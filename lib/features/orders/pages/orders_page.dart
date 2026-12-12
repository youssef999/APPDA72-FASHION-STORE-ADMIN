import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/cards/app_card.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../../../shared/widgets/inputs/app_search_field.dart';
import '../../../shared/widgets/layout/admin_scaffold.dart';
import '../../../shared/widgets/layout/page_toolbar.dart';
import '../controllers/orders_controller.dart';
import '../models/order_model.dart';
import '../services/shipping_export_service.dart';
import '../widgets/orders_list.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      route: AppRoutes.orders,
      title: 'الطلبات',
      body: GetBuilder<OrdersController>(
        builder: (controller) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageToolbar(
                title: 'إدارة الطلبات',
                subtitle: 'صدّر ملف شحن عام لأي شركة · غيّر الحالة وسيصل إشعار للعميل',
                actions: [
                  AppSearchField(hint: 'رقم الطلب، الاسم أو الهاتف', onChanged: controller.search),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _ShippingExportBar(controller: controller),
              const SizedBox(height: AppSpacing.md),
              _OpsFilters(controller: controller),
              const SizedBox(height: AppSpacing.md),
              _StatusFilters(controller: controller),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: AppCard(
                  expand: true,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: _body(controller),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(OrdersController controller) {
    if (controller.isLoading) return const AppLoader();
    if (controller.error != null) return AppErrorState(message: controller.error!);
    return GetBuilder<OrdersController>(
      id: OrdersController.listId,
      builder: (controller) {
        final orders = controller.filtered;
        if (orders.isEmpty) {
          return const AppEmptyState(icon: AppIcons.orders, title: 'لا توجد طلبات', message: 'لا توجد طلبات مطابقة للفلتر الحالي');
        }
        return OrdersList(orders: orders);
      },
    );
  }
}

class _ShippingExportBar extends StatelessWidget {
  final OrdersController controller;

  const _ShippingExportBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final selected = controller.selectedDocIds.length;
    final label = selected > 0 ? 'المحدد ($selected)' : 'الفلتر الحالي';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.border),
      ),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('تصدير للشحن · $label', style: AppTextStyles.body2.copyWith(color: c.textPrimary)),
          AppButton(
            label: 'تحديد الكل',
            variant: AppButtonVariant.outlined,
            onPressed: controller.selectAllFiltered,
          ),
          if (controller.hasSelection)
            AppButton(
              label: 'إلغاء التحديد',
              variant: AppButtonVariant.outlined,
              onPressed: controller.clearSelection,
            ),
          AppButton(
            label: 'CSV',
            icon: AppIcons.download,
            isLoading: controller.isExporting,
            onPressed: () => controller.exportShipping(ShippingExportFormat.csv),
          ),
          AppButton(
            label: 'Excel',
            icon: AppIcons.download,
            isLoading: controller.isExporting,
            onPressed: () => controller.exportShipping(ShippingExportFormat.xlsx),
          ),
        ],
      ),
    );
  }
}

class _OpsFilters extends StatelessWidget {
  final OrdersController controller;

  const _OpsFilters({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilterChip(
          label: Text('COD فقط', style: AppTextStyles.caption.copyWith(color: c.textPrimary)),
          selected: controller.codOnly,
          onSelected: controller.setCodOnly,
        ),
        FilterChip(
          label: Text(
            'تأكيد COD (${controller.codPendingCount})',
            style: AppTextStyles.caption.copyWith(color: c.textPrimary),
          ),
          selected: controller.codPendingOnly,
          onSelected: controller.setCodPendingOnly,
        ),
        SizedBox(
          width: 160,
          child: AppSearchField(hint: 'المدينة / الحي', onChanged: controller.setCityQuery, width: 160),
        ),
        AppButton(
          label: controller.dateFrom == null ? 'من تاريخ' : Formatters.date(controller.dateFrom!),
          variant: AppButtonVariant.outlined,
          icon: AppIcons.calendar,
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: controller.dateFrom ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime.now().add(const Duration(days: 1)),
            );
            if (picked != null) controller.setDateRange(picked, controller.dateTo);
          },
        ),
        AppButton(
          label: controller.dateTo == null ? 'إلى تاريخ' : Formatters.date(controller.dateTo!),
          variant: AppButtonVariant.outlined,
          icon: AppIcons.calendar,
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: controller.dateTo ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime.now().add(const Duration(days: 1)),
            );
            if (picked != null) controller.setDateRange(controller.dateFrom, picked);
          },
        ),
        if (controller.dateFrom != null || controller.dateTo != null)
          AppButton(
            label: 'مسح التاريخ',
            variant: AppButtonVariant.ghost,
            onPressed: () => controller.setDateRange(null, null),
          ),
      ],
    );
  }
}

class _StatusFilters extends StatelessWidget {
  final OrdersController controller;

  const _StatusFilters({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final statuses = <String?>[null, ...OrderStatus.all];
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: statuses.map((status) {
        final selected = controller.statusFilter == status;
        final label = status == null ? 'الكل' : OrderStatus.label(status);
        return ChoiceChip(
          selected: selected,
          showCheckmark: false,
          selectedColor: c.primary,
          label: Text(
            '$label (${controller.countFor(status)})',
            style: AppTextStyles.caption.copyWith(color: selected ? c.onPrimary : c.textPrimary),
          ),
          onSelected: (_) => controller.setStatusFilter(status),
        );
      }).toList(),
    );
  }
}
