import 'package:flutter/foundation.dart';

class NavViewModel extends ChangeNotifier {
  int _currentIndex = 0;

  NavViewModel();

  int get currentIndex => _currentIndex;

  void updateIndex(int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }
}
