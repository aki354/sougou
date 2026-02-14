import '../../shared/game_engine.dart';
import '../../shared/board.dart';
import '../../shared/move.dart';
import '../../shared/piece.dart';

// 将棋の駒種
enum ShogiPieceType {
  fu, // ポーン
  kyosha, // 香車
  keima, // 桂馬
  gin, // 銀
  kin, // 金
  hi, // 飛車
  kaku, // 角
  ou, // 王
  gyokusho, // 玉
  // 成り駒
  tokin, // と（成金）
  nkyosha, // 成香
  nkeima, // 成桂
  ngin, // 成銀
  uma, // 馬（角の成り）
  ryu, // 龍（飛車の成り）
}

// 将棋の駒クラス
class ShogiPiece extends Piece {
  final ShogiPieceType pieceType;
  final bool isPromoted; // 成り駒かどうか

  ShogiPiece({
    required String name,
    required PlayerColor color,
    required this.pieceType,
    this.isPromoted = false,
  }) : super(name, color);
}

/// ShogiEngine: 将棋のゲームロジック実装
class ShogiEngine implements GameEngine {
  late ShogiBoard _board;
  PlayerColor _currentPlayer = PlayerColor.black; // 黒先手
  bool _gameOver = false;
  
  // 持ち駒管理
  late Map<PlayerColor, List<ShogiPiece>> _capturedPieces;

  @override
  void initialize() {
    _board = ShogiBoard();
    _currentPlayer = PlayerColor.black;
    _gameOver = false;
    _capturedPieces = {
      PlayerColor.black: [],
      PlayerColor.white: [],
    };
    _setupInitialBoard();
  }

  void _setupInitialBoard() {
    // 9x9盤面を初期化
    
    // 白の駒配置（Y=0,1）- 盤面上側
    // 後列（Y=0）
    _board.cells[0][0] = ShogiPiece(
      name: 'kyosha',
      color: PlayerColor.white,
      pieceType: ShogiPieceType.kyosha,
    );
    _board.cells[1][0] = ShogiPiece(
      name: 'keima',
      color: PlayerColor.white,
      pieceType: ShogiPieceType.keima,
    );
    _board.cells[2][0] = ShogiPiece(
      name: 'gin',
      color: PlayerColor.white,
      pieceType: ShogiPieceType.gin,
    );
    _board.cells[3][0] = ShogiPiece(
      name: 'kin',
      color: PlayerColor.white,
      pieceType: ShogiPieceType.kin,
    );
    _board.cells[4][0] = ShogiPiece(
      name: 'gyokusho',
      color: PlayerColor.white,
      pieceType: ShogiPieceType.gyokusho,
    );
    _board.cells[5][0] = ShogiPiece(
      name: 'kin',
      color: PlayerColor.white,
      pieceType: ShogiPieceType.kin,
    );
    _board.cells[6][0] = ShogiPiece(
      name: 'gin',
      color: PlayerColor.white,
      pieceType: ShogiPieceType.gin,
    );
    _board.cells[7][0] = ShogiPiece(
      name: 'keima',
      color: PlayerColor.white,
      pieceType: ShogiPieceType.keima,
    );
    _board.cells[8][0] = ShogiPiece(
      name: 'kyosha',
      color: PlayerColor.white,
      pieceType: ShogiPieceType.kyosha,
    );

    // 飛車・角の配置（Y=1）
    _board.cells[1][1] = ShogiPiece(
      name: 'hi',
      color: PlayerColor.white,
      pieceType: ShogiPieceType.hi,
    );
    _board.cells[7][1] = ShogiPiece(
      name: 'kaku',
      color: PlayerColor.white,
      pieceType: ShogiPieceType.kaku,
    );

    // 白のポーン（Y=2）
    for (int i = 0; i < 9; i++) {
      _board.cells[i][2] = ShogiPiece(
        name: 'fu',
        color: PlayerColor.white,
        pieceType: ShogiPieceType.fu,
      );
    }

    // 黒のポーン（Y=6）
    for (int i = 0; i < 9; i++) {
      _board.cells[i][6] = ShogiPiece(
        name: 'fu',
        color: PlayerColor.black,
        pieceType: ShogiPieceType.fu,
      );
    }

    // 黒の飛車・角（Y=7）
    _board.cells[7][7] = ShogiPiece(
      name: 'hi',
      color: PlayerColor.black,
      pieceType: ShogiPieceType.hi,
    );
    _board.cells[1][7] = ShogiPiece(
      name: 'kaku',
      color: PlayerColor.black,
      pieceType: ShogiPieceType.kaku,
    );

    // 黒の駒配置（Y=7,8）
    _board.cells[0][8] = ShogiPiece(
      name: 'kyosha',
      color: PlayerColor.black,
      pieceType: ShogiPieceType.kyosha,
    );
    _board.cells[1][8] = ShogiPiece(
      name: 'keima',
      color: PlayerColor.black,
      pieceType: ShogiPieceType.keima,
    );
    _board.cells[2][8] = ShogiPiece(
      name: 'gin',
      color: PlayerColor.black,
      pieceType: ShogiPieceType.gin,
    );
    _board.cells[3][8] = ShogiPiece(
      name: 'kin',
      color: PlayerColor.black,
      pieceType: ShogiPieceType.kin,
    );
    _board.cells[4][8] = ShogiPiece(
      name: 'ou',
      color: PlayerColor.black,
      pieceType: ShogiPieceType.ou,
    );
    _board.cells[5][8] = ShogiPiece(
      name: 'kin',
      color: PlayerColor.black,
      pieceType: ShogiPieceType.kin,
    );
    _board.cells[6][8] = ShogiPiece(
      name: 'gin',
      color: PlayerColor.black,
      pieceType: ShogiPieceType.gin,
    );
    _board.cells[7][8] = ShogiPiece(
      name: 'keima',
      color: PlayerColor.black,
      pieceType: ShogiPieceType.keima,
    );
    _board.cells[8][8] = ShogiPiece(
      name: 'kyosha',
      color: PlayerColor.black,
      pieceType: ShogiPieceType.kyosha,
    );
  }

