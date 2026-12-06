import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_preferences_providers.dart';
import '../data/reader_data_providers.dart';
import '../data/reader_display_preferences_providers.dart';
import '../domain/library_display_mode.dart';
import '../domain/reader_display_preferences.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref
        .watch(appThemeModeProvider)
        .when(
          data: (mode) => mode,
          loading: () => ThemeMode.system,
          error: (error, stackTrace) => ThemeMode.system,
        );
    final isWide = MediaQuery.sizeOf(context).width >= 840;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 48 : 24,
          vertical: isWide ? 40 : 24,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Settings', style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 10),
              Text(
                'Make READEN feel right for your reading time.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 40),
              Text(
                'Appearance',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    RadioGroup<ThemeMode>(
                      groupValue: themeMode,
                      onChanged: (mode) {
                        if (mode != null) {
                          ref
                              .read(appThemeModeProvider.notifier)
                              .setThemeMode(mode);
                        }
                      },
                      child: const Column(
                        children: [
                          _ThemeChoice(
                            mode: ThemeMode.system,
                            icon: Icons.brightness_auto_outlined,
                            title: 'Use device setting',
                          ),
                          Divider(height: 1),
                          _ThemeChoice(
                            mode: ThemeMode.light,
                            icon: Icons.light_mode_outlined,
                            title: 'Light',
                          ),
                          Divider(height: 1),
                          _ThemeChoice(
                            mode: ThemeMode.dark,
                            icon: Icons.dark_mode_outlined,
                            title: 'Dark',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Text(
                'Library display',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              const _LibraryDisplayCard(),
              const SizedBox(height: 40),
              Text(
                'Reader defaults',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              const _ReaderDefaultsCard(),
              const SizedBox(height: 40),
              Text(
                'Reading data',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              const _ReadingDataCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _LibraryDisplayCard extends ConsumerWidget {
  const _LibraryDisplayCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final displayMode = ref
        .watch(libraryDisplayModeProvider)
        .when(
          data: (value) => value,
          loading: () => LibraryDisplayMode.grid,
          error: (error, stackTrace) => LibraryDisplayMode.grid,
        );
    return Card(
      child: RadioGroup<LibraryDisplayMode>(
        groupValue: displayMode,
        onChanged: (mode) {
          if (mode != null) {
            ref.read(libraryDisplayModeProvider.notifier).setDisplayMode(mode);
          }
        },
        child: const Column(
          children: [
            _LibraryDisplayChoice(
              mode: LibraryDisplayMode.grid,
              icon: Icons.grid_view_outlined,
              title: 'Cover grid',
            ),
            Divider(height: 1),
            _LibraryDisplayChoice(
              mode: LibraryDisplayMode.list,
              icon: Icons.view_list_outlined,
              title: 'Compact list',
            ),
          ],
        ),
      ),
    );
  }
}

class _LibraryDisplayChoice extends StatelessWidget {
  const _LibraryDisplayChoice({
    required this.mode,
    required this.icon,
    required this.title,
  });

  final LibraryDisplayMode mode;
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<LibraryDisplayMode>(
      value: mode,
      secondary: Icon(icon),
      title: Text(title),
    );
  }
}

class _ReadingDataCard extends ConsumerWidget {
  const _ReadingDataCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Clear reading activity',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Removes saved progress, bookmarks, highlights, notes, and '
              'reading history from this device. Your appearance and reader '
              'defaults stay unchanged.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _confirmAndClear(context, ref),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Clear reading activity'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmAndClear(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear reading activity?'),
        content: const Text(
          'This removes your saved progress, bookmarks, highlights, notes, '
          'and reading history from this device. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear data'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      await ref.read(readerDataRepositoryProvider).clearReadingActivity();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reading activity cleared.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reading activity could not be cleared.'),
          ),
        );
      }
    }
  }
}

class _ReaderDefaultsCard extends ConsumerWidget {
  const _ReaderDefaultsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(readerDisplayPreferencesProvider);
    return Card(
      child: preferences.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stackTrace) => const Padding(
          padding: EdgeInsets.all(24),
          child: Text('Reader settings could not be loaded.'),
        ),
        data: (value) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Used when opening a reflowable book',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Your choices are saved on this device. The selected reading '
                'engine will apply them when it is available.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<ReaderColorTheme>(
                key: ValueKey('reader-color-${value.colorTheme.name}'),
                initialValue: value.colorTheme,
                decoration: const InputDecoration(labelText: 'Reading colour'),
                items: const [
                  DropdownMenuItem(
                    value: ReaderColorTheme.followApp,
                    child: Text('Follow app appearance'),
                  ),
                  DropdownMenuItem(
                    value: ReaderColorTheme.light,
                    child: Text('Light'),
                  ),
                  DropdownMenuItem(
                    value: ReaderColorTheme.dark,
                    child: Text('Dark'),
                  ),
                  DropdownMenuItem(
                    value: ReaderColorTheme.sepia,
                    child: Text('Sepia'),
                  ),
                ],
                onChanged: (choice) {
                  if (choice != null) {
                    ref
                        .read(readerDisplayPreferencesProvider.notifier)
                        .setColorTheme(choice);
                  }
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<ReaderFontFamily>(
                key: ValueKey('reader-font-${value.fontFamily.name}'),
                initialValue: value.fontFamily,
                decoration: const InputDecoration(labelText: 'Font family'),
                items: const [
                  DropdownMenuItem(
                    value: ReaderFontFamily.system,
                    child: Text('System default'),
                  ),
                  DropdownMenuItem(
                    value: ReaderFontFamily.serif,
                    child: Text('Serif'),
                  ),
                  DropdownMenuItem(
                    value: ReaderFontFamily.sansSerif,
                    child: Text('Sans serif'),
                  ),
                ],
                onChanged: (choice) {
                  if (choice != null) {
                    ref
                        .read(readerDisplayPreferencesProvider.notifier)
                        .setFontFamily(choice);
                  }
                },
              ),
              const SizedBox(height: 12),
              _ValueStepper(
                label: 'Text size',
                value: '${value.fontSize.toStringAsFixed(0)} pt',
                onDecrease:
                    value.fontSize <= ReaderDisplayPreferences.minFontSize
                    ? null
                    : () => ref
                          .read(readerDisplayPreferencesProvider.notifier)
                          .setFontSize(value.fontSize - 1),
                onIncrease:
                    value.fontSize >= ReaderDisplayPreferences.maxFontSize
                    ? null
                    : () => ref
                          .read(readerDisplayPreferencesProvider.notifier)
                          .setFontSize(value.fontSize + 1),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<double>(
                key: ValueKey('reader-line-height-${value.lineHeight}'),
                initialValue: value.lineHeight,
                decoration: const InputDecoration(labelText: 'Line spacing'),
                items: const [
                  DropdownMenuItem(value: 1.2, child: Text('Compact')),
                  DropdownMenuItem(value: 1.5, child: Text('Comfortable')),
                  DropdownMenuItem(value: 1.8, child: Text('Relaxed')),
                ],
                onChanged: (choice) {
                  if (choice != null) {
                    ref
                        .read(readerDisplayPreferencesProvider.notifier)
                        .setLineHeight(choice);
                  }
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<double>(
                key: ValueKey('reader-margin-${value.horizontalMargin}'),
                initialValue: value.horizontalMargin,
                decoration: const InputDecoration(labelText: 'Page margins'),
                items: const [
                  DropdownMenuItem(value: 16, child: Text('Narrow')),
                  DropdownMenuItem(value: 24, child: Text('Balanced')),
                  DropdownMenuItem(value: 32, child: Text('Wide')),
                ],
                onChanged: (choice) {
                  if (choice != null) {
                    ref
                        .read(readerDisplayPreferencesProvider.notifier)
                        .setHorizontalMargin(choice);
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

class _ValueStepper extends StatelessWidget {
  const _ValueStepper({
    required this.label,
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;
  final String value;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(value),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onDecrease,
            icon: const Icon(Icons.remove_circle_outline),
            tooltip: 'Decrease $label',
          ),
          IconButton(
            onPressed: onIncrease,
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Increase $label',
          ),
        ],
      ),
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.mode,
    required this.icon,
    required this.title,
  });

  final ThemeMode mode;
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<ThemeMode>(
      value: mode,
      secondary: Icon(icon),
      title: Text(title),
    );
  }
}
