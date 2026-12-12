import 'package:flutter/foundation.dart';

import '../core/api/api_client.dart';
import '../models/pickup_point.dart';

/// Public list of partner pharmacies offering Click & Collect.
class PickupProvider extends ChangeNotifier {
  PickupProvider(this._api);

  final ApiClient _api;

  List<PickupPoint> _points = const [];
  bool _loading = false;
  String? _error;

  List<PickupPoint> get points => _points;
  bool get loading => _loading;
  String? get error => _error;
  bool get loaded => _points.isNotEmpty;

  Future<void> load() async {
    if (_loading) {
      return;
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _api.get('/api/pickup-points') as List<dynamic>;
      _points = data
          .map((json) => PickupPoint.fromJson(json as Map<String, dynamic>))
          .toList();
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
