import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:emsidrive_mobile/core/constants/storage_keys.dart';
import 'package:emsidrive_mobile/core/network/dio_client_provider.dart';
import 'package:emsidrive_mobile/core/router/routes.dart';
import 'package:emsidrive_mobile/features/rides/application/driver_tracking_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/pump_app.dart';

class _NoLocations extends DriverLocationSource {
  @override
  Future<Stream<Position>> open(String title, String text) async => const Stream.empty();
}

ResponseBody _list(List<Object> body) => ResponseBody.fromString(
  jsonEncode(body),
  200,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  testWidgets('new chat messages show a red count until the chat is opened', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    FlutterSecureStorage.setMockInitialValues({StorageKeys.accessToken: 'test-token'});

    final read = <String>{};
    Map<String, Object> notice(String id, String booking, String title, {bool seen = false}) => {
      'id': id,
      'booking_id': booking,
      'title': title,
      'body': 'Test Student',
      'seen': seen || read.contains(id),
    };
    final adapter = FakeHttpAdapter((options) async {
      if (options.method == 'PUT' && options.path.endsWith('/read')) {
        read.add(options.path.split('/').reversed.elementAt(1));
        return _list([]);
      }
      if (options.path.endsWith('/notifications')) {
        return _list([
          notice('m1', 'demo-trip', 'CHAT_MESSAGE'),
          notice('m2', 'demo-trip', 'CHAT_MESSAGE'),
          notice('m3', 'other-trip', 'CHAT_MESSAGE'),
          notice('a1', 'demo-trip', 'OFFER_ACCEPTED'),
          notice('m0', 'demo-trip', 'CHAT_MESSAGE', seen: true),
        ]);
      }
      if (options.path.endsWith('/messages')) return _list([]);
      return jsonResponse({
        'id': 'demo-trip',
        'partner': 'Test Student',
        'is_driver': false,
        'status': 'CONFIRMED',
        'tracking_state': 'CONFIRMED',
        'origin_latitude': 31.632123,
        'origin_longitude': -8.011123,
        'destination_latitude': 31.6529961,
        'destination_longitude': -8.0603932,
        'origin_label': 'Marrakech',
        'destination_label': 'EMSI Marrakech Targa',
        'departure': 1794916800000,
      });
    });
    await pumpEmsiDriveApp(
      tester,
      initialLocation: AppRoutes.acceptedRide('demo-trip'),
      overrides: [
        dioClientProvider.overrideWithValue(dioWithAdapter(adapter)),
        driverLocationSourceProvider.overrideWithValue(_NoLocations()),
      ],
    );

    final badge = find.byKey(const ValueKey('chat-unread-badge'));
    // Only this trip's unread messages count: not the other trip, not seen ones.
    expect(tester.widget<Badge>(badge).isLabelVisible, isTrue);
    expect(find.descendant(of: badge, matching: find.text('2')), findsOneWidget);

    await tester.tap(find.text(l10nOf().rideChat));
    await tester.pumpAndSettle();

    expect(read, {'m1', 'm2'});
    expect(tester.widget<Badge>(badge).isLabelVisible, isFalse);
  });
}
