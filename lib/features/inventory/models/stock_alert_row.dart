class StockAlertRow {
  final String productDocId;
  final String productId;
  final String nameAr;
  final String image;
  final String size;
  final num qty;
  final int waitlistCount;

  const StockAlertRow({
    required this.productDocId,
    required this.productId,
    required this.nameAr,
    required this.image,
    required this.size,
    required this.qty,
    this.waitlistCount = 0,
  });

  bool get isOut => qty <= 0;
  bool get isLow => qty > 0 && qty <= 3;
}
