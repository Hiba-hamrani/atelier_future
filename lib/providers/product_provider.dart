import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/product_service.dart';

enum LoadStatus { loading, success, error }

class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  List<Product> _products = [];
  LoadStatus _status = LoadStatus.loading;
  String? _errorMessage;

  List<Product> get products => _products;
  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  // ───── Filtre (ex. 5) et recherche (ex. 6) ─────
  String? _selectedCategory;   // null = toutes
  String _query = '';

  String? get selectedCategory => _selectedCategory;

  // catégories sans doublons
  List<String> get categories =>
      _products.map((p) => p.category).toSet().toList();

  // produits filtrés
  List<Product> get filtered {
    return _products.where((p) {
      final okCategory =
          _selectedCategory == null || p.category == _selectedCategory;
      final okQuery = p.name.toLowerCase().contains(_query.toLowerCase());
      return okCategory && okQuery;
    }).toList();
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setQuery(String query) {
    _query = query;
    notifyListeners();
  }
  Future<void> loadProducts() async {
    _status = LoadStatus.loading;
    notifyListeners();

    try {
      _products = await _service.fetchProducts();
      _status = LoadStatus.success;
    } catch (e) {
      _status = LoadStatus.error;
      _errorMessage = e.toString();
    }

    notifyListeners();
  }
}