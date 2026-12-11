import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:dummy_json_showcase/dependencies.dart';
import 'package:dummy_json_showcase/features/products/domain/product.dart';
import 'package:dummy_json_showcase/features/products/domain/product_page.dart';
import 'package:dummy_json_showcase/features/products/domain/product_repository.dart';
import 'package:dummy_json_showcase/features/products/presentation/product_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _ControlledProductRepository repository;

  setUp(() async {
    await configureDependencies();
    repository = _ControlledProductRepository();
    getIt.pushNewScope(
      init: (scope) => scope.registerSingleton<ProductRepository>(repository),
    );
  });
  tearDown(() => getIt.reset());

  testWidgets(
    'A late response from a cancelled search leaves the newer search active',
    (tester) async {
      final provider = getIt<ProductProvider>();
      try {
        await tester.pump();

        provider.updateQuery('camera');
        await tester.pump(const Duration(milliseconds: 300));
        final searchA = repository.searches.single;
        expect((searchA.query, searchA.limit, searchA.skip), ('camera', 20, 0));
        expect(provider.state, ProductLoadState.loading);

        provider.updateQuery('phone');
        expect(searchA.cancelled, isTrue);
        await tester.pump(const Duration(milliseconds: 299));
        expect(repository.searches, hasLength(1));
        await tester.pump(const Duration(milliseconds: 1));
        expect(repository.searches, hasLength(2));
        final searchB = repository.searches.last;
        expect((searchB.query, searchB.limit, searchB.skip), ('phone', 20, 0));
        expect(provider.state, ProductLoadState.loading);

        final phones = List.generate(
          20,
          (index) => _product(100 + index, 'Phone'),
        );
        searchB.response.complete(ProductPage(products: phones, total: 21));
        await tester.pump();
        expect(provider.products, orderedEquals(phones));
        expect(provider.state, ProductLoadState.loaded);
        expect(provider.paginationState, ProductPaginationState.idle);

        searchA.response.complete(
          ProductPage(products: [_product(1, 'Camera')], total: 1),
        );
        await tester.pump();
        expect(provider.products, orderedEquals(phones));
        expect(provider.state, ProductLoadState.loaded);
        expect(provider.paginationState, ProductPaginationState.idle);

        provider.loadMore();
        expect(repository.searches, hasLength(3));
        final nextPage = repository.searches.last;
        expect(
          (nextPage.query, nextPage.limit, nextPage.skip),
          ('phone', 20, 20),
        );
        expect(provider.paginationState, ProductPaginationState.loading);

        final lastPhone = _product(120, 'Phone');
        nextPage.response.complete(
          ProductPage(products: [lastPhone], total: 21),
        );
        await tester.pump();
        expect(provider.products, orderedEquals([...phones, lastPhone]));
        expect(provider.state, ProductLoadState.loaded);
        expect(provider.paginationState, ProductPaginationState.complete);
      } finally {
        provider.dispose();
      }
    },
  );

  test(
    'A failed deletion restores the product in order and allows a retry',
    () async {
      final camera = _product(1, 'Camera');
      final lens = _product(2, 'Lens');
      final tripod = _product(3, 'Tripod');
      final products = [camera, lens, tripod];
      repository.initialProducts = products;

      final provider = getIt<ProductProvider>();
      addTearDown(provider.dispose);
      final initialLoad = Completer<void>();
      void onInitialLoad() {
        if (provider.state == ProductLoadState.loading) return;
        provider.removeListener(onInitialLoad);
        initialLoad.complete();
      }

      provider.addListener(onInitialLoad);
      await initialLoad.future;
      expect(provider.products, orderedEquals(products));

      final deletion = provider.deleteProduct(lens.id);
      expect(provider.products, orderedEquals([camera, tripod]));
      expect(provider.isDeletingProduct(lens.id), isTrue);

      final request = repository.deletions.single;
      expect(request.id, lens.id);
      final failure = Exception('Product deletion failed');
      final deletionFailed = expectLater(deletion, throwsA(same(failure)));
      request.response.completeError(failure);
      await deletionFailed;

      expect(provider.products, orderedEquals(products));
      expect(provider.isDeletingProduct(lens.id), isFalse);

      await provider.refresh();
      expect(provider.products, orderedEquals(products));

      final retry = provider.deleteProduct(lens.id);
      expect(repository.deletions, hasLength(2));
      expect(repository.deletions.last.id, lens.id);
      repository.deletions.last.response.complete();
      await retry;
    },
  );
}

class _ControlledProductRepository implements ProductRepository {
  List<Product> initialProducts = const [];
  final searches = <_PendingSearch>[];
  final deletions = <({int id, Completer<void> response})>[];

  @override
  Future<Product> getProductById(int id) async => throw UnimplementedError();

  @override
  Future<void> deleteProduct(int id) {
    final response = Completer<void>();
    deletions.add((id: id, response: response));
    return response.future;
  }

  @override
  ProductRequest getProducts({required int limit, required int skip}) {
    return (
      result: Future.value(
        ProductPage(products: initialProducts, total: initialProducts.length),
      ),
      cancel: () {},
    );
  }

  @override
  ProductRequest searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) {
    final search = _PendingSearch(query: query, limit: limit, skip: skip);
    searches.add(search);
    return (
      result: search.response.future,
      // Cancellation leaves the response controllable so it can arrive late.
      cancel: () => search.cancelled = true,
    );
  }
}

class _PendingSearch {
  _PendingSearch({
    required this.query,
    required this.limit,
    required this.skip,
  });

  final String query;
  final int limit;
  final int skip;
  final response = Completer<ProductPage>();
  bool cancelled = false;
}

Product _product(int id, String name) {
  return Product(
    id: id,
    title: '$name $id',
    description: name,
    category: 'electronics',
    price: 100,
    discountPercentage: 0,
    rating: 5,
    stock: 1,
    thumbnail: '',
    images: const [],
  );
}
