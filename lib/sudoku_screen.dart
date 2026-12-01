import 'package:material_ui/material_ui.dart';
import 'package:fludoku/fludoku.dart';
import 'dart:async';

import 'victory_screen.dart';
import 'audio_manager.dart';
import 'models/game_result.dart';
import 'services/game_storage.dart';

class SudokuScreen extends StatefulWidget {
  final PuzzleDifficulty initialDifficulty;

  const SudokuScreen({
    super.key,
    this.initialDifficulty = PuzzleDifficulty.medium,
  });

  @override
  State<SudokuScreen> createState() => _SudokuScreenState();
}

class _SudokuScreenState extends State<SudokuScreen> {
  //dificultad actual (hay normal y difícil)
  late PuzzleDifficulty _difficulty;

  //tablero inicial de la partida actual (para poder reiniciar sin cambiar de tablero)
  late List<List<int>> _initialBoard;

  //copia editable del tablero para poder jugar
  late List<List<int>> _board;

  //marca las casillas que vienen de inicio y no se pueden editar
  late List<List<bool>> _isFixed;

  //solución del tablero calculada por fludoku (para detectar victoria)
  List<List<int>>? _solutionBoard;

  //guardan la fila y columna con la que el jugador interactúa
  int? _selectedRow;
  int? _selectedCol;

  bool _isCompleted = false;

  int _mistakes = 0;

  //temporizador
  Timer? _timer;
  Duration _elapsedTime = Duration.zero;

  @override
  void initState() {
    super.initState();

    _difficulty = widget.initialDifficulty;
    AudioManager.instance.playMusic(AudioManager.gameMusic);

    _generateNewGame();
  }

  //lee un valor del tablero y convierte null a 0
  int _readCell(Board board, int row, int col) {
    return board.getAt(row: row, col: col);
  }

  List<List<int>> _boardToMatrix(Board board) {
    return List.generate(
      9,
          (r) => List.generate(9, (c) => _readCell(board, r, c)),
    );
  }

  void _generateNewGame() {
    final (puzzle, _) = generateSudokuPuzzle(
      level: _difficulty,
      dimension: 9,
    );

    if (puzzle != null) {
      _initialBoard = _boardToMatrix(puzzle);

      final solutions = findSolutions(puzzle);
      if (solutions.isNotEmpty) {
        _solutionBoard = _boardToMatrix(solutions.first);
      } else {
        _solutionBoard = null;
      }
    } else {
      //por si acaso generateSudokuPuzzle devuelve null se ejecutaría esto
      _initialBoard = [
        [5, 3, 0, 0, 7, 0, 0, 0, 0],
        [6, 0, 0, 1, 9, 5, 0, 0, 0],
        [0, 9, 8, 0, 0, 0, 0, 6, 0],
        [8, 0, 0, 0, 6, 0, 0, 0, 3],
        [4, 0, 0, 8, 0, 3, 0, 0, 1],
        [7, 0, 0, 0, 2, 0, 0, 0, 6],
        [0, 6, 0, 0, 0, 0, 2, 8, 0],
        [0, 0, 0, 4, 1, 9, 0, 0, 5],
        [0, 0, 0, 0, 8, 0, 0, 7, 9],
      ];
      _solutionBoard = null;
    }

    setState(() {
      _loadPuzzleFromMatrix(_initialBoard);
    });
  }

  void _loadPuzzleFromMatrix(List<List<int>> source) {
    _board = List.generate(9, (r) => List<int>.from(source[r]));
    _isFixed = List.generate(
      9,
          (r) => List<bool>.generate(9, (c) => source[r][c] != 0),
    );
    _selectedRow = null;
    _selectedCol = null;
    _isCompleted = false;
    _mistakes = 0;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _elapsedTime = Duration.zero;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isCompleted) return;

