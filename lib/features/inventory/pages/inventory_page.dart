import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/cards/app_card.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../../../shared/widgets/inputs/app_search_field.dart';
import '../../../shared/widgets/layout/admin_scaffold.dart';
import '../../../shared/widgets/layout/page_toolbar.dart';
import '../controllers/inventory_controller.dart';
import '../models/stock_alert_row.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      route: AppRoutes.inventory,
      title: 'المخزون',
      body: GetBuilder<InventoryController>(
        builder: (ctrl) {
          if (ctrl.isLoading) return const AppLoader();
          if (ctrl.error != null) return AppErrorState(message: ctrl.error!);
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageToolbar(
                  title: 'مكتب تنبيهات المخزون',
                  subtitle: 'مقاسات ناقصة أو نفدت — عدّل الكمية بضغطة',
                  actions: [
                    AppSearchField(hint: 'منتج أو رقم', onChanged: ctrl.search, width: 220),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    _Chip(
                      label: 'الكل (${ctrl.rows.length})',
                      selected: ctrl.filter == InventoryFilter.all,
                      onTap: () => ctrl.setFilter(InventoryFilter.all),
                    ),
                    _Chip(
                      label: 'منخفض (${ctrl.lowCount})',
                      selected: ctrl.filter == InventoryFilter.low,
                      onTap: () => ctrl.setFilter(InventoryFilter.low),
                    ),
                    _Chip(
                      label: 'نفد (${ctrl.outCount})',
                      selected: ctrl.filter == InventoryFilter.out,
                      onTap: () => ctrl.setFilter(InventoryFilter.out),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: AppCard(
                    expand: true,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: GetBuilder<InventoryController>(
                      id: InventoryController.listId,
                      builder: (c) {
                        final rows = c.rows;
                        if (rows.isEmpty) {
                          return const AppEmptyState(
                            icon: AppIcons.inventory,
                            title: 'المخزون بخير',
                            message: 'لا توجد تنبيهات مطابقة للفلتر',
                          );
                        }
                        return ListView.separated(
                          itemCount: rows.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, i) => _RowTile(row: rows[i], ctrl: c),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: selected ? c.primary.withValues(alpha: 0.12) : c.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Text(
            label,
            style: AppTextStyles.body2.copyWith(color: selected ? c.primary : c.textSecondary),
          ),
        ),
      ),
    );
  }
}

class _RowTile extends StatelessWidget {
  final StockAlertRow row;
  final InventoryController ctrl;

  const _RowTile({required this.row, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final badgeColor = row.isOut ? c.error : c.warning;
    return ListTile(
      leading: AppNetworkImage(url: row.image, width: 48, height: 48, radius: AppRadius.sm),
      title: Text(row.nameAr, style: AppTextStyles.body1.copyWith(color: c.textPrimary)),
      subtitle: Text(
        'مقاس ${row.size} · قائمة انتظار ${row.waitlistCount}',
        style: AppTextStyles.caption.copyWith(color: c.textSecondary),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              row.isOut ? 'نفد' : '${row.qty}',
              style: AppTextStyles.caption.copyWith(color: badgeColor),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AppButton(
            label: '+1',
            variant: AppButtonVariant.outlined,
            isLoading: ctrl.updating.contains(row.productDocId),
            onPressed: () => ctrl.adjustStock(row, row.qty + 1),
          ),
          const SizedBox(width: AppSpacing.xs),
          AppButton(
            label: '+5',
            variant: AppButtonVariant.outlined,
            onPressed: () => ctrl.adjustStock(row, row.qty + 5),
          ),
        ],
      ),
    );
  }
}
