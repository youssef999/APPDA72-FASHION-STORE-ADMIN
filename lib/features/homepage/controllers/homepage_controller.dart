import 'package:get/get.dart';
import '../../../core/services/image_upload_service.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../models/homepage_model.dart';
import '../repositories/homepage_repository.dart';

class HomepageController extends GetxController {
  final HomepageRepository _repo = HomepageRepository();

  HomepageModel draft = HomepageModel.defaults();
  bool isLoading = true;
  bool isSaving = false;
  bool isUploading = false;
  String? error;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading = true;
    error = null;
    update();
    try {
      draft = await _repo.fetch();
    } catch (e) {
      error = '$e';
    } finally {
      isLoading = false;
      update();
    }
  }

  void patch(HomepageModel next) {
    draft = next;
    update();
  }

  void addBanner() {
    final id = 'bn_${DateTime.now().millisecondsSinceEpoch}';
    final nextOrder = draft.banners.isEmpty ? 0 : draft.banners.map((b) => b.order).reduce((a, b) => a > b ? a : b) + 1;
    patch(HomepageModel(
      banners: [...draft.banners, HomeBannerModel(id: id, order: nextOrder, titleAr: 'بانر جديد')],
      sections: draft.sections,
    ));
  }

  void updateBanner(HomeBannerModel banner) {
    patch(HomepageModel(
      banners: draft.banners.map((b) => b.id == banner.id ? banner : b).toList(),
      sections: draft.sections,
    ));
  }

  void removeBanner(String id) {
    patch(HomepageModel(
      banners: draft.banners.where((b) => b.id != id).toList(),
      sections: draft.sections,
    ));
  }

  void moveBanner(int oldIndex, int newIndex) {
    final list = [...draft.banners]..sort((a, b) => a.order.compareTo(b.order));
    if (newIndex > oldIndex) newIndex -= 1;
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    patch(HomepageModel(
      banners: [for (var i = 0; i < list.length; i++) list[i].copyWith(order: i)],
      sections: draft.sections,
    ));
  }

  void updateSection(HomeSectionModel section) {
    patch(HomepageModel(
      banners: draft.banners,
      sections: draft.sections.map((s) => s.id == section.id ? section : s).toList(),
    ));
  }

  void moveSection(int oldIndex, int newIndex) {
    final list = [...draft.sections]..sort((a, b) => a.order.compareTo(b.order));
    if (newIndex > oldIndex) newIndex -= 1;
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    patch(HomepageModel(
      banners: draft.banners,
      sections: [for (var i = 0; i < list.length; i++) list[i].copyWith(order: i)],
    ));
  }

  Future<void> uploadBannerImage(String bannerId) async {
    if (isUploading) return;
    try {
      final picked = await ImageUploadService.pick();
      if (picked.isEmpty) return;
      isUploading = true;
      update();
      final uploaded = await ImageUploadService.uploadCategoryImage(picked.first.bytes);
      final current = draft.banners.firstWhereOrNull((b) => b.id == bannerId);
      if (current == null) return;
      updateBanner(current.copyWith(imageUrl: uploaded.url));
      AppSnackbar.show('تم رفع صورة البانر', type: AppSnackbarType.success);
    } catch (e) {
      AppSnackbar.show('تعذر رفع الصورة: $e', type: AppSnackbarType.error);
    } finally {
      isUploading = false;
      update();
    }
  }

  Future<void> save() async {
    if (isSaving) return;
    isSaving = true;
    update();
    try {
      await _repo.save(draft);
      AppSnackbar.show('تم حفظ واجهة المتجر', type: AppSnackbarType.success);
    } catch (e) {
      AppSnackbar.show('فشل الحفظ: $e', type: AppSnackbarType.error);
    } finally {
      isSaving = false;
      update();
    }
  }
}
