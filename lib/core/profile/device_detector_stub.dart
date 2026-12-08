import 'device_profile.dart';

DeviceProfile detectDevice() {
  // Non-web platforms (future Android/iOS build & widget tests) default to phone
  return const DeviceProfile(
    deviceClass: DeviceClass.phone,
    hardwareConcurrency: 8,
    deviceMemory: 8,
  );
}
