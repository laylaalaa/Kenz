import 'package:Kenz/features/products/models/product_model.dart';
import 'package:flutter/foundation.dart';

class FavouritesViewModel extends ChangeNotifier {
  final List<ProductModel> _items = [];

  List<ProductModel> get items => List.unmodifiable(_items);

  int get count => _items.length;

  bool isFavourite(int productId) {
    return _items.any((product) => product.id == productId);
  }

  bool toggleFavourite(ProductModel product) {
    final index = _items.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _items.removeAt(index);
      notifyListeners();
      return false;
    } else {
      _items.add(product);
      notifyListeners();
      return true;
    }
  }

  void removeFavourite(int productId) {
    _items.removeWhere((p) => p.id == productId);
    notifyListeners();
  }

  void clearFavourites() {
    _items.clear();
    notifyListeners();
  }
}
