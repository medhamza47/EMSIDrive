import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/in_app_banner.dart';
import '../../auth/data/session_id_provider.dart';
import '../../notifications/data/ride_notices_provider.dart';
import '../application/active_rides_provider.dart';
import '../application/open_chat.dart';
import '../data/marketplace_api.dart';
import '../domain/marketplace_models.dart';
import 'trip_status.dart';

class ActiveRideBar extends ConsumerStatefulWidget {
  const ActiveRideBar({super.key});
  @override
  ConsumerState<ActiveRideBar> createState() => _ActiveRideBarState();
}

class _ActiveRideBarState extends ConsumerState<ActiveRideBar> {
  Set<String>? _seen;
  int? _session;

  /// Announces a new notice with a banner at the top of the screen.
  Future<void> _announce(RideNotice notice) async {
    final chat = notice.title == chatMessageNotice;
    // The message is already on screen when its chat is open.
    if (chat && openChatTrip.value == notice.bookingId) return;
    final l = AppLocalizations.of(context);
    String? preview;
    if (chat) {
      try {
        final messages = await ref
            .read(marketplaceApiProvider)
            .messages(notice.bookingId, 0);
        preview = messages.where((message) => !message.mine).lastOrNull?.body;
      } catch (_) {
        /* The banner still announces the message without its text. */
      }
      if (!mounted || openChatTrip.value == notice.bookingId) return;
    }
    final colors = Theme.of(context).colorScheme;
    // Captured now: the banner may be tapped after this bar left the screen.
    final router = GoRouter.of(context);
    HapticFeedback.mediumImpact();
    InAppBanner.show(
      context,
      leading: chat
          ? CircleAvatar(
              radius: 20,
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              child: Text(
                _initials(notice.accepter),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : CircleAvatar(
              radius: 20,
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.primary,
              child: Icon(_noticeIcon(notice.title)),
            ),
      title: chat
          ? l.tripNewMessage(notice.accepter)
          : rideNoticeLabel(l, notice),
      subtitle: chat ? (preview ?? l.pushChatMessage) : null,
      onTap: () => router.push(
        chat
            ? AppRoutes.tripChat(notice.bookingId)
            : AppRoutes.acceptedRide(notice.bookingId),
      ),
    );
  }

  static String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final letters = words.take(2).map((w) => w[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  static IconData _noticeIcon(String title) => switch (title) {
    'REQUEST_ACCEPTED' ||
    'OFFER_ACCEPTED' ||
    'BOOKING_CONFIRMED' => Icons.check_circle_rounded,
    'TRIP_STARTED' ||
    'RIDE_EN_ROUTE' ||
    'RIDE_IN_PROGRESS' => Icons.directions_car_rounded,
    'RIDE_ARRIVED' => Icons.place_rounded,
    'TRIP_COMPLETED' || 'RIDE_COMPLETED' => Icons.flag_rounded,
    'TRIP_CANCELLED' || 'RIDE_CANCELLED' => Icons.cancel_rounded,
    _ => Icons.notifications_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionIdProvider);
    if (_session != session) {
      _seen = null;
      _session = session;
    }
    final l = AppLocalizations.of(context),
        colors = Theme.of(context).colorScheme;
    ref.listen(rideNoticesProvider, (_, next) {
      final notices = next.asData?.value;
      if (notices == null) return;
      final fresh = _seen == null
          ? null
          : notices.where((n) => !n.seen && !_seen!.contains(n.id)).firstOrNull;
      _seen = notices.map((n) => n.id).toSet();
      if (fresh != null && mounted) {
        _announce(fresh);
        ref.invalidate(activeRidesProvider);
      }
    });
    final ride = ref.watch(activeRidesProvider).asData?.value.firstOrNull;
    if (ride == null) return const SizedBox.shrink();
    final unread = ref.watch(unreadMessagesProvider(ride.id)).length;
    return Material(
      color: colors.primaryContainer,
      child: ListTile(
        dense: true,
        leading: Badge(
          key: const ValueKey('active-ride-unread-badge'),
          isLabelVisible: unread > 0,
          label: Text(unread > 9 ? '9+' : '$unread'),
          child: Icon(
            Icons.directions_car_filled,
            color: colors.onPrimaryContainer,
          ),
        ),
        title: Text(
          ride.partner,
          style: TextStyle(
            color: colors.onPrimaryContainer,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          tripStageLabel(l, ride.stage),
          style: TextStyle(color: colors.onPrimaryContainer),
        ),
        trailing: const Icon(Icons.chevron_right),
        // With unread messages, the bar opens the chat directly.
        onTap: () => context.push(
          unread > 0
              ? AppRoutes.tripChat(ride.id)
              : AppRoutes.acceptedRide(ride.id),
        ),
      ),
    );
  }
}
