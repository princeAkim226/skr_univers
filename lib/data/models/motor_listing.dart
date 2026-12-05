import '../../core/constants/motor_catalog.dart';
import '../../core/utils/number_utils.dart';

/// Lecture typée d'un produit de la rubrique Moteur (`products.motor_details`).
class MotorListing {
  final Map<String, dynamic> product;
  final Map<String, dynamic> _details;

  MotorListing(this.product)
      : _details = product['motor_details'] is Map
            ? Map<String, dynamic>.from(product['motor_details'] as Map)
            : const {};

  String? _text(String key) {
    final value = _details[key]?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }

  MotorVehicle? get vehicle => MotorCatalog.vehicle(_text('vehicle'));
  MotorService? get service => MotorCatalog.service(_text('service'));
  String? get subtype => _text('subtype');
  String? get brand => _text('brand');
  String? get model => _text('model');
  String? get engine => _text('engine');
  int? get year => int.tryParse(_text('year') ?? '');
  int? get usage => int.tryParse(_text('usage') ?? '');
  String? get condition => _text('condition');
  String? get city => _text('city');
  String? get sellerType => _text('seller_type');
  String? get specialty => _text('specialty');
  bool get negotiable => _details['negotiable'] == true;

  /// Uniquement les liens web : la valeur est saisie par un tiers.
  Uri? get videoUrl => parseVideoUrl(_text('video_url'));

  static Uri? parseVideoUrl(String? value) {
    final uri = Uri.tryParse(value?.trim() ?? '');
    if (uri == null || uri.host.isEmpty) return null;
    return uri.scheme == 'https' || uri.scheme == 'http' ? uri : null;
  }

  double get price => NumberUtils.toDouble(product['price']);
  bool get hasPhotos => (product['images'] as List?)?.isNotEmpty ?? false;
  bool get isProfessional =>
      sellerType != null && sellerType != MotorCatalog.individual;

  Map<String, dynamic> get merchant => product['merchant'] is Map
      ? Map<String, dynamic>.from(product['merchant'] as Map)
      : const {};

  /// Caractéristiques à afficher sur la fiche, dans l'ordre.
  List<(String, String)> get specs => [
        if (service != null) ('Type d’annonce', service!.label),
        if (vehicle != null) ('Catégorie', vehicle!.label),
        if (subtype != null) ('Type', subtype!),
        if (brand != null) ('Marque', brand!),
        if (model != null) ('Modèle', model!),
        if (engine != null) (vehicle?.engineLabel ?? 'Motorisation', engine!),
        if (year != null) ('Année', '$year'),
        if (usage != null)
          (
            vehicle?.usageLabel ?? 'Kilométrage',
            '$usage ${vehicle?.usageUnit ?? 'km'}',
          ),
        if (condition != null) ('État', condition!),
        if (city != null) ('Localisation', city!),
        if (sellerType != null) ('Annonceur', sellerType!),
        if (specialty != null) ('Spécialité', specialty!),
        if (negotiable) ('Prix', 'Négociable'),
      ];

  String get searchText => normalize([
        product['title'],
        product['description'],
        product['address'],
        merchant['business_name'],
        ...specs.map((s) => s.$2),
        service?.description,
      ].whereType<Object>().join(' '));

  static const _accents = {
    'à': 'a', 'â': 'a', 'ä': 'a', 'ç': 'c', 'é': 'e', 'è': 'e', 'ê': 'e',
    'ë': 'e', 'î': 'i', 'ï': 'i', 'ô': 'o', 'ö': 'o', 'ù': 'u', 'û': 'u',
    'ü': 'u', '’': "'",
  };

  static String normalize(String value) => value
      .toLowerCase()
      .split('')
      .map((c) => _accents[c] ?? c)
      .join()
      .trim();
}

/// Critères de recherche de la rubrique Moteur. `null` = pas de filtre.
class MotorFilter {
  final String query;
  final String? vehicle;
  final String? subtype;
  final String? service;
  final String? brand;
  final String? model;
  final String? engine;
  final int? minYear;
  final int? maxUsage;
  final String? condition;
  final double? minPrice;
  final double? maxPrice;
  final String? city;

  /// `true` = professionnel, `false` = particulier.
  final bool? professional;
  final bool negotiableOnly;
  final bool withPhotos;
  final bool withVideo;

  const MotorFilter({
    this.query = '',
    this.vehicle,
    this.subtype,
    this.service,
    this.brand,
    this.model,
    this.engine,
    this.minYear,
    this.maxUsage,
    this.condition,
    this.minPrice,
    this.maxPrice,
    this.city,
    this.professional,
    this.negotiableOnly = false,
    this.withPhotos = false,
    this.withVideo = false,
  });

