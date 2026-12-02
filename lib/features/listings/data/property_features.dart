import 'package:flutter/material.dart';

class PropertyFeature {
  const PropertyFeature({
    required this.id,
    required this.label,
    required this.icon,
    required this.group,
    required this.audiences,
    this.aliases = const [],
  });

  final String id;
  final String label;
  final IconData icon;
  final String group;
  final Set<String> audiences;
  final List<String> aliases;
}

class FeatureView {
  const FeatureView({
    required this.id,
    required this.label,
    required this.icon,
    required this.group,
  });

  final String id;
  final String label;
  final IconData icon;
  final String group;
}

const propertyFeatures = <PropertyFeature>[
  PropertyFeature(
    id: 'generator',
    label: 'Generator',
    icon: Icons.power,
    group: 'Power & water',
    audiences: {'building', 'commercial'},
    aliases: ['Generator House'],
  ),
  PropertyFeature(
    id: 'inverter',
    label: 'Inverter',
    icon: Icons.battery_charging_full,
    group: 'Power & water',
    audiences: {'building', 'commercial'},
    aliases: ['Inverter'],
  ),
  PropertyFeature(
    id: 'solar',
    label: 'Solar',
    icon: Icons.wb_sunny_outlined,
    group: 'Power & water',
    audiences: {'building', 'commercial', 'land'},
  ),
  PropertyFeature(
    id: 'prepaid_meter',
    label: 'Prepaid meter',
    icon: Icons.speed,
    group: 'Power & water',
    audiences: {'building', 'commercial'},
    aliases: ['Prepaid Meter'],
  ),
  PropertyFeature(
    id: 'borehole',
    label: 'Borehole',
    icon: Icons.water_drop_outlined,
    group: 'Power & water',
    audiences: {'building', 'land', 'commercial'},
    aliases: ['Borehole'],
  ),
  PropertyFeature(
    id: 'water_heater',
    label: 'Water heater',
    icon: Icons.whatshot_outlined,
    group: 'Power & water',
    audiences: {'building', 'commercial'},
    aliases: ['Water Heater'],
  ),
  PropertyFeature(
    id: 'water_running',
    label: 'Running water',
    icon: Icons.water_outlined,
    group: 'Power & water',
    audiences: {'building', 'commercial'},
    aliases: ['Water Running'],
  ),
  PropertyFeature(
    id: 'all_day_power',
    label: '24-hour power',
    icon: Icons.bolt,
    group: 'Power & water',
    audiences: {'building', 'commercial'},
  ),
  PropertyFeature(
    id: 'gated_estate',
    label: 'Gated estate',
    icon: Icons.home_work_outlined,
    group: 'Security',
    audiences: {'building', 'commercial'},
    aliases: ['Gated Estate'],
  ),
  PropertyFeature(
    id: 'security',
    label: 'Security',
    icon: Icons.security,
    group: 'Security',
    audiences: {'building', 'land', 'commercial'},
    aliases: ['Security'],
  ),
  PropertyFeature(
    id: 'cctv',
    label: 'CCTV',
    icon: Icons.videocam_outlined,
    group: 'Security',
    audiences: {'building', 'commercial'},
  ),
  PropertyFeature(
    id: 'fenced',
    label: 'Fenced',
    icon: Icons.fence,
    group: 'Security',
    audiences: {'building', 'land', 'commercial'},
    aliases: ['Fenced'],
  ),
  PropertyFeature(
    id: 'gated_compound',
    label: 'Gated compound',
    icon: Icons.lock_outline,
    group: 'Security',
    audiences: {'building', 'commercial'},
    aliases: ['Gated Compound'],
  ),
  PropertyFeature(
    id: 'electric_fence',
    label: 'Electric fence',
    icon: Icons.gpp_good_outlined,
    group: 'Security',
    audiences: {'building', 'land', 'commercial'},
  ),
  PropertyFeature(
    id: 'pop_ceiling',
    label: 'POP ceiling',
    icon: Icons.grid_view_rounded,
    group: 'Interior',
    audiences: {'building', 'commercial'},
    aliases: ['POP Ceiling'],
  ),
  PropertyFeature(
    id: 'tiled',
    label: 'Tiled floors',
    icon: Icons.grid_on,
    group: 'Interior',
    audiences: {'building', 'commercial'},
    aliases: ['Tiled'],
  ),
  PropertyFeature(
    id: 'wardrobes',
    label: 'Wardrobes',
    icon: Icons.checkroom,
    group: 'Interior',
    audiences: {'building'},
    aliases: ['Wardrobes'],
  ),
  PropertyFeature(
    id: 'fitted_kitchen',
    label: 'Fitted kitchen',
    icon: Icons.kitchen,
    group: 'Interior',
    audiences: {'building'},
    aliases: ['Furnished Kitchen'],
  ),
  PropertyFeature(
    id: 'furnished',
    label: 'Furnished',
    icon: Icons.chair_outlined,
    group: 'Interior',
    audiences: {'building', 'commercial'},
  ),
  PropertyFeature(
    id: 'air_conditioning',
    label: 'Air conditioning',
    icon: Icons.ac_unit,
    group: 'Interior',
    audiences: {'building', 'commercial'},
  ),
  PropertyFeature(
    id: 'ensuite',
    label: 'Ensuite',
    icon: Icons.bathtub_outlined,
    group: 'Interior',
    audiences: {'building'},
    aliases: ['Ensuite', 'Ensuite Rooms'],
  ),
  PropertyFeature(
    id: 'study',
    label: 'Study',
    icon: Icons.menu_book_outlined,
    group: 'Interior',
    audiences: {'building'},
    aliases: ['Study'],
  ),
  PropertyFeature(
    id: 'bq',
    label: 'Boys\' quarters',
    icon: Icons.holiday_village_outlined,
    group: 'Interior',
    audiences: {'building'},
    aliases: ['BQ'],
  ),
  PropertyFeature(
    id: 'dining',
    label: 'Dining area',
    icon: Icons.restaurant_outlined,
    group: 'Interior',
    audiences: {'building'},
  ),
  PropertyFeature(
    id: 'laundry',
    label: 'Laundry',
    icon: Icons.local_laundry_service_outlined,
    group: 'Interior',
    audiences: {'building'},
  ),
  PropertyFeature(
    id: 'balcony',
    label: 'Balcony',
    icon: Icons.deck_outlined,
    group: 'Interior',
    audiences: {'building'},
  ),
  PropertyFeature(
    id: 'walk_in_closet',
    label: 'Walk-in closet',
    icon: Icons.door_sliding_outlined,
    group: 'Interior',
    audiences: {'building'},
  ),
  PropertyFeature(
    id: 'wifi',
    label: 'Wi-Fi',
    icon: Icons.wifi,
    group: 'Interior',
    audiences: {'building', 'commercial'},
  ),
  PropertyFeature(
    id: 'newly_painted',
    label: 'Newly painted',
    icon: Icons.format_paint_outlined,
    group: 'Interior',
    audiences: {'building', 'commercial'},
    aliases: ['Newly Painted'],
  ),
  PropertyFeature(
    id: 'guest_toilet',
    label: 'Guest toilet',
    icon: Icons.wc,
    group: 'Interior',
    audiences: {'building', 'commercial'},
  ),
  PropertyFeature(
    id: 'shared_kitchen',
    label: 'Shared kitchen',
    icon: Icons.countertops_outlined,
    group: 'Interior',
    audiences: {'building'},
    aliases: ['Shared Kitchen'],
  ),
  PropertyFeature(
    id: 'parking',
    label: 'Parking',
    icon: Icons.local_parking,
    group: 'Outdoor',
    audiences: {'building', 'commercial'},
    aliases: ['Parking'],
  ),
  PropertyFeature(
    id: 'paved_compound',
    label: 'Paved compound',
    icon: Icons.square_foot,
    group: 'Outdoor',
    audiences: {'building', 'commercial'},
    aliases: ['Paved Compound'],
  ),
  PropertyFeature(
    id: 'garden',
    label: 'Garden',
    icon: Icons.grass,
    group: 'Outdoor',
    audiences: {'building', 'land'},
  ),
  PropertyFeature(
    id: 'swimming_pool',
    label: 'Swimming pool',
    icon: Icons.pool,
    group: 'Outdoor',
    audiences: {'building'},
  ),
  PropertyFeature(
    id: 'veranda',
    label: 'Veranda',
    icon: Icons.house_siding,
    group: 'Outdoor',
    audiences: {'building'},
    aliases: ['Veranda'],
  ),
  PropertyFeature(
    id: 'fruit_trees',
    label: 'Fruit trees',
    icon: Icons.park_outlined,
    group: 'Outdoor',
    audiences: {'building', 'land'},
    aliases: ['Fruit Trees'],
  ),
  PropertyFeature(
    id: 'playground',
    label: 'Playground',
    icon: Icons.child_care,
    group: 'Outdoor',
    audiences: {'building'},
  ),
  PropertyFeature(
    id: 'rooftop',
    label: 'Rooftop',
    icon: Icons.apartment,
    group: 'Outdoor',
    audiences: {'building', 'commercial'},
  ),
  PropertyFeature(
    id: 'elevator',
    label: 'Elevator',
    icon: Icons.elevator,
    group: 'Building services',
    audiences: {'building', 'commercial'},
  ),
  PropertyFeature(
    id: 'gym',
    label: 'Gym',
    icon: Icons.fitness_center,
    group: 'Building services',
    audiences: {'building', 'commercial'},
  ),
  PropertyFeature(
    id: 'concierge',
    label: 'Concierge',
    icon: Icons.room_service_outlined,
    group: 'Building services',
    audiences: {'building', 'commercial'},
  ),
  PropertyFeature(
    id: 'store_room',
    label: 'Store room',
    icon: Icons.inventory_2_outlined,
    group: 'Building services',
    audiences: {'building', 'commercial'},
  ),
  PropertyFeature(
    id: 'servant_quarter',
    label: 'Servant quarter',
    icon: Icons.night_shelter_outlined,
    group: 'Building services',
    audiences: {'building'},
  ),
  PropertyFeature(
    id: 'owner_on_site',
    label: 'Owner on site',
    icon: Icons.person_pin_outlined,
    group: 'Building services',
    audiences: {'building', 'land', 'commercial'},
    aliases: ['Owner On Site'],
  ),
  PropertyFeature(
    id: 'c_of_o',
    label: 'C of O',
    icon: Icons.article_outlined,
    group: 'Title & land',
    audiences: {'land'},
    aliases: ['C of O Processing', 'C of O'],
  ),
  PropertyFeature(
    id: 'deed_of_assignment',
    label: 'Deed of Assignment',
    icon: Icons.assignment_outlined,
    group: 'Title & land',
    audiences: {'land'},
    aliases: ['Deed of Assignment'],
  ),
  PropertyFeature(
    id: 'surveyed',
    label: 'Surveyed',
    icon: Icons.straighten,
    group: 'Title & land',
    audiences: {'land'},
    aliases: ['Surveyed'],
  ),
  PropertyFeature(
    id: 'beaconed',
    label: 'Beaconed',
    icon: Icons.pin_drop_outlined,
    group: 'Title & land',
    audiences: {'land'},
    aliases: ['Beaconed'],
  ),
  PropertyFeature(
    id: 'road_frontage',
    label: 'Road frontage',
    icon: Icons.add_road,
    group: 'Title & land',
    audiences: {'land'},
    aliases: ['Road Frontage'],
  ),
  PropertyFeature(
    id: 'dry_land',
    label: 'Dry land',
    icon: Icons.landscape_outlined,
    group: 'Title & land',
    audiences: {'land'},
    aliases: ['Dry Land'],
  ),
  PropertyFeature(
    id: 'sand_filled',
    label: 'Sand-filled',
    icon: Icons.layers_outlined,
    group: 'Title & land',
    audiences: {'land'},
    aliases: ['Sand-filled'],
  ),
  PropertyFeature(
    id: 'laterite_access',
    label: 'Laterite access',
    icon: Icons.alt_route,
    group: 'Title & land',
    audiences: {'land'},
    aliases: ['Laterite Access'],
  ),
  PropertyFeature(
    id: 'gazette',
    label: 'Gazette',
    icon: Icons.account_balance_outlined,
    group: 'Title & land',
    audiences: {'land'},
  ),
  PropertyFeature(
    id: 'governors_consent',
    label: 'Governor\'s consent',
    icon: Icons.verified_outlined,
    group: 'Title & land',
    audiences: {'land'},
  ),
  PropertyFeature(
    id: 'excision',
    label: 'Excision',
    icon: Icons.content_cut,
    group: 'Title & land',
    audiences: {'land'},
  ),
  PropertyFeature(
    id: 'corner_piece',
    label: 'Corner piece',
    icon: Icons.crop_square,
    group: 'Title & land',
    audiences: {'land'},
  ),
  PropertyFeature(
    id: 'contiguous_plots',
    label: 'Contiguous plots',
    icon: Icons.view_module,
    group: 'Title & land',
    audiences: {'land'},
    aliases: ['Contiguous Plots'],
  ),
  PropertyFeature(
    id: 'plot_50x100',
    label: '50x100',
    icon: Icons.aspect_ratio,
    group: 'Title & land',
    audiences: {'land'},
    aliases: ['50x100'],
  ),
  PropertyFeature(
    id: 'roller_shutter',
    label: 'Roller shutter',
    icon: Icons.garage_outlined,
    group: 'Commercial',
    audiences: {'commercial'},
    aliases: ['Roller Shutter'],
  ),
  PropertyFeature(
    id: 'parking_bay',
    label: 'Parking bay',
    icon: Icons.local_parking,
    group: 'Commercial',
    audiences: {'commercial'},
    aliases: ['Parking Bay'],
  ),
  PropertyFeature(
    id: 'loading_bay',
    label: 'Loading bay',
    icon: Icons.local_shipping_outlined,
    group: 'Commercial',
    audiences: {'commercial'},
  ),
  PropertyFeature(
    id: 'reception',
    label: 'Reception',
    icon: Icons.sensor_door_outlined,
    group: 'Commercial',
    audiences: {'commercial'},
  ),
  PropertyFeature(
    id: 'conference_room',
    label: 'Conference room',
    icon: Icons.groups_outlined,
    group: 'Commercial',
    audiences: {'commercial'},
  ),
  PropertyFeature(
    id: 'kitchenette',
    label: 'Kitchenette',
    icon: Icons.coffee_outlined,
    group: 'Commercial',
    audiences: {'commercial'},
  ),
  PropertyFeature(
    id: 'open_plan',
    label: 'Open plan',
    icon: Icons.view_quilt_outlined,
    group: 'Commercial',
    audiences: {'commercial'},
  ),
];

