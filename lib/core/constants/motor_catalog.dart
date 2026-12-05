import 'package:flutter/material.dart';

/// Nomenclature de la rubrique Moteur (catégories, services, prestataires).
///
/// Les `id` sont enregistrés en base dans `products.motor_details` :
/// ne pas les renommer. Les libellés peuvent changer librement.
class MotorVehicle {
  final String id;
  final String label;
  final IconData icon;
  final List<String> subtypes;

  /// Cylindrée, motorisation ou puissance selon la catégorie.
  final String engineLabel;

  /// Kilométrage ou heures de travail selon la catégorie.
  final String usageLabel;
  final String usageUnit;

  const MotorVehicle({
    required this.id,
    required this.label,
    required this.icon,
    required this.subtypes,
    required this.engineLabel,
    required this.usageLabel,
    required this.usageUnit,
  });
}

class MotorService {
  final String id;
  final String label;
  final String description;
  final IconData icon;

  /// Le prix est obligatoire (sinon l'annonce peut être « sur devis »).
  final bool priceRequired;

  /// L'annonce porte sur un bien qui peut être neuf ou d'occasion.
  final bool hasCondition;

  /// Article vendable au panier, avec un stock.
  final bool isStockItem;

  const MotorService({
    required this.id,
    required this.label,
    required this.description,
    required this.icon,
    this.priceRequired = false,
    this.hasCondition = false,
    this.isStockItem = false,
  });
}

class MotorCatalog {
  MotorCatalog._();

  static const String category = 'Moteurs';

  static const List<MotorVehicle> vehicles = [
    MotorVehicle(
      id: 'motocyclettes',
      label: 'Motocyclettes',
      icon: Icons.two_wheeler,
      engineLabel: 'Cylindrée',
      usageLabel: 'Kilométrage',
      usageUnit: 'km',
      subtypes: [
        'Motos sportives',
        'Motos routières',
        'Motos urbaines',
        'Scooters',
        'Tricycles',
        'Motos électriques',
        'Motos tout-terrain',
        'Motos professionnelles',
      ],
    ),
    MotorVehicle(
      id: 'voitures',
      label: 'Voitures',
      icon: Icons.directions_car,
      engineLabel: 'Motorisation',
      usageLabel: 'Kilométrage',
      usageUnit: 'km',
      subtypes: [
        'Berlines',
        'SUV et 4x4',
        'Pick-up',
        'Coupés et voitures sportives',
        'Citadines',
        'Monospaces',
        'Minibus',
        'Voitures électriques et hybrides',
        'Véhicules utilitaires',
        'Bus et autocars',
      ],
    ),
    MotorVehicle(
      id: 'engins_lourds',
      label: 'Engins lourds',
      icon: Icons.agriculture,
      engineLabel: 'Puissance',
      usageLabel: 'Heures de travail',
      usageUnit: 'h',
      subtypes: [
        'Pelles mécaniques',
        'Bulldozers',
        'Chargeuses',
        'Niveleuses',
        'Grues',
        'Camions-bennes',
        'Camions-citernes',
        'Tracteurs agricoles',
        'Moissonneuses',
        'Compacteurs',
        'Chariots élévateurs',
        'Remorques et semi-remorques',
      ],
    ),
  ];

  static const List<MotorService> services = [
    MotorService(
      id: 'vente',
      label: 'Vente',
      description: 'Véhicules neufs et d’occasion',
      icon: Icons.sell_outlined,
      priceRequired: true,
      hasCondition: true,
    ),
    MotorService(
      id: 'location',
      label: 'Location',
      description: 'Courte et longue durée',
      icon: Icons.key_outlined,
      hasCondition: true,
    ),
    MotorService(
      id: 'location_chauffeur',
      label: 'Location avec chauffeur',
      description: 'Véhicule ou engin avec conducteur',
      icon: Icons.airline_seat_recline_normal,
    ),
    MotorService(
      id: 'commande',
      label: 'Achat sur commande',
      description: 'Recherche d’un modèle ou d’un équipement précis',
      icon: Icons.manage_search,
    ),
    MotorService(
      id: 'reparation',
      label: 'Réparation',
      description: 'Mécanique, électricité, électronique et carrosserie',
      icon: Icons.build_outlined,
    ),
    MotorService(
      id: 'entretien',
      label: 'Entretien',
      description: 'Vidange, révision, diagnostic et contrôle',
      icon: Icons.oil_barrel_outlined,
    ),
    MotorService(
      id: 'depannage',
      label: 'Dépannage',
      description: 'Intervention sur place, remorquage et assistance',
      icon: Icons.car_crash_outlined,
    ),
    MotorService(
      id: 'pieces',
      label: 'Pièces détachées',
      description: 'Pièces neuves et d’occasion',
      icon: Icons.settings_outlined,
      priceRequired: true,
      hasCondition: true,
      isStockItem: true,
    ),
    MotorService(
      id: 'accessoires',
      label: 'Accessoires',
      description: 'Pneus, jantes, équipements et accessoires',
      icon: Icons.tire_repair,
      priceRequired: true,
      hasCondition: true,
      isStockItem: true,
    ),
    MotorService(
      id: 'transport',
      label: 'Transport',
      description: 'Transport de véhicules, motos et engins',
      icon: Icons.local_shipping_outlined,
    ),
  ];

  static const List<String> conditions = ['Neuf', 'Occasion'];

  static const String individual = 'Particulier';

  static const List<String> sellerTypes = [
    individual,
    'Garage',
    'Concessionnaire',
    'Loueur',
    'Entreprise',
    'Prestataire',
  ];

  static const List<String> specialties = [
    'Garage automobile',
    'Mécanicien moto',
    'Électricien automobile',
    'Climatisation',
    'Carrossier',
    'Peintre',
    'Diagnostic',
    'Vendeur de pièces et accessoires',
    'Loueur de véhicules',
    'Loueur d’engins lourds',
    'Dépanneur',
    'Remorqueur',
    'Chauffeur professionnel',
    'Maintenance et réparation d’engins',
  ];

  static MotorVehicle? vehicle(String? id) {
    for (final v in vehicles) {
      if (v.id == id) return v;
    }
    return null;
  }

  static MotorService? service(String? id) {
    for (final s in services) {
      if (s.id == id) return s;
    }
    return null;
  }
}
