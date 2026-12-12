import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/constants/firestore_collections.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/web_link_actions.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../../orders/models/order_model.dart';
import '../../orders/repositories/orders_repository.dart';
import '../models/user_model.dart';
import '../repositories/users_repository.dart';

class UsersController extends GetxController {
  static const String listId = 'users_list';

  final UsersRepository _repository = UsersRepository();
  final OrdersRepository _ordersRepository = OrdersRepository();
  StreamSubscription<List<UserModel>>? _usersSubscription;
  StreamSubscription<List<OrderModel>>? _ordersSubscription;

  List<UserModel> users = [];
  bool isLoading = true;
  String? error;
  String query = '';
  bool vipOnly = false;
  bool upcomingBirthdaysOnly = false;
  static const int upcomingBirthdayDays = 7;
  int vipOrdersRequired = 2;

  /// Order count and spend per user, keyed by uid and by lowercase email (older orders have no uid).
  final Map<String, int> _orderCounts = {};
  final Map<String, num> _spent = {};

  List<UserModel> get filtered {
    final list = users.where((u) {
      if (!u.matches(query)) return false;
      if (vipOnly && !isVip(u)) return false;
      if (upcomingBirthdaysOnly) {
        final days = u.daysUntilBirthday();
        if (days == null || days > upcomingBirthdayDays) return false;
      }
      return true;
    }).toList();
    if (upcomingBirthdaysOnly) {
      list.sort((a, b) => (a.daysUntilBirthday() ?? 999).compareTo(b.daysUntilBirthday() ?? 999));
    }
    return list;
  }

  int get upcomingBirthdayCount => users.where((u) {
        final days = u.daysUntilBirthday();
        return days != null && days <= upcomingBirthdayDays;
      }).length;

  int get withDeviceToken => users.where((u) => u.hasDeviceToken).length;
  int get vipCount => users.where(isVip).length;

  int ordersOf(UserModel user) {
    final fromOrders = (_orderCounts[user.uid] ?? 0) + (_orderCounts[_emailKey(user)] ?? 0);
    return fromOrders > 0 ? fromOrders : user.orderCount;
  }

  num spentBy(UserModel user) => (_spent[user.uid] ?? 0) + (_spent[_emailKey(user)] ?? 0);

  bool isVip(UserModel user) => user.isVip || ordersOf(user) >= vipOrdersRequired;

  @override
  void onInit() {
    super.onInit();
    _loadVipThreshold();
    _usersSubscription = _repository.watchUsers().listen(
      (data) {
        users = data;
        isLoading = false;
        error = null;
        update();
      },
      onError: (Object e) {
        isLoading = false;
        error = '$e';
        update();
      },
    );
    _ordersSubscription = _ordersRepository.watchOrders().listen(_countOrders, onError: (_) {});
  }

  void search(String value) {
    query = value.trim();
    update([listId]);
  }

  void setVipOnly(bool value) {
    vipOnly = value;
    update();
  }

  void setUpcomingBirthdaysOnly(bool value) {
    upcomingBirthdaysOnly = value;
    update();
  }

  Future<void> _loadVipThreshold() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection(FirestoreCollections.config)
          .doc(FirestoreCollections.configCommerce)
          .get();
      final raw = snap.data()?['vipOrdersRequired'];
      vipOrdersRequired = raw is num ? raw.toInt() : int.tryParse('${raw ?? 2}') ?? 2;
      update([listId]);
    } catch (_) {}
  }

  /// Opens the composer with this user preselected as the only recipient.
  void notify(UserModel user) => Get.offAllNamed(
        AppRoutes.notifications,
        parameters: {'uid': user.uid, 'email': user.email, 'name': user.displayName},
      );

  /// Opens the coupon form with this user as the only recipient.
  void giftCoupon(UserModel user) => Get.offAllNamed(
        AppRoutes.coupons,
        parameters: {'uid': user.uid, 'email': user.email, 'name': user.displayName},
      );

  void openWhatsApp(UserModel user) {
    final phone = user.phone.trim();
    if (phone.isEmpty) {
      AppSnackbar.show('لا يوجد رقم واتساب محفوظ لهذا العميل', type: AppSnackbarType.info);
      return;
    }
    WebLinkActions.openExternal('https://wa.me/${phone.replaceAll(RegExp(r'[^0-9+]'), '')}');
  }

  Future<void> saveCrm(UserModel user, {required String notes, required String tagsCsv, required String phone}) async {
    final tags = tagsCsv.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    try {
      await _repository.saveCrmFields(uid: user.uid, adminNotes: notes, tags: tags, phone: phone);
      AppSnackbar.show('تم حفظ ملف العميل', type: AppSnackbarType.success);
    } catch (e) {
      AppSnackbar.show('تعذر الحفظ: $e', type: AppSnackbarType.error);
    }
  }

  void _countOrders(List<OrderModel> orders) {
    _orderCounts.clear();
    _spent.clear();
    for (final order in orders) {
      final key = order.userUid.isNotEmpty ? order.userUid : order.userEmail.trim().toLowerCase();
      if (key.isEmpty) continue;
      _orderCounts[key] = (_orderCounts[key] ?? 0) + 1;
      if (order.status != OrderStatus.refused) _spent[key] = (_spent[key] ?? 0) + order.finalTotal;
    }
    update([listId]);
  }

  String _emailKey(UserModel user) => user.email.trim().toLowerCase();

  @override
  void onClose() {
    _usersSubscription?.cancel();
    _ordersSubscription?.cancel();
    super.onClose();
  }
}
