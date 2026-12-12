import '../../../core/utils/formatters.dart';

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String photoUrl;
  final String provider;
  final String platform;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;
  final DateTime? birthDate;
  final int? birthMonth;
  final int? birthDay;
  final int deviceCount;
  final bool isVip;
  final int orderCount;
  final String phone;
  final String adminNotes;
  final List<String> tags;

  const UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.photoUrl,
    required this.provider,
    required this.platform,
    required this.createdAt,
    required this.lastLoginAt,
    this.birthDate,
    this.birthMonth,
    this.birthDay,
    required this.deviceCount,
    this.isVip = false,
    this.orderCount = 0,
    this.phone = '',
    this.adminNotes = '',
    this.tags = const [],
  });

  factory UserModel.fromMap(String docId, Map<String, dynamic> map) {
    final tokens = map['fcmTokens'] is List ? (map['fcmTokens'] as List).length : 0;
    final hasSingleToken = '${map['fcmToken'] ?? map['token'] ?? ''}'.isNotEmpty;
    final rawTags = map['adminTags'] is List ? map['adminTags'] as List : const [];
    final birth = Formatters.toDate(map['birthDate']);
    final month = map['birthMonth'] is num
        ? (map['birthMonth'] as num).toInt()
        : birth?.month;
    final day = map['birthDay'] is num ? (map['birthDay'] as num).toInt() : birth?.day;
    return UserModel(
      uid: '${map['uid'] ?? docId}',
      email: '${map['email'] ?? ''}',
      name: '${map['name'] ?? ''}',
      photoUrl: '${map['photoUrl'] ?? ''}',
      provider: '${map['provider'] ?? ''}',
      platform: '${map['platform'] ?? ''}',
      createdAt: Formatters.toDate(map['createdAt']),
      lastLoginAt: Formatters.toDate(map['lastLoginAt']),
      birthDate: birth,
      birthMonth: month,
      birthDay: day,
      deviceCount: tokens > 0 ? tokens : (hasSingleToken ? 1 : 0),
      isVip: map['isVip'] == true,
      orderCount: map['orderCount'] is num
          ? (map['orderCount'] as num).toInt()
          : int.tryParse('${map['orderCount'] ?? 0}') ?? 0,
      phone: '${map['phone'] ?? map['phoneNumber'] ?? ''}'.trim(),
      adminNotes: '${map['adminNotes'] ?? ''}'.trim(),
      tags: rawTags.map((e) => '$e'.trim()).where((e) => e.isNotEmpty).toList(),
    );
  }

  bool get hasBirthDate => birthMonth != null && birthDay != null;

  /// Next birthday occurrence from [from] (0 = today).
  int? daysUntilBirthday([DateTime? from]) {
    if (birthMonth == null || birthDay == null) return null;
    final now = from ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime occurrence(int year) {
      final m = birthMonth!;
      var d = birthDay!;
      if (m == 2 && d == 29) {
        final leap = (year % 4 == 0) && ((year % 100 != 0) || (year % 400 == 0));
        if (!leap) d = 28;
      }
      return DateTime(year, m, d);
    }

    var next = occurrence(today.year);
    if (next.isBefore(today)) next = occurrence(today.year + 1);
    return next.difference(today).inDays;
  }

  String get birthDateLabel {
    if (birthMonth == null || birthDay == null) return '—';
    final dd = birthDay!.toString().padLeft(2, '0');
    final mm = birthMonth!.toString().padLeft(2, '0');
    final y = birthDate?.year;
    return y == null ? '$dd/$mm' : '$dd/$mm/$y';
  }

  bool get hasDeviceToken => deviceCount > 0;

  String get displayName => name.isNotEmpty ? name : (email.isNotEmpty ? email.split('@').first : 'زائر');

  String get providerLabel => switch (provider) {
        'google' => 'Google',
        'password' => 'بريد إلكتروني',
        'guest' => 'زائر',
        _ => provider.isEmpty ? '—' : provider,
      };

  bool matches(String query) {
    if (query.isEmpty) return true;
    final q = query.toLowerCase();
    return name.toLowerCase().contains(q) ||
        email.toLowerCase().contains(q) ||
        uid.toLowerCase().contains(q) ||
        phone.contains(q) ||
        adminNotes.toLowerCase().contains(q) ||
        tags.any((t) => t.toLowerCase().contains(q));
  }
}
