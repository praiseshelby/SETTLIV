import 'device_profile.dart';

DeviceProfile detectDevice() {
  // Non-web platforms (VM widget tests) default to desktop unless overridden.
  return const DeviceProfile(
    deviceClass: DeviceClass.desktop,
    hardwareConcurrency: 8,
    deviceMemory: 8,
  );
}
