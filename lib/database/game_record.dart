class GameRecord {
  final int? id;
  final String whitePlayer;
  final String blackPlayer;
  final String gameMode;
  final String? difficulty;
  final String result;
  final String terminationReason;
  final String pgnMoves;
  final int durationSeconds;
  final String playedAt;

  GameRecord({
    this.id,
    required this.whitePlayer,
    required this.blackPlayer,
    required this.gameMode,
    this.difficulty,
    required this.result,
    required this.terminationReason,
    required this.pgnMoves,
    required this.durationSeconds,
    required this.playedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'white_player': whitePlayer,
        'black_player': blackPlayer,
        'game_mode': gameMode,
        'difficulty': difficulty,
        'result': result,
        'termination_reason': terminationReason,
        'pgn_moves': pgnMoves,
        'duration_seconds': durationSeconds,
        'played_at': playedAt,
      };

  factory GameRecord.fromMap(Map<String, dynamic> map) => GameRecord(
        id: map['id'],
        whitePlayer: map['white_player'],
        blackPlayer: map['black_player'],
        gameMode: map['game_mode'],
        difficulty: map['difficulty'],
        result: map['result'],
        terminationReason: map['termination_reason'],
        pgnMoves: map['pgn_moves'],
        durationSeconds: map['duration_seconds'],
        playedAt: map['played_at'],
      );
}
