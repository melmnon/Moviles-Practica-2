
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_result.dart';

class GameStorage {
  static const String _resultsKey = 'sudoku_results';

  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  //guardar partida
  static Future<void> saveResult(GameResult result) async {
    //recuperar las partidas
    final String? savedData = await _prefs.getString(_resultsKey);

    List<dynamic> results = [];

    if (savedData != null) {
      results = jsonDecode(savedData) as List<dynamic>;
    }

    results.add(result.toJson());

    await _prefs.setString(_resultsKey, jsonEncode(results));
  }

  static Future<List<GameResult>> getResults({String? difficulty}) async {
    final String? savedData = await _prefs.getString(_resultsKey);

    if (savedData == null) {
      return [];
    }

    final List<dynamic> decodedData = jsonDecode(savedData) as List<dynamic>;

    List<GameResult> results = decodedData
        .map((item) => GameResult.fromJson(item as Map<String, dynamic>))
        .toList();

    //filtrar por dificultad si se ha indicado una
    if (difficulty != null) {
      results = results
          .where((result) => result.difficulty == difficulty)
          .toList();
    }

    //ordenar por menos fallos, menor tiempo y partida más reciente.
    results.sort((a, b) {
      final mistakesComparison = a.mistakes.compareTo(b.mistakes);

      if (mistakesComparison != 0) {
        return mistakesComparison;
      }

      final timeComparison = a.timeInSeconds.compareTo(b.timeInSeconds);

      if (timeComparison != 0) {
        return timeComparison;
      }

      return b.completedAt.compareTo(a.completedAt);
    });

    return results;
  }
}
