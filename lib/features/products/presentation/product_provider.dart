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
  bool _isRefreshing = false;
  int _requestVersion = 0;
  int _nextSkip = 0;

  ProductLoadState _state = ProductLoadState.loading;
  ProductPaginationState _paginationState = ProductPaginationState.idle;
  List<Product> _products = const [];

  ProductLoadState get state => _state;
  ProductPaginationState get paginationState => _paginationState;
  List<Product> get products => _products;

  void retry() {
    if (_disposed || _isRefreshing || _state != ProductLoadState.error) return;
    unawaited(_loadProducts());
  }

  void loadMore() {
    if (_disposed ||
        _isRefreshing ||
        _state != ProductLoadState.loaded ||
        _paginationState != ProductPaginationState.idle) {
      return;
    }
    unawaited(_loadProducts());
  }

  void retryPagination() {
    if (_disposed ||
        _isRefreshing ||
        _paginationState != ProductPaginationState.error) {
      return;
    }
    unawaited(_loadProducts());
  }

  Future<void> refresh() async {
    if (_disposed || _isRefreshing || _state == ProductLoadState.loading) {
      return;
    }
    await _loadProducts(refreshing: true);
  }

  bool _isCurrentRequest(int version) =>
      !_disposed && version == _requestVersion;

  Future<void> _loadProducts({bool refreshing = false}) async {
    final version = ++_requestVersion;
    final isPagination = !refreshing && _state == ProductLoadState.loaded;
    final skip = isPagination ? _nextSkip : 0;

    if (refreshing) {
      _isRefreshing = true;
      _cancelLoad?.call();
      if (_paginationState == ProductPaginationState.loading) {
        _paginationState = ProductPaginationState.idle;
      }
    } else if (isPagination) {
      _paginationState = ProductPaginationState.loading;
    } else {
      _state = ProductLoadState.loading;
    }

    try {
      final request = _repository.getProducts(limit: _pageSize, skip: skip);
      _cancelLoad = request.cancel;
      notifyListeners();
      final page = await request.result;
      if (!_isCurrentRequest(version)) return;
      if (page.products.isEmpty && skip < page.total) {
        throw const FormatException('Empty product page before the total.');
      }

      if (!isPagination) _productIds.clear();
      _products = List.unmodifiable([
        if (isPagination) ..._products,
        for (final product in page.products)
          if (_productIds.add(product.id)) product,
      ]);
      _nextSkip = skip + page.products.length;
      _paginationState = _nextSkip < page.total
          ? ProductPaginationState.idle
          : ProductPaginationState.complete;
      _state = ProductLoadState.loaded;
    } on Exception {
      if (!_isCurrentRequest(version)) return;
      if (refreshing) rethrow;
      if (isPagination) {
        _paginationState = ProductPaginationState.error;
      } else {
        _state = ProductLoadState.error;
      }
    } finally {
      if (_isCurrentRequest(version)) {
        _cancelLoad = null;
        _isRefreshing = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelLoad?.call();
    super.dispose();
  }
}
