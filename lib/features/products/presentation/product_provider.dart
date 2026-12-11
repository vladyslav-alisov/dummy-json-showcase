import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import '../domain/product.dart';
import '../domain/product_repository.dart';

enum ProductLoadState { loading, loaded, error }

enum ProductPaginationState { idle, loading, error, complete }

class ProductProvider extends ChangeNotifier {
  ProductProvider() {
    unawaited(_loadProducts());
  }

  static const _pageSize = 20;

  final _repository = GetIt.instance<ProductRepository>();
  final _productIds = <int>{};
  void Function()? _cancelLoad;
  bool _disposed = false;
  int _nextSkip = 0;

  ProductLoadState _state = ProductLoadState.loading;
  ProductPaginationState _paginationState = ProductPaginationState.idle;
  List<Product> _products = const [];

  ProductLoadState get state => _state;
  ProductPaginationState get paginationState => _paginationState;
  List<Product> get products => _products;

  void retry() {
    if (_disposed || _state != ProductLoadState.error) return;
    unawaited(_loadProducts());
  }

  void loadMore() {
    if (_disposed ||
        _state != ProductLoadState.loaded ||
        _paginationState != ProductPaginationState.idle) {
      return;
    }
    unawaited(_loadProducts());
  }

  void retryPagination() {
    if (_disposed || _paginationState != ProductPaginationState.error) return;
    unawaited(_loadProducts());
  }

  Future<void> _loadProducts() async {
    final isPagination = _state == ProductLoadState.loaded;
    if (isPagination) {
      _paginationState = ProductPaginationState.loading;
    } else {
      _state = ProductLoadState.loading;
    }
    notifyListeners();

    try {
      final request = _repository.getProducts(
        limit: _pageSize,
        skip: _nextSkip,
      );
      _cancelLoad = request.cancel;
      final page = await request.result;
      if (_disposed) return;
      if (page.products.isEmpty && _nextSkip < page.total) {
        throw const FormatException('Empty product page before the total.');
      }

      _products = List.unmodifiable([
        ..._products,
        for (final product in page.products)
          if (_productIds.add(product.id)) product,
      ]);
      _nextSkip += page.products.length;
      _paginationState = _nextSkip < page.total
          ? ProductPaginationState.idle
          : ProductPaginationState.complete;
      _state = ProductLoadState.loaded;
    } on Exception {
      if (_disposed) return;
      if (isPagination) {
        _paginationState = ProductPaginationState.error;
      } else {
        _state = ProductLoadState.error;
      }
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
