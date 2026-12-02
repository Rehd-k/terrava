import 'package:terrava/features/listings/data/listing_models.dart';

class HeroSlide {
  const HeroSlide({
    required this.id,
    required this.imageUrl,
    required this.headline,
    required this.sortOrder,
    this.listingId,
    this.caption,
    this.active = true,
  });

  final String id;
  final String imageUrl;
  final String headline;
  final int sortOrder;
  final String? listingId;
  final String? caption;
  final bool active;

  factory HeroSlide.fromJson(Map<String, dynamic> json) {
    return HeroSlide(
      id: json['id'] as String,
      imageUrl: json['imageUrl'] as String,
      headline: json['headline'] as String,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      listingId: json['listingId'] as String?,
      caption: json['caption'] as String?,
      active: json['active'] as bool? ?? true,
    );
  }
}

class PromoButton {
  const PromoButton({
    required this.id,
    required this.label,
    required this.action,
    this.value,
    this.sortOrder = 0,
  });

  final String id;
  final String label;
  final String action;
  final String? value;
  final int sortOrder;

  factory PromoButton.fromJson(Map<String, dynamic> json) {
    return PromoButton(
      id: json['id'] as String? ?? '',
      label: json['label'] as String,
      action: json['action'] as String,
      value: json['value'] as String?,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'label': label,
    'action': action,
    if (value != null && value!.trim().isNotEmpty) 'value': value!.trim(),
  };
}

class PromoCard {
  const PromoCard({
    required this.id,
    required this.icon,
    required this.title,
    required this.body,
    required this.buttons,
    this.sortOrder = 0,
    this.active = true,
  });

  final String id;
  final String icon;
  final String title;
  final String body;
  final List<PromoButton> buttons;
  final int sortOrder;
  final bool active;

