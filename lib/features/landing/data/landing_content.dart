/// Content of the public landing page.
///
/// It is managed by the administrator from the Laravel panel and served by
/// `GET /api/landing`. Every section falls back to [LandingContent.defaults]
/// so the app always renders, even offline or with a partial payload.
class LandingContent {
  const LandingContent({
    required this.hero,
    required this.about,
    required this.roles,
    required this.benefits,
    required this.contact,
    this.announcement,
    this.isFallback = false,
  });

  final HeroSection hero;
  final AboutSection about;
  final CardsSection roles;
  final CardsSection benefits;
  final ContactInfo contact;
  final Announcement? announcement;

  /// True when the content comes from local defaults (API unreachable).
  final bool isFallback;

  factory LandingContent.fromJson(Map<String, dynamic> json) {
    const d = LandingContent.defaults;
    final root = _map(json['data']) ?? json;
    return LandingContent(
      hero: HeroSection.fromJson(_map(root['hero']), d.hero),
      about: AboutSection.fromJson(_map(root['about']), d.about),
      roles: CardsSection.fromJson(_map(root['roles']), d.roles),
      benefits: CardsSection.fromJson(_map(root['benefits']), d.benefits),
      contact: ContactInfo.fromJson(_map(root['contact']), d.contact),
      announcement: Announcement.tryParse(_map(root['announcement'])),
    );
  }

  LandingContent asFallback() => LandingContent(
        hero: hero,
        about: about,
        roles: roles,
        benefits: benefits,
        contact: contact,
        announcement: announcement,
        isFallback: true,
      );

  static const LandingContent defaults = LandingContent(
    hero: HeroSection(
      primaryCta: 'Comenzar Ahora',
      secondaryCta: 'Conoce Más',
      slides: [
        HeroSlide(
          title: 'Gestión Inteligente de',
          highlight: 'Cultivos',
          subtitle:
              'Potencia tu agronegocio con SIGVOS. Control integral, trazabilidad total y decisiones basadas en datos para maximizar tu productividad.',
          imageAsset: 'assets/images/hero_corn.jpg',
        ),
        HeroSlide(
          title: 'Trazabilidad total de cada',
          highlight: 'Lote',
          subtitle:
              'Registra labores, insumos y cosechas desde el campo. Conoce la historia completa de tus cultivos en un solo lugar.',
          imageAsset: 'assets/images/hero_fields.jpg',
        ),
        HeroSlide(
          title: 'Decisiones basadas en',
          highlight: 'Datos',
          subtitle:
              'Reportes de costos, rendimiento y rentabilidad en tiempo real para planificar cada temporada con confianza.',
          imageAsset: 'assets/images/hero_tech.jpg',
        ),
      ],
    ),
    about: AboutSection(
      eyebrow: 'Innovación agrícola',
      title: 'Transformamos el campo con',
      highlight: 'tecnología',
      description:
          'SIGVOS es una plataforma integral diseñada para digitalizar la gestión de tus cultivos. Desde la planificación de la siembra hasta el análisis de la cosecha, te brindamos las herramientas necesarias para optimizar recursos y aumentar la rentabilidad.',
      imageAsset: 'assets/images/seedlings.jpg',
      features: [
        FeatureItem(
          icon: 'leaf',
          title: 'Gestión Centralizada',
          description:
              'Controla todos tus lotes y variedades de cultivos desde un único panel intuitivo.',
        ),
        FeatureItem(
          icon: 'cloud-upload',
          title: 'Datos en Tiempo Real',
          description:
              'Sincronización instantánea de labores y reportes de campo, incluso en zonas de baja conectividad.',
        ),
      ],
    ),
    roles: CardsSection(
      title: 'Roles Especializados',
      subtitle:
          'El sistema se adapta a la estructura de tu equipo, brindando las herramientas exactas que cada rol necesita para brillar.',
      items: [
        FeatureItem(
          icon: 'user-tie',
          title: 'Administrador de Finca',
          description:
              'Posee la visión estratégica. Configura la finca, gestiona el personal, define los ciclos de cultivo y analiza los reportes financieros y productivos para tomar decisiones informadas.',
          bullets: [
            'Planificación de lotes y cultivos',
            'Análisis de costos y rentabilidad',
            'Generación de reportes gerenciales',
          ],
        ),
        FeatureItem(
          icon: 'tractor',
          title: 'Trabajador de Campo',
          description:
              'El motor operativo. Registra las labores diarias directamente desde el terreno, reporta novedades fitosanitarias y mantiene actualizada la bitácora de actividades del cultivo.',
          bullets: [
            'Registro rápido de labores',
            'Reporte de plagas o enfermedades',
            'Interfaz simplificada y directa',
          ],
        ),
      ],
    ),
    benefits: CardsSection(
      eyebrow: 'Beneficios',
      title: '¿Por qué elegir SIGVOS?',
      subtitle:
          'Herramientas pensadas para el productor colombiano, que convierten el trabajo de campo en información valiosa.',
      items: [
        FeatureItem(
          icon: 'chart',
          title: 'Mayor Productividad',
          description:
              'Métricas exactas de cosecha y rendimiento por lote para mejorar cada temporada.',
        ),
        FeatureItem(
          icon: 'route',
          title: 'Trazabilidad Total',
          description:
              'Historial completo de labores, insumos y responsables de cada cultivo.',
        ),
        FeatureItem(
          icon: 'savings',
          title: 'Control de Costos',
          description:
              'Conoce cuánto inviertes y cuánto ganas en cada ciclo productivo.',
        ),
        FeatureItem(
          icon: 'shield',
          title: 'Datos Protegidos',
          description:
              'Conexión segura y cifrada. Tu información agrícola siempre respaldada.',
        ),
      ],
    ),
    contact: ContactInfo(
      tagline:
          'Innovando en la gestión agrícola. Software especializado para potenciar la productividad y sostenibilidad del agro moderno.',
      email: 'sigvos.app@gmail.com',
      address: 'Vereda Palomas\nColombia',
      socials: {},
    ),
  );
}

