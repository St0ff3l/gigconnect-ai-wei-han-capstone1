import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// A column of a [GcTableCard]: its heading and its share of the row's width.
class GcTableColumn {
  const GcTableColumn(this.label, this.flex);
  final String label;
  final int flex;
}

/// A table on desktop screens: one white card, a heading row, and a row per record with a
/// divider between. Each row is a list of cells, one per column. Used by the admin queue.
class GcTableCard extends StatelessWidget {
  const GcTableCard({
    super.key,
    required this.columns,
    required this.rows,
    this.headerHeight = 50,
    this.rowMinHeight = 76,
    this.trailingSpace = 0,
  }) : skeletonBarFactors = null,
       skeletonBarHeight = 0,
       skeletonRows = 0;

  /// The same card while the rows are being read: grey bars in place of the cells. Each bar
  /// fills the given share of its column.
  const GcTableCard.skeleton({
    super.key,
    required this.columns,
    required List<double> barFactors,
    required this.skeletonBarHeight,
    required this.skeletonRows,
    this.headerHeight = 50,
    this.rowMinHeight = 76,
    this.trailingSpace = 0,
  }) : rows = const [],
       skeletonBarFactors = barFactors;

  final List<GcTableColumn> columns;
  final List<List<Widget>> rows;
  final double headerHeight;
  final double rowMinHeight;

  /// Empty room after the last column, for something that is added later (a chevron).
  final double trailingSpace;

  final List<double>? skeletonBarFactors;
  final double skeletonBarHeight;
  final int skeletonRows;

  @override
  Widget build(BuildContext context) {
    final factors = skeletonBarFactors;
    final body = factors == null
        ? [for (final cells in rows) _row(cells)]
        : [
            for (var i = 0; i < skeletonRows; i++)
              _row([
                for (var c = 0; c < columns.length; c++)
                  FractionallySizedBox(
                    widthFactor: factors[c % factors.length],
                    child: Container(
                      height: skeletonBarHeight,
                      decoration: BoxDecoration(
                        color: GcColors.successSoft,
                        borderRadius: BorderRadius.circular(GcRadius.full),
                      ),
                    ),
                  ),
              ]),
          ];
    final card = Container(
      decoration: BoxDecoration(
        color: GcColors.surface,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: headerHeight,
            child: _line([
              for (final column in columns)
                Text(
                  column.label,
                  style: context.text.label.copyWith(color: GcColors.textMuted),
                ),
            ]),
          ),
          for (final row in body) ...[const _Divider(), row],
        ],
      ),
    );
    return factors == null
        ? card
        : Semantics(label: 'Loading', liveRegion: true, child: card);
  }

  Widget _row(List<Widget> cells) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: rowMinHeight),
    child: _line(cells, vertical: GcSpace.s16),
  );

  Widget _line(List<Widget> cells, {double vertical = 0}) => Padding(
    padding: EdgeInsets.symmetric(horizontal: GcSpace.s24, vertical: vertical),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < columns.length; i++) ...[
          if (i > 0) const SizedBox(width: GcSpace.s16),
          Expanded(
            flex: columns[i].flex,
            child: Align(alignment: Alignment.centerLeft, child: cells[i]),
          ),
        ],
        if (trailingSpace > 0) SizedBox(width: GcSpace.s16 + trailingSpace),
      ],
    ),
  );
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: double.infinity,
    height: 1,
    child: ColoredBox(color: GcPalette.sand200),
  );
}
