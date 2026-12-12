import 'package:flutter/foundation.dart';

import '../core/api/api_client.dart';
import '../models/address.dart';

class AddressProvider extends ChangeNotifier {
  AddressProvider(this._api);

  final ApiClient _api;

  List<Address> _addresses = const [];
  bool _loading = false;
  String? _error;

  List<Address> get addresses => _addresses;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _api.get('/api/addresses');
      _addresses = (data as List<dynamic>)
          .map((json) => Address.fromJson(json as Map<String, dynamic>))
          .toList();
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> create({
    required String label,
    required String street,
    required String city,
    required String phone,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final data = await _api.post(
        '/api/addresses',
        body: {
          'label': label.trim(),
          'street': street.trim(),
          'city': city.trim(),
          'phone': phone.trim(),
          'latitude': latitude,
          'longitude': longitude,
        },
      ) as Map<String, dynamic>;
      _addresses = [..._addresses, Address.fromJson(data)];
      notifyListeners();
      return null;
    } on ApiException catch (error) {
      return error.message;
    }
  }

  Future<String?> update(
    int id, {
    required String label,
    required String street,
    required String city,
    required String phone,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final data = await _api.put(
        '/api/addresses/$id',
        body: {
          'label': label.trim(),
          'street': street.trim(),
          'city': city.trim(),
          'phone': phone.trim(),
          'latitude': latitude,
          'longitude': longitude,
        },
      ) as Map<String, dynamic>;
      final updated = Address.fromJson(data);
      _addresses = _addresses
          .map((address) => address.id == id ? updated : address)
          .toList();
      notifyListeners();
      return null;
    } on ApiException catch (error) {
      return error.message;
    }
  }

  Future<String?> delete(int id) async {
    try {
      await _api.delete('/api/addresses/$id');
      _addresses = _addresses.where((address) => address.id != id).toList();
      notifyListeners();
      return null;
    } on ApiException catch (error) {
      return error.message;
    }
  }

  void clear() {
    _addresses = const [];
    _error = null;
    notifyListeners();
  }
}
