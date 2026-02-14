import 'package:flutter/material.dart';

class Responsive {
  static double getBoardSize(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return size.width < size.height ? size.width * 0.95 : size.height * 0.95;
  }
}
