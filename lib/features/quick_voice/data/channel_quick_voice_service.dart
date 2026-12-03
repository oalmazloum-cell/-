import 'package:flutter/services.dart';

import 'quick_voice_service.dart';

/// [QuickVoiceService] backed by the Android code (VoiceChannel.kt).
class ChannelQuickVoiceService implements QuickVoiceService {
  static const _channel = MethodChannel('com.alsalam.hisabi/quick_voice');

  Future<T?> _call<T>(String method, [Object? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null; // Not on Android.
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<bool> isEnabled() async => await _call<bool>('isEnabled') ?? false;

  @override
  Future<void> setEnabled(bool enabled) => _call<void>('setEnabled', enabled);

  @override
  Future<void> refresh() => _call<void>('refresh');

  @override
  Future<void> showSaved(String text) => _call<void>('showSaved', text);

  @override
  Future<bool> isDeviceLocked() async =>
      await _call<bool>('isDeviceLocked') ?? false;

  @override
  Future<void> close() async {
    try {
      await _channel.invokeMethod<void>('close');
    } on MissingPluginException {
      await SystemNavigator.pop();
    }
  }
}
