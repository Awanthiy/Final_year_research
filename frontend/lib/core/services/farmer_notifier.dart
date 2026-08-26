import 'package:flutter/foundation.dart';
import 'storage_service.dart';

/// Global notifier so any screen (Home, Profile, etc.) reacts instantly
/// when the farmer's profile data changes — without needing to know about
/// bottom-navigation / IndexedStack internals.
class FarmerNotifier extends ValueNotifier<Map<String, dynamic>?> {
  FarmerNotifier._() : super(null);

  static final FarmerNotifier instance = FarmerNotifier._();

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  /// Loads farmer data from local storage into the notifier.
  /// Safe to call multiple times; screens call this once in initState.
  Future<void> load() async {
    value = await StorageService.getFarmer();
    _hasLoaded = true;
  }

  /// Call this right after successful login/register.
  void setFarmer(Map<String, dynamic> farmer) {
    value = farmer;
    _hasLoaded = true;
  }

  /// Call this after a successful profile edit — updates storage AND
  /// notifies every listening screen (Home, Profile, etc.) immediately.
  Future<void> updateFarmer(Map<String, dynamic> farmer) async {
    await StorageService.updateFarmer(farmer);
    value = farmer;
  }

  /// Call this on logout.
  void clear() {
    value = null;
    _hasLoaded = false;
  }
}