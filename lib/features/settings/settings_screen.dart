import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme.dart';
import '../../core/constants/board_themes.dart';
import '../../database/database_helper.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedTheme = 'classic_wooden';
  bool _soundEnabled = true;
  bool _autoFlip = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final t = await DatabaseHelper.instance.getSetting('board_theme', 'classic_wooden');
    final s = await DatabaseHelper.instance.getSetting('sound_enabled', 'true');
    final f = await DatabaseHelper.instance.getSetting('auto_flip', 'false');
    if (mounted) {
      setState(() {
        _selectedTheme = t;
        _soundEnabled = s == 'true';
        _autoFlip = f == 'true';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('SETTINGS', style: GoogleFonts.cinzel(color: RtbTheme.metallicGold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Board Theme', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          ...ChessBoardTheme.themes.map((t) => RadioListTile<String>(
                value: t.id,
                groupValue: _selectedTheme,
                activeColor: RtbTheme.metallicGold,
                title: Text(t.name),
                secondary: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 20, height: 20, color: t.lightSquare),
                    Container(width: 20, height: 20, color: t.darkSquare),
                  ],
                ),
                onChanged: (val) async {
                  setState(() => _selectedTheme = val!);
                  await DatabaseHelper.instance.setSetting('board_theme', val!);
                },
              )),
          const Divider(height: 32),
          SwitchListTile(
            title: const Text('Sound Effects'),
            activeColor: RtbTheme.metallicGold,
            value: _soundEnabled,
            onChanged: (val) async {
              setState(() => _soundEnabled = val);
              await DatabaseHelper.instance.setSetting('sound_enabled', val.toString());
            },
          ),
          SwitchListTile(
            title: const Text('Auto-Rotate Board (Pass N Play)'),
            subtitle: const Text('Automatically flip board after each turn'),
            activeColor: RtbTheme.metallicGold,
            value: _autoFlip,
            onChanged: (val) async {
              setState(() => _autoFlip = val);
              await DatabaseHelper.instance.setSetting('auto_flip', val.toString());
            },
          ),
          const Divider(height: 32),
          const ListTile(
            title: Text('About RTB Chess'),
            subtitle: Text('Version 1.0.0 • Offline Chess Engine powered by Stockfish (GPLv3).'),
          ),
        ],
      ),
    );
  }
}