class HeroSection {
  const HeroSection({
    required this.slides,
    required this.primaryCta,
    required this.secondaryCta,
  });

  final List<HeroSlide> slides;
  final String primaryCta;
  final String secondaryCta;

  factory HeroSection.fromJson(Map<String, dynamic>? json, HeroSection d) {
    if (json == null) return d;
    final raw = json['slides'];
    final slides = <HeroSlide>[];
    if (raw is List) {
      for (var i = 0; i < raw.length; i++) {
        final m = _map(raw[i]);
        if (m == null) continue;
        // Reuse local imagery when the admin did not upload a picture.
        final fallback = d.slides[i % d.slides.length];
        slides.add(HeroSlide.fromJson(m, fallback));
      }
    }
    return HeroSection(
      slides: slides.isEmpty ? d.slides : slides,
      primaryCta: _str(json['primary_cta']) ?? d.primaryCta,
      secondaryCta: _str(json['secondary_cta']) ?? d.secondaryCta,
    );
  }
}

class HeroSlide {
  const HeroSlide({
    required this.title,
    required this.highlight,
    required this.subtitle,
    required this.imageAsset,
    this.imageUrl,
  });

  final String title;
  final String highlight;
  final String subtitle;
  final String imageAsset;
  final String? imageUrl;

  factory HeroSlide.fromJson(Map<String, dynamic> json, HeroSlide d) => HeroSlide(
        title: _str(json['title']) ?? d.title,
        highlight: _str(json['highlight']) ?? '',
        subtitle: _str(json['subtitle']) ?? d.subtitle,
        imageUrl: _url(json['image_url']),
        imageAsset: d.imageAsset,
      );
}

class AboutSection {
  const AboutSection({
    required this.eyebrow,
    required this.title,
    required this.highlight,
    required this.description,
    required this.imageAsset,
    required this.features,
    this.imageUrl,
  });

  final String eyebrow;
  final String title;
  final String highlight;
  final String description;
  final String imageAsset;
  final String? imageUrl;
  final List<FeatureItem> features;

