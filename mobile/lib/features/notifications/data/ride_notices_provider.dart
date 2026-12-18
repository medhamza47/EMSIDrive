import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../rides/data/marketplace_api.dart';
import '../../rides/domain/marketplace_models.dart';
import '../../auth/data/session_id_provider.dart';

final rideNoticesProvider = StreamProvider.autoDispose<List<RideNotice>>((ref) {
  ref.watch(sessionIdProvider);
  final api = ref.watch(marketplaceApiProvider);
  final updates = StreamController<List<RideNotice>>();
  var loading = false;

  Future<void> refresh() async {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (loading ||
        (lifecycle != null && lifecycle != AppLifecycleState.resumed)) {
      return;
    }
    loading = true;
    try {
      final items = await api.notices();
      if (!updates.isClosed) updates.add(items);
    } catch (error, stack) {
      if (!updates.isClosed) updates.addError(error, stack);
    } finally {
      loading = false;
    }
  }

  unawaited(refresh());
  final timer = Timer.periodic(const Duration(seconds: 8), (_) => refresh());
  ref.onDispose(() {
    timer.cancel();
    unawaited(updates.close());
  });
  return updates.stream;
});

/// Notification title the server uses for each new chat message.
const chatMessageNotice = 'CHAT_MESSAGE';

/// Unread chat-message notices of one trip (booking id), newest first.
final unreadMessagesProvider = Provider.autoDispose
    .family<List<RideNotice>, String>((ref, bookingId) {
      final notices = ref.watch(rideNoticesProvider).asData?.value ?? const [];
      return notices
          .where(
            (n) =>
                n.title == chatMessageNotice &&
                !n.seen &&
                n.bookingId == bookingId,
          )
          .toList(growable: false);
    });
