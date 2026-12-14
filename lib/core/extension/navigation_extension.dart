import 'package:flutter/material.dart';

extension NavigationExtension on BuildContext {
  Future<T?> push<T>(Widget screen) {
    return Navigator.of(this)
        .push<T>(MaterialPageRoute(builder: (_) => screen));
  }

  Future<T?> pushReplacement<T, T0>(Widget screen) {
    return Navigator.of(this)
        .pushReplacement<T, T0>(MaterialPageRoute(builder: (_) => screen));
  }

  void pop<T>([T? result]) {
    Navigator.of(this).pop(result);
  }
}
