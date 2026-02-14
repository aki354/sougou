import 'package:flutter/material.dart';
import '../../core/responsive.dart';
import '../../shared/board.dart';
import '../../shared/piece.dart';

/// OthelloBoardWidget: オセロ盤面描画ウィジェット
class OthelloBoardWidget extends StatelessWidget {
  final Board board;
  final Function(int, int)? onTap;

  const OthelloBoardWidget({
    Key? key,
    required this.board,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double boardSize = Responsive.getBoardSize(context);

    return SizedBox(
      width: boardSize,
      height: boardSize,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.green[700],
          border: Border.all(color: Colors.brown, width: 3),
        ),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: board.size,
          ),
          itemCount: board.size * board.size,
          itemBuilder: (context, index) {
            int x = index % board.size;
            int y = index ~/ board.size;
            final piece = board.cells[x][y];

            return OthelloCellWidget(
              piece: piece,
              onTap: () => onTap?.call(x, y),
            );
          },
        ),
      ),
    );
  }
}

/// OthelloCellWidget: オセロセル（マス）
class OthelloCellWidget extends StatelessWidget {
  final Piece? piece;
  final VoidCallback? onTap;

  const OthelloCellWidget({
    Key? key,
    this.piece,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black54, width: 1),
        ),
        child: Center(
          child: piece != null
              ? Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: piece!.color == PlayerColor.black
                        ? Colors.black
                        : Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 2,
                      ),
                    ],
                  ),
                )
              : SizedBox.expand(),
        ),
      ),
    );
  }
}

/// GameInfoWidget: ゲーム情報表示
class GameInfoWidget extends StatelessWidget {
  final PlayerColor currentPlayer;
  final int blackCount;
  final int whiteCount;

  const GameInfoWidget({
    Key? key,
    required this.currentPlayer,
    this.blackCount = 0,
    this.whiteCount = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Text(
            'ターン: ${currentPlayer == PlayerColor.black ? '黒' : '白'}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                '黒: $blackCount',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                '白: $whiteCount',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
