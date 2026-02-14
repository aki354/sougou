import 'piece.dart';

abstract class Board {
  late List<List<Piece?>> cells;
  int get size;
}