const popularFeatureIds = <String, List<String>>{
  'LAND': [
    'c_of_o',
    'deed_of_assignment',
    'surveyed',
    'beaconed',
    'fenced',
    'road_frontage',
    'dry_land',
    'sand_filled',
  ],
  'HOUSE': [
    'bq',
    'pop_ceiling',
    'parking',
    'borehole',
    'generator',
    'security',
    'ensuite',
    'fitted_kitchen',
  ],
  'APARTMENT': [
    'ensuite',
    'parking',
    'pop_ceiling',
    'prepaid_meter',
    'security',
    'air_conditioning',
    'water_heater',
    'wifi',
  ],
  'ROOM': [
    'ensuite',
    'prepaid_meter',
    'water_running',
    'security',
    'wifi',
    'tiled',
    'wardrobes',
    'shared_kitchen',
  ],
  'COMMERCIAL': [
    'parking',
    'generator',
    'security',
    'air_conditioning',
    'roller_shutter',
    'reception',
    'loading_bay',
    'cctv',
  ],
  'OTHER': [
    'parking',
    'security',
    'generator',
    'borehole',
    'tiled',
    'wifi',
    'fenced',
    'water_running',
  ],
};

String featureAudience(String propertyType) {
  switch (propertyType) {
    case 'LAND':
      return 'land';
    case 'COMMERCIAL':
      return 'commercial';
    default:
      return 'building';
  }
}

