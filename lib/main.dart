
import 'package:material_ui/material_ui.dart';
import 'menu.dart';
import 'app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppTheme.loadTheme();

  runApp(const SudokuApp());
}

class SudokuApp extends StatelessWidget {
  const SudokuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Color>(
      valueListenable: AppTheme.colorNotifier,
      builder: (context, selectedColor, child) {
        return MaterialApp(
          title: 'Sudoku',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: selectedColor,
            ),
            useMaterial3: true,
          ),
          home: const MainMenu(),
        );
      },
    );
  }
}
