import 'package:flutter/material.dart';

IconData promoIcon(String key) {
  switch (key) {
    case 'real_estate_agent':
      return Icons.real_estate_agent_outlined;
    case 'apartment':
      return Icons.apartment_outlined;
    case 'landscape':
      return Icons.landscape_outlined;
    case 'key':
      return Icons.key_outlined;
    case 'sell':
      return Icons.sell_outlined;
    case 'campaign':
      return Icons.campaign_outlined;
    case 'villa':
      return Icons.villa_outlined;
    case 'holiday_village':
      return Icons.holiday_village_outlined;
    case 'location_city':
      return Icons.location_city_outlined;
    case 'home_work':
    default:
      return Icons.home_work_outlined;
  }
}

String formatListingCount(int count) {
  if (count >= 1000) {
    final thousands = count / 1000;
    final label = thousands >= 10
        ? thousands.round().toString()
        : thousands.toStringAsFixed(1).replaceAll('.0', '');
    return '${label}k listings';
  }
  return count == 1 ? '1 listing' : '$count listings';
}