  @override
  List<Move> getValidMoves() {
    List<Move> moves = [];

    // 盤面上の駒から合法手を取得
    for (int x = 0; x < 9; x++) {
      for (int y = 0; y < 9; y++) {
        final piece = _board.cells[x][y];
        if (piece != null && piece.color == _currentPlayer) {
          moves.addAll(_getMovesByPiece(x, y, piece as ShogiPiece));
        }
      }
    }

    // 持ち駒から駒打ちの合法手を取得
    if (_capturedPieces[_currentPlayer]!.isNotEmpty) {
      moves.addAll(_getDropMoves());
    }

    return moves;
  }

  List<Move> _getMovesByPiece(int x, int y, ShogiPiece piece) {
    List<Move> moves = [];

    switch (piece.pieceType) {
      case ShogiPieceType.fu:
        moves = _getFuMoves(x, y, piece);
        break;
      case ShogiPieceType.kyosha:
        moves = _getKyoshaMoves(x, y, piece);
        break;
      case ShogiPieceType.keima:
        moves = _getKeimaMoves(x, y, piece);
        break;
      case ShogiPieceType.gin:
        moves = _getGinMoves(x, y, piece);
        break;
      case ShogiPieceType.kin:
      case ShogiPieceType.tokin:
      case ShogiPieceType.nkyosha:
      case ShogiPieceType.nkeima:
      case ShogiPieceType.ngin:
        moves = _getKinMoves(x, y, piece);
        break;
      case ShogiPieceType.hi:
        moves = _getHiMoves(x, y, piece);
        break;
      case ShogiPieceType.kaku:
        moves = _getKakuMoves(x, y, piece);
        break;
      case ShogiPieceType.ryu:
        moves = _getRyuMoves(x, y, piece);
        break;
      case ShogiPieceType.uma:
        moves = _getUmaMoves(x, y, piece);
        break;
      case ShogiPieceType.ou:
      case ShogiPieceType.gyokusho:
        moves = _getOuMoves(x, y, piece);
        break;
    }

    return moves;
  }

