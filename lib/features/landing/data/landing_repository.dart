import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'landing_content.dart';

/// Loads the admin-managed landing content from `GET /api/landing`.
class LandingRepository {
  LandingRepository(this._api);

  final ApiClient _api;

  /// Never throws: returns local defaults flagged as fallback on failure.
  Future<LandingContent> fetch() async {
    try {
      final json = await _api.get('/landing');
      return LandingContent.fromJson(json);
    } on ApiException catch (e) {
      debugPrint('[landing] using defaults: $e');
      return LandingContent.defaults.asFallback();
    } catch (e) {
      // Malformed payload (wrong types): never break the public page.
      debugPrint('[landing] invalid payload, using defaults: $e');
      return LandingContent.defaults.asFallback();
    }
  }

  /// Sends the updated announcement to the Laravel backend.
  Future<void> saveAnnouncement({
    required String message,
    required String level,
    required bool active,
  }) async {
    try {
      await _api.post('/landing/announcement', body: {
        'message': message,
        'level': level,
        'active': active,
      });
    } catch (e) {
      debugPrint('[landing] failed to save announcement on remote server: $e');
    }
  }

  /// Sends the updated hero text to the Laravel backend.
  Future<void> saveHero({
    required String title,
    required String highlight,
    required String subtitle,
  }) async {
    try {
      await _api.post('/landing/hero', body: {
        'title': title,
        'highlight': highlight,
        'subtitle': subtitle,
      });
    } catch (e) {
      debugPrint('[landing] failed to save hero on remote server: $e');
    }
  }
}
