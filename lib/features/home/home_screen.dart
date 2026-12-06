import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme.dart';
import '../../core/constants/difficulty_config.dart';
import '../../core/widgets/rtb_logo.dart';
import '../../database/database_helper.dart';
import '../game/controllers/game_controller.dart';
import '../game/screens/game_screen.dart';
import '../history/history_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, int> _stats = {'total': 0, 'whiteWins': 0, 'blackWins': 0, 'draws': 0};

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats = await DatabaseHelper.instance.getStats();
    if (mounted) setState(() => _stats = stats);
  }

  void _showPassAndPlaySetup() {
    final p1Controller = TextEditingController(text: 'Player 1');
    final p2Controller = TextEditingController(text: 'Player 2');
    int? timerMinutes;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: RtbTheme.cardSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pass N Play Setup', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              TextField(
                controller: p1Controller,
                decoration: const InputDecoration(labelText: 'White Player Name', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: p2Controller,
                decoration: const InputDecoration(labelText: 'Black Player Name', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              Text('Chess Clock (Optional)', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [null, 5, 10, 15, 30].map((mins) {
                  return ChoiceChip(
                    label: Text(mins == null ? 'No Timer' : '$mins min'),
                    selected: timerMinutes == mins,
                    selectedColor: RtbTheme.metallicGold,
                    labelStyle: TextStyle(color: timerMinutes == mins ? RtbTheme.matteBlack : RtbTheme.ivoryText),
                    onSelected: (_) => setModalState(() => timerMinutes = mins),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final autoFlip = await DatabaseHelper.instance.getSetting('auto_flip', 'false') == 'true';
                    if (!mounted) return;
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GameScreen(
                          mode: GameMode.passAndPlay,
                          whiteName: p1Controller.text.trim().isEmpty ? 'Player 1' : p1Controller.text.trim(),
                          blackName: p2Controller.text.trim().isEmpty ? 'Player 2' : p2Controller.text.trim(),
                          timerMinutes: timerMinutes,
                          autoFlip: autoFlip,
                        ),
                      ),
                    );
                    _loadStats();
                  },
                  child: const Text('START MATCH'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showComputerSetup() {
    AiDifficulty selectedDifficulty = AiDifficulty.medium;
    bool playAsWhite = true;

    showModalBottomSheet(
      context: context,
      backgroundColor: RtbTheme.cardSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Play Against Stockfish', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              Text('Select Difficulty', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              ...AiDifficulty.values.map((diff) {
                final cfg = DifficultyConfig.configs[diff]!;
                return RadioListTile<AiDifficulty>(
                  value: diff,
                  groupValue: selectedDifficulty,
                  activeColor: RtbTheme.metallicGold,
                  title: Text(cfg.label, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(cfg.description),
                  onChanged: (val) => setModalState(() => selectedDifficulty = val!),
                );
              }),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Play White')),
                      selected: playAsWhite,
                      selectedColor: RtbTheme.metallicGold,
                      labelStyle: TextStyle(color: playAsWhite ? RtbTheme.matteBlack : RtbTheme.ivoryText),
                      onSelected: (_) => setModalState(() => playAsWhite = true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Play Black')),
                      selected: !playAsWhite,
                      selectedColor: RtbTheme.metallicGold,
                      labelStyle: TextStyle(color: !playAsWhite ? RtbTheme.matteBlack : RtbTheme.ivoryText),
                      onSelected: (_) => setModalState(() => playAsWhite = false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GameScreen(
                          mode: GameMode.computer,
                          whiteName: playAsWhite ? 'You' : 'Stockfish (${selectedDifficulty.name.toUpperCase()})',
                          blackName: playAsWhite ? 'Stockfish (${selectedDifficulty.name.toUpperCase()})' : 'You',
                          difficulty: selectedDifficulty,
                          playAsWhiteInAi: playAsWhite,
                        ),
                      ),
                    );
                    _loadStats();
                  },
                  child: const Text('CHALLENGE AI'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            const RtbLogo(size: 36),
            const SizedBox(width: 12),
            Text('RTB CHESS', style: GoogleFonts.cinzel(color: RtbTheme.metallicGold, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: RtbTheme.metallicGold),
            tooltip: 'Match History',
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()));
              _loadStats();
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: RtbTheme.metallicGold),
            tooltip: 'Settings',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome back, Strategist', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text('Select a game mode to begin.', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            _ModeCard(
              title: 'PASS N PLAY',
              subtitle: 'Challenge a friend on the same device.',
              icon: Icons.people_alt_outlined,
              onTap: _showPassAndPlaySetup,
            ),
            const SizedBox(height: 16),
            _ModeCard(
              title: 'PLAY AGAINST COMPUTER',
              subtitle: 'Test your strategy against AI.',
              icon: Icons.memory_outlined,
              onTap: _showComputerSetup,
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: RtbTheme.cardSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: RtbTheme.metallicGold.withOpacity(0.25)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatItem(label: 'MATCHES', value: '${_stats['total']}'),
                  _StatItem(label: 'WHITE WINS', value: '${_stats['whiteWins']}'),
                  _StatItem(label: 'BLACK WINS', value: '${_stats['blackWins']}'),
                  _StatItem(label: 'DRAWS', value: '${_stats['draws']}'),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [RtbTheme.cardSurface, Color(0xFF1F263B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RtbTheme.metallicGold.withOpacity(0.45), width: 1.2),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 12, offset: const Offset(0, 6)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: RtbTheme.metallicGold.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: RtbTheme.metallicGold, size: 32),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.cinzel(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: RtbTheme.metallicGold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: RtbTheme.metallicGold, size: 18),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.cinzel(fontSize: 20, fontWeight: FontWeight.bold, color: RtbTheme.metallicGold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: RtbTheme.mutedText, letterSpacing: 1)),
      ],
    );
  }
}
