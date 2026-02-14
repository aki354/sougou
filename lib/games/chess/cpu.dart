import '../../shared/move.dart';
import '../../shared/board.dart';
import '../../state/settings.dart';
import 'dart:math';

/// ChessCPU: チェスのAI思考エンジン
abstract class ChessCPU {
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level);
}

/// EasyChessCPU: ランダム選択
class EasyChessCPU implements ChessCPU {
  final Random _random = Random();

  @override
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level) {
    if (validMoves.isEmpty) {
      return Move(fromX: 0, fromY: 0, toX: 0, toY: 0);
    }
    return validMoves[_random.nextInt(validMoves.length)];
  }
}

/// NormalChessCPU: 評価関数ベース（駒価値最大化）
class NormalChessCPU implements ChessCPU {
  // 新しい駒を取ることを優先
  static const Map<String, int> _pieceValues = {
    'pawn': 1,
    'knight': 3,
    'bishop': 3,
    'rook': 5,
    'queen': 9,
    'king': 0,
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

      // より高スコアの手を選択
      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
    }

    return bestMove;
  }
}

/// HardChessCPU: Minimax + Alpha-Beta剪定
class HardChessCPU implements ChessCPU {
  static const Map<String, int> _pieceValues = {
    'pawn': 1,
    'knight': 3,
    'bishop': 3,
    'rook': 5,
    'queen': 9,
    'king': 0,
  };

  @override
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level) {
    if (validMoves.isEmpty) {
      return Move(fromX: 0, fromY: 0, toX: 0, toY: 0);
    }

    Move bestMove = validMoves[0];
    int bestScore = -9999;

    for (Move move in validMoves) {
      // (簡略版) 将来的にミニマックス探索を実装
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
