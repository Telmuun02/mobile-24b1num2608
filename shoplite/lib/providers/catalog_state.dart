import '../models/product.dart';

sealed class CatalogState {
  const CatalogState();
}

class Loading extends CatalogState {
  const Loading();
}

class Loaded extends CatalogState {
  const Loaded(this.products, this.hasMore);

  final List<Product> products;
  final bool hasMore;
}

class Failed extends CatalogState {
  const Failed(this.message);

  final String message;
}

class Empty extends CatalogState {
  const Empty();
}
