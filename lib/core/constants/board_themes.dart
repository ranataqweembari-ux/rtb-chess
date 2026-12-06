import 'package:flutter/material.dart';

class ChessBoardTheme {
  final String id;
  final String name;
  final Color lightSquare;
  final Color darkSquare;
  final Color border;

  const ChessBoardTheme({
    required this.id,
    required this.name,
    required this.lightSquare,
    required this.darkSquare,
    required this.border,
  });

  static const List<ChessBoardTheme> themes = [
    ChessBoardTheme(
      id: 'classic_wooden',
      name: 'Classic Wooden',
      lightSquare: Color(0xFFF0D9B5),
      darkSquare: Color(0xFFB58863),
      border: Color(0xFF5C3A21),
    ),
    ChessBoardTheme(
      id: 'marble',
      name: 'Royal Marble',
      lightSquare: Color(0xFFEAECEF),
      darkSquare: Color(0xFF6C7A89),
      border: Color(0xFF2C3E50),
    ),
    ChessBoardTheme(
      id: 'premium_dark',
      name: 'Obsidian & Gold',
      lightSquare: Color(0xFF4A5368),
      darkSquare: Color(0xFF1F2430),
      border: Color(0xFFD4AF37),
    ),
    ChessBoardTheme(
      id: 'traditional_green',
      name: 'Tournament Green',
      lightSquare: Color(0xFFEEEED2),
      darkSquare: Color(0xFF769656),
      border: Color(0xFF3E522B),
    ),
  ];

  static ChessBoardTheme fromId(String id) {
    return themes.firstWhere((t) => t.id == id, orElse: () => themes.first);
  }
}
