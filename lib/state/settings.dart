import 'package:flutter/foundation.dart';

enum CpuLevel { easy, normal, hard }

class Settings extends ChangeNotifier {
  CpuLevel cpuLevel = CpuLevel.easy;
  void setCpuLevel(CpuLevel level) {
    cpuLevel = level;
    notifyListeners();
  }
}
