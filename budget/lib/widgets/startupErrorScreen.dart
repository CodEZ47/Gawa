import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shown instead of the app when startup fails, so a failed initialization never
/// leaves the user on the loading screen forever.
///
/// Deliberately depends on nothing that startup sets up (settings, database,
/// translations, theme): any of those may be what failed. The text is plain English.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({
    super.key,
    required this.error,
    required this.stackTrace,
  });

  final Object error;
  final StackTrace stackTrace;

  String get _details =>
      'Gawa startup error (${kReleaseMode ? 'release' : 'debug'} build)\n'
      '$error\n\n$stackTrace';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gawa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFFB3522E)),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFFB3522E),
        brightness: Brightness.dark,
      ),
      home: _StartupErrorScreen(details: _details),
    );
  }
}

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({required this.details});

  final String details;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline, size: 48, color: colors.error),
              const SizedBox(height: 16),
              Text("Gawa couldn't start", style: text.headlineSmall),
              const SizedBox(height: 12),
              Text(
                'Something went wrong while the app was starting. Closing and '
                'reopening Gawa may help. If it keeps happening, copy the '
                'details below and send them to us.',
                style: text.bodyLarge,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      details,
                      style: text.bodySmall?.copyWith(fontFamily: 'monospace'),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy details'),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: details));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Copied')),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => SystemNavigator.pop(),
                      child: const Text('Close app'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
