import 'dart:math';
import '../../shared/move.dart';
import '../../shared/board.dart';
import '../../state/settings.dart';

abstract class OthelloCPU {
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level);
}

class EasyOthelloCPU implements OthelloCPU {
  final Random _random = Random();

  @override
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level) {
    if (validMoves.isEmpty) {
      return Move(fromX: 0, fromY: 0, toX: 0, toY: 0);
    }
    return validMoves[_random.nextInt(validMoves.length)];
  }
}

class NormalOthelloCPU implements OthelloCPU {
  @override
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level) {
    if (validMoves.isEmpty) {
      return Move(fromX: 0, fromY: 0, toX: 0, toY: 0);
    }
    // 評価関数ベース
    return validMoves[0];
  }
}

class HardOthelloCPU implements OthelloCPU {
  @override
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level) {
    if (validMoves.isEmpty) {
      return Move(fromX: 0, fromY: 0, toX: 0, toY: 0);
    }
    // Minimax + Alpha-Beta
    return validMoves[0];
  }
}
