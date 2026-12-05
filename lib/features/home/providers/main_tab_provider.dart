import 'package:flutter/foundation.dart';

class MainTabProvider extends ChangeNotifier {
  static const home = 0;
  static const friends = 1;
  static const courses = 2;
  static const articles = 3;
  static const music = 4;
  static const profile = 5;

  int _index = home;

  int get index => _index;

  void select(int index) {
    if (index == _index) return;

    _index = index;
    notifyListeners();
  }
}