  /// Même filtres détaillés, avec une autre navigation (recherche, catégorie,
  /// service). Changer de catégorie annule les critères qui lui sont propres.
  MotorFilter navigate({
    required String query,
    required String? vehicle,
    required String? subtype,
    required String? service,
  }) {
    final sameVehicle = vehicle == this.vehicle;
    return MotorFilter(
      query: query,
      vehicle: vehicle,
      subtype: sameVehicle ? subtype : null,
      service: service,
      brand: brand,
      model: model,
      engine: sameVehicle ? engine : null,
      minYear: minYear,
      maxUsage: sameVehicle ? maxUsage : null,
      condition: condition,
      minPrice: minPrice,
      maxPrice: maxPrice,
      city: city,
      professional: professional,
      negotiableOnly: negotiableOnly,
      withPhotos: withPhotos,
      withVideo: withVideo,
    );
  }

  /// Nombre de filtres détaillés actifs (hors recherche et navigation).
  int get detailCount => [
        brand != null,
        model != null,
        engine != null,
        minYear != null,
        maxUsage != null,
        condition != null,
        minPrice != null,
        maxPrice != null,
        city != null,
        professional != null,
        negotiableOnly,
        withPhotos,
        withVideo,
      ].where((active) => active).length;

  static bool _contains(String? value, String? wanted) =>
      wanted == null ||
      MotorListing.normalize(value ?? '')
          .contains(MotorListing.normalize(wanted));

  bool matches(MotorListing l) {
    if (vehicle != null && l.vehicle?.id != vehicle) return false;
    if (subtype != null && l.subtype != subtype) return false;
    if (service != null && l.service?.id != service) return false;
    if (!_contains(l.brand, brand)) return false;
    if (!_contains(l.model, model)) return false;
    if (!_contains(l.engine, engine)) return false;
    if (minYear != null && (l.year == null || l.year! < minYear!)) return false;
    if (maxUsage != null && (l.usage == null || l.usage! > maxUsage!)) {
      return false;
    }
    if (condition != null && l.condition != condition) return false;
    // Un prix à 0 signifie « sur devis » : hors de toute fourchette de prix.
    if ((minPrice != null || maxPrice != null) && l.price <= 0) return false;
    if (minPrice != null && l.price < minPrice!) return false;
    if (maxPrice != null && l.price > maxPrice!) return false;
    if (!_contains('${l.city ?? ''} ${l.product['address'] ?? ''}', city)) {
      return false;
    }
    if (professional != null &&
        (l.sellerType == null || l.isProfessional != professional)) {
      return false;
    }
    if (negotiableOnly && !l.negotiable) return false;
    if (withPhotos && !l.hasPhotos) return false;
    if (withVideo && l.videoUrl == null) return false;

    final words = MotorListing.normalize(query).split(RegExp(r'\s+'));
    final text = l.searchText;
    return words.every(text.contains);
  }
}

/// Professionnel déduit de ses annonces dans la rubrique Moteur.
class MotorProfessional {
  final String merchantId;
  final Map<String, dynamic> merchant;
  final Set<String> types = {};
  final Set<String> specialties = {};
  final Set<String> services = {};
  final Set<String> cities = {};
  int listingCount = 0;

  MotorProfessional(this.merchantId, this.merchant);

  String get name =>
      merchant['business_name']?.toString().trim().isNotEmpty == true
          ? merchant['business_name'].toString().trim()
          : 'Professionnel';

  String? get phone {
    final value = merchant['business_phone']?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }

  bool matches(String query, String? specialty) {
    if (specialty != null && !specialties.contains(specialty)) return false;
    final text = MotorListing.normalize(
      [name, ...types, ...specialties, ...services, ...cities].join(' '),
    );
    return MotorListing.normalize(query)
        .split(RegExp(r'\s+'))
        .every(text.contains);
  }

  static List<MotorProfessional> fromListings(Iterable<MotorListing> listings) {
    final byId = <String, MotorProfessional>{};
    for (final l in listings) {
      final id = l.product['merchant_id']?.toString() ?? '';
      if (id.isEmpty || !l.isProfessional) continue;
      final pro = byId.putIfAbsent(id, () => MotorProfessional(id, l.merchant));
      pro.listingCount++;
      pro.types.add(l.sellerType!);
      if (l.specialty != null) pro.specialties.add(l.specialty!);
      if (l.service != null) pro.services.add(l.service!.label);
      if (l.city != null) pro.cities.add(l.city!);
    }
    return byId.values.toList();
  }
}
