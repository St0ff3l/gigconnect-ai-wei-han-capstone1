import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// Checkbox from branding/guidelines.md §7: 24 × 24, radius 8, with a 44 × 44 tap area (§9).
class GcCheckbox extends StatelessWidget {
  const GcCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.errorText,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  /// The label; tapping it toggles the box too.
  final Widget label;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MergeSemantics(
          child: InkWell(
            onTap: () => onChanged(!value),
            borderRadius: BorderRadius.circular(GcRadius.r12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 44,
                    child: Center(
                      child: Semantics(
                        checked: value,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: GcSpace.s24,
                          height: GcSpace.s24,
                          decoration: BoxDecoration(
                            color: value
                                ? GcColors.actionPressed
                                : GcColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: value
                                ? null
                                : Border.all(
                                    color: GcColors.placeholder,
                                    width: 2,
                                  ),
                          ),
                          child: value
                              ? const Icon(
                                  Icons.check,
                                  size: 18,
                                  color: GcColors.surface,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: context.text.bodySm,
                      child: label,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 44),
            child: Text(
              errorText!,
              style: context.text.label.copyWith(color: GcColors.danger),
            ),
          ),
      ],
    );
  }
}
