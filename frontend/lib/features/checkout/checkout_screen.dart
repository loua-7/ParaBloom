import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/market/market_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../models/pickup_point.dart';
import '../../providers/address_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/market_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/pickup_provider.dart';
import '../../providers/promo_provider.dart';
import '../orders/order_confirmation_screen.dart';
import '../profile/address_form_dialog.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _step = 0;
  bool _pickup = false;
  bool _express = false;
  int? _addressId;
  int? _pickupPointId;
  String _payment = 'CARD';
  bool _submitting = false;
  String? _error;
  final _notes = TextEditingController();

  static const _methodIcons = {
    'CARD': Icons.credit_card,
    'WALLET': Icons.account_balance_wallet_outlined,
    'COD': Icons.payments_outlined,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final addresses = context.read<AddressProvider>();
      final pickup = context.read<PickupProvider>();
      if (addresses.addresses.isEmpty) {
        await addresses.load();
      }
      if (!pickup.loaded && !pickup.loading) {
        await pickup.load();
      }
      if (!mounted) {
        return;
      }
      if (_addressId == null && addresses.addresses.isNotEmpty) {
        setState(() => _addressId = addresses.addresses.first.id);
      }
      if (_pickupPointId == null && pickup.points.isNotEmpty) {
        setState(() => _pickupPointId = pickup.points.first.id);
      }
    });
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  bool get _canContinue {
    if (_step == 0) {
      if (_pickup) {
        return _pickupPointId != null;
      }
      return _addressId != null;
    }
    return true;
  }

  String get _deliveryOption => _pickup
      ? 'PICKUP'
      : (_express ? 'EXPRESS' : 'STANDARD');

  PickupPoint? get _selectedPoint {
    for (final point in context.read<PickupProvider>().points) {
      if (point.id == _pickupPointId) {
        return point;
      }
    }
    return null;
  }

  void _next() {
    if (_step < 2) {
      setState(() {
        _step += 1;
        _error = null;
      });
      return;
    }
    _submit();
  }

  void _previous() {
    if (_step == 0) {
      Navigator.pop(context);
      return;
    }
    setState(() => _step -= 1);
  }

  Future<void> _submit() async {
    final cart = context.read<CartProvider>();
    final promo = context.read<PromoProvider>();
    if (cart.isEmpty) {
      setState(() => _error = context.l10n.errorEmptyCart);
      return;
    }
    if (!_pickup && _addressId == null) {
      setState(() {
        _step = 0;
        _error = context.l10n.chooseAddress;
      });
      return;
    }
    if (_pickup && _pickupPointId == null) {
      setState(() {
        _step = 0;
        _error = context.l10n.pickupPointRequired;
      });
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final point = _selectedPoint;
      final order = await context.read<OrdersProvider>().create(
            items: cart.items,
            pickup: _pickup,
            addressId: _pickup ? null : _addressId,
            paymentMethod: _payment,
            promoCode: promo.code,
            deliveryOption: _deliveryOption,
            pickupPointId: _pickup ? _pickupPointId?.toString() : null,
            pickupPointName: _pickup ? point?.name : null,
            orderNotes: _notes.text,
          );
      if (!mounted) {
        return;
      }
      cart.clear();
      promo.clear();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderConfirmationScreen(order: order),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final promo = context.watch<PromoProvider>();
    final addresses = context.watch<AddressProvider>();
    final pickupPoints = context.watch<PickupProvider>();
    final config = context.watch<MarketProvider>().config;
    final discount = cart.discount(promo.percent);
    final delivery = cart.delivery(
      pickup: _pickup,
      promoPercent: promo.percent,
      express: _express,
    );
    final total = cart.total(
      pickup: _pickup,
      promoPercent: promo.percent,
      express: _express,
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.checkoutTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: CenteredBox(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: _Stepper(current: _step),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: switch (_step) {
                    0 => _deliveryStep(addresses, pickupPoints, config),
                    1 => _paymentStep(),
                    _ => _confirmStep(
                        cart,
                        promo,
                        config: config,
                        delivery: delivery,
                        discount: discount,
                        total: total,
                      ),
                  },
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: AppColors.sale,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _submitting ? null : _previous,
                        child: Text(
                          _step == 0
                              ? context.l10n.backToCart
                              : context.l10n.back,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: (!_canContinue || _submitting) ? null : _next,
                        child: _submitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _step == 2
                                    ? context.l10n.payAmount(
                                        config.money(total),
                                      )
                                    : context.l10n.continueLabel,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _deliveryStep(
    AddressProvider addresses,
    PickupProvider pickupPoints,
    MarketConfig config,
  ) {
    return Column(
      key: const ValueKey(0),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(context.l10n.receptionMode),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ModeCard(
                selected: !_pickup,
                icon: Icons.local_shipping_outlined,
                title: context.l10n.deliveryOption,
                subtitle: context.l10n.deliveryFeeShort(
                  config.money(CartProvider.deliveryFee),
                  config.money(context.read<CartProvider>().freeDeliveryFrom),
                ),
                onTap: () => setState(() => _pickup = false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ModeCard(
                selected: _pickup,
                icon: Icons.storefront_outlined,
                title: context.l10n.pickupOption,
                subtitle: context.l10n.freeInPharmacy,
                onTap: () => setState(() => _pickup = true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        if (!_pickup) ...[
          SectionTitle(context.l10n.deliverySection),
          const SizedBox(height: 10),
          ChoiceTile(
            selected: !_express,
            onTap: () => setState(() => _express = false),
            icon: Icons.local_shipping_outlined,
            title: context.l10n.deliveryStandard,
            subtitle: context.l10n.deliveryStandardFee(
              config.money(CartProvider.deliveryFee),
            ),
          ),
          ChoiceTile(
            selected: _express,
            onTap: () => setState(() => _express = true),
            icon: Icons.bolt_outlined,
            title: context.l10n.deliveryExpress,
            subtitle: context.l10n.deliveryExpressFee(
              config.money(CartProvider.expressFee),
            ),
          ),
          const SizedBox(height: 22),
          SectionTitle(context.l10n.deliveryAddress),
          const SizedBox(height: 10),
          if (addresses.loading)
            LoadingState(label: context.l10n.loadingAddresses)
          else if (addresses.addresses.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(context.l10n.noAddressStored),
            )
          else
            ...addresses.addresses.map(
              (address) => ChoiceTile(
                selected: _addressId == address.id,
                onTap: () => setState(() => _addressId = address.id),
                icon: Icons.location_on_outlined,
                title: '${address.label} · ${address.city}',
                subtitle: '${address.street} · ${address.phone}',
              ),
            ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final created = await showAddressEditor(
                  context,
                  autoLocate: true,
                );
                if (!mounted || created == null) {
                  return;
                }
                setState(() => _addressId = created.id);
              },
              icon: const Icon(Icons.my_location),
              label: Text(context.l10n.useMyLocation),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final created = await showAddressEditor(context);
                if (!mounted || created == null) {
                  return;
                }
                setState(() => _addressId = created.id);
              },
              icon: const Icon(Icons.add_location_alt_outlined),
              label: Text(context.l10n.addAddress),
            ),
          ),
        ] else ...[
          SectionTitle(context.l10n.pickupPointTitle),
          const SizedBox(height: 6),
          Text(
            context.l10n.pickupPointChoose,
            style: const TextStyle(color: AppColors.textLight),
          ),
          const SizedBox(height: 10),
          if (pickupPoints.loading && pickupPoints.points.isEmpty)
            LoadingState(label: context.l10n.loading)
          else if (pickupPoints.points.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(pickupPoints.error ?? context.l10n.pickupPointChoose),
            )
          else
            ...pickupPoints.points.map(
              (point) => ChoiceTile(
                selected: _pickupPointId == point.id,
                onTap: () => setState(() {
                  _pickupPointId = point.id;
                  _error = null;
                }),
                icon: Icons.storefront_outlined,
                title: point.name,
                subtitle: '${point.fullAddress}\n'
                    '${context.l10n.pickupHoursLabel(point.hours)}',
              ),
            ),
        ],
        const SizedBox(height: 22),
        SectionTitle(context.l10n.orderNotes),
        const SizedBox(height: 8),
        TextField(
          controller: _notes,
          maxLines: 3,
          maxLength: 240,
          decoration: InputDecoration(
            hintText: context.l10n.orderNotesHint,
            prefixIcon: const Icon(Icons.edit_note_outlined),
          ),
        ),
      ],
    );
  }

  Widget _paymentStep() {
    final methods = [
      (
        'CARD',
        context.l10n.cardPayment,
        context.l10n.cardHint,
        _methodIcons['CARD']!,
      ),
      (
        'WALLET',
        context.l10n.walletPayment,
        context.l10n.walletHint,
        _methodIcons['WALLET']!,
      ),
      (
        'COD',
        context.l10n.codPayment,
        context.l10n.codHint,
        _methodIcons['COD']!,
      ),
    ];

    return Column(
      key: const ValueKey(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(context.l10n.paymentMode),
        const SizedBox(height: 10),
        ...methods.map(
          (method) => ChoiceTile(
            selected: _payment == method.$1,
            onTap: () => setState(() => _payment = method.$1),
            icon: method.$4,
            title: method.$2,
            subtitle: method.$3,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: AppColors.cardBorder,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: AppColors.violet),
              const SizedBox(width: 10),
              Expanded(child: Text(context.l10n.simulatedPayment)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _confirmStep(
    CartProvider cart,
    PromoProvider promo, {
    required MarketConfig config,
    required double delivery,
    required double discount,
    required double total,
  }) {
    final rate = config.market.vatRate;
    final point = _selectedPoint;
    return Column(
      key: const ValueKey(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(context.l10n.orderSummary),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: AppColors.cardBorder,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              for (final item in cart.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.quantity} × ${item.product.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(config.money(item.lineTotal)),
                    ],
                  ),
                ),
              const Divider(height: 22),
              SummaryRow(
                context.l10n.subtotal,
                config.money(cart.subtotal),
              ),
              if (discount > 0)
                SummaryRow(
                  '${context.l10n.discountLabel} ${promo.code}',
                  '-${config.money(discount)}',
                  color: AppColors.sale,
                ),
              SummaryRow(
                context.l10n.deliveryLabel,
                _pickup
                    ? context.l10n.pickupInPharmacy
                    : (delivery == 0
                        ? context.l10n.free
                        : config.money(delivery)),
              ),
              SummaryRow(
                context.l10n.totalLabel,
                config.money(total),
                bold: true,
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  context.l10n.vatLine(
                    rate.toStringAsFixed(0),
                    config.vatAmount(total, rate: rate),
                  ),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textLight,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.receptionLabel,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                _pickup
                    ? (point == null
                        ? context.l10n.pickupInPharmacy
                        : '${point.name} · ${point.fullAddress}')
                    : '${_deliveryOption == 'EXPRESS' ? context.l10n.deliveryExpress : context.l10n.deliveryStandard} · '
                        '${_selectedAddressLabel()}',
                style: const TextStyle(color: AppColors.textLight),
              ),
              if (_pickup && point != null) ... [
                const SizedBox(height: 2),
                Text(
                  context.l10n.pickupHoursLabel(point.hours),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textLight,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                context.l10n.paymentLabelCheckout,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                paymentMethodLabel(context.l10n, _payment),
                style: const TextStyle(color: AppColors.textLight),
              ),
              if (_notes.text.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  context.l10n.orderNotes,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  _notes.text.trim(),
                  style: const TextStyle(color: AppColors.textLight),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _selectedAddressLabel() {
    final addresses = context.read<AddressProvider>().addresses;
    for (final address in addresses) {
      if (address.id == _addressId) {
        return '${address.label} · ${address.full}';
      }
    }
    return context.l10n.addressToConfirm;
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    final labels = [
      context.l10n.stepReception,
      context.l10n.stepPayment,
      context.l10n.stepSummary,
    ];
    return Row(
      children: List.generate(labels.length, (index) {
        final done = index < current;
        final active = index == current;
        return Expanded(
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active || done ? AppColors.violet : AppColors.border,
                  shape: BoxShape.circle,
                ),
                child: done
                    ? const Icon(Icons.check, size: 17, color: Colors.white)
                    : Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: active ? Colors.white : AppColors.textLight,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  labels[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? AppColors.darkPurple : AppColors.textLight,
                  ),
                ),
              ),
              if (index < labels.length - 1)
                Container(
                  width: 14,
                  height: 2,
                  color: done ? AppColors.violet : AppColors.border,
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.chipSelected : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.violet : AppColors.border,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.violet),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: AppColors.textLight),
            ),
          ],
        ),
      ),
    );
  }
}
