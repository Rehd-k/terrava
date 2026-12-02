import 'package:terrava/features/listings/presentation/listing_formatters.dart';

String roommateRoleLabel(String role) {
  return role == 'NEED_PLACE' ? 'Needs a place' : 'Has a place';
}

String roommateAmountLabel({required String role, required int amount}) {
  final figure = '₦${commas(amount)}';
  if (role == 'NEED_PLACE') {
    return 'Up to $figure / month';
  }
  return '$figure / month for the room';
}

String roommatePlaceLine({
  required String role,
  required String area,
  int? radiusKm,
}) {
  if (role == 'NEED_PLACE' && radiusKm != null) {
    return 'within $radiusKm km of $area';
  }
  return area;
}

String roommateVerificationLabel(String status) {
  return switch (status) {
    'VERIFIED' => 'Verified',
    'PENDING' => 'Verification pending',
    _ => 'Unverified',
  };
}

const roommateMonthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String formatRoommateMoveIn(String yearMonth) {
  final parts = yearMonth.split('-');
  if (parts.length != 2) {
    return yearMonth;
  }
  final month = int.tryParse(parts[1]);
  if (month == null || month < 1 || month > 12) {
    return yearMonth;
  }
  return '${roommateMonthNames[month - 1]} ${parts[0]}';
}

List<String> roommateMoveInChoices(DateTime now) {
  return List.generate(13, (index) {
    final date = DateTime(now.year, now.month + index);
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}-$month';
  });
}

String roommateReportLabel(String reason) {
  return switch (reason) {
    'FAKE_PROFILE' => 'Fake profile',
    'HARASSMENT' => 'Harassment',
    'SCAM' => 'Scam',
    _ => 'Other',
  };
}