  List<Move> _getFuMoves(int x, int y, ShogiPiece piece) {
    List<Move> moves = [];
    int direction = piece.color == PlayerColor.black ? -1 : 1;
    int nextY = y + direction;

    if (nextY >= 0 && nextY < 9) {
      final target = _board.cells[x][nextY];
      if (target == null || (target as ShogiPiece).color != piece.color) {
        moves.add(Move(fromX: x, fromY: y, toX: x, toY: nextY));
      }
    }

    return moves;
  }

  List<Move> _getKyoshaMoves(int x, int y, ShogiPiece piece) {
    List<Move> moves = [];
    int direction = piece.color == PlayerColor.black ? -1 : 1;

    for (int i = 1; i < 9; i++) {
      int nextY = y + direction * i;
      if (nextY < 0 || nextY >= 9) break;

      final target = _board.cells[x][nextY];
      if (target == null) {
        moves.add(Move(fromX: x, fromY: y, toX: x, toY: nextY));
      } else {
        if ((target as ShogiPiece).color != piece.color) {
          moves.add(Move(fromX: x, fromY: y, toX: x, toY: nextY));
        }
        break;
      }
    }

    return moves;
  }

  List<Move> _getKeimaMoves(int x, int y, ShogiPiece piece) {
    List<Move> moves = [];
    int direction = piece.color == PlayerColor.black ? -1 : 1;

    List<List<int>> offsets = [
      [-1, direction * 2],
      [1, direction * 2],
    ];

    for (var offset in offsets) {
      int nextX = x + offset[0];
      int nextY = y + offset[1];

      if (nextX >= 0 && nextX < 9 && nextY >= 0 && nextY < 9) {
        final target = _board.cells[nextX][nextY];
        if (target == null || (target as ShogiPiece).color != piece.color) {
          moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
        }
      }
    }

    return moves;
  }

  List<Move> _getGinMoves(int x, int y, ShogiPiece piece) {
    List<Move> moves = [];
    int direction = piece.color == PlayerColor.black ? -1 : 1;

    List<List<int>> offsets = [
      [0, direction], [-1, direction], [1, direction], [-1, -direction], [1, -direction],
    ];

    for (var offset in offsets) {
      int nextX = x + offset[0];
      int nextY = y + offset[1];

      if (nextX >= 0 && nextX < 9 && nextY >= 0 && nextY < 9) {
        final target = _board.cells[nextX][nextY];
        if (target == null || (target as ShogiPiece).color != piece.color) {
          moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
        }
      }
    }

    return moves;
  }

  List<Move> _getKinMoves(int x, int y, ShogiPiece piece) {
    List<Move> moves = [];
    int direction = piece.color == PlayerColor.black ? -1 : 1;

    List<List<int>> offsets = [
      [0, direction], [0, -direction],
      [-1, direction], [1, direction],
      [-1, 0], [1, 0],
    ];

    for (var offset in offsets) {
      int nextX = x + offset[0];
      int nextY = y + offset[1];

      if (nextX >= 0 && nextX < 9 && nextY >= 0 && nextY < 9) {
        final target = _board.cells[nextX][nextY];
        if (target == null || (target as ShogiPiece).color != piece.color) {
          moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
        }
      }
    }

    return moves;
  }

  List<Move> _getHiMoves(int x, int y, ShogiPiece piece) {
    List<Move> moves = [];
    List<List<int>> directions = [[0, -1], [0, 1], [-1, 0], [1, 0]];

    for (var direction in directions) {
      for (int i = 1; i < 9; i++) {
        int nextX = x + direction[0] * i;
        int nextY = y + direction[1] * i;

        if (nextX < 0 || nextX >= 9 || nextY < 0 || nextY >= 9) break;

        final target = _board.cells[nextX][nextY];
        if (target == null) {
          moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
        } else {
          if ((target as ShogiPiece).color != piece.color) {
            moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
          }
          break;
        }
      }
    }

    return moves;
  }

