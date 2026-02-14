import '../../shared/game_engine.dart';
import '../../shared/board.dart';
import '../../shared/move.dart';
import '../../shared/piece.dart';

class OthelloEngine implements GameEngine {
  late OthelloBoard _board;
  PlayerColor _currentPlayer = PlayerColor.black;
  bool _gameOver = false;

  @override
  void initialize() {
    _board = OthelloBoard();
    _currentPlayer = PlayerColor.black;
    _gameOver = false;
    _setupInitialBoard();
  }

  void _setupInitialBoard() {
    // 初期配置（4x4中央に白黒配置）
    _board.cells[3][3] = Piece('disc', PlayerColor.black);
    _board.cells[3][4] = Piece('disc', PlayerColor.white);
    _board.cells[4][3] = Piece('disc', PlayerColor.white);
    _board.cells[4][4] = Piece('disc', PlayerColor.black);
  }

  @override
  List<Move> getValidMoves() {
    return [];
  }

  @override
  void makeMove(Move move) {
    _board.cells[move.toX][move.toY] = Piece('disc', _currentPlayer);
    _currentPlayer = _currentPlayer == PlayerColor.black ? PlayerColor.white : PlayerColor.black;
  }

  @override
  bool isGameOver() => _gameOver;

  @override
  PlayerColor getCurrentPlayer() => _currentPlayer;

  @override
  GameResult getResult() => GameResult();

  @override
  Board getBoard() => _board;
}

class OthelloBoard extends Board {
  OthelloBoard() {
    cells = List.generate(8, (_) => List.filled(8, null));
  }

  @override
  int get size => 8;
}
