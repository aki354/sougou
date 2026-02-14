import '../../shared/game_engine.dart';
import '../../shared/board.dart';
import '../../shared/move.dart';
import '../../shared/piece.dart';

// チェスの駒種
enum ChessPieceType { pawn, knight, bishop, rook, queen, king }

// チェスの駒クラス
class ChessPiece extends Piece {
  final ChessPieceType pieceType;
  final bool hasMoved; // ポーン２マス移動やキャスリングの判定に使用

  ChessPiece({
    required String name,
    required PlayerColor color,
    required this.pieceType,
    this.hasMoved = false,
  }) : super(name, color);
}

/// ChessEngine: チェスのゲームロジック実装
class ChessEngine implements GameEngine {
  late ChessBoard _board;
  PlayerColor _currentPlayer = PlayerColor.black;
  bool _gameOver = false;
  
  // キング位置キャッシュ（チェック判定高速化）
  @override
  void initialize() {
    _board = ChessBoard();
    _currentPlayer = PlayerColor.black;
    _gameOver = false;
    _setupInitialBoard();
  }

  void _setupInitialBoard() {
    // 8x8盤面初期化
    // 白駒をY=0,1に、黒駒をY=6,7に配置

    // 黒のポーン（Y=6）
    for (int i = 0; i < 8; i++) {
      _board.cells[i][6] = ChessPiece(
        name: 'pawn',
        color: PlayerColor.black,
        pieceType: ChessPieceType.pawn,
      );
    }

    // 白のポーン（Y=1）
    for (int i = 0; i < 8; i++) {
      _board.cells[i][1] = ChessPiece(
        name: 'pawn',
        color: PlayerColor.white,
        pieceType: ChessPieceType.pawn,
      );
    }

    // 白の駒（Y=0）
    _board.cells[0][0] = ChessPiece(
      name: 'rook',
      color: PlayerColor.white,
      pieceType: ChessPieceType.rook,
    );
    _board.cells[1][0] = ChessPiece(
      name: 'knight',
      color: PlayerColor.white,
      pieceType: ChessPieceType.knight,
    );
    _board.cells[2][0] = ChessPiece(
      name: 'bishop',
      color: PlayerColor.white,
      pieceType: ChessPieceType.bishop,
    );
    _board.cells[3][0] = ChessPiece(
      name: 'queen',
      color: PlayerColor.white,
      pieceType: ChessPieceType.queen,
    );
    _board.cells[4][0] = ChessPiece(
      name: 'king',
      color: PlayerColor.white,
      pieceType: ChessPieceType.king,
    );
    _board.cells[5][0] = ChessPiece(
      name: 'bishop',
      color: PlayerColor.white,
      pieceType: ChessPieceType.bishop,
    );
    _board.cells[6][0] = ChessPiece(
      name: 'knight',
      color: PlayerColor.white,
      pieceType: ChessPieceType.knight,
    );
    _board.cells[7][0] = ChessPiece(
      name: 'rook',
      color: PlayerColor.white,
      pieceType: ChessPieceType.rook,
    );

    // 黒の駒（Y=7）
    _board.cells[0][7] = ChessPiece(
      name: 'rook',
      color: PlayerColor.black,
      pieceType: ChessPieceType.rook,
    );
    _board.cells[1][7] = ChessPiece(
      name: 'knight',
      color: PlayerColor.black,
      pieceType: ChessPieceType.knight,
    );
    _board.cells[2][7] = ChessPiece(
      name: 'bishop',
      color: PlayerColor.black,
      pieceType: ChessPieceType.bishop,
    );
    _board.cells[3][7] = ChessPiece(
      name: 'queen',
      color: PlayerColor.black,
      pieceType: ChessPieceType.queen,
    );
    _board.cells[4][7] = ChessPiece(
      name: 'king',
      color: PlayerColor.black,
      pieceType: ChessPieceType.king,
    );
    _board.cells[5][7] = ChessPiece(
      name: 'bishop',
      color: PlayerColor.black,
      pieceType: ChessPieceType.bishop,
    );
    _board.cells[6][7] = ChessPiece(
      name: 'knight',
      color: PlayerColor.black,
      pieceType: ChessPieceType.knight,
    );
    _board.cells[7][7] = ChessPiece(
      name: 'rook',
      color: PlayerColor.black,
      pieceType: ChessPieceType.rook,
    );
  }

  @override
  List<Move> getValidMoves() {
    List<Move> moves = [];
    
    // 全て の駒から合法手を取得
    for (int x = 0; x < 8; x++) {
      for (int y = 0; y < 8; y++) {
        final piece = _board.cells[x][y];
        if (piece != null && piece.color == _currentPlayer) {
          moves.addAll(_getMovesByPiece(x, y, piece as ChessPiece));
        }
      }
    }

    return moves;
  }

