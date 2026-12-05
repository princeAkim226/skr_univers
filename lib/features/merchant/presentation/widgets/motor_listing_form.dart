import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/motor_catalog.dart';
import '../../../../data/models/motor_listing.dart';

/// Valeurs saisies dans [MotorListingForm].
class MotorFormData {
  MotorService service = MotorCatalog.services.first;
  MotorVehicle vehicle = MotorCatalog.vehicles.first;
  String? subtype;
  String? condition;
  String? sellerType;
  String? specialty;
  bool negotiable = false;
  final brand = TextEditingController();
  final model = TextEditingController();
  final engine = TextEditingController();
  final year = TextEditingController();
  final usage = TextEditingController();
  final city = TextEditingController();
  final videoUrl = TextEditingController();

  void dispose() {
    for (final c in [brand, model, engine, year, usage, city, videoUrl]) {
      c.dispose();
    }
  }

  /// Contenu de `products.motor_details`, sans les champs vides.
  Map<String, dynamic> toMap() {
    final isPro = sellerType != null && sellerType != MotorCatalog.individual;
    final values = <String, dynamic>{
      'service': service.id,
      'vehicle': vehicle.id,
      'subtype': subtype,
      'condition': service.hasCondition ? condition : null,
      'seller_type': sellerType,
      'specialty': isPro ? specialty : null,
      'negotiable': negotiable,
      'brand': brand.text.trim(),
      'model': model.text.trim(),
      'engine': engine.text.trim(),
      'year': int.tryParse(year.text.trim()),
      'usage': int.tryParse(usage.text.trim()),
      'city': city.text.trim(),
      'video_url': videoUrl.text.trim(),
    };
    return values..removeWhere((_, v) => v == null || v == '');
  }
}

typedef MotorFieldDecoration = InputDecoration Function({
  required String label,
  required IconData icon,
  String? hint,
});

/// Champs propres à une annonce de la rubrique Moteur.
class MotorListingForm extends StatelessWidget {
  final MotorFormData data;
  final MotorFieldDecoration decoration;

  /// Appelé après chaque choix, pour reconstruire le formulaire parent.
  final VoidCallback onChanged;

  const MotorListingForm({
    super.key,
    required this.data,
    required this.decoration,
    required this.onChanged,
  });

  Widget _dropdown<T>({
    required String label,
    required IconData icon,
    required T? value,
    required Map<T, String> options,
    required ValueChanged<T?> onSelected,
    bool required = false,
    Key? key,
  }) =>
      DropdownButtonFormField<T>(
        key: key,
        value: value,
        isExpanded: true,
        decoration: decoration(
          label: label,
          icon: icon,
          hint: required ? null : 'Optionnel',
        ),
        items: [
          for (final e in options.entries)
            DropdownMenuItem(
              value: e.key,
              child: Text(e.value, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (v) {
          onSelected(v);
          onChanged();
        },
        validator: required ? (v) => v == null ? '$label requis' : null : null,
      );

  Widget _text(
    String label,
    IconData icon,
    TextEditingController controller, {
    String? hint = 'Optionnel',
    bool digits = false,
    TextInputType? keyboardType,
    FormFieldValidator<String>? validator,
  }) =>
      TextFormField(
        controller: controller,
        keyboardType: digits ? TextInputType.number : keyboardType,
        inputFormatters:
            digits ? [FilteringTextInputFormatter.digitsOnly] : null,
        decoration: decoration(label: label, icon: icon, hint: hint),
        validator: validator,
      );

  String? _validateYear(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final year = int.tryParse(text);
    return year == null || year < 1900 || year > DateTime.now().year + 1
        ? 'Année invalide'
        : null;
  }

  String? _validateVideo(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty || MotorListing.parseVideoUrl(text) != null) return null;
    return 'Lien invalide (doit commencer par https://)';
  }

  @override
  Widget build(BuildContext context) {
    final isPro = data.sellerType != null &&
        data.sellerType != MotorCatalog.individual;
    final fields = <Widget>[
      _dropdown<MotorService>(
        label: 'Type d’annonce',
        icon: Icons.sell_outlined,
        value: data.service,
        options: {for (final s in MotorCatalog.services) s: s.label},
        onSelected: (v) => data.service = v ?? data.service,
        required: true,
      ),
      _dropdown<MotorVehicle>(
        label: 'Catégorie de véhicule',
        icon: data.vehicle.icon,
        value: data.vehicle,
        options: {for (final v in MotorCatalog.vehicles) v: v.label},
        onSelected: (v) {
          if (v == null || v == data.vehicle) return;
          data.vehicle = v;
          data.subtype = null;
        },
        required: true,
      ),
      _dropdown<String>(
        key: ValueKey('subtype-${data.vehicle.id}'),
        label: 'Type de véhicule',
        icon: Icons.list_alt_outlined,
        value: data.subtype,
        options: {for (final t in data.vehicle.subtypes) t: t},
        onSelected: (v) => data.subtype = v,
        // Un garage ou un dépanneur intervient souvent sur plusieurs types.
        required: data.service.id == 'vente',
      ),
      _text('Marque', Icons.branding_watermark_outlined, data.brand),
      _text('Modèle', Icons.label_outline, data.model),
      _text(data.vehicle.engineLabel, Icons.speed_outlined, data.engine),
      _text(
        'Année',
        Icons.calendar_today_outlined,
        data.year,
        digits: true,
        validator: _validateYear,
      ),
      _text(
        '${data.vehicle.usageLabel} (${data.vehicle.usageUnit})',
        Icons.av_timer,
        data.usage,
        digits: true,
      ),
      if (data.service.hasCondition)
        _dropdown<String>(
          key: const ValueKey('condition'),
          label: 'État',
          icon: Icons.verified_outlined,
          value: data.condition,
          options: {for (final c in MotorCatalog.conditions) c: c},
          onSelected: (v) => data.condition = v,
          required: true,
        ),
      _text(
        'Ville / localisation',
        Icons.location_city_outlined,
        data.city,
        hint: 'Ex : Ouagadougou',
        validator: (v) =>
            v == null || v.trim().isEmpty ? 'Localisation requise' : null,
      ),
      _dropdown<String>(
        key: const ValueKey('seller'),
        label: 'Vous êtes',
        icon: Icons.badge_outlined,
        value: data.sellerType,
        options: {for (final t in MotorCatalog.sellerTypes) t: t},
        onSelected: (v) => data.sellerType = v,
        required: true,
      ),
      if (isPro)
        _dropdown<String>(
          key: const ValueKey('specialty'),
          label: 'Spécialité',
          icon: Icons.engineering_outlined,
          value: data.specialty,
          options: {for (final s in MotorCatalog.specialties) s: s},
          onSelected: (v) => data.specialty = v,
        ),
      _text(
        'Lien vidéo',
        Icons.videocam_outlined,
        data.videoUrl,
        hint: 'Optionnel : YouTube, TikTok…',
        keyboardType: TextInputType.url,
        validator: _validateVideo,
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Prix négociable'),
        value: data.negotiable,
        onChanged: (v) {
          data.negotiable = v;
          onChanged();
        },
      ),
    ];

    return Column(
      children: [
        for (final (i, field) in fields.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          field,
        ],
      ],
    );
  }
}
