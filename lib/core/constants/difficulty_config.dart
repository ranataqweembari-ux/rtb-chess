enum AiDifficulty { easy, medium, hard }

class DifficultyConfig {
  final AiDifficulty difficulty;
  final String label;
  final String description;
  final int skillLevel;
  final int searchDepth;
  final int moveTimeMs;

  const DifficultyConfig({
    required this.difficulty,
    required this.label,
    required this.description,
    required this.skillLevel,
    required this.searchDepth,
    required this.moveTimeMs,
  });

  static const Map<AiDifficulty, DifficultyConfig> configs = {
    AiDifficulty.easy: DifficultyConfig(
      difficulty: AiDifficulty.easy,
      label: 'Easy',
      description: 'Approachable play for beginners',
      skillLevel: 2,
      searchDepth: 3,
      moveTimeMs: 300,
    ),
    AiDifficulty.medium: DifficultyConfig(
      difficulty: AiDifficulty.medium,
      label: 'Medium',
      description: 'Balanced tactical challenge',
      skillLevel: 10,
      searchDepth: 8,
      moveTimeMs: 800,
    ),
    AiDifficulty.hard: DifficultyConfig(
      difficulty: AiDifficulty.hard,
      label: 'Hard',
      description: 'Deep grandmaster-level calculation',
      skillLevel: 20,
      searchDepth: 15,
      moveTimeMs: 1800,
    ),
  };
}