      setState(() {
        _elapsedTime += const Duration(seconds: 1);
      });
    });
  }

  String _formatTime(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  void _selectCell(int row, int col) {
    setState(() {
      _selectedRow = row;
      _selectedCol = col;
    });
  }


  Future<void> _setNumber(int value) async {
    final r = _selectedRow;
    final c = _selectedCol;

    if (r == null || c == null) return;
    if (_isFixed[r][c]) return;
    if (_isCompleted) return;

    setState(() {
      _board[r][c] = value;

      //fallo
      if (value != 0 && _isWrongMove(r, c)) {
        _mistakes++;
      }

      _isCompleted = _checkIfCompleted();

      if (_isCompleted) {
        _timer?.cancel();
      }
    });

    //victoria
    if (_isCompleted && mounted) {
      await AudioManager.instance.playVictory();
      final result = GameResult(
        mistakes: _mistakes,
        timeInSeconds: _elapsedTime.inSeconds,
        difficulty: _difficulty == PuzzleDifficulty.medium
            ? 'normal'
            : 'hard',
        completedAt: DateTime.now(),
      );

      await GameStorage.saveResult(result);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => VictoryScreen(
            mistakes: _mistakes,
            elapsedTime: _elapsedTime,
            difficulty: _difficulty,
          ),
        ),
      );
    }
  }


  void _resetBoard() {
    setState(() {
      _loadPuzzleFromMatrix(_initialBoard);
    });
  }

  //comprueba si el número puesto por el jugador coincide con la solución
  bool _isWrongMove(int row, int col) {
    final value = _board[row][col];
    if (value == 0 || _isFixed[row][col]) return false;
    if (_solutionBoard == null) return false;
    return _solutionBoard![row][col] != value;
  }

  bool _checkIfCompleted() {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (_board[r][c] == 0) return false;
        if (_solutionBoard != null && _solutionBoard![r][c] != _board[r][c]) {
          return false;
        }
      }
    }
    return true;
  }

  Color _getCellColor(int row, int col, ColorScheme scheme) {
    final isSelected = row == _selectedRow && col == _selectedCol;
    if (isSelected) {
      return scheme.primaryContainer;
    }

    final isSameRowOrCol = row == _selectedRow || col == _selectedCol;
    final isSameBox = _selectedRow != null &&
        _selectedCol != null &&
        (row ~/ 3) == (_selectedRow! ~/ 3) &&
        (col ~/ 3) == (_selectedCol! ~/ 3);

    if (isSameRowOrCol || isSameBox) {
      return scheme.primaryContainer.withValues(alpha: 0.3);
    }

    return scheme.surface;
  }

  Border _getCellBorder(int row, int col, ColorScheme scheme) {
    const thin = 0.7;
    const thick = 2.2;
    final borderColor = scheme.outlineVariant;
    final boxBorderColor = scheme.onSurface;

    return Border(
      top: BorderSide(
        width: row == 0 ? thick : (row % 3 == 0 ? thick : thin),
        color: (row == 0 || row % 3 == 0) ? boxBorderColor : borderColor,
      ),
      left: BorderSide(
        width: col == 0 ? thick : (col % 3 == 0 ? thick : thin),
        color: (col == 0 || col % 3 == 0) ? boxBorderColor : borderColor,
      ),
      right: BorderSide(
        width: col == 8 ? thick : thin,
        color: col == 8 ? boxBorderColor : borderColor,
      ),
      bottom: BorderSide(
        width: row == 8 ? thick : thin,
        color: row == 8 ? boxBorderColor : borderColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final difficultyLabel =
    _difficulty == PuzzleDifficulty.medium ? 'Normal' : 'Difícil';

    return Scaffold(
      appBar: AppBar(
        title: Text('Sudoku - $difficultyLabel'),
        actions: [
          IconButton(
            onPressed: () {
              AudioManager.instance.playButton();
              _generateNewGame();
            },
            tooltip: 'Nuevo tablero',
            icon: const Icon(Icons.autorenew),
          ),
          IconButton(
            onPressed: () {
              AudioManager.instance.playButton();
              _resetBoard();
            },
            tooltip: 'Reiniciar tablero',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /* temporal para probar la pantalla de victoria
              OutlinedButton.icon(
                onPressed: () {
                  AudioManager.instance.playVictory();
                  _timer?.cancel();

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => VictoryScreen(
                        mistakes: _mistakes,
                        elapsedTime: _elapsedTime,
                        difficulty: _difficulty,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.emoji_events),
                label: const Text('Probar pantalla de victoria'),
              ),
               fin de lo temporal */
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  //temporizador
                  Icon(
                    Icons.timer_outlined,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatTime(_elapsedTime),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(width: 24),

                  //fallos
                  Icon(
                    Icons.close,
                    color: colorScheme.error,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Fallos: $_mistakes',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 81,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 9,
                  ),
                  itemBuilder: (context, index) {
                    final row = index ~/ 9;
                    final col = index % 9;
                    final value = _board[row][col];
                    final fixed = _isFixed[row][col];
                    final wrong = _isWrongMove(row, col);

                    Color textColor;
                    if (fixed) {
                      textColor = colorScheme.onSurface;
                    } else if (wrong) {
                      textColor = colorScheme.error;
                    } else {
                      textColor = colorScheme.primary;
                    }

                    return GestureDetector(
                      onTap: () => _selectCell(row, col),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _getCellColor(row, col, colorScheme),
                          border: _getCellBorder(row, col, colorScheme),
                        ),
                        child: Text(
                          value == 0 ? '' : '$value',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: fixed ? FontWeight.bold : FontWeight.w500,
                            color: textColor,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              _buildNumberPad(colorScheme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberPad(ColorScheme colorScheme) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(9, (index) {
            final number = index + 1;
            return SizedBox(
              width: 36,
              height: 46,
              child: FilledButton.tonal(
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () => _setNumber(number),
                child: Text(
                  '$number',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _setNumber(0),
            icon: const Icon(Icons.backspace_outlined),
            label: const Text('Borrar celda'),
          ),
        ),
      ],
    );
  }
}