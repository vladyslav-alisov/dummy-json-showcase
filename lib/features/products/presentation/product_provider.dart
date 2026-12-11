import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import '../domain/product.dart';
import '../domain/product_repository.dart';

enum ProductLoadState { loading, loaded, error }

class ProductProvider extends ChangeNotifier {
  ProductProvider() {
    unawaited(_loadProducts());
  }

  final _repository = GetIt.instance<ProductRepository>();
  void Function()? _cancelLoad;
  bool _disposed = false;

  ProductLoadState _state = ProductLoadState.loading;
  List<Product> _products = const [];

  ProductLoadState get state => _state;
  List<Product> get products => _products;

  void retry() {
    if (_disposed || _state != ProductLoadState.error) return;

    _state = ProductLoadState.loading;
    notifyListeners();
    unawaited(_loadProducts());
  }

  Future<void> _loadProducts() async {
    try {
      final request = _repository.getProducts(limit: 20, skip: 0);
      _cancelLoad = request.cancel;
      final products = await request.result;
      if (_disposed) return;
      _products = products;
      _state = ProductLoadState.loaded;
    } on Exception {
      if (_disposed) return;
      _state = ProductLoadState.error;
    } finally {
      _cancelLoad = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelLoad?.call();
    super.dispose();
  }
}