  factory AboutSection.fromJson(Map<String, dynamic>? json, AboutSection d) {
    if (json == null) return d;
    final features = FeatureItem.listFrom(json['features']);
    return AboutSection(
      eyebrow: _str(json['eyebrow']) ?? d.eyebrow,
      title: _str(json['title']) ?? d.title,
      highlight: _str(json['highlight']) ?? '',
      description: _str(json['description']) ?? d.description,
      imageUrl: _url(json['image_url']),
      imageAsset: d.imageAsset,
      features: features.isEmpty ? d.features : features,
    );
  }
}

/// Generic titled grid of cards (roles, benefits).
class CardsSection {
  const CardsSection({
    required this.title,
    required this.subtitle,
    required this.items,
    this.eyebrow,
  });

  final String? eyebrow;
  final String title;
  final String subtitle;
  final List<FeatureItem> items;

  factory CardsSection.fromJson(Map<String, dynamic>? json, CardsSection d) {
    if (json == null) return d;
    final items = FeatureItem.listFrom(json['items']);
    return CardsSection(
      eyebrow: _str(json['eyebrow']) ?? d.eyebrow,
      title: _str(json['title']) ?? d.title,
      subtitle: _str(json['subtitle']) ?? d.subtitle,
      items: items.isEmpty ? d.items : items,
    );
  }
}

class FeatureItem {
  const FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
    this.bullets = const [],
  });

  /// Semantic icon key, resolved by `landingIcon()` in the UI layer.
  final String icon;
  final String title;
  final String description;
  final List<String> bullets;

  static List<FeatureItem> listFrom(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final e in raw)
        if (_map(e) case final m? when _str(m['title']) != null)
          FeatureItem(
            icon: _str(m['icon']) ?? 'leaf',
            title: _str(m['title'])!,
            description: _str(m['description']) ?? '',
            bullets: m['bullets'] is List
                ? [for (final b in m['bullets'] as List) if (_str(b) != null) _str(b)!]
                : const [],
          ),
    ];
  }
}

class ContactInfo {
  const ContactInfo({
    required this.tagline,
    required this.email,
    required this.address,
    required this.socials,
    this.phone,
  });

  final String tagline;
  final String email;
  final String address;
  final String? phone;

  /// Keys: `facebook`, `instagram`, `whatsapp` → absolute URLs.
  final Map<String, String> socials;

  factory ContactInfo.fromJson(Map<String, dynamic>? json, ContactInfo d) {
    if (json == null) return d;
    final socials = <String, String>{};
    final raw = _map(json['socials']);
    raw?.forEach((k, v) {
      if (_url(v) case final url?) socials[k] = url;
    });
    return ContactInfo(
      tagline: _str(json['tagline']) ?? d.tagline,
      email: _str(json['email']) ?? d.email,
      address: _str(json['address']) ?? d.address,
      phone: _str(json['phone']),
      socials: socials,
    );
  }
}

enum AnnouncementLevel { info, success, warning }

/// Optional banner the administrator can publish on the landing page.
class Announcement {
  const Announcement({required this.message, this.level = AnnouncementLevel.info});

  final String message;
  final AnnouncementLevel level;

  static Announcement? tryParse(Map<String, dynamic>? json) {
    final message = _str(json?['message']);
    if (message == null || json?['active'] == false) return null;
    final level = AnnouncementLevel.values.firstWhere(
      (l) => l.name == json?['level'],
      orElse: () => AnnouncementLevel.info,
    );
    return Announcement(message: message, level: level);
  }
}

Map<String, dynamic>? _map(Object? v) =>
    v is Map ? v.map((k, val) => MapEntry('$k', val)) : null;

String? _str(Object? v) {
  if (v is! String) return null;
  final t = v.trim();
  return t.isEmpty ? null : t;
}

/// Only absolute http(s) URLs are accepted from the server.
String? _url(Object? v) {
  final s = _str(v);
  if (s == null) return null;
  final uri = Uri.tryParse(s);
  return (uri != null && (uri.scheme == 'https' || uri.scheme == 'http') && uri.host.isNotEmpty)
      ? s
      : null;
}
