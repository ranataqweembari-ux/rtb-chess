import 'package:chess/chess.dart' as ch;
import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../core/constants/board_themes.dart';
import '../controllers/game_controller.dart';

class ChessBoardWidget extends StatelessWidget {
  final GameController controller;
  final ChessBoardTheme theme;
  final Future<String?> Function() onPromotionNeeded;

  const ChessBoardWidget({
    super.key,
    required this.controller,
    required this.theme,
    required this.onPromotionNeeded,
  });

  static const List<String> _files = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];
  static const List<String> _ranks = ['8', '7', '6', '5', '4', '3', '2', '1'];

  String _unicodePiece(ch.Piece piece) {
    final isWhite = piece.color == ch.Color.WHITE;
    switch (piece.type) {
      case ch.PieceType.KING:
        return isWhite ? '♔' : '♚';
      case ch.PieceType.QUEEN:
        return isWhite ? '♕' : '♛';
      case ch.PieceType.ROOK:
        return isWhite ? '♖' : '♜';
      case ch.PieceType.BISHOP:
        return isWhite ? '♗' : '♝';
      case ch.PieceType.KNIGHT:
        return isWhite ? '♘' : '♞';
      case ch.PieceType.PAWN:
        return isWhite ? '♙' : '♟';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayRanks = controller.isBoardFlipped ? _ranks.reversed.toList() : _ranks;
    final displayFiles = controller.isBoardFlipped ? _files.reversed.toList() : _files;

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: theme.border, width: 4),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 8),
            itemCount: 64,
            itemBuilder: (context, index) {
              final row = index ~/ 8;
              final col = index % 8;
              final rank = displayRanks[row];
              final file = displayFiles[col];
              final square = '$file$rank';

              final fileIdx = _files.indexOf(file);
              final rankIdx = _ranks.indexOf(rank);
              final isLight = (fileIdx + rankIdx) % 2 == 0;

              final piece = controller.chess.get(square);
              final isSelected = controller.selectedSquare == square;
              final isLegalTarget = controller.legalDestinations.contains(square);
              final isLastMove = controller.lastMoveFrom == square || controller.lastMoveTo == square;
              final isKingInCheck = controller.isInCheck &&
                  piece != null &&
                  piece.type == ch.PieceType.KING &&
                  piece.color == controller.chess.turn;

              Color sqColor = isLight ? theme.lightSquare : theme.darkSquare;
              if (isKingInCheck) {
                sqColor = RtbTheme.checkRed;
              } else if (isSelected) {
                sqColor = RtbTheme.metallicGold.withOpacity(0.75);
              } else if (isLastMove) {
                sqColor = Color.alphaBlend(RtbTheme.metallicGold.withOpacity(0.35), sqColor);
              }

              return GestureDetector(
                onTap: () => controller.onSquareTapped(square, onPromotionNeeded: onPromotionNeeded),
                child: Container(
                  color: sqColor,
                  child: Stack(
                    children: [
                      if (col == 0)
                        Positioned(
                          top: 2,
                          left: 3,
                          child: Text(
                            rank,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isLight ? theme.darkSquare : theme.lightSquare,
                            ),
                          ),
                        ),
                      if (row == 7)
                        Positioned(
                          bottom: 1,
                          right: 3,
                          child: Text(
                            file,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isLight ? theme.darkSquare : theme.lightSquare,
                            ),
                          ),
                        ),
                      if (piece != null)
                        Center(
                          child: AnimatedScale(
                            scale: isSelected ? 1.15 : 1.0,
                            duration: const Duration(milliseconds: 150),
                            child: Text(
                              _unicodePiece(piece),
                              style: TextStyle(
                                fontSize: 34,
                                height: 1.0,
                                color: piece.color == ch.Color.WHITE ? Colors.white : const Color(0xFF141414),
                                shadows: [
                                  Shadow(
                                    color: piece.color == ch.Color.WHITE
                                        ? Colors.black.withOpacity(0.85)
                                        : Colors.white.withOpacity(0.35),
                                    blurRadius: 3,
                                    offset: const Offset(0, 1.5),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (isLegalTarget)
                        Center(
                          child: Container(
                            width: piece != null ? 38 : 14,
                            height: piece != null ? 38 : 14,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: piece != null
                                  ? Colors.transparent
                                  : Colors.black.withOpacity(0.28),
                              border: piece != null
                                  ? Border.all(color: Colors.black.withOpacity(0.35), width: 3)
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
