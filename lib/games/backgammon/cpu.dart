import '../../shared/move.dart';
import '../../shared/board.dart';
import '../../state/settings.dart';
import 'dart:math';

/// BackgammonCPU: バックギャモンのAI思考エンジン
abstract class BackgammonCPU {
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level);
}

/// EasyBackgammonCPU: ランダム選択
class EasyBackgammonCPU implements BackgammonCPU {
  final Random _random = Random();

  @override
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level) {
    if (validMoves.isEmpty) {
      return Move(fromX: 0, fromY: 0, toX: 0, toY: 0);
    }
    return validMoves[_random.nextInt(validMoves.length)];
  }
}

/// NormalBackgammonCPU: 戦術的手の選択
class NormalBackgammonCPU implements BackgammonCPU {
  @override
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level) {
    if (validMoves.isEmpty) {
      return Move(fromX: 0, fromY: 0, toX: 0, toY: 0);
    }

    // ゴールに近い駒を優先的に進める
    Move bestMove = validMoves[0];
    int bestWeight = -9999;

    for (Move move in validMoves) {
      int weight = 0;

      // ゴールに近いほど高いウェイト
      if (move.toX == 24) {
        weight += 100; // ゴール最優先
      } else if (move.toX >= 18) {
        weight += 50; // ゴール区間が次点
      } else {
        weight += move.toX; // 進行度
      }

      if (weight > bestWeight) {
        bestWeight = weight;
        bestMove = move;
      }
    }

    return bestMove;
  }
}

/// HardBackgammonCPU: 高度な戦術（ブロック・キャプチャー重視）
class HardBackgammonCPU implements BackgammonCPU {
  @override
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level) {
    if (validMoves.isEmpty) {
      return Move(fromX: 0, fromY: 0, toX: 0, toY: 0);
    }

    Move bestMove = validMoves[0];
    int bestScore = -9999;

    for (Move move in validMoves) {
      int score = _evaluateMove(board, move);
      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
    }

    return bestMove;
  }

  int _evaluateMove(Board board, Move move) {
    int score = 0;

    // ゴール優先
    if (move.toX == 24) {
      score += 100;
    } else if (move.toX >= 18) {
      score += 50;
    }

    // 相手駒を取ったらボーナス
    if (move.toX < 24 && board.cells[move.toX].isNotEmpty) {
      score += 30;
    }

    return score;
  }
}
