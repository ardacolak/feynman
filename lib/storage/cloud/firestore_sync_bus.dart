import 'dart:async';

class FirestoreSyncBus {
  FirestoreSyncBus._();

  static final FirestoreSyncBus instance = FirestoreSyncBus._();

  final StreamController<void> _localMutations =
      StreamController<void>.broadcast();

  Stream<void> get localMutations => _localMutations.stream;

  void notifyLocalMutation() {
    if (_localMutations.isClosed) return;
    _localMutations.add(null);
  }
}
