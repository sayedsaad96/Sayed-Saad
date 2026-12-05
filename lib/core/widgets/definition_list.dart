import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';

/// One label-over-value fact.
typedef DefinitionEntry = ({String label, String value});

/// Facts as a ruled list: a small label, the value beneath it, a hairline
/// after it. The site's single pattern for details, without icons or boxes.
class DefinitionList extends StatelessWidget {
  const DefinitionList({super.key, required this.entries});

  final List<DefinitionEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final entry in entries)
          DefinitionRow(label: entry.label, value: entry.value),
      ],
    );
  }
}

class DefinitionRow extends StatelessWidget {
  const DefinitionRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: type.overline().copyWith(color: colors.textMuted)),
          const SizedBox(height: Spacing.xxs),
          Text(
            value,
            style: type.body16.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: Spacing.sm - 2),
          Container(height: 1, color: colors.line),
        ],
      ),
    );
  }
}
