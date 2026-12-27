import 'package:flutter/services.dart';

/// `flutter test` draws with a placeholder font whose glyphs are much wider
/// than real text. Call this in `setUpAll` to measure real typography.
Future<void> loadSutraFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final loader = FontLoader(family);
    for (final a in assets) {
      loader.addFont(rootBundle.load(a));
    }
    await loader.load();
  }

  await load('packages/lucide_icons_flutter/Lucide', [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ]);
  await load('packages/sutra_ui/IBMPlexSans', ['assets/fonts/IBMPlexSans.ttf']);
  await load('packages/sutra_ui/IBMPlexMono', [
    'assets/fonts/IBMPlexMono-Regular.ttf',
    'assets/fonts/IBMPlexMono-Medium.ttf',
    'assets/fonts/IBMPlexMono-SemiBold.ttf',
  ]);
  await load('packages/sutra_ui/Eczar', ['assets/fonts/Eczar.ttf']);
  await load('packages/sutra_ui/DMSans', ['assets/fonts/DMSans.ttf']);
  await load('packages/sutra_ui/Mukta', [
    'assets/fonts/Mukta-Regular.ttf',
    'assets/fonts/Mukta-SemiBold.ttf',
  ]);
  await load('packages/sutra_ui/RozhaOne', [
    'assets/fonts/RozhaOne-Regular.ttf',
  ]);
  await load('packages/sutra_ui/SpaceGrotesk', [
    'assets/fonts/SpaceGrotesk.ttf',
  ]);
}
