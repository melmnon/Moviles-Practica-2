import 'package:material_ui/material_ui.dart';
import 'package:prac2/sudoku_screen.dart';
import 'menu.dart';

void main() {
  runApp(const SudokuApp());
}

class SudokuApp extends StatelessWidget {
  const SudokuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sudoku',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.red),
        useMaterial3: true,
      ),
      home: const MainMenu(),
    );
  }
}