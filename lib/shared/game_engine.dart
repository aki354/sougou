import 'move.dart';
import 'board.dart';
import 'piece.dart';

class GameResult {
  final bool isWin;
  final String? winner;
  GameResult({this.isWin = false, this.winner});
}

abstract class GameEngine {
  void initialize();
  List<Move> getValidMoves();
  void makeMove(Move move);
  bool isGameOver();
  PlayerColor getCurrentPlayer();
  GameResult getResult();
  Board getBoard();
}
