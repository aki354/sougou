// アプリ全体のエントリーポイント
import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'games/othello/controller.dart';
import 'games/chess/controller.dart';
import 'games/shogi/controller.dart';
import 'games/backgammon/controller.dart';

void main() {
  runApp(BoardGameApp());
}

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
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ChessController()),
              ),
            ),
            ElevatedButton(
              child: Text('将棋'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ShogiController()),
              ),
            ),
            ElevatedButton(
              child: Text('バックギャモン'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BackgammonController()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
