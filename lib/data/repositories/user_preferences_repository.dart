import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/user_preferences.dart';

class UserPreferencesRepository {
  UserPreferencesRepository();

  static const _storageKey = 'flowtask_user_preferences';
  static const _legacyNameKey = 'profile_name';

  SharedPreferences? _preferences;
  Future<void> _pendingWrites = Future<void>.value();

  Future<SharedPreferences> get _store async =>
      _preferences ??= await SharedPreferences.getInstance();

  Future<UserPreferences> load() async {
    final store = await _store;
    final encoded = store.getString(_storageKey);
    if (encoded == null) {
      final legacyName = store.getString(_legacyNameKey)?.trim();
      return UserPreferences(name: legacyName ?? '');
    }

    final decoded = jsonDecode(encoded);
    if (decoded is! Map) {
      throw const FormatException('Saved FlowTask preferences are invalid.');
    }
    return UserPreferences.fromJson(decoded);
  }

  Future<void> saveDraft(UserPreferences preferences) {
    return _save(
      preferences.copyWith(onboardingCompleted: false, onboardingStarted: true),
    );
  }

  Future<void> completeOnboarding(UserPreferences preferences) {
    return _save(
      preferences.copyWith(
        name: preferences.name.trim(),
        onboardingCompleted: true,
        onboardingStarted: true,
        onboardingStep: 4,
      ),
    );
  }

  Future<void> saveProfile(UserPreferences preferences) => _save(preferences);

  Future<void> clear() async {
    await _pendingWrites;
    final store = await _store;
    await store.remove(_storageKey);
    await store.remove(_legacyNameKey);
  }

  Future<void> _save(UserPreferences preferences) {
    final operation = _pendingWrites.then((_) async {
      final store = await _store;
      final saved = await store.setString(
        _storageKey,
        jsonEncode(preferences.toJson()),
      );
      if (!saved) {
        throw StateError('Could not save FlowTask preferences.');
      }
    });
    _pendingWrites = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return operation;
  }
}
