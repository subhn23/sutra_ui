import 'package:flutter/services.dart';

/// `flutter test` draws with a placeholder font whose glyphs are much wider
/// than real text, which causes false overflow errors. Load the real fonts.
Future<void> loadSutraFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final loader = FontLoader(family);
    for (final a in assets) {
      loader.addFont(rootBundle.load('packages/sutra_ui/assets/fonts/$a'));
    }
    await loader.load();
  }

  await load('packages/sutra_ui/IBMPlexSans', ['IBMPlexSans.ttf']);
  await load('packages/sutra_ui/IBMPlexMono', [
    'IBMPlexMono-Regular.ttf',
    'IBMPlexMono-Medium.ttf',
    'IBMPlexMono-SemiBold.ttf',
  ]);
}
