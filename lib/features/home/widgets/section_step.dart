import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/utils/responsive.dart';

class SectionStep extends StatelessWidget {
  final String title;

  const SectionStep({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: context.scale(12)),
      padding: EdgeInsets.all(context.scale(AppSpacing.standardPadding)),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(context.scale(10)),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, color: Colors.white, size: context.scale(16)),
          ),
          SizedBox(width: context.scale(16)),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: context.scale(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
