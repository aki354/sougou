import 'package:flutter/material.dart';
import '../../core/responsive.dart';
import '../../shared/board.dart';
import '../../shared/piece.dart';
import 'engine.dart';

/// ShogiBoardWidget: 将棋盤面描画ウィジェット
class ShogiBoardWidget extends StatelessWidget {
  final Board board;
  final Function(int, int)? onTap;

  const ShogiBoardWidget({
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
          color: Colors.yellow[100],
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

            return ShogiCellWidget(
              piece: piece as ShogiPiece?,
              onTap: () => onTap?.call(x, y),
            );
          },
        ),
      ),
    );
  }
}

/// ShogiCellWidget: 将棋のセル
class ShogiCellWidget extends StatelessWidget {
  final ShogiPiece? piece;
  final VoidCallback? onTap;

  const ShogiCellWidget({
    Key? key,
    this.piece,
    this.onTap,
  }) : super(key: key);

  String _getPieceSymbol() {
    if (piece == null) return '';

    String symbol = '';
    switch (piece!.pieceType) {
      case ShogiPieceType.fu:
        symbol = '歩';
        break;
      case ShogiPieceType.kyosha:
        symbol = '香';
        break;
      case ShogiPieceType.keima:
        symbol = '桂';
        break;
      case ShogiPieceType.gin:
        symbol = '銀';
        break;
      case ShogiPieceType.kin:
        symbol = '金';
        break;
      case ShogiPieceType.hi:
        symbol = '飛';
        break;
      case ShogiPieceType.kaku:
        symbol = '角';
        break;
      case ShogiPieceType.ou:
        symbol = '王';
        break;
      case ShogiPieceType.gyokusho:
        symbol = '玉';
        break;
      case ShogiPieceType.tokin:
        symbol = 'と';
        break;
      case ShogiPieceType.nkyosha:
        symbol = '成香';
        break;
      case ShogiPieceType.nkeima:
        symbol = '成桂';
        break;
      case ShogiPieceType.ngin:
        symbol = '成銀';
        break;
      case ShogiPieceType.uma:
        symbol = '馬';
        break;
      case ShogiPieceType.ryu:
        symbol = '龍';
        break;
    }
    return symbol;
  }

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
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _getPieceSymbol(),
                      style: TextStyle(
                        fontSize: 20,
                        color: piece!.color == PlayerColor.black
                            ? Colors.black
                            : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (piece!.isPromoted)
                      Text(
                        '成',
                        style: TextStyle(fontSize: 12),
                      ),
                  ],
                )
              : SizedBox.expand(),
        ),
      ),
    );
  }
}

/// ShogiInfoWidget: 将棋情報表示
class ShogiInfoWidget extends StatelessWidget {
  final PlayerColor currentPlayer;
  final Map<PlayerColor, List<ShogiPiece>> capturedPieces;

  const ShogiInfoWidget({
    Key? key,
    required this.currentPlayer,
    required this.capturedPieces,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Text(
            'ターン: ${currentPlayer == PlayerColor.black ? '先手' : '後手'}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          SizedBox(height: 8),
          Text(
            '持ち駒数: 先手${capturedPieces[PlayerColor.black]?.length ?? 0} 後手${capturedPieces[PlayerColor.white]?.length ?? 0}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
