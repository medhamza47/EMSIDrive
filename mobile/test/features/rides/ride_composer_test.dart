import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:emsidrive_mobile/core/constants/storage_keys.dart';
import 'package:emsidrive_mobile/core/network/dio_client_provider.dart';
import 'package:emsidrive_mobile/features/rides/application/ride_mode_provider.dart';
import 'package:emsidrive_mobile/features/rides/presentation/ride_composer_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/pump_app.dart';

ResponseBody _jsonList(List<Object> body) => ResponseBody.fromString(
  jsonEncode(body),
  200,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({StorageKeys.accessToken: 'test-token'});
  });

  Future<FakeHttpAdapter> openDriverComposer(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final adapter = FakeHttpAdapter((options) async {
      if (options.method == 'POST') return jsonResponse({'id': 'new-offer'});
      if (options.path == '/me/vehicles') {
        return _jsonList([
          {'id': 'v1', 'type': 'VOITURE', 'brand': 'Dacia', 'model': 'Logan', 'seats': 3},
        ]);
      }
      return _jsonList([]);
    });
    await pumpEmsiDriveApp(
      tester,
      initialLocation: '/rides?mode=driver&create=true',
      overrides: [dioClientProvider.overrideWithValue(dioWithAdapter(adapter))],
    );
    return adapter;
  }

  Future<void> pickCityPoint(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('composer-city-point')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    // Map tiles keep loading in tests, so the map never fully settles.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    tester.widget<FlutterMap>(find.byType(FlutterMap)).options.onTap!(
      const TapPosition(Offset.zero, Offset.zero),
      const LatLng(31.632, -8.0111),
    );
    await tester.pump();
    await tester.tap(find.text(l10nOf().confirmMapPoint));
    await tester.pumpAndSettle();
  }

  final primary = find.byKey(const ValueKey('composer-primary'));

  testWidgets('a driver publishes an offer with vehicle, price and seats', (tester) async {
    final adapter = await openDriverComposer(tester);
    final l10n = l10nOf();

    expect(tester.widget<RideComposerSheet>(find.byType(RideComposerSheet)).isOffer, isTrue);
    expect(find.text(l10n.composerOfferTitle), findsOneWidget);

    // Step 1 cannot continue without a meeting point.
    expect(tester.widget<FilledButton>(find.descendant(of: primary, matching: find.byType(FilledButton))).onPressed, isNull);
    await pickCityPoint(tester);
    await tester.tap(find.byKey(const ValueKey('composer-campus-targa')));
    await tester.pumpAndSettle();
    await tester.tap(primary);
    await tester.pumpAndSettle();

    // Going back keeps the point already chosen.
    await tester.tap(find.text(l10n.composerBack));
    await tester.pumpAndSettle();
    expect(find.text(l10n.composerStepWhere), findsOneWidget);
    expect(find.text(l10n.ridePointReady), findsOneWidget);
    await tester.tap(primary);
    await tester.pumpAndSettle();

    // Step 2: quick departure.
    expect(find.text(l10n.composerStepWhen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('composer-when-tomorrow8')));
    await tester.pumpAndSettle();
    await tester.tap(primary);
    await tester.pumpAndSettle();

    // Step 3: the only vehicle is chosen, 20 DH, two seats.
    expect(find.text('Dacia Logan'), findsOneWidget);
    await tester.tap(find.text(l10n.composerPriceValue('20')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10n.addSeat));
    await tester.pumpAndSettle();
    await tester.tap(primary);
    await tester.pumpAndSettle();

    final post = adapter.requests.singleWhere((request) => request.method == 'POST');
    expect(post.data['kind'], 'OFFER');
    expect(post.data['campus'], 'TARGA');
    expect(post.data['pricePerSeat'], 20);
    expect(post.data['seats'], 2);
    expect(post.data['vehicleId'], 'v1');
    final departure = DateTime.parse(post.data['departure'] as String).toLocal();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    expect((departure.day, departure.hour), (tomorrow.day, 8));

    expect(find.byType(RideComposerSheet), findsNothing);
    expect(find.text(l10n.composerPublishedOffer), findsOneWidget);
    // The tab then shows the driver's own offers.
    final lastListing = adapter.requests.lastWhere(
      (request) => request.method == 'GET' && request.path == '/marketplace/listings',
    );
    expect(lastListing.queryParameters['kind'], 'OFFER');
    expect(lastListing.queryParameters['mine'], isTrue);
  });

  testWidgets('the chosen mode is remembered on the phone', (tester) async {
    await openDriverComposer(tester);
    await tester.tapAt(const Offset(200, 40)); // Close the sheet.
    await tester.pumpAndSettle();

    const storage = FlutterSecureStorage();
    expect(await storage.read(key: RideModeController.storageKey), RideMode.driver.name);
  });
}
