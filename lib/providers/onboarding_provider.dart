import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingProvider extends ChangeNotifier {
  static const String _onboardingKey = 'onboarding_completed';
  bool _isOnboardingCompleted = false;
  bool _useMemoryStorage = false;
  bool _isLoading = true;

  bool get isOnboardingCompleted => _isOnboardingCompleted;
  bool get isLoading => _isLoading;

  OnboardingProvider() {
    _loadOnboardingState();
  }

  Future<void> _loadOnboardingState() async {
    if (_useMemoryStorage) {
      _isOnboardingCompleted = false;
      _isLoading = false;
      notifyListeners();
      return;
    }
    
    try {
      final prefs = await SharedPreferences.getInstance();
      _isOnboardingCompleted = prefs.getBool(_onboardingKey) ?? false;
      debugPrint('Onboarding state loaded from SharedPreferences: $_isOnboardingCompleted');
    } catch (e) {
      debugPrint('Error loading onboarding state from SharedPreferences: $e');
      debugPrint('Falling back to memory storage');
      _useMemoryStorage = true;
      _isOnboardingCompleted = false;
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    if (_isOnboardingCompleted) {
      debugPrint('Onboarding already completed, skipping');
      return;
    }
    
    _isOnboardingCompleted = true;
    debugPrint('Marking onboarding as completed');
    
    if (!_useMemoryStorage) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_onboardingKey, true);
        debugPrint('Onboarding completed and saved to SharedPreferences');
      } catch (e) {
        debugPrint('Error saving onboarding state to SharedPreferences: $e');
        debugPrint('Using memory storage instead');
        _useMemoryStorage = true;
      }
    }
    
    notifyListeners();
  }
}
