import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((
  ref,
) {
  return ProfileNotifier();
});

class ProfileState {
  final String name;
  final String emoji;
  final bool onboardingDone;

  const ProfileState({
    this.name = 'User',
    this.emoji = '🐝',
    this.onboardingDone = false,
  });

  ProfileState copyWith({String? name, String? emoji, bool? onboardingDone}) {
    return ProfileState(
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      onboardingDone: onboardingDone ?? this.onboardingDone,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier() : super(const ProfileState()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = ProfileState(
      name: prefs.getString('user_name') ?? 'User',
      emoji: prefs.getString('user_emoji') ?? '🐝',
      onboardingDone: prefs.getBool('onboarding_done') ?? false,
    );
  }

  Future<void> setName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    state = state.copyWith(name: name);
  }

  Future<void> setEmoji(String emoji) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_emoji', emoji);
    state = state.copyWith(emoji: emoji);
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    state = state.copyWith(onboardingDone: true);
  }
}
