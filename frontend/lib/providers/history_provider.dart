import 'package:flutter/foundation.dart';

import '../models/product.dart';

/// In-memory browsing history used for "Recently viewed" and the
/// recommendation score. It is deliberately local to the device.
class HistoryProvider extends ChangeNotifier {
  final List<Product> _viewed = [];

  List<Product> get recentlyViewed => List.unmodifiable(_viewed);

  void record(Product product) {
    _viewed.removeWhere((item) => item.id == product.id);
    _viewed.insert(0, product);
    if (_viewed.length > 12) {
      _viewed.removeRange(12, _viewed.length);
    }
    notifyListeners();
  }

  void clear() {
    _viewed.clear();
    notifyListeners();
  }
}
