import 'piece.dart';

class Move {
  final int fromX;
  final int fromY;
  final int toX;
  final int toY;
  final Piece? piece;

  Move({
    required this.fromX,
    required this.fromY,
    required this.toX,
    required this.toY,
    this.piece,
  });
}
