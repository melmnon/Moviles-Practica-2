
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppTheme {
  static const String _themeKey = 'sudoku_theme_color';

  static const Map<String, Color> colors = {
    'Rojo': Colors.red,
    'Azul': Colors.blue,
    'Verde': Colors.green,
    'Morado': Colors.purple,
    'Naranja': Colors.orange,
    'Rosa': Colors.pink,
  };

  static final ValueNotifier<Color> colorNotifier =
  ValueNotifier<Color>(Colors.red);

  static String selectedColorName = 'Rojo';

  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static Future<void> loadTheme() async {
    final savedColor = await _prefs.getString(_themeKey);

    if (savedColor != null && colors.containsKey(savedColor)) {
      selectedColorName = savedColor;
      colorNotifier.value = colors[savedColor]!;
    }
  }

  static Future<void> changeTheme(String colorName) async {
    if (!colors.containsKey(colorName)) return;

    selectedColorName = colorName;
    colorNotifier.value = colors[colorName]!;

    await _prefs.setString(_themeKey, colorName);
  }
}
