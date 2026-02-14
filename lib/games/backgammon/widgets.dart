import 'package:flutter/material.dart';
import '../../core/responsive.dart';
import '../../shared/piece.dart';
import 'engine.dart';

/// BackgammonBoardWidget: バックギャモン盤面描画ウィジェット
class BackgammonBoardWidget extends StatelessWidget {
  final BackgammonBoard board;
  final Function(int, int)? onTap;

  const BackgammonBoardWidget({
    Key? key,
    required this.board,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double boardWidth = Responsive.getBoardSize(context);
    double boardHeight = boardWidth * 0.5; // 横長レイアウト

    return SizedBox(
      width: boardWidth,
      height: boardHeight,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.brown[900],
          border: Border.all(color: Colors.black, width: 3),
        ),
        child: Row(
          children: [
            // 左側（6ポイント）
            Expanded(
              child: _buildPointSection(context, null, 0, 6, boardHeight),
            ),
            // バー（中央）
            Container(
              width: 40,
              color: Colors.brown[700],
              child: Center(
                child: Text(
                  'BAR',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            // 右側（6ポイント）
            Expanded(
              child: _buildPointSection(context, null, 6, 12, boardHeight),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPointSection(BuildContext context, dynamic parent, int startPoint,
      int endPoint, double height) {
    return Row(
      children: List.generate(endPoint - startPoint, (index) {
        int pointIndex = startPoint + index;
        return Expanded(
          child: BackgammonPointWidget(
            point: board.points[pointIndex],
            pointNumber: pointIndex,
            onTap: () => onTap?.call(pointIndex, 0),
          ),
        );
      }),
    );
  }
}

/// BackgammonPointWidget: バックギャモンのポイント（三角形）表示
class BackgammonPointWidget extends StatelessWidget {
  final BackgammonPoint point;
  final int pointNumber;
  final VoidCallback? onTap;

  const BackgammonPointWidget({
    Key? key,
    required this.point,
    required this.pointNumber,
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
        child: CustomPaint(
          painter: TrianglePainter(
            color: pointNumber % 2 == 0 ? Colors.red[900]! : Colors.black,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: List.generate(
                  point.pieces.length > 5 ? 5 : point.pieces.length,
                  (index) {
                    return Container(
                      width: 25,
                      height: 20,
                      margin: EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: point.pieces[index].color == PlayerColor.black
                            ? Colors.black
                            : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey, width: 1),
                      ),
                    );
                  },
                ),
              ),
              if (point.pieces.length > 5)
                Positioned(
                  bottom: 5,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.yellow,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '+${point.pieces.length - 5}',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// TrianglePainter: 三角形描画
class TrianglePainter extends CustomPainter {
  final Color color;

  TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(TrianglePainter oldDelegate) => false;
}

/// BackgammonInfoWidget: バックギャモン情報表示
class BackgammonInfoWidget extends StatelessWidget {
  final PlayerColor currentPlayer;
  final Map<PlayerColor, int> bearPieces;
  final Map<PlayerColor, int> goalPieces;

  const BackgammonInfoWidget({
    Key? key,
    required this.currentPlayer,
    required this.bearPieces,
    required this.goalPieces,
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
                '黒: ゴール${goalPieces[PlayerColor.black]}/15',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                '白: ゴール${goalPieces[PlayerColor.white]}/15',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
