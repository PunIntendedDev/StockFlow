import 'package:flutter/material.dart';
import '../theme.dart';

class AppDropdownItem<T> {
  final T value;
  final String label;
  final IconData? icon;
  final String? subtitle;

  const AppDropdownItem({
    required this.value,
    required this.label,
    this.icon,
    this.subtitle,
  });
}

/// Styled select field that opens a polished bottom sheet instead of the default dropdown.
class AppDropdown<T> extends FormField<T> {
  AppDropdown({
    super.key,
    required List<AppDropdownItem<T>> items,
    required T? value,
    required ValueChanged<T?> onChanged,
    String? label,
    IconData? prefixIcon,
    String? hint,
    super.validator,
    super.autovalidateMode,
  }) : super(
          initialValue: value,
          builder: (state) {
            final theme = Theme.of(state.context);
            final cs = theme.colorScheme;
            final isDark = theme.brightness == Brightness.dark;
            final selected = items.where((i) => i.value == state.value).firstOrNull;

            Future<void> openPicker() async {
              FocusScope.of(state.context).unfocus();
              final picked = await showModalBottomSheet<T>(
                context: state.context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (ctx) => _DropdownSheet<T>(
                  items: items,
                  selected: state.value,
                  title: label ?? 'Select',
                ),
              );
              if (picked != null) {
                state.didChange(picked);
                onChanged(picked);
              }
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label != null) ...[
                  Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: openPicker,
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCardAlt : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: state.hasError
                              ? cs.error
                              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                          width: state.hasError ? 1.5 : 1,
                        ),
                        boxShadow: isDark ? null : AppTheme.inputShadow,
                      ),
                      child: Row(
                        children: [
                          if (prefixIcon != null) ...[
                            Icon(prefixIcon, size: 20, color: cs.primary),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Text(
                              selected?.label ?? hint ?? 'Choose an option',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: selected != null
                                    ? cs.onSurface
                                    : cs.onSurfaceVariant.withOpacity(0.6),
                                fontWeight: selected != null ? FontWeight.w500 : FontWeight.w400,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: cs.onSurfaceVariant,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4),
                    child: Text(
                      state.errorText!,
                      style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
                    ),
                  ),
              ],
            );
          },
        );
}

class _DropdownSheet<T> extends StatelessWidget {
  final List<AppDropdownItem<T>> items;
  final T? selected;
  final String title;

  const _DropdownSheet({
    required this.items,
    required this.selected,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.floatingShadow,
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: cs.outline.withOpacity(0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
            child: Row(
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 20),
                  style: IconButton.styleFrom(
                    backgroundColor: cs.surfaceContainerHighest,
                    padding: const EdgeInsets.all(8),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 4),
              itemBuilder: (ctx, i) {
                final item = items[i];
                final isSelected = item.value == selected;
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Navigator.pop(context, item.value),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(
                                colors: [
                                  cs.primary.withOpacity(isDark ? 0.22 : 0.12),
                                  cs.primary.withOpacity(isDark ? 0.10 : 0.04),
                                ],
                              )
                            : null,
                        borderRadius: BorderRadius.circular(14),
                        border: isSelected
                            ? Border.all(color: cs.primary.withOpacity(0.35))
                            : null,
                      ),
                      child: Row(
                        children: [
                          if (item.icon != null) ...[
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: cs.primary.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(item.icon, size: 18, color: cs.primary),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.label,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                    color: isSelected ? cs.primary : cs.onSurface,
                                  ),
                                ),
                                if (item.subtitle != null)
                                  Text(
                                    item.subtitle!,
                                    style: theme.textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(Icons.check_circle_rounded, color: cs.primary, size: 22),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: MediaQuery.paddingOf(context).bottom + 8),
        ],
      ),
    );
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (it.moveNext()) return it.current;
    return null;
  }
}
