import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/location/location_service.dart';
import '../../core/market/market_config.dart';
import '../../core/theme/app_theme.dart';
import '../../models/address.dart';
import '../../providers/address_provider.dart';
import '../../providers/market_provider.dart';

/// Opens the create / edit address bottom sheet.
///
/// Returns the saved address, or null when the user cancels. [locationService]
/// is injectable so widget tests can fake the device position.
Future<Address?> showAddressEditor(
  BuildContext context, {
  Address? address,
  LocationService locationService = const LocationService(),
  bool autoLocate = false,
}) {
  return showModalBottomSheet<Address>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _AddressSheet(
      address: address,
      locationService: locationService,
      autoLocate: autoLocate,
    ),
  );
}

class _AddressSheet extends StatefulWidget {
  const _AddressSheet({
    this.address,
    required this.locationService,
    this.autoLocate = false,
  });

  final Address? address;
  final LocationService locationService;
  final bool autoLocate;

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _label = TextEditingController(text: widget.address?.label);
  late final _street = TextEditingController(text: widget.address?.street);
  late final _city = TextEditingController(text: widget.address?.city);
  late final _phone = TextEditingController(text: widget.address?.phone);
  late double? _latitude = widget.address?.latitude;
  late double? _longitude = widget.address?.longitude;
  bool _busy = false;
  bool _locating = false;
  String? _error;
  String? _locationError;

  bool get _editing => widget.address != null;

  @override
  void initState() {
    super.initState();
    if (widget.autoLocate) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _useLocation());
    }
  }

  @override
  void dispose() {
    _label.dispose();
    _street.dispose();
    _city.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _useLocation() async {
    setState(() {
      _locating = true;
      _locationError = null;
    });
    final result = await widget.locationService.locate();
    if (!mounted) {
      return;
    }
    setState(() {
      _locating = false;
      switch (result) {
        case LocationSuccess(:final latitude, :final longitude):
          _latitude = latitude;
          _longitude = longitude;
        case LocationError(:final failure):
          _locationError = _locationFailureMessage(failure);
      }
    });
  }

  String _locationFailureMessage(LocationFailure failure) {
    return switch (failure) {
      LocationFailure.serviceDisabled => context.l10n.locationServiceDisabled,
      LocationFailure.permissionDenied =>
        context.l10n.locationPermissionDenied,
      LocationFailure.permissionDeniedForever =>
        context.l10n.locationPermissionDeniedForever,
      LocationFailure.timeout => context.l10n.locationTimeout,
      LocationFailure.unsupported => context.l10n.locationUnsupported,
      LocationFailure.unknown => context.l10n.locationError,
    };
  }

  String get _coordinates {
    return '${_latitude!.toStringAsFixed(5)}, '
        '${_longitude!.toStringAsFixed(5)}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final provider = context.read<AddressProvider>();
    String? error;
    if (_editing) {
      error = await provider.update(
        widget.address!.id,
        label: _label.text,
        street: _street.text,
        city: _city.text,
        phone: _phone.text,
        latitude: _latitude,
        longitude: _longitude,
      );
    } else {
      error = await provider.create(
        label: _label.text,
        street: _street.text,
        city: _city.text,
        phone: _phone.text,
        latitude: _latitude,
        longitude: _longitude,
      );
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error == null) {
      Address? saved;
      if (provider.addresses.isNotEmpty) {
        if (_editing) {
          for (final item in provider.addresses) {
            if (item.id == widget.address!.id) {
              saved = item;
              break;
            }
          }
        }
        saved ??= provider.addresses.last;
      }
      Navigator.pop(context, saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 18,
          bottom: MediaQuery.of(context).viewInsets.bottom + 18,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _editing ? context.l10n.editAddress : context.l10n.newAddress,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _label,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: context.l10n.labelField,
                    prefixIcon: const Icon(Icons.bookmark_border),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? context.l10n.labelRequired
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _street,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: context.l10n.streetField,
                    prefixIcon: const Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? context.l10n.streetRequired
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _city,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: context.l10n.cityField,
                    prefixIcon: const Icon(Icons.location_city_outlined),
                    helperText: '${context.l10n.postcodeField} · '
                        '${context.watch<MarketProvider>().market.addressExample}',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? context.l10n.cityRequired
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: context.l10n.phoneField,
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? context.l10n.phoneRequired
                      : null,
                ),
                const SizedBox(height: 12),
                _LocationControl(
                  locating: _locating,
                  coordinates: _latitude != null && _longitude != null
                      ? _coordinates
                      : null,
                  error: _locationError,
                  onPressed: _locating ? null : _useLocation,
                  onClear: () => setState(() {
                    _latitude = null;
                    _longitude = null;
                    _locationError = null;
                  }),
                ),
                if (_latitude != null && _longitude != null) ...[
                  const SizedBox(height: 10),
                  _LocationMapPreview(
                    latitude: _latitude!,
                    longitude: _longitude!,
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(color: AppColors.sale),
                  ),
                ],
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _busy ? null : _save,
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(context.l10n.saveAddress),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Use my location" block shared by the create and edit forms.
class _LocationControl extends StatelessWidget {
  const _LocationControl({
    required this.locating,
    required this.coordinates,
    required this.error,
    required this.onPressed,
    required this.onClear,
  });

  final bool locating;
  final String? coordinates;
  final String? error;
  final VoidCallback? onPressed;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lavender,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: onPressed,
            icon: locating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.violet,
                    ),
                  )
                : const Icon(Icons.my_location, size: 18),
            label: Text(
              locating ? context.l10n.locating : context.l10n.useMyLocation,
            ),
          ),
          if (coordinates != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 16,
                  color: AppColors.violet,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.l10n.locationCaptured(coordinates!),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkPurple,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onClear,
                  tooltip: context.l10n.removeLocation,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close, size: 16),
                ),
              ],
            ),
          ],
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(
              error!,
              style: const TextStyle(fontSize: 12, color: AppColors.sale),
            ),
          ],
        ],
      ),
    );
  }
}

/// Keyless OpenStreetMap preview: a single public tile around the coordinates.
///
/// Tiles are loaded from `tile.openstreetmap.org` (no API key, attribution
/// required by their usage policy). When tiles are unavailable — offline or in
/// widget tests — a neutral placeholder is shown instead.
class _LocationMapPreview extends StatelessWidget {
  const _LocationMapPreview({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  static const int _zoom = 14;

  String get _tileUrl {
    final tiles = 1 << _zoom;
    // Clamp to the Web Mercator limit so log(tan(...)) stays finite.
    final lat = latitude.clamp(-85.0, 85.0);
    final x = (((longitude + 180) / 360) * tiles)
        .floor()
        .clamp(0, tiles - 1);
    final radians = lat * math.pi / 180;
    final y = ((1 - math.log(math.tan(radians) + 1 / math.cos(radians)) / math.pi) /
            2 *
            tiles)
        .floor()
        .clamp(0, tiles - 1);
    return 'https://tile.openstreetmap.org/$_zoom/$x/$y.png';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 130,
            width: double.infinity,
            child: Image.network(
              _tileUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppColors.lavender,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.map_outlined,
                  size: 30,
                  color: AppColors.violet,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.locationMapAttribution,
          style: const TextStyle(fontSize: 10, color: AppColors.textLight),
        ),
      ],
    );
  }
}
