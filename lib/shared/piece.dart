enum PlayerColor { black, white, red, blue }

class Piece {
  final String type;
  final PlayerColor color;
  
  Piece(this.type, this.color);
  
  @override
  String toString() => '$type($color)';
}
