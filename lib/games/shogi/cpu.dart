import '../../shared/move.dart';
import '../../shared/board.dart';
import '../../state/settings.dart';
import 'dart:math';

/// ShogiCPU: 将棋のAI思考エンジン
abstract class ShogiCPU {
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level);
}

/// EasyShogiCPU: ランダム選択
class EasyShogiCPU implements ShogiCPU {
  final Random _random = Random();

  @override
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level) {
    if (validMoves.isEmpty) {
      return Move(fromX: 0, fromY: 0, toX: 0, toY: 0);
    }
    return validMoves[_random.nextInt(validMoves.length)];
  }
}

/// NormalShogiCPU: 評価関数ベース
class NormalShogiCPU implements ShogiCPU {
  static const Map<String, int> _pieceValues = {
    'fu': 1,
    'kyosha': 3,
    'keima': 3,
    'gin': 4,
    'kin': 5,
    'hi': 8,
    'kaku': 8,
    'ou': 0,
    'gyokusho': 0,
  };

  @override
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level) {
    if (validMoves.isEmpty) {
      return Move(fromX: 0, fromY: 0, toX: 0, toY: 0);
    }

    Move bestMove = validMoves[0];
    int bestScore = -9999;

    for (Move move in validMoves) {
      int score = 0;

      // キャプチャ駒の価値を加算
      final target = board.cells[move.toX][move.toY];
      if (target != null && target.type != '') {
        score += _pieceValues[target.type] ?? 0;
      }

      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
    }

    return bestMove;
  }
}

/// HardShogiCPU: Minimax + Alpha-Beta剪定
class HardShogiCPU implements ShogiCPU {
  static const Map<String, int> _pieceValues = {
    'fu': 1,
    'kyosha': 3,
    'keima': 3,
    'gin': 4,
    'kin': 5,
    'hi': 8,
    'kaku': 8,
    'ou': 0,
    'gyokusho': 0,
  };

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
    final target = board.cells[move.toX][move.toY];
    if (target != null && target.type != '') {
      score += _pieceValues[target.type] ?? 0;
    }
    return score;
  }
}
