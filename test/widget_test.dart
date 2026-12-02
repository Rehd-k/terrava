import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terrava/features/listings/data/listing_models.dart';
import 'package:terrava/features/listings/presentation/listing_formatters.dart';
import 'package:terrava/features/onboarding/presentation/onboarding_screen.dart';
import 'package:terrava/features/onboarding/presentation/splash_screen.dart';
import 'package:terrava/features/roommates/presentation/roommate_formatters.dart';

void main() {
  test('formats NGN sale, land, and annual rent beacons', () {
    expect(
      formatListingPrice(
        price: 85000000,
        currency: 'NGN',
        transactionType: 'SALE',
      ),
      '₦85M',
    );
    expect(
      formatListingPrice(
        price: 12500000,
        currency: 'NGN',
        transactionType: 'SALE',
        propertyType: 'LAND',
        landSize: 930,
      ),
      '₦12.5M · 2 plots',
    );
    expect(
      formatListingPrice(
        price: 2400000,
        currency: 'NGN',
        transactionType: 'RENT',
        pricePeriod: 'PER_YEAR',
      ),
      '₦2.4M/yr',
    );
  });

  test('formats USD sale and rental prices', () {
    expect(
      formatListingPrice(
        price: 4850000,
        currency: 'USD',
        transactionType: 'SALE',
      ),
      '\$4.85M',
    );
    expect(
      formatListingPrice(
        price: 12500,
        currency: 'USD',
        transactionType: 'RENT',
      ),
      '\$12.5k/yr',
    );
  });

  test('listed-by labels and distance copy', () {
    expect(listedByLabel('OWNER'), 'Directly by owner');
    expect(listedByLabel('AGENT'), 'Listed by agent');
    expect(listedByLabel('ESTATE_MANAGER'), 'Listed by estate manager');
    expect(listedByLabel('TENANT'), 'Listed by existing tenant');
    expect(
      formatDistanceFromUser(listingLat: 5.0377, listingLng: 7.9128),
      'Turn on location to see distance',
    );
    final nearby = formatDistanceFromUser(
      listingLat: 5.0377,
      listingLng: 7.9128,
      userLat: 5.038,
      userLng: 7.913,
    );
    expect(nearby.endsWith('from you'), isTrue);
  });

  test('parses listing detail fees, listedBy, and total due', () {
    final detail = ListingDetail.fromJson({
      'id': 'listing-1',
      'title': 'Ewet Housing 4-Bed Duplex',
      'description': 'Owner duplex',
      'price': 85000000,
      'agencyFee': 0,
      'legalFee': 1500000,
      'currency': 'NGN',
      'transactionType': 'SALE',
      'listedBy': 'OWNER',
      'pricePeriod': 'ONE_OFF',
      'listingType': 'STANDARD',
      'status': 'APPROVED',
      'createdAt': '2026-09-17T05:00:00.000Z',
      'updatedAt': '2026-11-02T05:00:00.000Z',
      'viewCount': 18,
      'saveCount': 4,
      'property': {
        'id': 'prop-1',
        'type': 'HOUSE',
        'address': '14 Ewet Housing Estate',
        'city': 'Ewet Housing',
        'state': 'Akwa Ibom',
        'country': 'NG',
        'latitude': 5.0165,
        'longitude': 7.908,
        'propertySize': 280,
        'landSize': 465,
        'bedrooms': 4,
        'bathrooms': 5,
        'description': null,
        'amenities': ['BQ'],
      },
      'media': const [],
      'lister': {
        'id': 'user-1',
        'name': 'Chinedu Okon',
        'profileImageUrl': null,
        'verificationStatus': 'VERIFIED',
      },
    });
    expect(detail.listedBy, 'OWNER');
    expect(detail.totalDue, 86500000);
    expect(detail.property.city, 'Ewet Housing');
    expect(detail.viewCount, 18);
    expect(detail.saveCount, 4);
    expect(detail.updatedAt, isNotNull);
  });

  testWidgets('splash and onboarding fit a small phone', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 560));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: SplashView()));
    expect(tester.takeException(), isNull);
    expect(find.text('Property, on the map'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(home: OnboardingView(onFinished: () async {})),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('List it. Keep the agency fee.'), findsNothing);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('List it. Keep the agency fee.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('No inspection fee'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Save it, then ask'), findsOneWidget);
    expect(find.text('Explore the map'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('formats roommate amounts and move-in months', () {
    expect(
      roommateAmountLabel(role: 'NEED_PLACE', amount: 80000),
      'Up to ₦80,000 / month',
    );
    expect(
      roommateAmountLabel(role: 'HAVE_PLACE', amount: 150000),
      '₦150,000 / month for the room',
    );
    expect(
      roommatePlaceLine(role: 'NEED_PLACE', area: 'Yaba', radiusKm: 15),
      'within 15 km of Yaba',
    );
    expect(formatRoommateMoveIn('2026-10'), 'October 2026');
  });
}