  List<Move> _getMovesByPiece(int x, int y, ChessPiece piece) {
    List<Move> moves = [];

    switch (piece.pieceType) {
      case ChessPieceType.pawn:
        moves = _getPawnMoves(x, y, piece);
        break;
      case ChessPieceType.knight:
        moves = _getKnightMoves(x, y, piece);
        break;
      case ChessPieceType.bishop:
        moves = _getBishopMoves(x, y, piece);
        break;
      case ChessPieceType.rook:
        moves = _getRookMoves(x, y, piece);
        break;
      case ChessPieceType.queen:
        moves = _getQueenMoves(x, y, piece);
        break;
      case ChessPieceType.king:
        moves = _getKingMoves(x, y, piece);
        break;
    }

    return moves;
  }

  List<Move> _getPawnMoves(int x, int y, ChessPiece piece) {
    List<Move> moves = [];
    int direction = piece.color == PlayerColor.white ? -1 : 1;
    int startY = piece.color == PlayerColor.white ? 1 : 6;

    // 前に1マス
    int nextY = y + direction;
    if (nextY >= 0 && nextY < 8 && _board.cells[x][nextY] == null) {
      moves.add(Move(fromX: x, fromY: y, toX: x, toY: nextY));

      // 初期位置から2マス
      if (y == startY) {
        int nextNextY = nextY + direction;
        if (_board.cells[x][nextNextY] == null) {
          moves.add(Move(fromX: x, fromY: y, toX: x, toY: nextNextY));
        }
      }
    }

    // 斜め前 (キャプチャ)
    for (int dx = -1; dx <= 1; dx += 2) {
      int nextX = x + dx;
      if (nextX >= 0 && nextX < 8) {
        int nextY = y + direction;
        if (nextY >= 0 && nextY < 8) {
          final target = _board.cells[nextX][nextY];
          if (target != null && (target as ChessPiece).color != piece.color) {
            moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
          }
        }
      }
    }

    return moves;
  }

  List<Move> _getKnightMoves(int x, int y, ChessPiece piece) {
    List<Move> moves = [];
    List<List<int>> knightMoves = [
      [-2, -1], [-2, 1], [-1, -2], [-1, 2],
      [1, -2], [1, 2], [2, -1], [2, 1],
    ];

    for (var move in knightMoves) {
      int nextX = x + move[0];
      int nextY = y + move[1];

      if (nextX >= 0 && nextX < 8 && nextY >= 0 && nextY < 8) {
        final target = _board.cells[nextX][nextY];
        if (target == null || (target as ChessPiece).color != piece.color) {
          moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
        }
      }
    }

    return moves;
  }

  List<Move> _getBishopMoves(int x, int y, ChessPiece piece) {
    List<Move> moves = [];
    List<List<int>> directions = [
      [-1, -1], [-1, 1], [1, -1], [1, 1],
    ];

    for (var direction in directions) {
      for (int i = 1; i < 8; i++) {
        int nextX = x + direction[0] * i;
        int nextY = y + direction[1] * i;

        if (nextX < 0 || nextX >= 8 || nextY < 0 || nextY >= 8) break;

        final target = _board.cells[nextX][nextY];
        if (target == null) {
          moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
        } else {
          if ((target as ChessPiece).color != piece.color) {
            moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
          }
          break;
        }
      }
    }

    return moves;
  }

  List<Move> _getRookMoves(int x, int y, ChessPiece piece) {
    List<Move> moves = [];
    List<List<int>> directions = [[-1, 0], [1, 0], [0, -1], [0, 1]];

    for (var direction in directions) {
      for (int i = 1; i < 8; i++) {
        int nextX = x + direction[0] * i;
        int nextY = y + direction[1] * i;

        if (nextX < 0 || nextX >= 8 || nextY < 0 || nextY >= 8) break;

        final target = _board.cells[nextX][nextY];
        if (target == null) {
          moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
        } else {
          if ((target as ChessPiece).color != piece.color) {
            moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
          }
          break;
        }
      }
    }

    return moves;
  }

  List<Move> _getQueenMoves(int x, int y, ChessPiece piece) {
    List<Move> moves = [];
    moves.addAll(_getBishopMoves(x, y, piece));
    moves.addAll(_getRookMoves(x, y, piece));
    return moves;
  }

  List<Move> _getKingMoves(int x, int y, ChessPiece piece) {
    List<Move> moves = [];
    List<List<int>> directions = [
      [-1, -1], [-1, 0], [-1, 1],
      [0, -1], [0, 1],
      [1, -1], [1, 0], [1, 1],
    ];

    for (var direction in directions) {
      int nextX = x + direction[0];
      int nextY = y + direction[1];

      if (nextX >= 0 && nextX < 8 && nextY >= 0 && nextY < 8) {
        final target = _board.cells[nextX][nextY];
        if (target == null || (target as ChessPiece).color != piece.color) {
          moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
        }
      }
    }

    return moves;
  }

  @override
  void makeMove(Move move) {
    final piece = _board.cells[move.fromX][move.fromY];
    _board.cells[move.toX][move.toY] = piece;
    _board.cells[move.fromX][move.fromY] = null;

    // ターン切り替え
    _currentPlayer = _currentPlayer == PlayerColor.black 
                     ? PlayerColor.white 
                     : PlayerColor.black;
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

/// ChessBoard: 8x8のチェス盤
class ChessBoard extends Board {
  ChessBoard() {
    cells = List.generate(8, (_) => List.filled(8, null));
  }

  @override
  int get size => 8;
}
