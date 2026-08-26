import 'package:flutter/foundation.dart';

import 'storage_service.dart';

class ProfileImageNotifier
    extends ValueNotifier<String?> {
  ProfileImageNotifier._() : super(null);

  static final ProfileImageNotifier instance =
      ProfileImageNotifier._();

  bool _hasLoaded = false;

  bool get hasLoaded => _hasLoaded;

  // =========================================================
  // LOAD CURRENT FARMER PROFILE IMAGE
  // =========================================================

  Future<void> load() async {
    try {
      final path = await StorageService
          .getCurrentFarmerProfileImagePath();

      value = (path == null || path.trim().isEmpty)
          ? null
          : path;

      _hasLoaded = true;

      notifyListeners();
    } catch (error) {
      debugPrint(
        'Profile image load error: $error',
      );

      value = null;
      _hasLoaded = true;

      notifyListeners();
    }
  }

  // =========================================================
  // UPDATE CURRENT FARMER PROFILE IMAGE
  // =========================================================

  Future<void> updateImage(
    String path,
  ) async {
    try {
      final saved = await StorageService
          .saveCurrentFarmerProfileImagePath(
        path,
      );

      if (!saved) {
        debugPrint(
          'Profile image was not saved because farmer ID was not found.',
        );

        return;
      }

      value = path;
      _hasLoaded = true;

      notifyListeners();
    } catch (error) {
      debugPrint(
        'Profile image update error: $error',
      );
    }
  }

  // =========================================================
  // REMOVE CURRENT FARMER PROFILE IMAGE
  // =========================================================

  Future<void> clearImage() async {
    try {
      final removed = await StorageService
          .removeCurrentFarmerProfileImage();

      if (!removed) {
        debugPrint(
          'Profile image was not removed because farmer ID was not found.',
        );

        return;
      }

      value = null;
      _hasLoaded = true;

      notifyListeners();
    } catch (error) {
      debugPrint(
        'Profile image remove error: $error',
      );
    }
  }

  // =========================================================
  // CLEAR ONLY MEMORY
  //
  // Used on logout.
  // Saved farmer-specific image is NOT deleted.
  // =========================================================

  void clearMemory() {
    value = null;
    _hasLoaded = false;

    notifyListeners();
  }

  // =========================================================
  // FORCE RELOAD
  //
  // Useful when another farmer logs in.
  // =========================================================

  Future<void> reload() async {
    value = null;
    _hasLoaded = false;

    await load();
  }
}