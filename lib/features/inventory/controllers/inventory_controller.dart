import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/constants/firestore_collections.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../../products/models/product_model.dart';
import '../../products/repositories/products_repository.dart';
import '../models/stock_alert_row.dart';

enum InventoryFilter { all, low, out }

class InventoryController extends GetxController {
  static const String listId = 'inventory_list';
  static const int lowLimit = 3;

  final ProductsRepository _productsRepo = ProductsRepository();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  StreamSubscription? _productsSub;

  List<ProductModel> products = [];
  final Map<String, int> waitlistByProduct = {};
  bool isLoading = true;
  String? error;
  InventoryFilter filter = InventoryFilter.all;
  String query = '';
  final Set<String> updating = {};

  List<StockAlertRow> get rows {
    final out = <StockAlertRow>[];
    for (final p in products) {
      if (query.isNotEmpty) {
        final q = query.toLowerCase();
        final hay = '${p.displayName} ${p.productId} ${p.brand}'.toLowerCase();
        if (!hay.contains(q)) continue;
      }
      if (p.stock.isNotEmpty) {
        for (final e in p.stock.entries) {
          final qty = e.value;
          final row = StockAlertRow(
            productDocId: p.docId,
            productId: p.productId,
            nameAr: p.displayName,
            image: p.thumbnail.isNotEmpty ? p.thumbnail : p.image,
            size: e.key,
            qty: qty,
            waitlistCount: waitlistByProduct[p.productId] ?? 0,
          );
          if (_matchesFilter(row)) out.add(row);
        }
      } else {
        final row = StockAlertRow(
          productDocId: p.docId,
          productId: p.productId,
          nameAr: p.displayName,
          image: p.thumbnail.isNotEmpty ? p.thumbnail : p.image,
          size: 'إجمالي',
          qty: p.quant,
          waitlistCount: waitlistByProduct[p.productId] ?? 0,
        );
        if (_matchesFilter(row)) out.add(row);
      }
    }
    out.sort((a, b) => a.qty.compareTo(b.qty));
    return out;
  }

  bool _matchesFilter(StockAlertRow row) => switch (filter) {
        InventoryFilter.out => row.isOut,
        InventoryFilter.low => row.isLow,
        InventoryFilter.all => row.isOut || row.isLow,
      };

  int get outCount => rows.where((r) => r.isOut).length;
  int get lowCount => rows.where((r) => r.isLow).length;

  @override
  void onInit() {
    super.onInit();
    _productsSub = _productsRepo.watchProducts().listen(
      (data) {
        products = data;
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
    _loadWaitlist();
  }

  Future<void> _loadWaitlist() async {
    try {
      final snap = await _db.collection(FirestoreCollections.stockWaitlist).get();
      waitlistByProduct.clear();
      for (final doc in snap.docs) {
        final pid = '${doc.data()['productId'] ?? doc.data()['productid'] ?? ''}';
        if (pid.isEmpty) continue;
        waitlistByProduct[pid] = (waitlistByProduct[pid] ?? 0) + 1;
      }
      update([listId]);
    } catch (_) {}
  }

  void setFilter(InventoryFilter value) {
    filter = value;
    update();
  }

  void search(String value) {
    query = value.trim();
    update([listId]);
  }

  Future<void> adjustStock(StockAlertRow row, num nextQty) async {
    if (updating.contains(row.productDocId)) return;
    if (nextQty < 0) nextQty = 0;
    updating.add(row.productDocId);
    update();
    try {
      final ref = _db.collection(FirestoreCollections.products).doc(row.productDocId);
      if (row.size == 'إجمالي') {
        await ref.set({'quant': nextQty}, SetOptions(merge: true));
      } else {
        final product = products.firstWhereOrNull((p) => p.docId == row.productDocId);
        final stock = Map<String, num>.from(product?.stock ?? {});
        stock[row.size] = nextQty;
        final total = stock.values.fold<num>(0, (a, b) => a + b);
        await ref.set({'stock': stock, 'quant': total}, SetOptions(merge: true));
      }
      AppSnackbar.show('تم تحديث المخزون', type: AppSnackbarType.success);
    } catch (e) {
      AppSnackbar.show('تعذر التحديث: $e', type: AppSnackbarType.error);
    } finally {
      updating.remove(row.productDocId);
      update();
    }
  }

  @override
  void onClose() {
    _productsSub?.cancel();
    super.onClose();
  }
}
