import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:noor_daily/services/updates.dart';
import 'package:noor_daily/state.dart';

enum UpdateStatus {
  unknown,
  checking,
  current,
  available,
  downloading,

  /// The download broke off and can be continued.
  broken,

  /// Downloaded, and only needs to be installed.
  ready,

  /// The check failed.
  failed,
}

@immutable
class UpdateState {
  const new(this.status, {this.update, this.percent = 0, this.hidden = false});

  final UpdateStatus status;
  final Update? update;

  /// How much of it is downloaded.
  final int percent;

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
  bool _stopped = false;

  @override
  UpdateState build() => const UpdateState(UpdateStatus.unknown);

  /// Checks by itself when the app is opened, but not each time in a row.
  Future<void> checkQuietly() async {
    final last = _checked;
    if (last != null && ref.read(clockProvider)().difference(last).abs() < _pause) return;
    await check(quiet: true);
  }

  Future<void> check({bool quiet = false}) async {
    if (state.status case UpdateStatus.checking || UpdateStatus.downloading || UpdateStatus.ready) {
      return;
    }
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

  /// Downloads the update, then offers to install it.
  Future<void> download() async {
    final update = state.update;
    if (update == null || state.status == UpdateStatus.downloading) return;
    var percent = 0;
    _stopped = false;
    state = UpdateState(UpdateStatus.downloading, update: update);
    try {
      await ref.read(updatesProvider).download(update, (share) {
        final now = (share * 100).floor();
        if (now == percent || state.status != UpdateStatus.downloading) return;
        percent = now;
        state = UpdateState(UpdateStatus.downloading, update: update, percent: now);
      });
    } on Object {
      state = UpdateState(
        _stopped ? UpdateStatus.available : UpdateStatus.broken,
        update: update,
        percent: percent,
      );
      return;
    }
    state = UpdateState(UpdateStatus.ready, update: update, percent: 100);
    await install();
  }

  void stop() {
    _stopped = true;
    ref.read(updatesProvider).stop();
  }

  Future<void> install() async {
    final update = state.update;
    if (update == null || state.status != UpdateStatus.ready) return;
    try {
      await ref.read(updatesProvider).install(update);
    } on Object {
      // The phone may have cleared the file to make room.
      state = UpdateState(UpdateStatus.broken, update: update);
    }
  }

  void hide() => state = UpdateState(state.status, update: state.update, hidden: true);
}
