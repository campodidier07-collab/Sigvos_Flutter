import 'package:flutter/material.dart';

/// Resolves the icon key configured by the admin to a Material icon.
///
/// Accepts plain keys (`tractor`) and Font Awesome classes used by the web
/// (`fa-solid fa-tractor`), so the same value works on both clients.
IconData landingIcon(String key) {
  final normalized = key
      .trim()
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .last
      .replaceFirst(RegExp(r'^fa-'), '');

  return switch (normalized) {
    'leaf' || 'eco' || 'seedling' || 'sprout' => Icons.eco_rounded,
    'cloud-upload' || 'cloud-upload-alt' || 'cloud' || 'sync' => Icons.cloud_upload_rounded,
    'user-tie' || 'admin' || 'user-shield' => Icons.person_rounded,
    'tractor' || 'agriculture' => Icons.agriculture_rounded,
    'chart' || 'chart-line' || 'trending-up' => Icons.trending_up_rounded,
    'chart-pie' || 'report' || 'file-chart' => Icons.assessment_rounded,
    'route' || 'timeline' || 'history' => Icons.timeline_rounded,
    'savings' || 'coins' || 'money' || 'dollar-sign' || 'piggy-bank' => Icons.savings_rounded,
    'shield' || 'shield-alt' || 'lock' => Icons.verified_user_rounded,
    'users' || 'team' || 'people' => Icons.groups_rounded,
    'water' || 'tint' || 'droplet' => Icons.water_drop_rounded,
    'sun' || 'weather' || 'cloud-sun' => Icons.wb_sunny_rounded,
    'calendar' || 'calendar-alt' => Icons.event_note_rounded,
    'bug' || 'pest' => Icons.bug_report_rounded,
    'mobile' || 'mobile-alt' || 'phone' => Icons.smartphone_rounded,
    'map' || 'map-marked' || 'location' => Icons.map_rounded,
    'wifi-off' || 'offline' => Icons.wifi_off_rounded,
    _ => Icons.eco_rounded,
  };
}
