import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_text_styles.dart';
import 'section_card.dart';
import '../../core/theme/app_spacing.dart';

/// A responsive table. When its columns do not fit, each row becomes a block
/// of labelled values. Long wide tables scroll their rows below a fixed
/// heading; the card never scrolls sideways and hides actions offscreen.
class DataTableCard extends StatelessWidget {
  final List<String> headers;
  final List<List<Widget>> rows;
  final List<int>? flexes;
  final List<VoidCallback?>? onRowTap;
  final List<String>? rowTapLabels;

  const DataTableCard({
    super.key,
    required this.headers,
    required this.rows,
    this.flexes,
    this.onRowTap,
    this.rowTapLabels,
  }) : assert(flexes == null || flexes.length == headers.length),
       assert(onRowTap == null || onRowTap.length == rows.length),
       assert(rowTapLabels == null || rowTapLabels.length == rows.length);

  Widget _row(int index, Widget child) {
    final callback = onRowTap?[index];
    if (callback == null) return child;

    return Semantics(
      button: true,
      label: rowTapLabels?[index] ?? 'View row details',
      child: Material(
        color: Colors.transparent,
        child: InkWell(onTap: callback, child: child),
      ),
    );
  }

  Widget _primaryCell(int rowIndex) {
    final first = rows[rowIndex].first;
    if (onRowTap?[rowIndex] == null) return first;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: first),
        const SizedBox(width: AppSpacing.xs),
        const Icon(Icons.chevron_right, size: 18, color: AppColors.gray500),
      ],
    );
  }

  /// The narrowest a column may be before the table stops being readable.
  static const double _minimumColumnWidth = 84;

  /// Width given to each unit of flex when columns have different weights.
  static const double _minimumFlexUnitWidth = 52;

  /// The least width at which every column is still readable side by side.
  double get _minimumTableWidth {
    final byColumn = headers.length * _minimumColumnWidth;
    final columnFlexes = flexes;
    if (columnFlexes == null) return headers.length * 110.0;

    final byFlex =
        columnFlexes.fold<int>(0, (sum, flex) => sum + flex) *
        _minimumFlexUnitWidth;
    return math.max(byColumn, byFlex);
  }

  Widget _buildStacked(double width) {
    // One labelled value per line on a phone; two or three across where
    // there is room, so a tablet does not waste its width.
    final columns = width < 520
        ? 1
        : width < 860
        ? 2
        : 3;
    const horizontalPadding = 16.0;
    const gap = 16.0;
    final cellWidth =
        (width - horizontalPadding * 2 - gap * (columns - 1)) / columns;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int rowIndex = 0; rowIndex < rows.length; rowIndex++) ...[
          _row(
            rowIndex,
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (rows[rowIndex].isNotEmpty) _primaryCell(rowIndex),
                  if (rows[rowIndex].length > 1)
                    const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: gap,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (int i = 1; i < rows[rowIndex].length; i++)
                        SizedBox(
                          width: cellWidth,
                          child: _stackedCell(
                            label: i < headers.length ? headers[i] : '',
                            value: rows[rowIndex][i],
                            labelBeside: columns == 1,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (rowIndex != rows.length - 1)
            const Divider(height: 1, color: AppColors.gray200),
        ],
      ],
    );
  }

  Widget _stackedCell({
    required String label,
    required Widget value,
    required bool labelBeside,
  }) {
    final labelText = Text(
      label,
      style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
    );

    // An action column has no heading; its button stands on its own.
    if (label.isEmpty) return value;

    if (labelBeside) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 104, child: labelText),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: value),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        labelText,
        const SizedBox(height: AppSpacing.xs),
        value,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final columnFlexes = flexes ?? List.filled(headers.length, 1);

    return SectionCard(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < _minimumTableWidth) {
            return _buildStacked(constraints.maxWidth);
          }

          final header = Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    for (int i = 0; i < headers.length; i++)
                      Expanded(
                        flex: columnFlexes[i],
                        child: Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: Text(
                            headers[i],
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.gray200),
            ],
          );

          Widget tableRow(int rowIndex) => Column(
            children: [
              _row(
                rowIndex,
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      for (int i = 0; i < rows[rowIndex].length; i++)
                        Expanded(
                          flex: columnFlexes[i],
                          child: Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.sm),
                            child: i == 0
                                ? _primaryCell(rowIndex)
                                : rows[rowIndex][i],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (rowIndex != rows.length - 1)
                const Divider(height: 1, color: AppColors.gray200),
            ],
          );

          // Long tables own their row scrolling, so the headings stay visible
          // while moving through a page of results. Short tables keep their
          // natural height and don't add an unnecessary nested scroll area.
          if (rows.length < 6) {
            return Column(
              children: [
                header,
                for (var i = 0; i < rows.length; i++) tableRow(i),
              ],
            );
          }

          final height = (MediaQuery.sizeOf(context).height * .55)
              .clamp(180.0, 560.0)
              .toDouble();
          return ClipRRect(
            borderRadius: AppRadius.all,
            child: SizedBox(
              height: height,
              child: Column(
                children: [
                  header,
                  Expanded(
                    child: ListView.builder(
                      primary: false,
                      itemCount: rows.length,
                      itemBuilder: (context, index) => tableRow(index),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
