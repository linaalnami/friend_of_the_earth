class LevelUtils {
  static const List<String> levels = [
    'Earth Spark',
    'Nature Explorer',
    'Eco Ranger',
    'Earth Keeper',
    'Planet Guard',
    'Nature Knight',
    'Eco Warrior',
    'Planet Champion',
    'Eco Leader',
    'Earth Guardian 👑',
  ];

  static String getLevelName(int points) {
    // Basic progression: level increases every 200 points
    int index = (points / 200).floor();
    if (index < 0) index = 0;
    if (index >= levels.length) index = levels.length - 1;
    return levels[index];
  }
}
