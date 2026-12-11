import 'dart:async';

enum SessionEvent { expired, restored, loggedOut }

class SessionController {
  final _controller = StreamController<SessionEvent>.broadcast();

  Stream<SessionEvent> get stream => _controller.stream;
  SessionEvent? latestEvent;
  bool get isExpired => latestEvent == SessionEvent.expired;

  void emit(SessionEvent event) {
    latestEvent = event;
    _controller.add(event);
  }

  void dispose() {
    _controller.close();
  }
}
