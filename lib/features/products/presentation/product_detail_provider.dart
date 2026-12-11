import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import '../domain/product.dart';
import '../domain/product_repository.dart';

class ProductDetailProvider extends ChangeNotifier {
  final _repository = GetIt.instance<ProductRepository>();

  Product? _product;
  bool _isLoading = false;
  String? _errorMessage;
  int? _lastRequestedId;
  int _requestVersion = 0;
  bool _disposed = false;

  Product? get product => _product;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadProduct(int id) async {
    if (_disposed) return;

    final version = ++_requestVersion;
    _lastRequestedId = id;
    _product = null;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    if (!_isCurrentRequest(version)) return;

    try {
      final product = await _repository.getProductById(id);
      if (_isCurrentRequest(version)) _product = product;
    } on Exception {
      if (_isCurrentRequest(version)) {
        _errorMessage = 'Could not load the product. Please try again.';
      }
    } finally {
      if (_isCurrentRequest(version)) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> retry() async {
    final id = _lastRequestedId;
    if (id == null || _errorMessage == null) return;
    await loadProduct(id);
  }

  bool _isCurrentRequest(int version) =>
      !_disposed && version == _requestVersion;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
