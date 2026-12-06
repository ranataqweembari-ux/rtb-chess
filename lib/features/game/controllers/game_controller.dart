import 'dart:async';
import 'package:chess/chess.dart' as ch;
import 'package:flutter/material.dart';
import '../../../core/constants/difficulty_config.dart';
import '../../../database/database_helper.dart';
import '../../../database/game_record.dart';
import '../engine/stockfish_service.dart';

enum GameMode { passAndPlay, computer }

class GameController extends ChangeNotifier {
  final GameMode mode;
  final String whiteName;
  final String blackName;
  final AiDifficulty? difficulty;
  final bool playAsWhiteInAi;
  final int? initialTimerMinutes;

  final ch.Chess _chess = ch.Chess();
  final StockfishService _engine = StockfishService();

  String? selectedSquare;
  List<String> legalDestinations = [];
  String? lastMoveFrom;
  String? lastMoveTo;

  bool isEngineThinking = false;
  bool isBoardFlipped = false;
  bool autoFlipPassAndPlay = false;

  Timer? _clockTimer;
  int whiteSecondsRemaining = 0;
  int blackSecondsRemaining = 0;
  int elapsedSeconds = 0;

  bool isGameOver = false;
  String gameResult = '';
  String terminationReason = '';

  GameController({
    required this.mode,
    required this.whiteName,
    required this.blackName,
    this.difficulty,
    this.playAsWhiteInAi = true,
    this.initialTimerMinutes,
    this.autoFlipPassAndPlay = false,
  }) {
    if (initialTimerMinutes != null) {
      whiteSecondsRemaining = initialTimerMinutes! * 60;
      blackSecondsRemaining = initialTimerMinutes! * 60;
    }
    if (mode == GameMode.computer && !playAsWhiteInAi) {
      isBoardFlipped = true;
    }
    _initGame();
  }

  ch.Chess get chess => _chess;
  bool get isWhiteTurn => _chess.turn == ch.Color.WHITE;
  bool get isInCheck => _chess.in_check;
  List<String> get sanHistory => _chess.san_moves().whereType<String>().toList();

  Future<void> _initGame() async {
    _startClock();
    if (mode == GameMode.computer) {
      await _engine.initialize();
      if (!playAsWhiteInAi) {
        await _triggerEngineMove();
      }
    }
  }

