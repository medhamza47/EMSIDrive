import 'package:flutter/foundation.dart';

/// Trip (booking id) whose Chat tab is on screen right now, if any. A message
/// for that trip is already visible, so no banner announces it.
final openChatTrip = ValueNotifier<String?>(null);
