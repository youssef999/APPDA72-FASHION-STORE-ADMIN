import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/constants/firestore_collections.dart';
import '../../../core/utils/web_download.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../models/order_model.dart';
import '../repositories/orders_repository.dart';
import '../services/invoice_print_service.dart';
import '../services/shipping_export_service.dart';

class OrdersController extends GetxController {
  static const String listId = 'orders_list';

  final OrdersRepository _repository = OrdersRepository();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  StreamSubscription<List<OrderModel>>? _subscription;

  List<OrderModel> orders = [];
  bool isLoading = true;
  bool isExporting = false;
  String? error;
  String? statusFilter;
  String query = '';
  bool codOnly = false;
  bool codPendingOnly = false;
  DateTime? dateFrom;
  DateTime? dateTo;
  String cityQuery = '';
  final Set<String> updating = {};
  final Set<String> selectedDocIds = {};

  List<OrderModel> get filtered => orders.where((o) {
        if (statusFilter != null && o.status != statusFilter) return false;
        if (!o.matches(query)) return false;
        if (codOnly && !o.isCod) return false;
        if (codPendingOnly && !o.needsCodConfirm) return false;
        if (cityQuery.isNotEmpty && !o.area.toLowerCase().contains(cityQuery.toLowerCase())) {
          return false;
        }
        if (dateFrom != null && o.createdAt != null && o.createdAt!.isBefore(dateFrom!)) return false;
        if (dateTo != null && o.createdAt != null) {
          final end = DateTime(dateTo!.year, dateTo!.month, dateTo!.day, 23, 59, 59);
          if (o.createdAt!.isAfter(end)) return false;
        }
        return true;
      }).toList();

  int get codPendingCount => orders.where((o) => o.needsCodConfirm).length;

  List<OrderModel> get selectedOrders =>
      orders.where((o) => selectedDocIds.contains(o.docId)).toList();

  bool get hasSelection => selectedDocIds.isNotEmpty;

  int countFor(String? status) => status == null ? orders.length : orders.where((o) => o.status == status).length;

  num get deliveredRevenue => orders
      .where((o) => o.status == OrderStatus.delivered)
      .fold<num>(0, (sum, o) => sum + o.finalTotal);

  @override
  void onInit() {
    super.onInit();
    _subscription = _repository.watchOrders().listen(
      (data) {
        orders = data;
        isLoading = false;
        error = null;
        selectedDocIds.removeWhere((id) => !orders.any((o) => o.docId == id));
        update();
      },
      onError: (Object e) {
        isLoading = false;
        error = '$e';
        update();
      },
    );
  }

  void setStatusFilter(String? status) {
    statusFilter = status;
    update();
  }

  void search(String value) {
    query = value.trim();
    update([listId]);
  }

  void setCodOnly(bool value) {
    codOnly = value;
    if (value) codPendingOnly = false;
    update();
  }

  void setCodPendingOnly(bool value) {
    codPendingOnly = value;
    if (value) {
      codOnly = false;
      statusFilter = OrderStatus.waiting;
    }
    update();
  }

  void setCityQuery(String value) {
    cityQuery = value.trim();
    update([listId]);
  }

  void setDateRange(DateTime? from, DateTime? to) {
    dateFrom = from;
    dateTo = to;
    update();
  }

  Future<void> confirmCod(OrderModel order) async {
    if (!order.isCod || updating.contains(order.docId)) return;
    updating.add(order.docId);
    update();
    try {
      await _repository.confirmCod(order);
      AppSnackbar.show('تم تأكيد طلب الدفع عند الاستلام', type: AppSnackbarType.success);
    } catch (e) {
      AppSnackbar.show('تعذر تأكيد COD: $e', type: AppSnackbarType.error);
    } finally {
      updating.remove(order.docId);
      update();
    }
  }

  Future<void> markReturn(OrderModel order, String reason) async {
    if (updating.contains(order.docId)) return;
    updating.add(order.docId);
    update();
    try {
      await _repository.markReturn(order, reason);
      AppSnackbar.show('تم تسجيل المرتجع ورفض الطلب مع إرجاع المخزون', type: AppSnackbarType.success);
    } catch (e) {
      AppSnackbar.show('تعذر تسجيل المرتجع: $e', type: AppSnackbarType.error);
    } finally {
      updating.remove(order.docId);
      update();
    }
  }

  void printInvoice(OrderModel order) {
    InvoicePrintService.printInvoice(order);
  }