  void _startClock() {
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isGameOver) return;
      elapsedSeconds++;
      if (initialTimerMinutes != null) {
        if (isWhiteTurn) {
          whiteSecondsRemaining--;
          if (whiteSecondsRemaining <= 0) {
            _concludeGame('0-1', '$whiteName ran out of time');
          }
        } else {
          blackSecondsRemaining--;
          if (blackSecondsRemaining <= 0) {
            _concludeGame('1-0', '$blackName ran out of time');
          }
        }
      }
      notifyListeners();
    });
  }

  void onSquareTapped(String square, {required Future<String?> Function() onPromotionNeeded}) async {
    if (isGameOver || isEngineThinking) return;

    if (mode == GameMode.computer) {
      final isHumanTurn = (playAsWhiteInAi && isWhiteTurn) || (!playAsWhiteInAi && !isWhiteTurn);
      if (!isHumanTurn) return;
    }

    if (selectedSquare != null && legalDestinations.contains(square)) {
      await _executeMove(selectedSquare!, square, onPromotionNeeded);
      return;
    }

    final piece = _chess.get(square);
    if (piece != null && piece.color == _chess.turn) {
      selectedSquare = square;
      final moves = _chess.moves({'square': square, 'verbose': true});
      legalDestinations = moves.map((m) => m['to'] as String).toList();
    } else {
      selectedSquare = null;
      legalDestinations = [];
    }
    notifyListeners();
  }

  Future<void> _executeMove(
    String from,
    String to,
    Future<String?> Function() onPromotionNeeded,
  ) async {
    final piece = _chess.get(from);
    String? promotionPiece;

    if (piece != null && piece.type == ch.PieceType.PAWN) {
      final isPromotionRank = (piece.color == ch.Color.WHITE && to.endsWith('8')) ||
          (piece.color == ch.Color.BLACK && to.endsWith('1'));
      if (isPromotionRank) {
        promotionPiece = await onPromotionNeeded();
        if (promotionPiece == null) return;
      }
    }

    final moveSuccess = _chess.move({
      'from': from,
      'to': to,
      if (promotionPiece != null) 'promotion': promotionPiece,
    });

    if (moveSuccess) {
      lastMoveFrom = from;
      lastMoveTo = to;
      selectedSquare = null;
      legalDestinations = [];

      if (mode == GameMode.passAndPlay && autoFlipPassAndPlay) {
        isBoardFlipped = !isWhiteTurn;
      }

      notifyListeners();
      _evaluateBoardState();

      if (!isGameOver && mode == GameMode.computer) {
        await _triggerEngineMove();
      }
    }
  }

  Future<void> _triggerEngineMove() async {
    if (isGameOver) return;
    isEngineThinking = true;
    notifyListeners();

    final config = DifficultyConfig.configs[difficulty ?? AiDifficulty.medium]!;
    final uciMove = await _engine.getBestMove(fen: _chess.fen, config: config);

    isEngineThinking = false;

    if (uciMove != null && uciMove.length >= 4) {
      final from = uciMove.substring(0, 2);
      final to = uciMove.substring(2, 4);
      final promo = uciMove.length > 4 ? uciMove.substring(4, 5) : null;

      final moved = _chess.move({
        'from': from,
        'to': to,
        if (promo != null) 'promotion': promo,
      });

      if (moved) {
        lastMoveFrom = from;
        lastMoveTo = to;
      } else {
        final legal = _chess.moves({'verbose': true});
        if (legal.isNotEmpty) {
          _chess.move(legal.first);
          lastMoveFrom = legal.first['from'];
          lastMoveTo = legal.first['to'];
        }
      }
    }

    notifyListeners();
    _evaluateBoardState();
  }

  void _evaluateBoardState() {
    if (_chess.in_checkmate) {
      final winner = isWhiteTurn ? blackName : whiteName;
      final score = isWhiteTurn ? '0-1' : '1-0';
      _concludeGame(score, 'Checkmate • $winner wins');
    } else if (_chess.in_stalemate) {
      _concludeGame('1/2-1/2', 'Draw by Stalemate');
    } else if (_chess.in_threefold_repetition) {
      _concludeGame('1/2-1/2', 'Draw by Threefold Repetition');
    } else if (_chess.insufficient_material) {
      _concludeGame('1/2-1/2', 'Draw by Insufficient Material');
    } else if (_chess.in_draw) {
      _concludeGame('1/2-1/2', 'Draw by Fifty-Move Rule');
    }
  }

  void undoMove() {
    if (isEngineThinking || isGameOver || _chess.history.isEmpty) return;

    if (mode == GameMode.passAndPlay) {
      _chess.undo();
      if (autoFlipPassAndPlay) isBoardFlipped = !isWhiteTurn;
    } else {
      _chess.undo();
      if (_chess.history.isNotEmpty) {
        _chess.undo();
      }
    }

    selectedSquare = null;
    legalDestinations = [];
    if (_chess.history.isNotEmpty) {
      final prev = _chess.history.last.move;
      lastMoveFrom = prev.fromAlgebraic;
      lastMoveTo = prev.toAlgebraic;
    } else {
      lastMoveFrom = null;
      lastMoveTo = null;
    }
    notifyListeners();
  }

  void toggleFlipBoard() {
    isBoardFlipped = !isBoardFlipped;
    notifyListeners();
  }

  void resign() {
    if (isGameOver) return;
    if (mode == GameMode.computer) {
      _concludeGame(playAsWhiteInAi ? '0-1' : '1-0', 'You resigned');
    } else {
      final winner = isWhiteTurn ? blackName : whiteName;
      _concludeGame(isWhiteTurn ? '0-1' : '1-0', 'Resignation • $winner wins');
    }
  }

  void restartGame() {
    _chess.reset();
    selectedSquare = null;
    legalDestinations = [];
    lastMoveFrom = null;
    lastMoveTo = null;
    isGameOver = false;
    gameResult = '';
    terminationReason = '';
    elapsedSeconds = 0;
    if (initialTimerMinutes != null) {
      whiteSecondsRemaining = initialTimerMinutes! * 60;
      blackSecondsRemaining = initialTimerMinutes! * 60;
    }
    notifyListeners();
    if (mode == GameMode.computer && !playAsWhiteInAi) {
      _triggerEngineMove();
    }
  }

  Future<void> _concludeGame(String result, String reason) async {
    isGameOver = true;
    gameResult = result;
    terminationReason = reason;
    _clockTimer?.cancel();
    notifyListeners();

    await DatabaseHelper.instance.insertGame(
      GameRecord(
        whitePlayer: whiteName,
        blackPlayer: blackName,
        gameMode: mode == GameMode.passAndPlay ? 'Pass N Play' : 'Computer',
        difficulty: difficulty?.name.toUpperCase(),
        result: result,
        terminationReason: reason,
        pgnMoves: _chess.pgn(),
        durationSeconds: elapsedSeconds,
        playedAt: DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, List<String>> getCapturedPieces() {
    const startingCounts = {'p': 8, 'n': 2, 'b': 2, 'r': 2, 'q': 1};
    final whiteOnBoard = {'p': 0, 'n': 0, 'b': 0, 'r': 0, 'q': 0};
    final blackOnBoard = {'p': 0, 'n': 0, 'b': 0, 'r': 0, 'q': 0};

    for (final sq in ch.Chess.SQUARES.keys) {
      final p = _chess.get(sq);
      if (p != null && p.type != ch.PieceType.KING) {
        final key = p.type.name;
        if (p.color == ch.Color.WHITE) {
          whiteOnBoard[key] = (whiteOnBoard[key] ?? 0) + 1;
        } else {
          blackOnBoard[key] = (blackOnBoard[key] ?? 0) + 1;
        }
      }
    }

    final capturedByWhite = <String>[];
    final capturedByBlack = <String>[];

    startingCounts.forEach((type, count) {
      final missingBlack = count - (blackOnBoard[type] ?? 0);
      for (int i = 0; i < missingBlack; i++) {
        capturedByWhite.add('b$type');
      }
      final missingWhite = count - (whiteOnBoard[type] ?? 0);
      for (int i = 0; i < missingWhite; i++) {
        capturedByBlack.add('w$type');
      }
    });

    return {'white': capturedByWhite, 'black': capturedByBlack};
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _engine.dispose();
    super.dispose();
  }
}