List<PropertyFeature> featuresFor(String propertyType) {
  final audience = featureAudience(propertyType);
  return [
    for (final feature in propertyFeatures)
      if (feature.audiences.contains(audience)) feature,
  ];
}

PropertyFeature? featureById(String id) {
  for (final feature in propertyFeatures) {
    if (feature.id == id) return feature;
  }
  return null;
}

final Map<String, PropertyFeature> _featureIndex = {
  for (final feature in propertyFeatures) ...{
    feature.id: feature,
    feature.label.toLowerCase(): feature,
    for (final alias in feature.aliases) alias.toLowerCase(): feature,
  },
};

FeatureView resolveFeature(String raw) {
  final feature = _featureIndex[raw.trim().toLowerCase()];
  if (feature != null) {
    return FeatureView(
      id: feature.id,
      label: feature.label,
      icon: feature.icon,
      group: feature.group,
    );
  }
  return FeatureView(
    id: raw,
    label: raw,
    icon: Icons.star_outline,
    group: 'Features',
  );
}

bool amenitySelected(List<String> amenities, String featureId) {
  for (final raw in amenities) {
    if (resolveFeature(raw).id == featureId) return true;
  }
  return false;
}

String? titleDocumentLabel(List<String> amenities) {
  for (final raw in amenities) {
    final view = resolveFeature(raw);
    final hay = '${view.id} ${view.label}'.toLowerCase();
    if (hay.contains('c_of_o') ||
        hay.contains('c of o') ||
        hay.contains('deed') ||
        hay.contains('survey')) {
      return view.label;
    }
  }
  return null;
}
