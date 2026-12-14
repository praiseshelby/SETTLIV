import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/repositories/in_memory_app_repository.dart' show sharedPreferencesProvider;
import 'device_profile.dart';
import 'experience_session_stub.dart'
    if (dart.library.js_interop) 'experience_session_web.dart';
export '../../data/repositories/in_memory_app_repository.dart' show sharedPreferencesProvider;

const bool kExperienceResetsOnExit = true;

enum ExperienceMode {
  auto,
  app,
  web,
}

enum EffectiveExperience {
  app,
  web,
}

final deviceProfileProvider = Provider<DeviceProfile>((ref) {
  return DeviceProfile.detect();
});

class ExperienceModeNotifier extends StateNotifier<ExperienceMode> {
  static const String legacyPrefKey = 'settliv_experience_mode';
  final DeviceProfile _profile;

  ExperienceModeNotifier(SharedPreferences? prefs, [DeviceProfile? profile])
      : _profile = profile ?? const DeviceProfile(deviceClass: DeviceClass.desktop),
        super(_resolveInitial(
          prefs,
          profile ?? const DeviceProfile(deviceClass: DeviceClass.desktop),
        ));

  static ExperienceMode _resolveInitial(
    SharedPreferences? prefs,
    DeviceProfile profile,
  ) {
    // Migrate legacy persistent Experience key once: stop reading it for initial layout
    if (prefs != null && prefs.containsKey(legacyPrefKey)) {
      prefs.remove(legacyPrefKey);
    }
    if (profile.isPhone) {
      final phoneMode = ExperienceSession.readPhoneLayout();
      if (phoneMode == 'web') return ExperienceMode.web;
      if (phoneMode == 'app') return ExperienceMode.app;
      return ExperienceMode.auto;
    }
    final sessionMode = ExperienceSession.readMode();
    if (sessionMode == 'app') return ExperienceMode.app;
    if (sessionMode == 'web') return ExperienceMode.web;
    return ExperienceMode.auto;
  }

  Future<void> setMode(ExperienceMode mode) async {
    state = mode;
    if (_profile.isPhone) {
      if (mode == ExperienceMode.auto) {
        ExperienceSession.clearPhoneLayout();
      } else {
        ExperienceSession.writePhoneLayout(mode.name);
      }
      return;
    }
    if (mode == ExperienceMode.auto) {
      ExperienceSession.clearMode();
    } else {
      ExperienceSession.writeMode(mode.name);
    }
  }

  Future<void> resetOnExit() async {
    if (!kExperienceResetsOnExit || _profile.isPhone) return;
    state = ExperienceMode.auto;
    ExperienceSession.clearMode();
  }
}

final experienceModeProvider =
    StateNotifierProvider<ExperienceModeNotifier, ExperienceMode>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final profile = ref.watch(deviceProfileProvider);
  return ExperienceModeNotifier(prefs, profile);
});

EffectiveExperience resolveEffectiveExperience({
  required DeviceProfile profile,
  required ExperienceMode mode,
  bool isDashboard = true,
}) {
  // Public and pre-dashboard routes always use the web layout of the device's family
  if (!isDashboard) {
    return EffectiveExperience.web;
  }
  // Phones default to full-screen app view on every dashboard entry unless explicitly switched to mobile web
  if (profile.isPhone) {
    if (mode == ExperienceMode.web) {
      return EffectiveExperience.web;
    }
    return EffectiveExperience.app;
  }
  // Desktop-like devices (desktops, tablets, non-phones) default to web; switch to app preview only when chosen
  if (mode == ExperienceMode.app) {
    return EffectiveExperience.app;
  }
  return EffectiveExperience.web;
}

final effectiveExperienceProvider = Provider<EffectiveExperience>((ref) {
  final profile = ref.watch(deviceProfileProvider);
  final mode = ref.watch(experienceModeProvider);

  return resolveEffectiveExperience(profile: profile, mode: mode);
});
