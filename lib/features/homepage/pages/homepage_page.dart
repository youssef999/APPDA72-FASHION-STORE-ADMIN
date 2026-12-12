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
import '../../../shared/widgets/layout/admin_scaffold.dart';
import '../../../shared/widgets/layout/page_toolbar.dart';
import '../controllers/homepage_controller.dart';
import '../models/homepage_model.dart';

class HomepagePage extends StatelessWidget {
  const HomepagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      route: AppRoutes.homepage,
      title: 'واجهة المتجر',
      body: GetBuilder<HomepageController>(
        builder: (ctrl) {
          if (ctrl.isLoading) return const AppLoader();
          if (ctrl.error != null) return AppErrorState(message: ctrl.error!);
          final banners = [...ctrl.draft.banners]..sort((a, b) => a.order.compareTo(b.order));
          final sections = [...ctrl.draft.sections]..sort((a, b) => a.order.compareTo(b.order));
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageToolbar(
                  title: 'بانرات وترتيب أقسام الهوم',
                  subtitle: 'تحكم في شكل الصفحة الرئيسية كما يراه العميل',
                  actions: [
                    AppButton(label: 'حفظ', isLoading: ctrl.isSaving, onPressed: ctrl.save),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: ListView(
                    children: [
                      AppCard(
                        title: 'بانرات الهيرو',
                        trailing: AppButton(
                          label: 'إضافة بانر',
                          icon: AppIcons.add,
                          variant: AppButtonVariant.outlined,
                          onPressed: ctrl.addBanner,
                        ),
                        child: banners.isEmpty
                            ? Text(
                                'لا توجد بانرات بعد — أضف صورة عرض رئيسية لمتجرك',
                                style: AppTextStyles.body2.copyWith(color: context.colors.textSecondary),
                              )
                            : ReorderableListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: banners.length,
                                onReorder: ctrl.moveBanner,
                                itemBuilder: (context, index) => _BannerTile(
                                  key: ValueKey(banners[index].id),
                                  banner: banners[index],
                                  ctrl: ctrl,
                                ),
                              ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppCard(
                        title: 'ترتيب أقسام الصفحة',
                        child: ReorderableListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: sections.length,
                          onReorder: ctrl.moveSection,
                          itemBuilder: (context, index) {
                            final section = sections[index];
                            return ListTile(
                              key: ValueKey(section.id),
                              leading: Icon(Icons.drag_indicator_rounded, color: context.colors.textSecondary),
                              title: Text(
                                section.typeLabel,
                                style: AppTextStyles.body1.copyWith(color: context.colors.textPrimary),
                              ),
                              subtitle: Text(
                                section.titleAr,
                                style: AppTextStyles.caption.copyWith(color: context.colors.textSecondary),
                              ),
                              trailing: Switch.adaptive(
                                value: section.enabled,
                                onChanged: (v) => ctrl.updateSection(section.copyWith(enabled: v)),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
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

class _BannerTile extends StatefulWidget {
  final HomeBannerModel banner;
  final HomepageController ctrl;

  const _BannerTile({super.key, required this.banner, required this.ctrl});

  @override
  State<_BannerTile> createState() => _BannerTileState();
}

class _BannerTileState extends State<_BannerTile> {
  late final TextEditingController _title;
  late final TextEditingController _subtitle;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.banner.titleAr);
    _subtitle = TextEditingController(text: widget.banner.subtitleAr);
  }

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final banner = widget.banner;
    final ctrl = widget.ctrl;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.drag_indicator_rounded, color: c.textSecondary),
              const SizedBox(width: AppSpacing.sm),
              AppNetworkImage(url: banner.imageUrl, width: 96, height: 56, radius: AppRadius.sm),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  children: [
                    TextField(
                      controller: _title,
                      decoration: const InputDecoration(labelText: 'العنوان'),
                      onChanged: (v) => ctrl.updateBanner(banner.copyWith(titleAr: v)),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _subtitle,
                      decoration: const InputDecoration(labelText: 'النص الفرعي'),
                      onChanged: (v) => ctrl.updateBanner(banner.copyWith(subtitleAr: v)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              AppButton(
                label: 'رفع صورة',
                icon: AppIcons.upload,
                variant: AppButtonVariant.outlined,
                isLoading: ctrl.isUploading,
                onPressed: () => ctrl.uploadBannerImage(banner.id),
              ),
              const SizedBox(width: AppSpacing.sm),
              Switch.adaptive(
                value: banner.active,
                onChanged: (v) => ctrl.updateBanner(banner.copyWith(active: v)),
              ),
              Text('نشط', style: AppTextStyles.caption.copyWith(color: c.textSecondary)),
              const Spacer(),
              AppIconButton(
                icon: AppIcons.delete,
                tooltip: 'حذف',
                onPressed: () => ctrl.removeBanner(banner.id),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
