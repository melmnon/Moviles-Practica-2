import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'audio_manager.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    AudioManager.instance.playMusic(AudioManager.settingsMusic);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            AudioManager.instance.playButton();
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Personalización',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Elige el color principal de la aplicación.',
                style: TextStyle(
                  fontSize: 15,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 24),

              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.5,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: AppTheme.colors.entries.map((entry) {
                  final colorName = entry.key;
                  final color = entry.value;
                  final isSelected = AppTheme.selectedColorName == colorName;

                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () async {
                      AudioManager.instance.playButton();
                      await AppTheme.changeTheme(colorName);

                      if (!mounted) return;

                      setState(() {});
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? colorScheme.primary
                              : colorScheme.outlineVariant,
                          width: isSelected ? 3 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: color,
                            child: isSelected
                                ? const Icon(Icons.check, color: Colors.white)
                                : null,
                          ),

                          const SizedBox(height: 10),

                          Text(
                            colorName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),

              Text(
                'Audio',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),

              const SizedBox(height: 8),

              SwitchListTile(
                title: const Text('Música de fondo'),
                subtitle: const Text('Activa o desactiva la música'),
                value: AudioManager.instance.musicEnabled,
                onChanged: (value) async {
                  AudioManager.instance.playButton();
                  await AudioManager.instance.setMusicEnabled(value);
                  if (!mounted) return;
                  setState(() {});
                },
              ),

              SwitchListTile(
                title: const Text('Efectos de sonido'),
                subtitle: const Text('Sonidos de botones y eventos'),
                value: AudioManager.instance.sfxEnabled,
                onChanged: (value) {
                  setState(() {
                    AudioManager.instance.sfxEnabled = value;
                  });
                  if (value) {
                    AudioManager.instance.playButton();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