  List<Move> _getKakuMoves(int x, int y, ShogiPiece piece) {
    List<Move> moves = [];
    List<List<int>> directions = [[-1, -1], [-1, 1], [1, -1], [1, 1]];

    for (var direction in directions) {
      for (int i = 1; i < 9; i++) {
        int nextX = x + direction[0] * i;
        int nextY = y + direction[1] * i;

        if (nextX < 0 || nextX >= 9 || nextY < 0 || nextY >= 9) break;

        final target = _board.cells[nextX][nextY];
        if (target == null) {
          moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
        } else {
          if ((target as ShogiPiece).color != piece.color) {
            moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
          }
          break;
        }
      }
    }

    return moves;
  }

  List<Move> _getOuMoves(int x, int y, ShogiPiece piece) {
    List<Move> moves = [];
    List<List<int>> directions = [
      [-1, -1], [-1, 0], [-1, 1],
      [0, -1], [0, 1],
      [1, -1], [1, 0], [1, 1],
    ];

    for (var direction in directions) {
      int nextX = x + direction[0];
      int nextY = y + direction[1];

      if (nextX >= 0 && nextX < 9 && nextY >= 0 && nextY < 9) {
        final target = _board.cells[nextX][nextY];
        if (target == null || (target as ShogiPiece).color != piece.color) {
          moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
        }
      }
    }

    return moves;
  }

  List<Move> _getRyuMoves(int x, int y, ShogiPiece piece) {
    // 龍 = 飛車の動き + 王の動き
    List<Move> moves = [];
    moves.addAll(_getHiMoves(x, y, piece));

    List<List<int>> kingDirections = [
      [-1, -1], [-1, 1], [1, -1], [1, 1],
    ];

    for (var direction in kingDirections) {
      int nextX = x + direction[0];
      int nextY = y + direction[1];

      if (nextX >= 0 && nextX < 9 && nextY >= 0 && nextY < 9) {
        final target = _board.cells[nextX][nextY];
        if (target == null || (target as ShogiPiece).color != piece.color) {
          // 既に登録済みなら スキップ
          if (!moves.any((m) => m.toX == nextX && m.toY == nextY)) {
            moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
          }
        }
      }
    }

    return moves;
  }

  List<Move> _getUmaMoves(int x, int y, ShogiPiece piece) {
    // 馬 = 角の動き + 王の動き
    List<Move> moves = [];
    moves.addAll(_getKakuMoves(x, y, piece));

    List<List<int>> kingDirections = [
      [0, -1], [0, 1], [-1, 0], [1, 0],
    ];

    for (var direction in kingDirections) {
      int nextX = x + direction[0];
      int nextY = y + direction[1];

      if (nextX >= 0 && nextX < 9 && nextY >= 0 && nextY < 9) {
        final target = _board.cells[nextX][nextY];
        if (target == null || (target as ShogiPiece).color != piece.color) {
          if (!moves.any((m) => m.toX == nextX && m.toY == nextY)) {
            moves.add(Move(fromX: x, fromY: y, toX: nextX, toY: nextY));
          }
        }
      }
    }

    return moves;
  }

  List<Move> _getDropMoves() {
    List<Move> moves = [];
    // 持ち駒を盤面に打つ
    for (int x = 0; x < 9; x++) {
      for (int y = 0; y < 9; y++) {
        if (_board.cells[x][y] == null) {
          moves.add(Move(fromX: -1, fromY: -1, toX: x, toY: y));
        }
      }
    }
    return moves;
  }

  @override
  void makeMove(Move move) {
    final piece = _board.cells[move.fromX][move.fromY];
    final target = _board.cells[move.toX][move.toY];

    // 駒の移動
    _board.cells[move.toX][move.toY] = piece;
    if (move.fromX >= 0 && move.fromY >= 0) {
      _board.cells[move.fromX][move.fromY] = null;
    }

    // 相手駒をキャプチャした場合、持ち駒に追加
    if (target != null) {
      _capturedPieces[_currentPlayer]!.add(target as ShogiPiece);
    }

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

/// ShogiBoard: 9x9の将棋盤
class ShogiBoard extends Board {
  ShogiBoard() {
    cells = List.generate(9, (_) => List.filled(9, null));
  }

  @override
  int get size => 9;
}
