import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:stockfish/stockfish.dart';
import '../../../core/constants/difficulty_config.dart';

class StockfishService {
  Stockfish? _stockfish;
  StreamSubscription<String>? _stdoutSub;
  Completer<String>? _bestMoveCompleter;
  bool _isReady = false;

  Future<void> initialize() async {
    if (_stockfish != null) return;
    _stockfish = Stockfish();

    final readyCompleter = Completer<void>();
    _stdoutSub = _stockfish!.stdout.listen((line) {
      if (line.contains('uciok')) {
        _stockfish!.stdin = 'isready';
      } else if (line.contains('readyok') && !readyCompleter.isCompleted) {
        _isReady = true;
        readyCompleter.complete();
      } else if (line.startsWith('bestmove')) {
        final parts = line.split(' ');
        if (parts.length >= 2 && _bestMoveCompleter != null && !_bestMoveCompleter!.isCompleted) {
          _bestMoveCompleter!.complete(parts[1].trim());
        }
      }
    });

    await Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 50));
      return _stockfish!.state.value != StockfishState.ready;
    });

    _stockfish!.stdin = 'uci';
    await readyCompleter.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () => debugPrint('Stockfish initialization timeout'),
    );
  }

  Future<String?> getBestMove({
    required String fen,
    required DifficultyConfig config,
  }) async {
    if (!_isReady || _stockfish == null) {
      await initialize();
    }

    if (_bestMoveCompleter != null && !_bestMoveCompleter!.isCompleted) {
      _stockfish!.stdin = 'stop';
    }

    _bestMoveCompleter = Completer<String>();

    _stockfish!.stdin = 'setoption name Skill Level value ${config.skillLevel}';
    _stockfish!.stdin = 'position fen $fen';
    _stockfish!.stdin = 'go depth ${config.searchDepth} movetime ${config.moveTimeMs}';

    try {
      final move = await _bestMoveCompleter!.future.timeout(
        Duration(milliseconds: config.moveTimeMs + 3000),
      );
      return move == '(none)' ? null : move;
    } catch (e) {
      debugPrint('Stockfish calculation error: $e');
      _stockfish?.stdin = 'stop';
      return null;
    }
  }

  void dispose() {
    _stdoutSub?.cancel();
    _stockfish?.dispose();
    _stockfish = null;
    _isReady = false;
  }
}
