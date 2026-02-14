# 子供向けボードゲーム統合アプリ - 実装仕様書

**作成日:** 2026年2月14日  
**バージョン:** 1.0  
**対応ゲーム:** オセロ、チェス、将棋、バックギャモン

---

## 📑 目次

1. [プロジェクト構成](#プロジェクト構成)
2. [アーキテクチャ全体図](#アーキテクチャ全体図)
3. [ファイル呼び出しフロー](#ファイル呼び出しフロー)
4. [クラス設計と責務](#クラス設計と責務)
5. [共通インターフェース](#共通インターフェース)
6. [ゲームロジック層](#ゲームロジック層)
7. [状態管理](#状態管理)
8. [UI層](#ui層)
9. [今後の実装予定](#今後の実装予定)

---

## プロジェクト構成

```
lib/
├─ main.dart                   # アプリケーションエントリーポイント
├─ core/
│  ├─ theme.dart              # UIテーマ定義（子供向けスタイル）
│  └─ responsive.dart         # 画面サイズ対応ユーティリティ
├─ shared/
│  ├─ game_engine.dart        # GameEngine抽象クラス、GameResult定義
│  ├─ board.dart              # Board抽象クラス
│  ├─ move.dart               # Move クラス（駒の移動情報）
│  └─ piece.dart              # Piece クラス、PlayerColor列挙型
├─ games/
│  ├─ othello/
│  │  ├─ engine.dart          # OthelloEngine、OthelloBoard実装
│  │  ├─ cpu.dart             # CPU思考エンジン（Easy/Normal/Hard）
│  │  ├─ controller.dart      # オセロゲーム画面コントローラー
│  │  └─ widgets.dart         # オセロ専用UI部品（今後実装）
│  ├─ chess/
│  │  ├─ engine.dart          # ChessEngine、ChessBoard実装（今後）
│  │  ├─ cpu.dart             # CPU思考エンジン（今後）
│  │  ├─ controller.dart      # チェスゲーム画面コントローラー
│  │  └─ widgets.dart         # チェス専用UI部品（今後）
│  ├─ shogi/
│  │  ├─ engine.dart          # ShogiEngine、ShogiBoard実装（今後）
│  │  ├─ cpu.dart             # CPU思考エンジン（今後）
│  │  ├─ controller.dart      # 将棋ゲーム画面コントローラー
│  │  └─ widgets.dart         # 将棋専用UI部品（今後）
│  └─ backgammon/
│     ├─ engine.dart          # BackgammonEngine実装（今後）
│     ├─ cpu.dart             # CPU思考エンジン（今後）
│     ├─ controller.dart      # バックギャモン画面コントローラー
│     └─ widgets.dart         # バックギャモン専用UI部品（今後）
└─ state/
   ├─ game_state.dart         # ゲーム状態管理（Provider用）
   └─ settings.dart           # アプリ設定管理（CPU強さなど）
```

---

## アーキテクチャ全体図

### レイヤー構成

```
┌───────────────────────────────────────────────────┐
│          Presentation層（UI）                      │
│  - main.dart (HomeScreen)                        │
│  - games/*/controller.dart (ゲーム画面)           │
│  - games/*/widgets.dart (UI部品)                  │
└──────────────────┬────────────────────────────────┘
                   │ Provider/ChangeNotifier
                   ▼
┌───────────────────────────────────────────────────┐
│          Domain層（ビジネスロジック）                │
│  - shared/game_engine.dart (抽象インターフェース)   │
│  - games/*/engine.dart (各ゲームエンジン)          │
│  - games/*/cpu.dart (CPU思考エンジン)              │
└──────────────────┬────────────────────────────────┘
                   │
                   ▼
┌───────────────────────────────────────────────────┐
│          Data層（データ管理）                      │
│  - shared/board.dart (盤面管理)                   │
│  - shared/move.dart (移動情報)                    │
│  - shared/piece.dart (駒情報)                     │
│  - state/game_state.dart (ゲーム状態)             │
└───────────────────────────────────────────────────┘
```

---

## ファイル呼び出しフロー

### 1. アプリケーション起動フロー

```
main()
  ↓
runApp(BoardGameApp())
  ↓
BoardGameApp.build()
  ├─ theme: appTheme（core/theme.dart）を適用
  │
  └─ home: HomeScreen()
        │
        └─ MaterialApp（全体ルート）
```

**説明:**
- `main.dart` の `main()` 関数がアプリケーションのエントリーポイント
- `BoardGameApp` ウィジェットが `MaterialApp` でアプリケーションをラップ
- `appTheme`（`core/theme.dart` で定義）が全体のテーマを統一
- `HomeScreen` がゲーム選択画面（初期表示）

---

### 2. ゲーム選択から開始フロー

```
HomeScreen（ゲーム選択画面）
  ↓
ElevatedButton(onPressed)
  ├─ 'オセロ' ボタン → OthelloController()
  ├─ 'チェス' ボタン → ChessController()
  ├─ '将棋' ボタン → ShogiController()
  └─ 'バックギャモン' ボタン → BackgammonController()
        ↓
   Navigator.push()で子画面へ遷移
```

**各ゲーム遷移先:**

| ボタン | 遷移先ファイル | クラス |
|-------|---|---|
| オセロ | `games/othello/controller.dart` | `OthelloController` |
| チェス | `games/chess/controller.dart` | `ChessController` |
| 将棋 | `games/shogi/controller.dart` | `ShogiController` |
| バックギャモン | `games/backgammon/controller.dart` | `BackgammonController` |

---

### 3. ゲーム画面-ロジック呼び出しフロー（オセロの例）

```
OthelloController（UI層）
  │
  ├─ GameState（状態管理）
  │   ├─ board: Board型
  │   ├─ currentTurn: PlayerColor
  │   ├─ history: List<Move>
  │   └─ gameOver: bool
  │
  └─ OthelloEngine（ロジック層）
        │
        ├─ initialize() メソッド
        │  └─ OthelloBoard 作成 → _setupInitialBoard()
        │     └─ 8x8盤面初期化、駒配置
        │
        ├─ getValidMoves() メソッド
        │  └─ 現在の盤面状態から合法手リストを返す
        │
        ├─ makeMove(Move move) メソッド
        │  ├─ move情報から盤面更新
        │  ├─ GameState.makeMove()を呼び出し
        │  └─ ターン切り替え
        │
        ├─ getCurrentPlayer() メソッド
        │  └─ 現在のプレイヤー（black/white）を返す
        │
        └─ getResult() メソッド
           └─ GameResult（勝敗判定）を返す
```

---

## クラス設計と責務

### 1. core/theme.dart

**ファイル:** [lib/core/theme.dart](lib/core/theme.dart)

```dart
final ThemeData appTheme = ThemeData(...)
```

**責務:**
- アプリ全体のビジュアルスタイルを定義
- 子供向けUIに適したサイズ・色を統一

**プロパティ:**
- `primarySwatch: Colors.blue` - 主色
- `bodyLarge: TextStyle(fontSize: 24)` - 大型テキスト
- `elevatedButtonTheme.minimumSize: Size(200, 60)` - ボタン最小サイズ
- `textStyle: fontSize: 24` - ボタンテキストサイズ

**使用場所:**
- `main.dart` の `MaterialApp.theme` に設定

---

### 2. shared/piece.dart

**ファイル:** [lib/shared/piece.dart](lib/shared/piece.dart)

```dart
enum PlayerColor { black, white, red, blue }

class Piece {
  final String type;
  final PlayerColor color;
  Piece(this.type, this.color);
}
```

**責務:**
- 駒の種別と色を統一管理
- 全ゲーム共通の駒データ構造

**PlayerColor列挙型:**
- `black` - 黒（先手・オセロ黒・チェス黒駒など）
- `white` - 白（後手・オセロ白・チェス白駒など）
- `red` - 赤（将棋用）
- `blue` - 青（バックギャモン用）

**Pieceクラス:**
- `type: String` - 駒の種類（例："disc"=オセロの駒、"pawn"=チェスのポーン）
- `color: PlayerColor` - 駒の色
- `@override toString()` - デバッグ出力

**使用箇所:**
- `games/*/engine.dart` で駒を生成・配置
- `shared/board.dart` で盤面管理
- `shared/move.dart` で移動対象の駒

---

### 3. shared/move.dart

**ファイル:** [lib/shared/move.dart](lib/shared/move.dart)

```dart
class Move {
  final int fromX;
  final int fromY;
  final int toX;
  final int toY;
  final Piece? piece;
  
  Move({required this.fromX, ...});
}
```

**責務:**
- 駒の移動情報を統一フォーマットで管理

**プロパティ:**
- `fromX, fromY` - 移動元座標（0-7など）
- `toX, toY` - 移動先座標
- `piece` - 移動する駒情報（オセロはnull、チェスは駒指定）

**使用箇所:**
- `games/*/engine.dart` の `makeMove(Move move)` で盤面更新
- タッチ検出時に Move インスタンス生成
- 履歴管理（`state/game_state.dart`）に保存

---

### 4. shared/board.dart

**ファイル:** [lib/shared/board.dart](lib/shared/board.dart)

```dart
abstract class Board {
  late List<List<Piece?>> cells;
  int get size;
}
```

**責務:**
- 盤面レイアウト管理の抽象インターフェース

**プロパティ:**
- `cells: List<List<Piece?>>` - 2D配列（盤面の駒配置）
- `size: int` - 盤面サイズ（オセロ:8, チェス:8, 将棋:9, バックギャモン:24等）

**実装（ゲーム別）:**

| ゲーム | ファイル | クラス | size値 |
|-------|----------|--------|-------|
| オセロ | games/othello/engine.dart | OthelloBoard | 8 |
| チェス | games/chess/engine.dart（未実装） | ChessBoard | 8 |
| 将棋 | games/shogi/engine.dart（未実装） | ShogiBoard | 9 |
| バックギャモン | games/backgammon/engine.dart（未実装） | BackgammonBoard | 24 |

---

### 5. shared/game_engine.dart

**ファイル:** [lib/shared/game_engine.dart](lib/shared/game_engine.dart)

**GameResult クラス:**

```dart
class GameResult {
  final bool isWin;
  final String? winner;
  GameResult({this.isWin = false, this.winner});
}
```

**責務:** ゲーム終了結果を保持

**プロパティ:**
- `isWin: bool` - ゲーム終了フラグ
- `winner: String?` - 勝者名（black/white/draw等）

---

**GameEngine 抽象クラス:**

```dart
abstract class GameEngine {
  void initialize();
  List<Move> getValidMoves();
  void makeMove(Move move);
  bool isGameOver();
  PlayerColor getCurrentPlayer();
  GameResult getResult();
  Board getBoard();
}
```

**責務:**
- ゲームロジックの共通インターフェース定義
- すべてのゲーム（オセロ・チェス・将棋・バックギャモン）が実装

**メソッド仕様:**

| メソッド | 戻り値 | 説明 | 使用箇所 |
|---------|-------|------|---------|
| `initialize()` | void | ゲーム初期化・盤面セットアップ | OthelloController等で初回呼び出し |
| `getValidMoves()` | List\<Move\> | 現在の合法手リストを取得 | UI層で選択可能手を表示 |
| `makeMove(Move)` | void | 駒を移動、ターン切り替え | プレイヤー/CPU行動後に呼び出し |
| `isGameOver()` | bool | ゲーム終了判定 | ゲーム終了画面判定 |
| `getCurrentPlayer()` | PlayerColor | 現在のターンプレイヤー取得 | UI層でターン表示 |
| `getResult()` | GameResult | 勝敗結果取得 | ゲーム終了時に勝者表示 |
| `getBoard()` | Board | 盤面オブジェクト取得 | UI層で盤面描画 |

---

## 共通インターフェース

### GameEngine インターフェース（継承仕様）

すべてのゲーム（Othello/Chess/Shogi/Backgammon）は `GameEngine` インターフェースを実装する必要があります。

**実装例（オセロ）:**

```dart
class OthelloEngine implements GameEngine {
  late OthelloBoard _board;
  PlayerColor _currentPlayer = PlayerColor.black;
  bool _gameOver = false;

  @override
  void initialize() {
    _board = OthelloBoard();
    _currentPlayer = PlayerColor.black;
    _setupInitialBoard();
  }
  
  // ... その他メソッドの実装
}
```

**ゲーム追加時の実装手順:**
1. `games/xxx/engine.dart` に `XxxEngine` クラスを作成
2. `GameEngine` を `implements` で継承
3. 7つ全メソッドを `@override` で実装
4. グローバル状態管理と連携

---

## ゲームロジック層

### games/othello/engine.dart

**ファイル:** [lib/games/othello/engine.dart](lib/games/othello/engine.dart)

```dart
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
    // 初期配置（8x8盤面の中央4マスに駒配置）
    //   3 4 5 6
    // 3 □ ● □ ○
    // 4 ○ ■ ■ □
    // ...
    _board.cells[3][3] = Piece('disc', PlayerColor.black);
    _board.cells[3][4] = Piece('disc', PlayerColor.white);
    _board.cells[4][3] = Piece('disc', PlayerColor.white);
    _board.cells[4][4] = Piece('disc', PlayerColor.black);
  }

  @override
  List<Move> getValidMoves() {
    // これから実装：盤面から合法手を計算
    return [];
  }

  @override
  void makeMove(Move move) {
    // 駒を移動先へ配置
    _board.cells[move.toX][move.toY] = Piece('disc', _currentPlayer);
    // ターン切り替え（黒→白 or 白→黒）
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

class OthelloBoard extends Board {
  OthelloBoard() {
    // 8x8盤面を null で初期化
    cells = List.generate(8, (_) => List.filled(8, null));
  }

  @override
  int get size => 8;
}
```

**クラス責務:**

| クラス | 役割 |
|-------|------|
| `OthelloEngine` | オセロゲームロジック・ルール管理 |
| `OthelloBoard` | 8x8盤面データ管理 |

**主要メソッド:**

- `initialize()` - ゲーム開始時に呼び出し、盤面を初期化
- `_setupInitialBoard()` - 初期駒配置を実行（中央4マス）
- `makeMove(Move move)` - 渡された座標に駒を配置、ターン切り替え
- `getCurrentPlayer()` - 現在のターンプレイヤーを返す

**今後実装予定:**
- `getValidMoves()` - フリップ判定ロジック追加
- `isGameOver()` - ゲーム終了判定
- ターンスキップ判定
- 石数計数ロジック

---

### games/othello/cpu.dart

**ファイル:** [lib/games/othello/cpu.dart](lib/games/othello/cpu.dart)

```dart
abstract class OthelloCPU {
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level);
}

/// Easy: ランダムに合法手を選択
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

/// Normal: 評価関数ベース（最良手を選択）
class NormalOthelloCPU implements OthelloCPU {
  @override
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level) {
    if (validMoves.isEmpty) {
      return Move(fromX: 0, fromY: 0, toX: 0, toY: 0);
    }
    // これから実装：盤面評価、最高スコア手を返す
    return validMoves[0];
  }
}

/// Hard: Minimax + Alpha-Beta剪定
class HardOthelloCPU implements OthelloCPU {
  @override
  Move selectMove(Board board, List<Move> validMoves, CpuLevel level) {
    if (validMoves.isEmpty) {
      return Move(fromX: 0, fromY: 0, toX: 0, toY: 0);
    }
    // これから実装：minimax探索
    return validMoves[0];
  }
}
```

**クラス責務:**

| クラス | CPU強さ | アルゴリズム | 特徴 |
|-------|--------|------------|------|
| `EasyOthelloCPU` | Easy | ランダム選択 | 最も弱い、計算量少 |
| `NormalOthelloCPU` | Normal | 評価関数 | 中程度の強さ |
| `HardOthelloCPU` | Hard | Minimax+剪定 | 最も強い、計算量多 |

**メソッド:**
- `selectMove(Board, List<Move>, CpuLevel)` - 与えられた合法手から最適な一手を選択・返す

**使用フロー（今後実装）:**
```
OthelloController（UI層）
  → CPU turn判定
  → EasyOthelloCPU/NormalOthelloCPU/HardOthelloCPU
  → selectMove()呼び出し
  → Move返却
  → engine.makeMove(move)で盤面更新
  → UI更新
```

---

### games/othello/controller.dart

**ファイル:** [lib/games/othello/controller.dart](lib/games/othello/controller.dart)

```dart
class OthelloController extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('オセロ')),
      body: Center(child: Text('オセロ画面（今後実装）')),
    );
  }
}
```

**責務:**
- オセロゲーム画面UIの構築・管理
- ユーザーインタラクション処理（タップ・UI操作）
- GameState・OthelloEngine・OthelloCPUの連携

**今後実装内容:**
- 盤面描画（GridView）
- タッチ検出・駒選択
- ターン表示
- CPU処理の呼び出し
- ゲーム終了画面

---

## 状態管理

### state/game_state.dart

**ファイル:** [lib/state/game_state.dart](lib/state/game_state.dart)

```dart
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
```

**責務:**
- ゲーム進行状態の一元管理
- UI の自動再構築トリガー（ChangeNotifier）

**プロパティ:**

| プロパティ | 型 | 説明 |
|----------|-----|------|
| `board` | Board? | 現在の盤面オブジェクト |
| `currentTurn` | PlayerColor | 現在のターンプレイヤー |
| `history` | List\<Move\> | 移動履歴（Undo用） |
| `gameOver` | bool | ゲーム終了フラグ |

**メソッド:**

| メソッド | 説明 | 使用箇所 |
|---------|------|---------|
| `setBoard(Board b)` | 盤面をセット・リスナー通知 | GameEngine初期化後 |
| `makeMove(Move move)` | 移動を履歴に追加・リスナー通知 | プレイヤー手/CPU手後 |
| `undo()` | 最後の移動を取消・リスナー通知 | Undoボタン押下時 |

**Future: Provider/Riverpod 統合**
```dart
// (参考) Provider統合後の使用
final gameStateProvider = ChangeNotifierProvider((ref) => GameState());

// UI層での利用
Consumer(
  builder: (context, ref, child) {
    final gameState = ref.watch(gameStateProvider);
    return buildBoardUI(gameState.board);
  },
)
```

---

### state/settings.dart

**ファイル:** [lib/state/settings.dart](lib/state/settings.dart)

```dart
enum CpuLevel { easy, normal, hard }

class Settings extends ChangeNotifier {
  CpuLevel cpuLevel = CpuLevel.easy;
  
  void setCpuLevel(CpuLevel level) {
    cpuLevel = level;
    notifyListeners();
  }
}
```

**責務:**
- アプリケーション全体設定の管理
- CPU難易度選択

**プロパティ:**

| プロパティ | 型 | 説明 | デフォルト |
|----------|-----|------|----------|
| `cpuLevel` | CpuLevel | CPU戦時の難易度 | easy |

**枚挙型 CpuLevel:**
- `easy` - ランダム選択（初心者向け）
- `normal` - 評価関数ベース（通常）
- `hard` - Minimax+剪定（上級者向け）

**メソッド:**
- `setCpuLevel(CpuLevel level)` - CPU難易度を変更・リスナー通知

**今後実装予定:**
- 音量設定
- 言語選択
- プレイヤー名設定
- ダークモード切り替え

---

## UI層

### main.dart

**ファイル:** [lib/main.dart](lib/main.dart)

#### main() 関数

```dart
void main() {
  runApp(BoardGameApp());
}
```

**責務:** アプリケーション起動エントリーポイント

---

#### BoardGameApp クラス

```dart
class BoardGameApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '子供向けボードゲーム',
      theme: appTheme,
      home: HomeScreen(),
    );
  }
}
```

**責務:**
- アプリケーション全体のルーティング・設定管理
- テーマ統一

**プロパティ:**
- `title: '子供向けボードゲーム'` - タスクバー表示名
- `theme: appTheme` - core/theme.dart で定義のデザイン
- `home: HomeScreen()` - 起動時の最初の画面

---

#### HomeScreen クラス

```dart
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('ゲーム選択')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              child: Text('オセロ'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => OthelloController()),
              ),
            ),
            ElevatedButton(
              child: Text('チェス'),
              onPressed: () => Navigator.push(...),
            ),
            ElevatedButton(
              child: Text('将棋'),
              onPressed: () => Navigator.push(...),
            ),
            ElevatedButton(
              child: Text('バックギャモン'),
              onPressed: () => Navigator.push(...),
            ),
          ],
        ),
      ),
    );
  }
}
```

**責務:**
- ゲーム選択画面表示
- 各ゲームへのナビゲーション

**UI要素:**

| 要素 | 説明 |
|-----|------|
| `AppBar` | ヘッダー（タイトル："ゲーム選択"） |
| `Column` | ボタン配列（縦方向） |
| `ElevatedButton` | ゲーム選択ボタン（4個） |

**ナビゲーション仕様:**
- 各ボタン押下時 `Navigator.push()` で新しいRoute（ゲーム画面）をスタックに追加
- 戻るボタンで自動的に HomeScreen に戻る

| ボタン | 遷移先 | パス |
|-------|--------|------|
| オセロ | OthelloController | games/othello/controller.dart |
| チェス | ChessController | games/chess/controller.dart |
| 将棋 | ShogiController | games/shogi/controller.dart |
| バックギャモン | BackgammonController | games/backgammon/controller.dart |

---

### core/theme.dart

**ファイル:** [lib/core/theme.dart](lib/core/theme.dart)

```dart
final ThemeData appTheme = ThemeData(
  primarySwatch: Colors.blue,
  textTheme: TextTheme(
    bodyLarge: TextStyle(fontSize: 24),
    bodyMedium: TextStyle(fontSize: 20),
    bodySmall: TextStyle(fontSize: 16),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ButtonStyle(
      minimumSize: MaterialStateProperty.all(Size(200, 60)),
      textStyle: MaterialStateProperty.all(TextStyle(fontSize: 24)),
    ),
  ),
);
```

**責務:**
- アプリ全体のビジュアルスタイル定義
- 子供向けの大きめ・シンプルなUIを統一

**スタイル設定:**

| 設定項目 | 値 | 目的 |
|---------|-----|------|
| `primarySwatch` | Colors.blue | 主色（ブルー系） |
| `TextStyle.bodyLarge` | fontSize: 24 | 見出し・大型テキスト |
| `TextStyle.bodyMedium` | fontSize: 20 | 標準テキスト |
| `TextStyle.bodySmall` | fontSize: 16 | 補足テキスト |
| `ElevatedButton.minimumSize` | Size(200, 60) | ボタン最小サイズ（タップしやすく） |
| `ElevatedButton.textStyle` | fontSize: 24 | ボタンテキストサイズ |

**使用:**
- `main.dart` の `MaterialApp.theme = appTheme` で全ウィジェットに適用

---

### core/responsive.dart

**ファイル:** [lib/core/responsive.dart](lib/core/responsive.dart)

```dart
class Responsive {
  static double getBoardSize(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return size.width < size.height ? size.width * 0.95 : size.height * 0.95;
  }
}
```

**責務:**
- 画面サイズに応じた盤面サイズ計算
- レスポンシブ対応

**メソッド:**

| メソッド | パラメータ | 戻り値 | 説明 |
|---------|----------|--------|------|
| `getBoardSize()` | BuildContext | double | 端末に応じた最適な盤面サイズ（95%を目安） |

**ロジック:**
```
端末の幅 < 高さ → 幅 × 0.95 (縦向き)
端末の幅 ≥ 高さ → 高さ × 0.95 (横向き)
```

**使用例（将来実装）:**
```dart
double boardSize = Responsive.getBoardSize(context);
return SizedBox(
  width: boardSize,
  height: boardSize,
  child: GridView.builder(...), // 盤面描画
);
```

---

## 今後の実装予定

### Phase 1: オセロ完全実装
- [ ] `getValidMoves()` にフリップ判定ロジック追加
- [ ] `games/othello/widgets.dart` に盤面UI部品
- [ ] ゲーム終了判定実装
- [ ] CPU思考エンジン実装（Easy → Normal → Hard の順）
- [ ] Undo機能統合

### Phase 2: チェス実装
- [ ] games/chess/engine.dart → ChessEngine 実装
- [ ] 各駒の移動ルール実装
- [ ] チェック・チェックメイト判定
- [ ] games/chess/cpu.dart → CPU思考エンジン実装
- [ ] games/chess/widgets.dart → UI部品

### Phase 3: 将棋実装
- [ ] games/shogi/engine.dart → ShogiEngine 実装
- [ ] 持ち駒管理、成り判定
- [ ] games/shogi/cpu.dart
- [ ] games/shogi/widgets.dart

### Phase 4: バックギャモン実装
- [ ] games/backgammon/engine.dart
- [ ] サイコロ処理
- [ ] games/backgammon/cpu.dart
- [ ] games/backgammon/widgets.dart

### Phase 5: 機能強化
- [ ] Provider / Riverpod 導入・状態管理統合
- [ ] オンライン対戦対応（WebSocket/Firebase）
- [ ] AI強化（強化学習等）
- [ ] 複雑な盤面導出対応

### Phase 6: ポーランド対応
- [ ] 多言語対応 (i18n)
- [ ] ダークモード
- [ ] アクセシビリティ対応（音声ガイド等）

---

## まとめ

このアーキテクチャにより以下が実現されます：

✅ **Clean Architecture** - UI・ロジック・データが明確に分離  
✅ **ゲーム追加容易化** - `GameEngine` インターフェース継承で簡単追加  
✅ **レスポンシブ設計** - 全画面サイズで対応  
✅ **子供向けUI** - 大きめボタン・シンプル設計  
✅ **CPU拡張性** - 難易度別アルゴリズム対応  
✅ **状態管理** - ChangeNotifier でUI自動更新  
✅ **将来拡張性** - オンライン対応・AI強化に対応可能

このドキュメントは開発フェーズごとに更新される予定です。
