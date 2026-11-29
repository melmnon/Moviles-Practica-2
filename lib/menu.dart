import 'package:material_ui/material_ui.dart';
import 'sudoku_screen.dart';

class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sudoku')),
      body: Center(
        child: FloatingActionButton.large(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
              builder: (context) => const SudokuScreen(),
              )
            );
          },
        child: const Text('Jugar'),
        ),
      )
    );
  }
}