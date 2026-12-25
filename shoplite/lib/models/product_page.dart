import 'product.dart';

class ProductPage {
  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  const ProductPage({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory ProductPage.fromJson(Map<String, dynamic> json) {
    return ProductPage(
      products: [
        for (final item in json['products'] as List)
          Product.fromJson(item as Map<String, dynamic>),
      ],
      total: json['total'] as int? ?? 0,
      skip: json['skip'] as int? ?? 0,
      limit: json['limit'] as int? ?? 0,
    );
  }

  bool get hasMore {
    return skip + products.length < total;
  }
}
