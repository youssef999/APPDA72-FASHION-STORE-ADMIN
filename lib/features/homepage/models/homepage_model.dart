/// Firestore `config/homepage` — hero banners + section order for the storefront.
class HomeBannerModel {
  final String id;
  final String imageUrl;
  final String titleAr;
  final String subtitleAr;
  final String ctaLabel;
  final bool active;
  final int order;

  const HomeBannerModel({
    required this.id,
    this.imageUrl = '',
    this.titleAr = '',
    this.subtitleAr = '',
    this.ctaLabel = '',
    this.active = true,
    this.order = 0,
  });

  factory HomeBannerModel.fromMap(Map<String, dynamic> map) => HomeBannerModel(
        id: '${map['id'] ?? ''}',
        imageUrl: '${map['imageUrl'] ?? ''}',
        titleAr: '${map['titleAr'] ?? ''}',
        subtitleAr: '${map['subtitleAr'] ?? ''}',
        ctaLabel: '${map['ctaLabel'] ?? ''}',
        active: map['active'] != false,
        order: map['order'] is num ? (map['order'] as num).toInt() : int.tryParse('${map['order'] ?? 0}') ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'imageUrl': imageUrl,
        'titleAr': titleAr,
        'subtitleAr': subtitleAr,
        'ctaLabel': ctaLabel,
        'active': active,
        'order': order,
      };

  HomeBannerModel copyWith({
    String? id,
    String? imageUrl,
    String? titleAr,
    String? subtitleAr,
    String? ctaLabel,
    bool? active,
    int? order,
  }) =>
      HomeBannerModel(
        id: id ?? this.id,
        imageUrl: imageUrl ?? this.imageUrl,
        titleAr: titleAr ?? this.titleAr,
        subtitleAr: subtitleAr ?? this.subtitleAr,
        ctaLabel: ctaLabel ?? this.ctaLabel,
        active: active ?? this.active,
        order: order ?? this.order,
      );
}

class HomeSectionModel {
  static const String hero = 'hero';
  static const String categories = 'categories';
  static const String bestsellers = 'bestsellers';
  static const String drops = 'drops';
  static const String sales = 'sales';

  final String id;
  final String type;
  final String titleAr;
  final bool enabled;
  final int order;

  const HomeSectionModel({
    required this.id,
    required this.type,
    this.titleAr = '',
    this.enabled = true,
    this.order = 0,
  });

  factory HomeSectionModel.fromMap(Map<String, dynamic> map) => HomeSectionModel(
        id: '${map['id'] ?? ''}',
        type: '${map['type'] ?? categories}',
        titleAr: '${map['titleAr'] ?? ''}',
        enabled: map['enabled'] != false,
        order: map['order'] is num ? (map['order'] as num).toInt() : int.tryParse('${map['order'] ?? 0}') ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'titleAr': titleAr,
        'enabled': enabled,
        'order': order,
      };

  HomeSectionModel copyWith({
    String? id,
    String? type,
    String? titleAr,
    bool? enabled,
    int? order,
  }) =>
      HomeSectionModel(
        id: id ?? this.id,
        type: type ?? this.type,
        titleAr: titleAr ?? this.titleAr,
        enabled: enabled ?? this.enabled,
        order: order ?? this.order,
      );

  String get typeLabel => switch (type) {
        hero => 'بانرات الهيرو',
        categories => 'الأقسام',
        bestsellers => 'الأفضل مبيعاً',
        drops => 'الإطلاقات',
        sales => 'التخفيضات',
        _ => type,
      };
}

class HomepageModel {
  final List<HomeBannerModel> banners;
  final List<HomeSectionModel> sections;

  const HomepageModel({this.banners = const [], this.sections = const []});

  factory HomepageModel.defaults() => HomepageModel(
        banners: const [],
        sections: [
          const HomeSectionModel(id: 'sec_hero', type: HomeSectionModel.hero, titleAr: 'الهيرو', order: 0),
          const HomeSectionModel(id: 'sec_cats', type: HomeSectionModel.categories, titleAr: 'تسوق حسب القسم', order: 1),
          const HomeSectionModel(id: 'sec_best', type: HomeSectionModel.bestsellers, titleAr: 'الأكثر مبيعاً', order: 2),
          const HomeSectionModel(id: 'sec_drops', type: HomeSectionModel.drops, titleAr: 'إطلاقات جديدة', order: 3),
          const HomeSectionModel(id: 'sec_sales', type: HomeSectionModel.sales, titleAr: 'تخفيضات', order: 4),
        ],
      );

  factory HomepageModel.fromMap(Map<String, dynamic>? data) {
    if (data == null) return HomepageModel.defaults();
    final rawBanners = data['banners'] is List ? data['banners'] as List : const [];
    final rawSections = data['sections'] is List ? data['sections'] as List : const [];
    final banners = rawBanners
        .whereType<Map>()
        .map((e) => HomeBannerModel.fromMap(Map<String, dynamic>.from(e)))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    var sections = rawSections
        .whereType<Map>()
        .map((e) => HomeSectionModel.fromMap(Map<String, dynamic>.from(e)))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    if (sections.isEmpty) sections = HomepageModel.defaults().sections;
    return HomepageModel(banners: banners, sections: sections);
  }

  Map<String, dynamic> toMap() => {
        'banners': banners.map((b) => b.toMap()).toList(),
        'sections': sections.map((s) => s.toMap()).toList(),
      };

  List<HomeBannerModel> get activeBanners =>
      banners.where((b) => b.active && b.imageUrl.trim().isNotEmpty).toList()
        ..sort((a, b) => a.order.compareTo(b.order));
}
