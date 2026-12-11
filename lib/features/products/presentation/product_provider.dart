import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import '../domain/product.dart';
import '../domain/product_repository.dart';

enum ProductLoadState { loading, loaded, error }

enum ProductPaginationState { idle, loading, error, complete, cancelled }

enum ProductRefreshState { idle, loading, error }

class ProductProvider extends ChangeNotifier {
  ProductProvider() {
    unawaited(_loadProducts());
  }

  static const _pageSize = 20;
  static const _searchDebounce = Duration(milliseconds: 300);

  final _repository = GetIt.instance<ProductRepository>();
  final _productIds = <int>{};
  Timer? _searchTimer;
  void Function()? _cancelLoad;
  bool _disposed = false;
  int _requestVersion = 0;
  int _nextSkip = 0;
  String _query = '';

  ProductLoadState _state = ProductLoadState.loading;
  ProductPaginationState _paginationState = ProductPaginationState.idle;
  ProductRefreshState _refreshState = ProductRefreshState.idle;
  List<Product> _products = const [];

  ProductLoadState get state => _state;
  ProductPaginationState get paginationState => _paginationState;
  ProductRefreshState get refreshState => _refreshState;
  List<Product> get products => _products;
  bool get isSearching => _query.isNotEmpty;
  bool get _isRefreshing => _refreshState == ProductRefreshState.loading;

  void updateQuery(String input) {
    final query = input.trim();
    if (_disposed || query == _query) return;

    final version = ++_requestVersion;
    _searchTimer?.cancel();
    _cancelRequest();

    _query = query;
    _refreshState = ProductRefreshState.idle;
    _nextSkip = 0;
    _productIds.clear();
    _products = const [];
    _state = ProductLoadState.loading;
    _paginationState = ProductPaginationState.idle;

    _searchTimer = Timer(_searchDebounce, () {
      if (!_isCurrentRequest(version)) return;
      _searchTimer = null;
      unawaited(_loadProducts());
    });
    notifyListeners();
  }

  void retry() {
    if (_disposed || _isRefreshing || _state != ProductLoadState.error) return;
    unawaited(_loadProducts());
  }

  void loadMore() {
    if (_disposed ||
        _isRefreshing ||
        _state != ProductLoadState.loaded ||
        (_paginationState != ProductPaginationState.idle &&
            _paginationState != ProductPaginationState.cancelled)) {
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
    await _loadProducts(refreshing: _state == ProductLoadState.loaded);
  }

  bool _isCurrentRequest(int version) =>
      !_disposed && version == _requestVersion;

  void _cancelRequest() {
    final cancel = _cancelLoad;
    _cancelLoad = null;
    cancel?.call();
  }

  Future<void> _loadProducts({bool refreshing = false}) async {
    final version = ++_requestVersion;
    final isPagination = !refreshing && _state == ProductLoadState.loaded;
    final skip = isPagination ? _nextSkip : 0;

    if (refreshing) {
      _refreshState = ProductRefreshState.loading;
      _cancelRequest();
      if (_paginationState == ProductPaginationState.loading) {
        _paginationState = ProductPaginationState.cancelled;
      }
    } else if (isPagination) {
      _paginationState = ProductPaginationState.loading;
    } else {
      _state = ProductLoadState.loading;
    }

    try {
      final request = isSearching
          ? _repository.searchProducts(
              query: _query,
              limit: _pageSize,
              skip: skip,
            )
          : _repository.getProducts(limit: _pageSize, skip: skip);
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
    } on ProductRequestCancelled {
      if (!_isCurrentRequest(version) || refreshing) return;
      if (isPagination) {
        _paginationState = ProductPaginationState.cancelled;
      } else {
        _state = ProductLoadState.loaded;
        _paginationState = ProductPaginationState.complete;
      }
    } on Exception {
      if (!_isCurrentRequest(version)) return;
      if (refreshing) {
        _refreshState = ProductRefreshState.error;
      } else if (isPagination) {
        _paginationState = ProductPaginationState.error;
      } else {
        _state = ProductLoadState.error;
      }
    } finally {
      if (_isCurrentRequest(version)) {
        _cancelLoad = null;
        if (_isRefreshing) _refreshState = ProductRefreshState.idle;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _searchTimer?.cancel();
    _cancelRequest();
    super.dispose();
  }
}