  factory PromoCard.fromJson(Map<String, dynamic> json) {
    return PromoCard(
      id: json['id'] as String,
      icon: json['icon'] as String? ?? 'home_work',
      title: json['title'] as String,
      body: json['body'] as String? ?? '',
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      active: json['active'] as bool? ?? true,
      buttons: (json['buttons'] as List<dynamic>? ?? const [])
          .map((item) => PromoButton.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class HomeStory {
  const HomeStory({
    required this.id,
    required this.title,
    required this.mediaType,
    required this.mediaUrl,
    required this.linkUrl,
    this.thumbnailUrl,
    this.sortOrder = 0,
    this.active = true,
  });

  final String id;
  final String title;
  final String mediaType;
  final String mediaUrl;
  final String linkUrl;
  final String? thumbnailUrl;
  final int sortOrder;
  final bool active;

  bool get isVideo => mediaType == 'VIDEO';

  factory HomeStory.fromJson(Map<String, dynamic> json) {
    return HomeStory(
      id: json['id'] as String,
      title: json['title'] as String,
      mediaType: json['mediaType'] as String? ?? 'IMAGE',
      mediaUrl: json['mediaUrl'] as String,
      linkUrl: json['linkUrl'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      active: json['active'] as bool? ?? true,
    );
  }
}

class HomeAgent {
  const HomeAgent({
    required this.id,
    required this.name,
    required this.yearsOnPlatform,
    required this.listingCount,
    this.profileImageUrl,
    this.email,
    this.featuredOnHome = false,
    this.homeSortOrder = 0,
  });

  final String id;
  final String name;
  final String yearsOnPlatform;
  final int listingCount;
  final String? profileImageUrl;
  final String? email;
  final bool featuredOnHome;
  final int homeSortOrder;

  factory HomeAgent.fromJson(Map<String, dynamic> json) {
    return HomeAgent(
      id: json['id'] as String,
      name: json['name'] as String,
      yearsOnPlatform: json['yearsOnPlatform'] as String? ?? '',
      listingCount: (json['listingCount'] as num?)?.toInt() ?? 0,
      profileImageUrl: json['profileImageUrl'] as String?,
      email: json['email'] as String?,
      featuredOnHome: json['featuredOnHome'] as bool? ?? false,
      homeSortOrder: (json['homeSortOrder'] as num?)?.toInt() ?? 0,
    );
  }
}

class PopularSearch {
  const PopularSearch({
    required this.label,
    required this.query,
    this.id,
    this.imageUrl,
    this.listingCount = 0,
    this.sortOrder = 0,
    this.active = true,
  });

  final String label;
  final String query;
  final String? id;
  final String? imageUrl;
  final int listingCount;
  final int sortOrder;
  final bool active;

  factory PopularSearch.fromJson(Map<String, dynamic> json) {
    return PopularSearch(
      label: json['label'] as String,
      query: json['query'] as String,
      id: json['id'] as String?,
      imageUrl: json['imageUrl'] as String?,
      listingCount: (json['listingCount'] as num?)?.toInt() ?? 0,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      active: json['active'] as bool? ?? true,
    );
  }
}

class HomeRecommendations {
  const HomeRecommendations({required this.mode, required this.listings});

  final String mode;
  final List<MapListingPin> listings;

  factory HomeRecommendations.fromJson(Map<String, dynamic> json) {
    return HomeRecommendations(
      mode: json['mode'] as String? ?? 'guest',
      listings: (json['listings'] as List<dynamic>? ?? const [])
          .map((item) => MapListingPin.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class HomeFeed {
  const HomeFeed({
    required this.slides,
    required this.recommendations,
    required this.promos,
    required this.agents,
    required this.stories,
    required this.popularSearches,
  });

  final List<HeroSlide> slides;
  final HomeRecommendations recommendations;
  final List<PromoCard> promos;
  final List<HomeAgent> agents;
  final List<HomeStory> stories;
  final List<PopularSearch> popularSearches;

  factory HomeFeed.fromJson(Map<String, dynamic> json) {
    return HomeFeed(
      slides: _list(json['slides'], HeroSlide.fromJson),
      recommendations: HomeRecommendations.fromJson(
        (json['recommendations'] as Map<String, dynamic>?) ?? const {},
      ),
      promos: _list(json['promos'], PromoCard.fromJson),
      agents: _list(json['agents'], HomeAgent.fromJson),
      stories: _list(json['stories'], HomeStory.fromJson),
      popularSearches: _list(json['popularSearches'], PopularSearch.fromJson),
    );
  }
}

class AgentProfile {
  const AgentProfile({required this.agent, required this.listings});

  final HomeAgent agent;
  final List<MapListingPin> listings;

  factory AgentProfile.fromJson(Map<String, dynamic> json) {
    return AgentProfile(
      agent: HomeAgent.fromJson(json['agent'] as Map<String, dynamic>),
      listings: (json['listings'] as List<dynamic>? ?? const [])
          .map((item) => MapListingPin.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class NewsletterSubscriber {
  const NewsletterSubscriber({
    required this.id,
    required this.email,
    required this.createdAt,
  });

  final String id;
  final String email;
  final DateTime createdAt;

  factory NewsletterSubscriber.fromJson(Map<String, dynamic> json) {
    return NewsletterSubscriber(
      id: json['id'] as String,
      email: json['email'] as String,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

List<T> _list<T>(Object? raw, T Function(Map<String, dynamic> json) parse) {
  return (raw as List<dynamic>? ?? const [])
      .map((item) => parse(item as Map<String, dynamic>))
      .toList();
}

const promoIconKeys = [
  'home_work',
  'real_estate_agent',
  'apartment',
  'landscape',
  'key',
  'sell',
  'campaign',
  'villa',
  'holiday_village',
  'location_city',
];

const promoActions = [
  'LIST_PROPERTY',
  'SIGN_IN',
  'OPEN_URL',
  'SEARCH',
  'OPEN_LISTING',
];
