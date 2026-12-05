import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/motor_catalog.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/motor_listing.dart';

Future<MotorFilter?> showMotorFilterSheet(
  BuildContext context,
  MotorFilter current,
) =>
    showModalBottomSheet<MotorFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => _MotorFilterSheet(current),
    );

class _MotorFilterSheet extends StatefulWidget {
  final MotorFilter current;

  const _MotorFilterSheet(this.current);

  @override
  State<_MotorFilterSheet> createState() => _MotorFilterSheetState();
}

class _MotorFilterSheetState extends State<_MotorFilterSheet> {
  late final _brand = TextEditingController(text: widget.current.brand);
  late final _model = TextEditingController(text: widget.current.model);
  late final _engine = TextEditingController(text: widget.current.engine);
  late final _city = TextEditingController(text: widget.current.city);
  late final _minYear = _number(widget.current.minYear);
  late final _maxUsage = _number(widget.current.maxUsage);
  late final _minPrice = _number(widget.current.minPrice?.toInt());
  late final _maxPrice = _number(widget.current.maxPrice?.toInt());
  late String? _condition = widget.current.condition;
  late bool? _professional = widget.current.professional;
  late bool _negotiable = widget.current.negotiableOnly;
  late bool _photos = widget.current.withPhotos;
  late bool _video = widget.current.withVideo;

  TextEditingController _number(int? value) =>
      TextEditingController(text: value?.toString());

  @override
  void dispose() {
    for (final c in [
      _brand,
      _model,
      _engine,
      _city,
      _minYear,
      _maxUsage,
      _minPrice,
      _maxPrice,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _text(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  void _reset() {
    final nav = widget.current;
    Navigator.pop(
      context,
      MotorFilter(
        query: nav.query,
        vehicle: nav.vehicle,
        subtype: nav.subtype,
        service: nav.service,
      ),
    );
  }

  void _apply() {
    final nav = widget.current;
    Navigator.pop(
      context,
      MotorFilter(
        query: nav.query,
        vehicle: nav.vehicle,
        subtype: nav.subtype,
        service: nav.service,
        brand: _text(_brand),
        model: _text(_model),
        engine: _text(_engine),
        city: _text(_city),
        minYear: int.tryParse(_minYear.text),
        maxUsage: int.tryParse(_maxUsage.text),
        minPrice: double.tryParse(_minPrice.text),
        maxPrice: double.tryParse(_maxPrice.text),
        condition: _condition,
        professional: _professional,
        negotiableOnly: _negotiable,
        withPhotos: _photos,
        withVideo: _video,
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool number = false,
  }) =>
      TextField(
        controller: controller,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        inputFormatters:
            number ? [FilteringTextInputFormatter.digitsOnly] : null,
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

  Widget _pair(Widget a, Widget b) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Expanded(child: a),
            const SizedBox(width: 12),
            Expanded(child: b),
          ],
        ),
      );

  Widget _choices<T>(
    String label,
    Map<T?, String> options,
    T? selected,
    ValueChanged<T?> onSelected,
  ) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                for (final e in options.entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: e.key == selected,
                    showCheckmark: false,
                    selectedColor: AppTheme.primaryColor,
                    labelStyle: TextStyle(
                      color: e.key == selected
                          ? Colors.white
                          : AppTheme.textPrimaryColor,
                    ),
                    onSelected: (_) => onSelected(e.key),
                  ),
              ],
            ),
          ],
        ),
      );

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(label),
        value: value,
        onChanged: onChanged,
      );

  @override
  Widget build(BuildContext context) {
    final vehicle = MotorCatalog.vehicle(widget.current.vehicle);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            vehicle == null ? 'Filtres' : 'Filtres · ${vehicle.label}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
                  _pair(_field('Marque', _brand), _field('Modèle', _model)),
                  if (vehicle != null)
                    _pair(
                      _field(vehicle.engineLabel, _engine),
                      _field(
                        '${vehicle.usageLabel} max',
                        _maxUsage,
                        number: true,
                      ),
                    ),
                  _pair(
                    _field('Année minimum', _minYear, number: true),
                    _field('Localisation', _city),
                  ),
                  _pair(
                    _field('Prix min (FCFA)', _minPrice, number: true),
                    _field('Prix max (FCFA)', _maxPrice, number: true),
                  ),
                  _choices<String>(
                    'État',
                    {
                      null: 'Tous',
                      for (final c in MotorCatalog.conditions) c: c,
                    },
                    _condition,
                    (v) => setState(() => _condition = v),
                  ),
                  _choices<bool>(
                    'Vendeur',
                    {null: 'Tous', false: 'Particulier', true: 'Professionnel'},
                    _professional,
                    (v) => setState(() => _professional = v),
                  ),
                  _toggle(
                    'Prix négociable',
                    _negotiable,
                    (v) => setState(() => _negotiable = v),
                  ),
                  _toggle(
                    'Avec photos',
                    _photos,
                    (v) => setState(() => _photos = v),
                  ),
                  _toggle(
                    'Avec vidéo',
                    _video,
                    (v) => setState(() => _video = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _reset,
                  child: const Text('Réinitialiser'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _apply,
                  child: const Text('Appliquer'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
