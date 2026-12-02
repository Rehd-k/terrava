class RoommateListingLink {
  const RoommateListingLink({required this.id, required this.title, this.city});

  final String id;
  final String title;
  final String? city;

  factory RoommateListingLink.fromJson(Map<String, dynamic> json) {
    return RoommateListingLink(
      id: json['id'] as String,
      title: json['title'] as String,
      city: json['city'] as String?,
    );
  }
}

class RoommateCard {
  const RoommateCard({
    required this.userId,
    required this.name,
    this.profileImageUrl,
    required this.verificationStatus,
    required this.role,
    required this.area,
    this.radiusKm,
    required this.monthlyAmount,
    required this.moveInMonth,
    this.bio,
    this.listing,
  });

  final String userId;
  final String name;
  final String? profileImageUrl;
  final String verificationStatus;
  final String role;
  final String area;
  final int? radiusKm;
  final int monthlyAmount;
  final String moveInMonth;
  final String? bio;
  final RoommateListingLink? listing;

  factory RoommateCard.fromJson(Map<String, dynamic> json) {
    return RoommateCard(
      userId: json['userId'] as String,
      name: json['name'] as String,
      profileImageUrl: json['profileImageUrl'] as String?,
      verificationStatus: json['verificationStatus'] as String,
      role: json['role'] as String,
      area: json['area'] as String,
      radiusKm: (json['radiusKm'] as num?)?.toInt(),
      monthlyAmount: (json['monthlyAmount'] as num).toInt(),
      moveInMonth: json['moveInMonth'] as String,
      bio: json['bio'] as String?,
      listing: json['listing'] == null
          ? null
          : RoommateListingLink.fromJson(
              json['listing'] as Map<String, dynamic>,
            ),
    );
  }
}

class RoommatePage {
  const RoommatePage({required this.items, this.nextCursor});

  final List<RoommateCard> items;
  final String? nextCursor;

  factory RoommatePage.fromJson(Map<String, dynamic> json) {
    return RoommatePage(
      items: (json['items'] as List<dynamic>? ?? const [])
          .map((item) => RoommateCard.fromJson(item as Map<String, dynamic>))
          .toList(),
      nextCursor: json['nextCursor'] as String?,
    );
  }
}

class RoommateProfileView {
  const RoommateProfileView({
    required this.available,
    required this.self,
    required this.matched,
    required this.userId,
    required this.name,
    this.profileImageUrl,
    this.card,
  });

  final bool available;
  final bool self;
  final bool matched;
  final String userId;
  final String name;
  final String? profileImageUrl;
  final RoommateCard? card;

  factory RoommateProfileView.fromJson(Map<String, dynamic> json) {
    return RoommateProfileView(
      available: json['available'] as bool? ?? false,
      self: json['self'] as bool? ?? false,
      matched: json['matched'] as bool? ?? false,
      userId: json['userId'] as String,
      name: json['name'] as String,
      profileImageUrl: json['profileImageUrl'] as String?,
      card: json['card'] == null
          ? null
          : RoommateCard.fromJson(json['card'] as Map<String, dynamic>),
    );
  }
}

class MyRoommateProfile {
  const MyRoommateProfile({
    required this.role,
    required this.area,
    this.radiusKm,
    required this.monthlyAmount,
    required this.moveInMonth,
    this.bio,
    this.listingId,
    this.listingTitle,
    this.listingCity,
    required this.listingLive,
    required this.status,
    required this.publishedAt,
  });

  final String role;
  final String area;
  final int? radiusKm;
  final int monthlyAmount;
  final String moveInMonth;
  final String? bio;
  final String? listingId;
  final String? listingTitle;
  final String? listingCity;
  final bool listingLive;
  final String status;
  final DateTime publishedAt;

  bool get isLive => status == 'LIVE';

  factory MyRoommateProfile.fromJson(Map<String, dynamic> json) {
    return MyRoommateProfile(
      role: json['role'] as String,
      area: json['area'] as String,
      radiusKm: (json['radiusKm'] as num?)?.toInt(),
      monthlyAmount: (json['monthlyAmount'] as num).toInt(),
      moveInMonth: json['moveInMonth'] as String,
      bio: json['bio'] as String?,
      listingId: json['listingId'] as String?,
      listingTitle: json['listingTitle'] as String?,
      listingCity: json['listingCity'] as String?,
      listingLive: json['listingLive'] as bool? ?? false,
      status: json['status'] as String,
      publishedAt: DateTime.parse(json['publishedAt'] as String).toLocal(),
    );
  }
}

class RoommateSwipeResult {
  const RoommateSwipeResult({
    required this.direction,
    required this.matched,
    this.conversationId,
  });

  final String direction;
  final bool matched;
  final String? conversationId;

  factory RoommateSwipeResult.fromJson(Map<String, dynamic> json) {
    return RoommateSwipeResult(
      direction: json['direction'] as String,
      matched: json['matched'] as bool? ?? false,
      conversationId: json['conversationId'] as String?,
    );
  }
}

class AdminRoommateReportItem {
  const AdminRoommateReportItem({
    required this.reporterId,
    required this.reporterName,
    required this.reason,
    required this.createdAt,
    this.dismissedAt,
  });

  final String reporterId;
  final String reporterName;
  final String reason;
  final DateTime createdAt;
  final DateTime? dismissedAt;

  factory AdminRoommateReportItem.fromJson(Map<String, dynamic> json) {
    return AdminRoommateReportItem(
      reporterId: json['reporterId'] as String,
      reporterName: json['reporterName'] as String,
      reason: json['reason'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      dismissedAt: json['dismissedAt'] == null
          ? null
          : DateTime.parse(json['dismissedAt'] as String).toLocal(),
    );
  }
}

class AdminRoommateReport {
  const AdminRoommateReport({
    required this.userId,
    required this.name,
    this.profileImageUrl,
    required this.role,
    required this.area,
    required this.status,
    required this.openReportCount,
    required this.reports,
  });

  final String userId;
  final String name;
  final String? profileImageUrl;
  final String role;
  final String area;
  final String status;
  final int openReportCount;
  final List<AdminRoommateReportItem> reports;

  factory AdminRoommateReport.fromJson(Map<String, dynamic> json) {
    return AdminRoommateReport(
      userId: json['userId'] as String,
      name: json['name'] as String,
      profileImageUrl: json['profileImageUrl'] as String?,
      role: json['role'] as String,
      area: json['area'] as String,
      status: json['status'] as String,
      openReportCount: json['openReportCount'] as int? ?? 0,
      reports: (json['reports'] as List<dynamic>? ?? const [])
          .map(
            (item) =>
                AdminRoommateReportItem.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
