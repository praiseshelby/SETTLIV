import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/repositories/in_memory_app_repository.dart' show sharedPreferencesProvider;
import 'device_profile.dart';
import 'experience_session_stub.dart'
    if (dart.library.js_interop) 'experience_session_web.dart';
export '../../data/repositories/in_memory_app_repository.dart' show sharedPreferencesProvider;

const bool EXPERIENCE_RESETS_ON_EXIT = true;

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
  final SharedPreferences? _prefs;

  ExperienceModeNotifier(this._prefs) : super(_resolveInitial(_prefs));

  static ExperienceMode _resolveInitial(SharedPreferences? prefs) {
    // Migrate legacy persistent Experience key once: stop reading it for initial layout
    if (prefs != null && prefs.containsKey(legacyPrefKey)) {
      prefs.remove(legacyPrefKey);
    }
    final sessionMode = ExperienceSession.readMode();
    if (sessionMode == 'app') return ExperienceMode.app;
    if (sessionMode == 'web') return ExperienceMode.web;
    return ExperienceMode.auto;
  }

  Future<void> setMode(ExperienceMode mode) async {
    state = mode;
    if (mode == ExperienceMode.auto) {
      ExperienceSession.clearMode();
    } else {
      ExperienceSession.writeMode(mode.name);
    }
  }

  Future<void> resetOnExit() async {
    if (!EXPERIENCE_RESETS_ON_EXIT) return;
    state = ExperienceMode.auto;
    ExperienceSession.clearMode();
  }
}

final experienceModeProvider =
    StateNotifierProvider<ExperienceModeNotifier, ExperienceMode>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ExperienceModeNotifier(prefs);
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
  // Tablets and other non-phones/non-desktops always use web layouts
  if (profile.isTablet) {
    return EffectiveExperience.web;
  }
  // Phones and desktops default to web; switch to app/preview only when chosen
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
