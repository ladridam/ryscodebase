/*
A Future delivers one value later. A Stream delivers many values over time. 
A chat connection is naturally a stream: each incoming message is another event.
 */

// countdown Function
/**
1. async* marks a function that produces a Stream.
2. yield is like return, but the function keeps running. 
    It emits one value into the stream and carries on to the next loop iteration.
 */
Stream<int> countdown(int from) async* {
  for (var i = from; i > 0; i--){
    await Future.delayed(const Duration(seconds: 1));
    yield i;
  }
}

void main() async {
  print('start');

  // --- Approach 1: await for (Sequential / Blocking) ---
  // await for, Pauses only main() not the whole program, until the entire stream finishes before moving to 'end'.
  /*  EXPLANATION
  1.  main() pauses at each event and waits for the entire stream to finish before proceeding.
  2.  'start' → 3 → 2 → 1 → 'end'
  3.  Return value:	None (it's a control flow loop).
  4.  Lifecycle events:	Handled with standard try/catch/finally.
   */
  
  /* === CODE ===
  await for (final n in countdown(3)) {
    print(n);
  }
  */
  /* 
  Use await for when processing events sequentially or when subsequent code must not run until the stream completes.
  */

  // CONCURRENT STREAM EXAMPLE
  final s = countdown(3);
  s.listen((n) => print('A: $n'));
  s.listen((n) => print('B: $n'));
  // ERROR MSG:
  /*
  Unhandled exception:
  Bad state: Stream has already been listened to.
  #0      _StreamController._subscribe (dart:async/stream_controller.dart:695:7)
  #1      _ControllerStream._createSubscription (dart:async/stream_controller.dart:854:20)
  #2      _StreamImpl.listen (dart:async/stream_impl.dart:516:42)
  #3      main (file:///Users/rhythm/Desktop/RysCodeBase/Dart/stream.dart:38:5)
  #4      _delayEntrypointInvocation.<anonymous closure> (dart:isolate-patch/isolate_patch.dart:313:19)
  #5      _RawReceivePort._handleMessage (dart:isolate-patch/isolate_patch.dart:192:12)
  */

  // --- Approach 2: .listen (Subscription / Non-blocking) ---
  // Registers a callback and returns immediately. 'end' will print BEFORE the countdown!
  /*  EXPLANATION
  1.  Registers callbacks and immediately continues execution without waiting.
  2.  'start' → 'end' → 3 → 2 → 1
  3.  Return value: Returns a StreamSubscription, allowing you to cancel(), pause(), or resume().
  4.  Lifecycle events: Handled with callback parameters (onError, onDone).
  */
  
  /*
  countdown(3).listen(
    (n) => print(n),
    onDone: () => print('stream completed!'),
  );

  print('end');
  */

  /*
  Use .listen() when you want an ongoing subscription (e.g. listening to UI button clicks, WebSocket messages) while the rest of your app continues executing concurrently.
  */
}

