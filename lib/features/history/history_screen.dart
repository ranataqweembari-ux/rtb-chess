import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme.dart';
import '../../database/database_helper.dart';
import '../../database/game_record.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('MATCH ARCHIVE', style: GoogleFonts.cinzel(color: RtbTheme.metallicGold)),
      ),
      body: FutureBuilder<List<GameRecord>>(
        future: DatabaseHelper.instance.getAllGames(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final games = snapshot.data!;
          if (games.isEmpty) {
            return const Center(child: Text('No matches played yet.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: games.length,
            itemBuilder: (_, idx) {
              final g = games[idx];
              return Card(
                color: RtbTheme.cardSurface,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text('${g.whitePlayer} vs ${g.blackPlayer}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${g.gameMode} • ${g.terminationReason}'),
                  trailing: Text(
                    g.result,
                    style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, color: RtbTheme.metallicGold, fontSize: 16),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
