import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/api_client.dart';
import '../data/product_repository.dart';
import '../models/product.dart';
import '../models/product_page.dart';
import 'catalog_state.dart';

class CatalogProvider extends ChangeNotifier {
  CatalogProvider(
    this._repository, {
    this.pageSize = 20,
    this.debounce = const Duration(milliseconds: 400),
  });

  final ProductRepository _repository;
  final int pageSize;
  final Duration debounce;

  final List<Product> _products = [];
  List<String> _categories = [];
  String? _category;
  String _query = '';
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _error;

  Timer? _debounceTimer;
  int _requestId = 0;

  List<Product> get products => List.unmodifiable(_products);
  List<String> get categories => _categories;
  String? get category => _category;
  String get query => _query;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;

  CatalogState get state {
    final message = _error;
    if (_products.isNotEmpty) return Loaded(products, hasMore);
    if (_isLoading) return const Loading();
    if (message != null) return Failed(message);
    return const Empty();
  }

  Future<void> loadInitial() async {
    await Future.wait([_loadCategories(), refresh()]);
  }

  Future<void> _loadCategories() async {
    try {
      _categories = await _repository.fetchCategories();
      notifyListeners();
    } on ApiException catch (_) {
    }
  }

  Future<void> refresh() async {
    final id = ++_requestId;
    _isLoading = true;
    _isLoadingMore = false;
    _error = null;
    notifyListeners();
    try {
      final page = await _fetch(skip: 0);
      if (id != _requestId) return;
      _products
        ..clear()
        ..addAll(page.products);
      _hasMore = page.hasMore;
    } on ApiException catch (e) {
      if (id != _requestId) return;
      _products.clear();
      _error = e.message;
    } finally {
      if (id == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    final isTyping = _debounceTimer?.isActive ?? false;
    if (_isLoading || _isLoadingMore || !_hasMore || _error != null || isTyping) {
      return;
    }
    final id = _requestId;
    _isLoadingMore = true;
    notifyListeners();
    try {
      final page = await _fetch(skip: _products.length);
      if (id != _requestId) return;
      _products.addAll(page.products);
      _hasMore = page.hasMore;
    } on ApiException catch (e) {
      if (id != _requestId) return;
      _error = e.message;
    } finally {
      if (id == _requestId) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<void> setCategory(String? category) {
    _debounceTimer?.cancel();
    _category = category;
    _query = '';
    return refresh();
  }

  void setQuery(String query) {
    _query = query.trim();
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      _category = null;
      refresh();
    });
  }

  Future<ProductPage> _fetch({required int skip}) {
    if (_query.isNotEmpty) {
      return _repository.search(_query, limit: pageSize, skip: skip);
    }
    return _repository.fetchProducts(
      limit: pageSize,
      skip: skip,
      category: _category,
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
