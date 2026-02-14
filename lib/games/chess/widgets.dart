import 'package:flutter/material.dart';
import '../../core/responsive.dart';
import '../../shared/board.dart';
import '../../shared/piece.dart';
import 'engine.dart';

/// ChessBoardWidget: チェス盤面描画ウィジェット
class ChessBoardWidget extends StatelessWidget {
  final Board board;
  final Function(int, int)? onTap;

  const ChessBoardWidget({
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

            // チェッカー盤のカラーリング
            bool isLightSquare = (x + y) % 2 == 0;

            return ChessCellWidget(
              piece: piece as ChessPiece?,
              isLightSquare: isLightSquare,
              onTap: () => onTap?.call(x, y),
            );
          },
        ),
      ),
    );
  }
}

/// ChessCellWidget: チェスセル
class ChessCellWidget extends StatelessWidget {
  final ChessPiece? piece;
  final bool isLightSquare;
  final VoidCallback? onTap;

  const ChessCellWidget({
    Key? key,
    this.piece,
    this.isLightSquare = true,
    this.onTap,
  }) : super(key: key);

  String _getPieceSymbol() {
    if (piece == null) return '';
    String symbol = '';
    switch (piece!.pieceType) {
      case ChessPieceType.pawn:
        symbol = '♟';
        break;
      case ChessPieceType.knight:
        symbol = '♞';
        break;
      case ChessPieceType.bishop:
        symbol = '♗';
        break;
      case ChessPieceType.rook:
        symbol = '♖';
        break;
      case ChessPieceType.queen:
        symbol = '♕';
        break;
      case ChessPieceType.king:
        symbol = '♔';
        break;
    }
    return symbol;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: isLightSquare ? Colors.yellow[100] : Colors.brown[700],
        child: Center(
          child: piece != null
              ? Text(
                  _getPieceSymbol(),
                  style: TextStyle(
                    fontSize: 36,
                    color: piece!.color == PlayerColor.black
                        ? Colors.black
                        : Colors.white,
                  ),
                )
              : SizedBox.expand(),
        ),
      ),
    );
  }
}

/// ChessPieceInfoWidget: 駒情報表示
class ChessPieceInfoWidget extends StatelessWidget {
  final PlayerColor currentPlayer;
  final int capturedBlack;
  final int capturedWhite;

  const ChessPieceInfoWidget({
    Key? key,
    required this.currentPlayer,
    this.capturedBlack = 0,
    this.capturedWhite = 0,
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
                '黒キャプチャ: $capturedBlack',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                '白キャプチャ: $capturedWhite',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
