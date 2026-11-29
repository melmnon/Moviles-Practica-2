
class GameResult {
  final int mistakes;
  final int timeInSeconds;
  final String difficulty;
  final DateTime completedAt;

  GameResult({
    required this.mistakes,
    required this.timeInSeconds,
    required this.difficulty,
    required this.completedAt,
  });

  //convertir una partida a JSON para poder guardarla
  Map<String, dynamic> toJson() {
    return {
      'mistakes': mistakes,
      'timeInSeconds': timeInSeconds,
      'difficulty': difficulty,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  //recuperar una partida
  factory GameResult.fromJson(Map<String, dynamic> json) {
    return GameResult(
      mistakes: json['mistakes'],
      timeInSeconds: json['timeInSeconds'],
      difficulty: json['difficulty'],
      completedAt: DateTime.parse(json['completedAt']),
    );
  }
}
