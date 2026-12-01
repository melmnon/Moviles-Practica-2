import 'package:material_ui/material_ui.dart';
import 'package:fludoku/fludoku.dart';

import 'sudoku_screen.dart';
import 'ranking_screen.dart';
import 'settings_screen.dart';
import 'credits_screen.dart';
import 'audio_manager.dart';
import 'app_theme.dart';

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  PuzzleDifficulty _difficulty = PuzzleDifficulty.medium;

  @override
  void initState() {
    //pone la música del menú al entrar a la pantalla
    super.initState();
    AudioManager.instance.playMusic(AudioManager.menuMusic);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    //se guarda el color del tema actual para pintar la imagen de fondo
    final tintColor =
        AppTheme.colors[AppTheme.selectedColorName] ?? colorScheme.primary;

    return Scaffold(
      //fondo sólido blanco para que se multiplique el color de tintado por encima
      backgroundColor: colorScheme.surface,
      //se envuelve el SafeArea en un Stack para poner el fondo detrás
      body: Stack(
        children: [
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                tintColor.withValues(alpha: 0.18),
                BlendMode.modulate,
              ),
              child: Image.asset(
                'assets/fondoMenu.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.grid_on, size: 90, color: colorScheme.primary),

                    const SizedBox(height: 16),

                    Text(
                      'Sugoiku',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),

                    const SizedBox(height: 40),

                    //dicicultad
                    Text(
                      'Dificultad',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),

                    const SizedBox(height: 12),

                    SegmentedButton<PuzzleDifficulty>(
                      segments: const [
                        ButtonSegment(
                          value: PuzzleDifficulty.medium,
                          label: Text('Normal'),
                        ),
                        ButtonSegment(
                          value: PuzzleDifficulty.hard,
                          label: Text('Difícil'),
                        ),
                      ],
                      selected: {_difficulty},
                      onSelectionChanged: (selection) {
                        AudioManager.instance.playButton();
                        setState(() {
                          _difficulty = selection.first;
                        });
                      },
                    ),

                    const SizedBox(height: 32),

                    //jugar
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          AudioManager.instance.playButton();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  SudokuScreen(initialDifficulty: _difficulty),
                            ),
                          ).then((_) {
                            AudioManager.instance.playMusic(AudioManager.menuMusic);
                          });
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Jugar'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    //ajustes
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          AudioManager.instance.playButton();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SettingsScreen(),
                            ),
                          ).then((_) {
                            AudioManager.instance.playMusic(AudioManager.menuMusic);
                            //repintar el menú al volver por si se cambió el color
                            if (!mounted) return;
                            setState(() {});
                          });
                        },
                        icon: const Icon(Icons.settings),
                        label: const Text('Ajustes'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    //ranking
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          AudioManager.instance.playButton();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RankingScreen(),
                            ),
                          ).then((_) {
                            AudioManager.instance.playMusic(AudioManager.menuMusic);
                          });
                        },
                        icon: const Icon(Icons.emoji_events),
                        label: const Text('Ranking'),
                      ),
                    ),
                    const SizedBox(height: 12),

                    //créditos
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          AudioManager.instance.playButton();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CreditsScreen(),
                            ),
                          ).then((_) {
                            AudioManager.instance.playMusic(AudioManager.menuMusic);
                          });
                        },
                        icon: const Icon(Icons.info_outline),
                        label: const Text('Créditos'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}