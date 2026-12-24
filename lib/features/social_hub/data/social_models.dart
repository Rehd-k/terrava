class SocialAccount {
  SocialAccount({
    required this.id,
    required this.platform,
    required this.externalAccountId,
    required this.displayName,
    required this.scopes,
    required this.status,
    this.accountType,
    this.avatarUrl,
    this.tokenExpiresAt,
    this.lastCheckedAt,
  });

  final String id;
  final String platform;
  final String externalAccountId;
  final String displayName;
  final String? accountType;
  final String? avatarUrl;
  final List<String> scopes;
  final String status;
  final DateTime? tokenExpiresAt;
  final DateTime? lastCheckedAt;

  factory SocialAccount.fromJson(Map<String, dynamic> json) {
    return SocialAccount(
      id: json['id'] as String,
      platform: json['platform'] as String,
      externalAccountId: json['externalAccountId'] as String,
      displayName: json['displayName'] as String,
      accountType: json['accountType'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      scopes: (json['scopes'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      status: json['status'] as String? ?? 'CONNECTED',
      tokenExpiresAt: json['tokenExpiresAt'] != null
          ? DateTime.tryParse(json['tokenExpiresAt'].toString())
          : null,
      lastCheckedAt: json['lastCheckedAt'] != null
          ? DateTime.tryParse(json['lastCheckedAt'].toString())
          : null,
    );
  }
}

class SocialGuideStep {
  SocialGuideStep({
    required this.title,
    required this.body,
    this.imageUrl,
    this.videoUrl,
    this.linkUrl,
    this.linkLabel,
  });

  final String title;
  final String body;
  final String? imageUrl;
  final String? videoUrl;
  final String? linkUrl;
  final String? linkLabel;

  factory SocialGuideStep.fromJson(Map<String, dynamic> json) {
    return SocialGuideStep(
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      videoUrl: json['videoUrl'] as String?,
      linkUrl: json['linkUrl'] as String?,
      linkLabel: json['linkLabel'] as String?,
    );
  }
}

class SocialConnectionGuide {
  SocialConnectionGuide({
    required this.platform,
    required this.title,
    required this.summary,
    required this.steps,
    required this.permissions,
    required this.troubleshooting,
  });

  final String platform;
  final String title;
  final String summary;
  final List<SocialGuideStep> steps;
  final List<String> permissions;
  final List<SocialGuideStep> troubleshooting;

  factory SocialConnectionGuide.fromJson(Map<String, dynamic> json) {
    final stepsRaw = json['steps'];
    final troubleRaw = json['troubleshooting'];
    return SocialConnectionGuide(
      platform: json['platform'] as String,
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      steps: stepsRaw is List
          ? stepsRaw
                .whereType<Map>()
                .map((e) => SocialGuideStep.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      permissions: (json['permissions'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      troubleshooting: troubleRaw is List
          ? troubleRaw
                .whereType<Map>()
                .map((e) => SocialGuideStep.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
    );
  }
}

class GeneratedCaptions {
  GeneratedCaptions({
    required this.facebook,
    required this.instagram,
    required this.tiktok,
    required this.hashtags,
    required this.tone,
  });

  final String facebook;
  final String instagram;
  final String tiktok;
  final List<String> hashtags;
  final String tone;

  factory GeneratedCaptions.fromJson(Map<String, dynamic> json) {
    return GeneratedCaptions(
      facebook: json['facebook'] as String? ?? '',
      instagram: json['instagram'] as String? ?? '',
      tiktok: json['tiktok'] as String? ?? '',
      hashtags: (json['hashtags'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      tone: json['tone'] as String? ?? 'professional',
    );
  }

  String forPlatform(String platform) {
    return switch (platform) {
      'FACEBOOK' => facebook,
      'INSTAGRAM' => instagram,
      'TIKTOK' => tiktok,
      _ => facebook,
    };
  }
}

class SocialPublicationSummary {
  SocialPublicationSummary({
    required this.id,
    required this.status,
    required this.listingId,
    required this.listingTitle,
    required this.createdAt,
    required this.posts,
    this.shareUrl,
    this.listingImageUrl,
  });

  final String id;
  final String status;
  final String listingId;
  final String listingTitle;
  final String? listingImageUrl;
  final String? shareUrl;
  final DateTime createdAt;
  final List<SocialPlatformPostSummary> posts;

  factory SocialPublicationSummary.fromJson(Map<String, dynamic> json) {
    final listing = json['listing'] as Map<String, dynamic>? ?? const {};
    final media = listing['media'] as List<dynamic>? ?? const [];
    final firstMedia = media.isNotEmpty
        ? media.first as Map<String, dynamic>
        : null;
    return SocialPublicationSummary(
      id: json['id'] as String,
      status: json['status'] as String? ?? 'QUEUED',
      listingId: listing['id'] as String? ?? '',
      listingTitle: listing['title'] as String? ?? 'Listing',
      listingImageUrl:
          firstMedia?['thumbnailUrl'] as String? ??
          firstMedia?['url'] as String?,
      shareUrl: json['shareUrl'] as String?,
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      posts: (json['platformPosts'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (e) => SocialPlatformPostSummary.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(),
    );
  }
}

class SocialPlatformPostSummary {
  SocialPlatformPostSummary({
    required this.id,
    required this.platform,
    required this.channel,
    required this.caption,
    required this.status,
    this.externalUrl,
    this.accountName,
    this.errorMessage,
    this.publishedAt,
  });

  final String id;
  final String platform;
  final String channel;
  final String caption;
  final String status;
  final String? externalUrl;
  final String? accountName;
  final String? errorMessage;
  final DateTime? publishedAt;

  factory SocialPlatformPostSummary.fromJson(Map<String, dynamic> json) {
    final account = json['socialAccount'] as Map<String, dynamic>?;
    return SocialPlatformPostSummary(
      id: json['id'] as String,
      platform: json['platform'] as String? ?? '',
      channel: json['channel'] as String? ?? '',
      caption: json['caption'] as String? ?? '',
      status: json['status'] as String? ?? 'QUEUED',
      externalUrl: json['externalUrl'] as String?,
      accountName: account?['displayName'] as String?,
      errorMessage: json['errorMessage'] as String?,
      publishedAt: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt'].toString())
          : null,
    );
  }
}

class SocialAnalytics {
  SocialAnalytics({
    required this.metrics,
    this.fetchedAt,
    this.unavailableReason,
  });

  final Map<String, num?> metrics;
  final DateTime? fetchedAt;
  final String? unavailableReason;

  factory SocialAnalytics.fromJson(Map<String, dynamic> json) {
    final raw = json['metrics'] as Map<String, dynamic>? ?? const {};
    return SocialAnalytics(
      metrics: raw.map(
        (key, value) => MapEntry(key, value == null ? null : value as num),
      ),
      fetchedAt: json['fetchedAt'] != null
          ? DateTime.tryParse(json['fetchedAt'].toString())
          : null,
      unavailableReason: json['unavailableReason'] as String?,
    );
  }
}
