import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

/// Compact controls that work without assuming a server-side total count.
class TablePageControls extends StatelessWidget {
  final int page;
  final bool hasMore;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const TablePageControls({
    super.key,
    required this.page,
    required this.hasMore,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton.icon(
            onPressed: page == 0 ? null : onPrevious,
            icon: const Icon(Icons.chevron_left),
            label: const Text('Previous'),
          ),
          Text('Page ${page + 1}'),
          TextButton.icon(
            onPressed: hasMore ? onNext : null,
            icon: const Icon(Icons.chevron_right),
            label: const Text('Next'),
          ),
        ],
      ),
    );
  }
}
