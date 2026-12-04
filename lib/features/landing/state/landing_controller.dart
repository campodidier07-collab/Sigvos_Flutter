import 'package:flutter/foundation.dart';

import '../data/landing_content.dart';
import '../data/landing_repository.dart';

/// State holder for the landing page content.
/// Allows the administrator to perform actions in real-time and see them reflected.
class LandingController extends ChangeNotifier {
  LandingController(this._repository);

  final LandingRepository _repository;

  LandingContent _content = LandingContent.defaults;
  bool _loading = false;
  String? _errorMessage;

  LandingContent get content => _content;
  bool get loading => _loading;
  String? get errorMessage => _errorMessage;

  Future<void> load({bool forceRefresh = false}) async {
    if (_loading) return;
    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _content = await _repository.fetch();
    } catch (e) {
      _errorMessage = 'No se pudo actualizar el contenido del servidor.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Administrator action: publish or dismiss an announcement banner.
  Future<void> setAnnouncement({
    required String message,
    required AnnouncementLevel level,
    required bool active,
  }) async {
    final updatedAnnouncement = active
        ? Announcement(message: message, level: level)
        : null;

    _content = LandingContent(
      hero: _content.hero,
      about: _content.about,
      roles: _content.roles,
      benefits: _content.benefits,
      contact: _content.contact,
      announcement: updatedAnnouncement,
      isFallback: _content.isFallback,
    );
    notifyListeners();

    // Persist to Laravel API
    await _repository.saveAnnouncement(
      message: message,
      level: level.name,
      active: active,
    );
  }

  /// Administrator action: update the main Hero title & highlight.
  Future<void> updateHeroHeadline({
    required String title,
    required String highlight,
    required String subtitle,
  }) async {
    final slides = List<HeroSlide>.from(_content.hero.slides);
    if (slides.isNotEmpty) {
      final first = slides.first;
      slides[0] = HeroSlide(
        title: title,
        highlight: highlight,
        subtitle: subtitle,
        imageAsset: first.imageAsset,
        imageUrl: first.imageUrl,
      );
    }

    final updatedHero = HeroSection(
      slides: slides,
      primaryCta: _content.hero.primaryCta,
      secondaryCta: _content.hero.secondaryCta,
    );

    _content = LandingContent(
      hero: updatedHero,
      about: _content.about,
      roles: _content.roles,
      benefits: _content.benefits,
      contact: _content.contact,
      announcement: _content.announcement,
      isFallback: _content.isFallback,
    );
    notifyListeners();

    await _repository.saveHero(
      title: title,
      highlight: highlight,
      subtitle: subtitle,
    );
  }
}
