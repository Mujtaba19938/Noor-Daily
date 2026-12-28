import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:noor_daily/services/updates.dart';
import 'package:noor_daily/state.dart';

enum UpdateStatus { unknown, checking, current, available, failed }

@immutable
class UpdateState {
  const new(this.status, {this.update, this.hidden = false});

  final UpdateStatus status;
  final Update? update;

  /// Put off on the home page; settings still show it.
  final bool hidden;
}

final installedVersionProvider = FutureProvider(
  (ref) => ref.watch(updatesProvider).installedVersion(),
);

final updateCheckProvider = NotifierProvider<UpdateCheck, UpdateState>(UpdateCheck.new);

class UpdateCheck extends Notifier<UpdateState> {
  static const _pause = Duration(hours: 6);

  DateTime? _checked;

  @override
  UpdateState build() => const UpdateState(UpdateStatus.unknown);

  /// Checks by itself when the app is opened, but not each time in a row.
  Future<void> checkQuietly() async {
    final last = _checked;
    if (last != null && ref.read(clockProvider)().difference(last).abs() < _pause) return;
    await check(quiet: true);
  }

  Future<void> check({bool quiet = false}) async {
    if (state.status == UpdateStatus.checking) return;
    final before = state;
    state = UpdateState(UpdateStatus.checking, update: before.update, hidden: before.hidden);
    try {
      final update = await ref.read(updatesProvider).find();
      _checked = ref.read(clockProvider)();
      state = update == null
          ? const UpdateState(UpdateStatus.current)
          : UpdateState(
              UpdateStatus.available,
              update: update,
              hidden: before.hidden && before.update?.version == update.version,
            );
    } on Object {
      // Usually there is no internet. Only someone who asked needs to know.
      state = quiet ? before : const UpdateState(UpdateStatus.failed);
    }
  }

  void hide() => state = UpdateState(state.status, update: state.update, hidden: true);
}
