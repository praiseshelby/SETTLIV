import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;
import 'device_profile.dart';

DeviceProfile? _cachedProfile;

DeviceProfile detectDevice() {
  if (_cachedProfile != null && !kDebugMode) {
    return _cachedProfile!;
  }
  try {
    if (kDebugMode) {
      final search = web.window.location.search;
      final uri = Uri.tryParse(search);
      final override = uri?.queryParameters['device']?.toLowerCase();
      if (override == 'desktop') {
        return const DeviceProfile(deviceClass: DeviceClass.desktop);
      } else if (override == 'phone' || override == 'touch') {
        return const DeviceProfile(deviceClass: DeviceClass.phone);
      } else if (override == 'tablet') {
        return const DeviceProfile(deviceClass: DeviceClass.tablet);
      }
    }

    if (_cachedProfile != null) return _cachedProfile!;

    final nav = web.window.navigator;
    final ua = nav.userAgent;
    final hasCoarse = web.window.matchMedia('(pointer: coarse)').matches;
    final hasNoHover = web.window.matchMedia('(hover: none)').matches;
    final minScreen = math.min(web.window.screen.width, web.window.screen.height);
    final maxScreen = math.max(web.window.screen.width, web.window.screen.height);

    bool? uaDataMobile;
    double? mem;
    try {
      final navObj = nav as JSObject;
      if (navObj.has('userAgentData')) {
        final uad = navObj.getProperty('userAgentData'.toJS);
        if (uad != null && uad.isA<JSObject>()) {
          final mob = (uad as JSObject).getProperty('mobile'.toJS);
          if (mob != null && mob.isA<JSBoolean>()) {
            uaDataMobile = (mob as JSBoolean).toDart;
          }
        }
      }
      if (navObj.has('deviceMemory')) {
        final dm = navObj.getProperty('deviceMemory'.toJS);
        if (dm != null && dm.isA<JSNumber>()) {
          mem = (dm as JSNumber).toDartDouble;
        }
      }
    } catch (_) {}

    final cls = classifyDevice(
      hasCoarsePointer: hasCoarse,
      hasNoHover: hasNoHover,
      minScreenSideCssPx: minScreen,
      maxScreenSideCssPx: maxScreen,
      userAgent: ua,
      maxTouchPoints: nav.maxTouchPoints,
      userAgentDataMobile: uaDataMobile,
    );

    _cachedProfile = DeviceProfile(
      deviceClass: cls,
      hardwareConcurrency: nav.hardwareConcurrency,
      deviceMemory: mem,
    );
    return _cachedProfile!;
  } catch (_) {
    _cachedProfile = const DeviceProfile(deviceClass: DeviceClass.desktop);
    return _cachedProfile!;
  }
}
