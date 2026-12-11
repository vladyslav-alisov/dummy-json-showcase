import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../dependencies.dart';
import '../../auth/presentation/auth_provider.dart';
import 'product_detail_screen.dart';
import 'product_list_screen/product_list_item.dart';
import 'product_list_screen/product_search_field.dart';
import 'product_provider.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProductProvider>(
      create: (_) => getIt<ProductProvider>(),
      child: const _ProductListScreenBody(),
    );
  }
}

class _ProductListScreenBody extends StatefulWidget {
  const _ProductListScreenBody();

  @override
  State<_ProductListScreenBody> createState() => _ProductListScreenBodyState();
}

class _ProductListScreenBodyState extends State<_ProductListScreenBody> {
  static const _loadMoreThreshold = 300.0;

  final _scrollController = ScrollController(keepScrollOffset: false);
  final _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreNearEnd);
  }

  void _loadMoreNearEnd() {
    if (!mounted || !_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.hasContentDimensions &&
        position.extentAfter <= _loadMoreThreshold) {
      context.read<ProductProvider>().loadMore();
    }
  }

  Future<void> _openProduct(int id) async {
    FocusScope.of(context).unfocus();
    final provider = context.read<ProductProvider>();
    final deleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ChangeNotifierProvider<ProductProvider>.value(
          value: provider,
          child: ProductDetailScreen(productId: id),
        ),
      ),
    );

    if (!mounted ||
        deleted != true ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Product deleted.')));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          TextButton(
            onPressed: context.read<AuthProvider>().logout,
            child: const Text('Log out'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: ProductSearchField(onChanged: provider.updateQuery),
                ),
                if (provider.refreshState == ProductRefreshState.error)
                  MaterialBanner(
                    content: Text(
                      provider.isSearching
                          ? 'Could not refresh search results.'
                          : 'Could not refresh products.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () =>
                            _refreshIndicatorKey.currentState?.show(),
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                Expanded(
                  child: switch (provider.state) {
                    ProductLoadState.loading => Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: provider.isSearching
                            ? 'Searching products'
                            : 'Loading products',
                      ),
                    ),
                    ProductLoadState.loaded ||
                    ProductLoadState.error => RefreshIndicator(
                      key: _refreshIndicatorKey,
                      onRefresh: provider.refresh,
                      child: provider.products.isEmpty
                          ? _buildPlaceholder(provider)
                          : _buildList(provider),
                    ),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder(ProductProvider provider) {
    return CustomScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: provider.state == ProductLoadState.error
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          provider.isSearching
                              ? 'Could not search products.'
                              : 'Could not load products.',
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: provider.retry,
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  )
                : Text(
                    provider.isSearching
                        ? 'No products match your search.'
                        : 'No products available.',
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildList(ProductProvider provider) {
    final products = provider.products;
    if (provider.paginationState == ProductPaginationState.idle) {
      // A page can leave the list near the bottom without another scroll event.
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadMoreNearEnd());
    }

    final footer = switch (provider.paginationState) {
      ProductPaginationState.loading => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Loading more products',
          ),
        ),
      ),
      ProductPaginationState.error => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Could not load more products.'),
            TextButton(
              onPressed: provider.refreshState == ProductRefreshState.loading
                  ? null
                  : provider.retryPagination,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
      ProductPaginationState.idle ||
      ProductPaginationState.complete ||
      ProductPaginationState.cancelled => null,
    };

    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: products.length + (footer == null ? 0 : 1),
      itemBuilder: (context, index) {
        if (index == products.length) return footer;
        final product = products[index];
        return ProductListItem(
          product: product,
          onTap: () => _openProduct(product.id),
        );
      },
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
