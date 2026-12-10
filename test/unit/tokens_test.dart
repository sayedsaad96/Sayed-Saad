import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/tokens.dart';

void main() {
  test('All design token foreground/background pairs meet WCAG AA contrast (>= 4.5:1)', () {
    const colors = PortfolioColors.standard();
    final pairs = <(String, Color, Color)>[
      ('limestone on forest', colors.forestInk, colors.forest),
      ('forestMuted on forest', colors.forestMuted, colors.forest),
      ('nileLight on forest', colors.nileLight, colors.forest),
      ('sand on forest', colors.sand, colors.forest),
      ('errorOnForest on forest', colors.errorOnForest, colors.forest),
      ('successOnForest on forest', colors.successOnForest, colors.forest),
      ('limestone on forestDeep', colors.forestInk, colors.forestDeep),
      ('forestMuted on forestDeep', colors.forestMuted, colors.forestDeep),
      ('nileLight on forestDeep', colors.nileLight, colors.forestDeep),
      ('limestone on forestElevated', colors.forestInk, colors.forestElevated),
      (
        'forestMuted on forestElevated',
        colors.forestMuted,
        colors.forestElevated,
      ),
      ('nileLight on forestElevated', colors.nileLight, colors.forestElevated),
      ('sand on forestElevated', colors.sand, colors.forestElevated),
      ('ink on limestone', colors.ink, colors.limestone),
      ('inkMuted on limestone', colors.inkMuted, colors.limestone),
      ('nile on limestone', colors.nile, colors.limestone),
      ('error on limestone', colors.error, colors.limestone),
      ('success on limestone', colors.success, colors.limestone),
      ('ink on limestoneCard', colors.ink, colors.limestoneCard),
      ('inkMuted on limestoneCard', colors.inkMuted, colors.limestoneCard),
      ('nile on limestoneCard', colors.nile, colors.limestoneCard),
      ('error on limestoneCard', colors.error, colors.limestoneCard),
      ('success on limestoneCard', colors.success, colors.limestoneCard),
      ('ink on limestoneDeep', colors.ink, colors.limestoneDeep),
      ('inkMuted on limestoneDeep', colors.inkMuted, colors.limestoneDeep),
      ('nile on limestoneDeep', colors.nile, colors.limestoneDeep),
      ('error on limestoneDeep', colors.error, colors.limestoneDeep),
      ('success on limestoneDeep', colors.success, colors.limestoneDeep),
      ('ink on sand', colors.ink, colors.sand),
      ('limestone on nile', colors.limestone, colors.nile),
    ];

    for (final (label, fg, bg) in pairs) {
      final ratio = ContrastMath.contrastRatio(fg, bg);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: '$label contrast ratio was ${ratio.toStringAsFixed(2)}:1',
      );
    }
  });

  test('Night canvas text, accent and state colours meet WCAG AA contrast (>= 4.5:1)', () {
    const colors = PortfolioColors.standard();
    final grounds = <(String, Color)>[
      ('night', colors.night),
      ('nightDeep', colors.nightDeep),
      ('nightRaised', colors.nightRaised),
      ('surface', colors.surface),
      ('surfaceHover', colors.surfaceHover),
      ('stageEmerald', Palette.stageEmerald),
      ('stageSlate', Palette.stageSlate),
      ('stageSage', Palette.stageSage),
      ('stageIndigo', Palette.stageIndigo),
    ];
    final inks = <(String, Color)>[
      ('textPrimary', colors.textPrimary),
      ('textSecondary', colors.textSecondary),
      ('textMuted', colors.textMuted),
      ('nileLight', colors.nileLight),
      ('sand', colors.sand),
      ('errorOnForest', colors.errorOnForest),
      ('successOnForest', colors.successOnForest),
    ];
    final pairs = <(String, Color, Color)>[
      for (final (_, ground) in grounds)
        for (final (inkLabel, ink) in inks)
          ('$inkLabel on $ground', ink, ground),
      // Filled primary call to action and accent surfaces.
      ('night on sand', colors.night, colors.sand),
      ('night on nileLight', colors.night, colors.nileLight),
    ];

    for (final (label, fg, bg) in pairs) {
      final ratio = ContrastMath.contrastRatio(fg, bg);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: '$label contrast ratio was ${ratio.toStringAsFixed(2)}:1',
      );
    }
  });
}
