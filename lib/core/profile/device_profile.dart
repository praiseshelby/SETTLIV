import 'device_detector_stub.dart'
    if (dart.library.js_interop) 'device_detector_web.dart';

enum DeviceClass {
  phone,
  tablet,
  desktop,
}

class DeviceProfile {
  final DeviceClass deviceClass;
  final int? hardwareConcurrency;
  final double? deviceMemory;

  const DeviceProfile({
    required this.deviceClass,
    this.hardwareConcurrency,
    this.deviceMemory,
  });

  bool get isPhone => deviceClass == DeviceClass.phone;
  bool get isTablet => deviceClass == DeviceClass.tablet;
  bool get isDesktop => deviceClass == DeviceClass.desktop;
  bool get isDesktopLike => deviceClass != DeviceClass.phone;
  bool get isTouch => deviceClass != DeviceClass.desktop;

  String get diagnosticName => deviceClass.name;

  static DeviceProfile detect() => detectDevice();
}

/// Pure device classification helper shared by web detector and unit tests.
DeviceClass classifyDevice({
  required bool hasCoarsePointer,
  required bool hasNoHover,
  required num minScreenSideCssPx,
  num? maxScreenSideCssPx,
  required String userAgent,
  required int maxTouchPoints,
  bool? userAgentDataMobile,
}) {
  final ua = userAgent.toLowerCase();
  final isIpad = ua.contains('ipad') ||
      (ua.contains('macintosh') && maxTouchPoints > 1);
  final isTvOrKiosk = ua.contains('smart-tv') ||
      ua.contains('tizen') ||
      ua.contains('web0s') ||
      ua.contains('googletv') ||
      ua.contains('appletv') ||
      ua.contains('crkey');

  if (isTvOrKiosk) {
    return DeviceClass.desktop;
  }

  if ((!hasCoarsePointer || !hasNoHover) && !isIpad) {
    return DeviceClass.desktop;
  }

  final bool smallPortraitPhoneLike = minScreenSideCssPx <= 480 &&
      maxScreenSideCssPx != null &&
      minScreenSideCssPx > 0 &&
      (maxScreenSideCssPx / minScreenSideCssPx) >= 1.6;
  final mobileHint = (userAgentDataMobile == true) ||
      (userAgentDataMobile != false && ua.contains('mobi')) ||
      smallPortraitPhoneLike;
  if (hasCoarsePointer &&
      hasNoHover &&
      minScreenSideCssPx < 600 &&
      mobileHint &&
      !isIpad) {
    return DeviceClass.phone;
  }

  return DeviceClass.tablet;
}
