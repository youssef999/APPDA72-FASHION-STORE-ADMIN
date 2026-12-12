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
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../../../shared/widgets/layout/admin_scaffold.dart';
import '../../../shared/widgets/layout/page_toolbar.dart';
import '../../branding/controllers/branding_controller.dart';
import '../../branding/bindings/branding_binding.dart';
import '../../homepage/controllers/homepage_controller.dart';
import '../../homepage/bindings/homepage_binding.dart';
import '../../homepage/models/homepage_model.dart';

class StorefrontPreviewBinding extends Bindings {
  @override
  void dependencies() {
    BrandingBinding().dependencies();
    HomepageBinding().dependencies();
  }
}

class StorefrontPreviewPage extends StatelessWidget {
  const StorefrontPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      route: AppRoutes.storefrontPreview,
      title: 'معاينة المتجر',
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageToolbar(
              title: 'معاينة واجهة الموبايل',
              subtitle: 'هوية + بانرات الهوم كما يراها العميل تقريباً',
              actions: [
                AppButton(
                  label: 'تعديل الواجهة',
                  variant: AppButtonVariant.outlined,
                  onPressed: () => Get.offAllNamed(AppRoutes.homepage),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: Center(
                child: GetBuilder<BrandingController>(
                  builder: (branding) {
                    return GetBuilder<HomepageController>(
                      builder: (home) {
                        if (home.isLoading || branding.isLoading) return const AppLoader();
                        return _PhoneFrame(
                          brandName: branding.draft.brandName,
                          logoUrl: branding.draft.logoUrl,
                          primary: branding.draft.primaryColor,
                          accent: branding.draft.accentColor,
                          banners: home.draft.activeBanners,
                          sections: [...home.draft.sections]
                            ..sort((a, b) => a.order.compareTo(b.order)),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  final String brandName;
  final String logoUrl;
  final Color primary;
  final Color accent;
  final List<HomeBannerModel> banners;
  final List<HomeSectionModel> sections;

  const _PhoneFrame({
    required this.brandName,
    required this.logoUrl,
    required this.primary,
    required this.accent,
    required this.banners,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 320,
      height: 640,
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: c.border, width: 3),
        boxShadow: [
          BoxShadow(color: c.shadow.withValues(alpha: 0.18), blurRadius: 24, offset: const Offset(0, 12)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            height: 56,
            color: primary,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                if (logoUrl.isNotEmpty)
                  AppNetworkImage(url: logoUrl, width: 28, height: 28, radius: AppRadius.full)
                else
                  Icon(AppIcons.branding, color: c.onPrimary, size: AppIconSize.md),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    brandName,
                    style: AppTextStyles.h6.copyWith(color: c.onPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (banners.isEmpty)
                  Container(
                    height: 140,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Text(
                      'أضف بانر من واجهة المتجر',
                      style: AppTextStyles.caption.copyWith(color: c.textSecondary),
                    ),
                  )
                else
                  SizedBox(
                    height: 140,
                    child: PageView(
                      children: [
                        for (final b in banners)
                          Stack(
                            fit: StackFit.expand,
                            children: [
                              AppNetworkImage(url: b.imageUrl, width: 280, height: 140, radius: AppRadius.md),
                              Positioned(
                                left: 12,
                                right: 12,
                                bottom: 12,
                                child: Text(
                                  b.titleAr,
                                  style: AppTextStyles.h6.copyWith(color: Colors.white, shadows: const [
                                    Shadow(blurRadius: 8, color: Colors.black54),
                                  ]),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                for (final section in sections.where((s) => s.enabled && s.type != HomeSectionModel.hero)) ...[
                  Text(section.titleAr.isEmpty ? section.typeLabel : section.titleAr,
                      style: AppTextStyles.h6.copyWith(color: c.textPrimary)),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    height: 64,
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: c.border),
                    ),
                    alignment: Alignment.center,
                    child: Text(section.typeLabel, style: AppTextStyles.caption.copyWith(color: c.textSecondary)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