  void toggleSelect(String docId) {
    if (selectedDocIds.contains(docId)) {
      selectedDocIds.remove(docId);
    } else {
      selectedDocIds.add(docId);
    }
    update();
  }

  void selectAllFiltered() {
    for (final o in filtered) {
      selectedDocIds.add(o.docId);
    }
    update();
  }

  void clearSelection() {
    selectedDocIds.clear();
    update();
  }

  OrderModel? byDocId(String docId) => orders.firstWhereOrNull((o) => o.docId == docId);

  Future<void> changeStatus(OrderModel order, String status) async {
    if (order.status == status || updating.contains(order.docId)) return;
    if (status == OrderStatus.refused) {
      final confirmed = await AppConfirmDialog.show(
        title: 'رفض الطلب',
        message: 'سيتم رفض الطلب #${order.orderId} وإرجاع الكميات للمخزون'
            '${order.couponCode.isEmpty ? '' : ' وإرجاع الكوبون ${order.couponCode} للعميل'} وإشعاره.',
        confirmLabel: 'رفض الطلب',
        isDanger: true,
      );
      if (!confirmed) return;
    }
    updating.add(order.docId);
    update();
    try {
      await _repository.updateStatus(order, status);
      AppSnackbar.show('تم تحديث الطلب إلى "${OrderStatus.label(status)}" وإشعار العميل');
    } catch (e) {
      AppSnackbar.show('تعذر تحديث الطلب: $e', type: AppSnackbarType.error);
    } finally {
      updating.remove(order.docId);
      update();
    }
  }

  Future<ShippingExportDefaults> _loadExportDefaults() async {
    try {
      final snap = await _db
          .collection(FirestoreCollections.delivery)
          .doc(FirestoreCollections.deliveryMainDoc)
          .get();
      final data = snap.data() ?? const <String, dynamic>{};
      final weightRaw = data['defaultParcelWeightKg'];
      final weight = weightRaw is num
          ? weightRaw.toDouble()
          : double.tryParse('${weightRaw ?? ''}') ?? 1;
      return ShippingExportDefaults(
        defaultParcelWeightKg: weight > 0 ? weight : 1,
        shipperName: '${data['shipperName'] ?? ''}'.trim(),
        shipperPhone: '${data['shipperPhone'] ?? ''}'.trim(),
        shipperCity: '${data['shipperCity'] ?? ''}'.trim(),
      );
    } catch (_) {
      return const ShippingExportDefaults();
    }
  }

  /// Exports selected orders (or all filtered if none selected) as CSV/XLSX.
  Future<void> exportShipping(ShippingExportFormat format) async {
    if (isExporting) return;
    final source = hasSelection ? selectedOrders : filtered;
    if (source.isEmpty) {
      AppSnackbar.show('لا توجد طلبات للتصدير', type: AppSnackbarType.info);
      return;
    }

    isExporting = true;
    update();
    try {
      final defaults = await _loadExportDefaults();
      final bytes = format == ShippingExportFormat.csv
          ? ShippingExportService.buildCsv(source, defaults: defaults)
          : ShippingExportService.buildXlsx(source, defaults: defaults);
      downloadBytes(
        bytes,
        ShippingExportService.fileName(format),
        ShippingExportService.mimeType(format),
      );
      await _repository.markShippingExported(source.map((o) => o.docId).toList());
      AppSnackbar.show(
        'تم تنزيل ملف الشحن (${source.length} طلب) — سلّمه لأي شركة شحن',
        type: AppSnackbarType.success,
      );
    } catch (e) {
      AppSnackbar.show('تعذر التصدير: $e', type: AppSnackbarType.error);
    } finally {
      isExporting = false;
      update();
    }
  }

  Future<void> saveShippingTracking({
    required String docId,
    required String carrier,
    required String tracking,
  }) async {
    if (updating.contains(docId)) return;
    updating.add(docId);
    update();
    try {
      await _repository.updateShippingTracking(
        docId: docId,
        shippingCarrier: carrier,
        trackingNumber: tracking,
      );
      AppSnackbar.show(
        tracking.trim().isEmpty ? 'تم تحديث بيانات الشحن' : 'تم حفظ رقم التتبع — يظهر للعميل في التطبيق',
        type: AppSnackbarType.success,
      );
    } catch (e) {
      AppSnackbar.show('تعذر حفظ التتبع: $e', type: AppSnackbarType.error);
    } finally {
      updating.remove(docId);
      update();
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
