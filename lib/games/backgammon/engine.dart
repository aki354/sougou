import '../../shared/game_engine.dart';
import '../../shared/board.dart';
import '../../shared/move.dart';
import '../../shared/piece.dart';
import 'dart:math';

// バックギャモンの特殊データ構造
class BackgammonPoint {
  List<Piece> pieces; // このポイント上の駒リスト
  BackgammonPoint() : pieces = [];
}

/// BackgammonEngine: バックギャモンのゲームロジック実装
class BackgammonEngine implements GameEngine {
  late BackgammonBoard _board;
  PlayerColor _currentPlayer = PlayerColor.black;
  bool _gameOver = false;
  
  // サイコロの目
  int _diceResult1 = 0;
  int _diceResult2 = 0;
  
  // ベア（ボード外）の駒数
  late Map<PlayerColor, int> _bearPieces;
  
  // ボード外に出た駒数（ゴール）
  late Map<PlayerColor, int> _goalPieces;

  @override
  void initialize() {
    _board = BackgammonBoard();
    _currentPlayer = PlayerColor.black;
    _gameOver = false;
    _bearPieces = {PlayerColor.black: 0, PlayerColor.white: 0};
    _goalPieces = {PlayerColor.black: 0, PlayerColor.white: 0};
    _diceResult1 = 0;
    _diceResult2 = 0;
    _setupInitialBoard();
  }

  void _setupInitialBoard() {
    // バックギャモンの標準初期配置
    // 黒が右から左へ移動、白が左から右へ移動
    
    // ポイント0: 黒駒2個
    for (int i = 0; i < 2; i++) {
      _board.points[0].pieces
          .add(Piece('checker', PlayerColor.black));
    }

    // ポイント5: 白駒5個
    for (int i = 0; i < 5; i++) {
      _board.points[5].pieces
          .add(Piece('checker', PlayerColor.white));
    }

    // ポイント7: 白駒3個
    for (int i = 0; i < 3; i++) {
      _board.points[7].pieces
          .add(Piece('checker', PlayerColor.white));
    }

    // ポイント11: 黒駒5個
    for (int i = 0; i < 5; i++) {
      _board.points[11].pieces
          .add(Piece('checker', PlayerColor.black));
    }

    // ポイント12: 白駒5個
    for (int i = 0; i < 5; i++) {
      _board.points[12].pieces
          .add(Piece('checker', PlayerColor.white));
    }

    // ポイント16: 黒駒3個
    for (int i = 0; i < 3; i++) {
      _board.points[16].pieces
          .add(Piece('checker', PlayerColor.black));
    }

    // ポイント18: 白駒2個
    for (int i = 0; i < 2; i++) {
      _board.points[18].pieces
          .add(Piece('checker', PlayerColor.white));
    }

    // ポイント23: 黒駒5個
    for (int i = 0; i < 5; i++) {
      _board.points[23].pieces
          .add(Piece('checker', PlayerColor.black));
    }
  }

  /// サイコロを振る
  void rollDice() {
    _diceResult1 = Random().nextInt(6) + 1;
    _diceResult2 = Random().nextInt(6) + 1;
  }

  /// 現在のサイコロの目が利用可能
  List<int> getAvailableDices() {
    List<int> dices = [];
    if (_diceResult1 > 0) dices.add(_diceResult1);
    if (_diceResult2 > 0 && _diceResult1 != _diceResult2) dices.add(_diceResult2);
    return dices;
  }

  /// ダブル判定
  bool isDouble() => _diceResult1 == _diceResult2;

  @override
  List<Move> getValidMoves() {
    List<Move> moves = [];

    // ベアに駒がある場合、まずベアの駒を動かす
    if (_bearPieces[_currentPlayer]! > 0) {
      List<int> dices = getAvailableDices();
      for (int dock in dices) {
        // ベアから24-dock のポイント（ボード上）へ移動
        int targetPoint = 24 - dock;
        if (targetPoint >= 0 && targetPoint < 24) {
          final targetSpeed = _board.points[targetPoint].pieces;
          // 相手駒が1個以下なら移動可能
          if (targetSpeed.isEmpty || targetSpeed.length == 1) {
            moves.add(Move(fromX: -1, fromY: -1, toX: targetPoint, toY: 0));
          }
        }
      }
      return moves; // ベアの駒がある場合、他の駒は動かせない
    }

    // 通常の駒の移動
    for (int from = 0; from < 24; from++) {
      if (_board.points[from].pieces.isEmpty) continue;
      if (_board.points[from].pieces[0].color != _currentPlayer) {
        continue; // 現在のプレイヤーの駒でない
      }

      List<int> dices = getAvailableDices();
      for (int dice in dices) {
        int to = from + dice;

        // ベアリング（盤から出す）
        if (to >= 24) {
          // 全ての駒がゴール区間（18-23）いるか確認
          bool allInGoal = true;
          for (int p = 0; p < 18; p++) {
            if (_board.points[p].pieces.isNotEmpty &&
                _board.points[p].pieces[0].color == _currentPlayer) {
              allInGoal = false;
              break;
            }
          }

          if (allInGoal) {
            moves.add(Move(fromX: from, fromY: 0, toX: 24, toY: 0)); // 24 = ゴール
          }
        } else {
          // 通常の移動
          final targetPoint = _board.points[to].pieces;
          // 相手駒が2個以上ならブロック
          if (targetPoint.isEmpty || targetPoint.length == 1) {
            moves.add(Move(fromX: from, fromY: 0, toX: to, toY: 0));
          }
        }
      }
    }

    return moves;
  }

  @override
  void makeMove(Move move) {
    // ベアからの移動
    if (move.fromX == -1) {
      _bearPieces[_currentPlayer] = _bearPieces[_currentPlayer]! - 1;
      _board.points[move.toX].pieces
          .add(Piece('checker', _currentPlayer));
    }
    // ゴールへの移動
    else if (move.toX == 24) {
      _board.points[move.fromX].pieces.removeLast();
      _goalPieces[_currentPlayer] = _goalPieces[_currentPlayer]! + 1;
    }
    // 通常の移動
    else {
      final piece = _board.points[move.fromX].pieces.removeLast();

      // 相手の駒を取ったか確認
      if (_board.points[move.toX].pieces.length == 1) {
        _board.points[move.toX].pieces.removeLast();
        PlayerColor opponent = _currentPlayer == PlayerColor.black
            ? PlayerColor.white
            : PlayerColor.black;
        _bearPieces[opponent] = _bearPieces[opponent]! + 1;
      }

      _board.points[move.toX].pieces.add(piece);
    }

    // ゲーム終了判定
    if (_goalPieces[_currentPlayer]! == 15) {
      _gameOver = true;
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
  GameResult getResult() {
    if (_goalPieces[PlayerColor.black]! == 15) {
      return GameResult(isWin: true, winner: 'black');
    } else if (_goalPieces[PlayerColor.white]! == 15) {
      return GameResult(isWin: true, winner: 'white');
    }
    return GameResult();
  }

  @override
  Board getBoard() => _board;
  
  // ゲッターメソッド
  int getDiceResult1() => _diceResult1;
  int getDiceResult2() => _diceResult2;
  Map<PlayerColor, int> getBearPieces() => _bearPieces;
  Map<PlayerColor, int> getGoalPieces() => _goalPieces;
}

/// BackgammonBoard: 24ポイントのバックギャモン盤
class BackgammonBoard extends Board {
  late List<BackgammonPoint> points;

  BackgammonBoard() {
    points = List.generate(24, (_) => BackgammonPoint());
    cells = List.generate(24, (i) => <Piece?>[]);
  }

  @override
  int get size => 24;
}
