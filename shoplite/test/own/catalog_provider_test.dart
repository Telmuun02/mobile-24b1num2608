import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shoplite/data/api_client.dart';
import 'package:shoplite/data/product_repository.dart';
import 'package:shoplite/models/product.dart';
import 'package:shoplite/models/product_page.dart';
import 'package:shoplite/providers/catalog_provider.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockProductRepository repo;
  late CatalogProvider catalog;

  setUp(() {
    repo = MockProductRepository();
    catalog = CatalogProvider(repo, pageSize: 1);
  });

  tearDown(() => catalog.dispose());

  test('loadMore: дараагийн хуудсыг skip-ээр авч, жагсаалтад нэмнэ', () async {
    when(() => repo.fetchProducts(limit: 1, skip: 0)).thenAnswer(
      (_) async => const ProductPage(
        products: [Product(id: 1, title: 'Bag', price: 50)],
        total: 2,
        skip: 0,
        limit: 1,
      ),
    );
    when(() => repo.fetchProducts(limit: 1, skip: 1)).thenAnswer(
      (_) async => const ProductPage(
        products: [Product(id: 2, title: 'Shoe', price: 20)],
        total: 2,
        skip: 1,
        limit: 1,
      ),
    );

    await catalog.refresh();
    await catalog.loadMore();

    expect(catalog.products.map((p) => p.id), [1, 2]);
    expect(catalog.hasMore, isFalse);
    verify(() => repo.fetchProducts(limit: 1, skip: 1)).called(1);
  });

  test(
    'refresh: repository алдаа өгвөл мессежийг хадгалж, ачаалалт зогсоно',
    () async {
      when(() => repo.fetchProducts(limit: 1, skip: 0))
          .thenThrow(const ApiException('Сүлжээ алга'));

      await catalog.refresh();

      expect(catalog.error, 'Сүлжээ алга');
      expect(catalog.products, isEmpty);
      expect(catalog.isLoading, isFalse);
    },
  );
}
