import 'package:flutter/foundation.dart';
import '../shared/board.dart';
import '../shared/move.dart';
import '../shared/piece.dart';

class GameState extends ChangeNotifier {
  Board? board;
  PlayerColor currentTurn = PlayerColor.black;
  List<Move> history = [];
  bool gameOver = false;

  void setBoard(Board b) {
    board = b;
    notifyListeners();
  }

  void makeMove(Move move) {
    history.add(move);
    notifyListeners();
  }

  void undo() {
    if (history.isNotEmpty) {
      history.removeLast();
      notifyListeners();
    }
  }
}
