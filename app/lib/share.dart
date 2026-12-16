import 'dart:async';

import 'package:flutter/services.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

/// Text shared to FTL through Android's share sheet (F1, D36): first the
/// share that opened the app, if any, then each one while it runs.
Stream<String> sharedTexts() async* {
  final intake = ReceiveSharingIntent.instance;
  try {
    final initial = await intake.getInitialMedia();
    yield* Stream.fromIterable(_texts(initial));
    await intake.reset();
  } on MissingPluginException {
    return; // No share support on this platform.
  }
  yield* intake.getMediaStream().expand(_texts);
}

Iterable<String> _texts(List<SharedMediaFile> shared) => shared
    .where(
      (f) => f.type == SharedMediaType.text || f.type == SharedMediaType.url,
    )
    .map((f) => f.path);
