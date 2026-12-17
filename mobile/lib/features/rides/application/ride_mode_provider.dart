import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/secure_storage_provider.dart';

/// How the student is using the app right now. Any student can be both: the
/// mode only decides which listings and actions the Trajets tab puts forward.
enum RideMode { passenger, driver }

final rideModeProvider = NotifierProvider<RideModeController, RideMode>(
  RideModeController.new,
);

/// Remembers the last mode on the phone, so the app reopens where the student
/// left it. Starts as passenger, the most common use.
class RideModeController extends Notifier<RideMode> {
  static const storageKey = 'rides.mode';
  int _revision = 0;
  Future<void> _writes = Future.value();

  @override
  RideMode build() {
    final storage = ref.watch(secureStorageProvider);
    final revision = ++_revision;
    storage
        .read(key: storageKey)
        .then((value) {
          if (!ref.mounted || revision != _revision) return;
          final stored = RideMode.values.where((mode) => mode.name == value);
          if (stored.isNotEmpty) state = stored.first;
        })
        .catchError((Object _) {
          /* Keep the passenger default if storage is unavailable. */
        });
    return RideMode.passenger;
  }

  Future<void> choose(RideMode mode) {
    _revision++;
    state = mode;
    final storage = ref.read(secureStorageProvider);
    final write = _writes.then(
      (_) => storage.write(key: storageKey, value: mode.name),
    );
    _writes = write.catchError((Object _) {});
    return write;
  }
}
