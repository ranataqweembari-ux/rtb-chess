import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme.dart';
import '../../../core/constants/board_themes.dart';
import '../../../core/constants/difficulty_config.dart';
import '../../../database/database_helper.dart';
import '../controllers/game_controller.dart';
import '../widgets/chess_board_widget.dart';

class GameScreen extends StatefulWidget {
  final GameMode mode;
  final String whiteName;
  final String blackName;
  final AiDifficulty? difficulty;
  final bool playAsWhiteInAi;
  final int? timerMinutes;
  final bool autoFlip;

  const GameScreen({
    super.key,
    required this.mode,
    required this.whiteName,
    required this.blackName,
    this.difficulty,
    this.playAsWhiteInAi = true,
    this.timerMinutes,
    this.autoFlip = false,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController _controller;
  ChessBoardTheme _boardTheme = ChessBoardTheme.themes.first;
  bool _soundEnabled = true;

  @override
  void initState() {
    super.initState();
    _controller = GameController(
      mode: widget.mode,
      whiteName: widget.whiteName,
      blackName: widget.blackName,
      difficulty: widget.difficulty,
      playAsWhiteInAi: widget.playAsWhiteInAi,
      initialTimerMinutes: widget.timerMinutes,
      autoFlipPassAndPlay: widget.autoFlip,
    );
    _controller.addListener(_onGameUpdate);
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final themeId = await DatabaseHelper.instance.getSetting('board_theme', 'classic_wooden');
    final sound = await DatabaseHelper.instance.getSetting('sound_enabled', 'true');
    if (mounted) {
      setState(() {
        _boardTheme = ChessBoardTheme.fromId(themeId);
        _soundEnabled = sound == 'true';
      });
    }
  }

  void _onGameUpdate() {
    if (!mounted) return;
    setState(() {});
    if (_controller.isGameOver) {
      _showGameOverDialog();
    }
  }

  Future<String?> _showPromotionDialog() {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: RtbTheme.cardSurface,
        title: Text('Promote Pawn', style: GoogleFonts.cinzel(color: RtbTheme.metallicGold)),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _promoOption(ctx, 'q', '♕'),
            _promoOption(ctx, 'r', '♖'),
            _promoOption(ctx, 'b', '♗'),
            _promoOption(ctx, 'n', '♘'),
          ],
        ),
      ),
    );
  }

  Widget _promoOption(BuildContext ctx, String code, String symbol) {
    return InkWell(
      onTap: () => Navigator.pop(ctx, code),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: RtbTheme.metallicGold),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(symbol, style: const TextStyle(fontSize: 32, color: Colors.white)),
      ),
    );
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: RtbTheme.cardSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: RtbTheme.metallicGold),
        ),
        title: Text('Match Concluded', style: GoogleFonts.cinzel(color: RtbTheme.metallicGold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_controller.gameResult, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(_controller.terminationReason, textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('HOME', style: TextStyle(color: RtbTheme.mutedText)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _controller.restartGame();
            },
            child: const Text('PLAY AGAIN'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmAction(String title, String message, VoidCallback onConfirm) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: RtbTheme.cardSurface,
        title: Text(title, style: const TextStyle(color: RtbTheme.metallicGold)),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCEL')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('CONFIRM')),
        ],
      ),
    );
    if (confirmed == true) onConfirm();
  }

  String _formatTime(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  void dispose() {
    _controller.removeListener(_onGameUpdate);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final captured = _controller.getCapturedPieces();
    final topIsBlack = !_controller.isBoardFlipped;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          widget.mode == GameMode.passAndPlay ? 'PASS N PLAY' : 'VS STOCKFISH',
          style: GoogleFonts.cinzel(color: RtbTheme.metallicGold, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(_soundEnabled ? Icons.volume_up : Icons.volume_off, color: RtbTheme.metallicGold),
            onPressed: () async {
              setState(() => _soundEnabled = !_soundEnabled);
              await DatabaseHelper.instance.setSetting('sound_enabled', _soundEnabled.toString());
            },
          ),
          IconButton(
            icon: const Icon(Icons.screen_rotation, color: RtbTheme.metallicGold),
            tooltip: 'Flip Board',
            onPressed: _controller.toggleFlipBoard,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          children: [
            _PlayerBar(
              name: topIsBlack ? widget.blackName : widget.whiteName,
              isTurn: topIsBlack ? !_controller.isWhiteTurn : _controller.isWhiteTurn,
              isThinking: topIsBlack && widget.mode == GameMode.computer && _controller.isEngineThinking,
              timeText: widget.timerMinutes != null
                  ? _formatTime(topIsBlack ? _controller.blackSecondsRemaining : _controller.whiteSecondsRemaining)
                  : null,
              capturedCodes: topIsBlack ? captured['black']! : captured['white']!,
            ),
            const SizedBox(height: 10),
            ChessBoardWidget(
              controller: _controller,
              theme: _boardTheme,
              onPromotionNeeded: _showPromotionDialog,
            ),
            const SizedBox(height: 10),
            _PlayerBar(
              name: topIsBlack ? widget.whiteName : widget.blackName,
              isTurn: topIsBlack ? _controller.isWhiteTurn : !_controller.isWhiteTurn,
              isThinking: !topIsBlack && widget.mode == GameMode.computer && _controller.isEngineThinking,
              timeText: widget.timerMinutes != null
                  ? _formatTime(topIsBlack ? _controller.whiteSecondsRemaining : _controller.blackSecondsRemaining)
                  : null,
              capturedCodes: topIsBlack ? captured['white']! : captured['black']!,
            ),
            const SizedBox(height: 10),
            Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: RtbTheme.cardSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _controller.sanHistory.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final moveNum = (idx ~/ 2) + 1;
                  final prefix = idx % 2 == 0 ? '$moveNum. ' : '';
                  return Center(
                    child: Text(
                      '$prefix${_controller.sanHistory[idx]}',
                      style: const TextStyle(fontSize: 13, color: RtbTheme.ivoryText),
                    ),
                  );
                },
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ControlButton(icon: Icons.undo, label: 'Undo', onTap: _controller.undoMove),
                _ControlButton(
                  icon: Icons.refresh,
                  label: 'Restart',
                  onTap: () => _confirmAction('Restart Match?', 'Current progress will be lost.', _controller.restartGame),
                ),
                _ControlButton(
                  icon: Icons.flag_outlined,
                  label: 'Resign',
                  onTap: () => _confirmAction('Resign Match?', 'Are you sure you want to resign?', _controller.resign),
                ),
                _ControlButton(
                  icon: Icons.add_circle_outline,
                  label: 'New Game',
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _PlayerBar extends StatelessWidget {
  final String name;
  final bool isTurn;
  final bool isThinking;
  final String? timeText;
  final List<String> capturedCodes;

  const _PlayerBar({
    required this.name,
    required this.isTurn,
    required this.isThinking,
    this.timeText,
    required this.capturedCodes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: RtbTheme.cardSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isTurn ? RtbTheme.metallicGold : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.circle,
            size: 10,
            color: isTurn ? RtbTheme.metallicGold : RtbTheme.mutedText.withOpacity(0.3),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    if (isThinking) ...[
                      const SizedBox(width: 10),
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2, color: RtbTheme.metallicGold),
                      ),
                      const SizedBox(width: 6),
                      const Text('Thinking...', style: TextStyle(fontSize: 12, color: RtbTheme.metallicGold)),
                    ],
                  ],
                ),
                if (capturedCodes.isNotEmpty)
                  Text(
                    'Captured: ${capturedCodes.length}',
                    style: const TextStyle(fontSize: 11, color: RtbTheme.mutedText),
                  ),
              ],
            ),
          ),
          if (timeText != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: RtbTheme.matteBlack,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                timeText!,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isTurn ? RtbTheme.metallicGold : RtbTheme.ivoryText,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ControlButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            Icon(icon, color: RtbTheme.metallicGold, size: 22),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 11, color: RtbTheme.ivoryText)),
          ],
        ),
      ),
    );
  }
}
