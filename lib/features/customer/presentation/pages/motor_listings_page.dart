import 'package:flutter/material.dart';
import '../../../../core/constants/motor_catalog.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/motor_listing.dart';
import '../../../../data/services/product_service.dart';
import '../widgets/motor_filter_sheet.dart';
import '../widgets/motor_widgets.dart';

/// Annonces Moteur filtrées par catégorie, service et critères détaillés.
class MotorListingsPage extends StatefulWidget {
  final String? initialVehicle;
  final String? initialService;
  final String initialQuery;
  final MotorLoader? loader;

  const MotorListingsPage({
    super.key,
    this.initialVehicle,
    this.initialService,
    this.initialQuery = '',
    this.loader,
  });

  @override
  State<MotorListingsPage> createState() => _MotorListingsPageState();
}

class _MotorListingsPageState extends State<MotorListingsPage> {
  late final _searchCtrl = TextEditingController(text: widget.initialQuery);
  late MotorFilter _filter = MotorFilter(
    query: widget.initialQuery,
    vehicle: MotorCatalog.vehicle(widget.initialVehicle)?.id,
    service: MotorCatalog.service(widget.initialService)?.id,
  );
  List<MotorListing> _all = [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final products =
          await (widget.loader ?? ProductService().getMotorProducts)();
      if (!mounted) return;
      setState(() {
        _all = products.map(MotorListing.new).toList();
        _loading = false;
      });
    } catch (e) {
      debugPrint('Annonces Moteur indisponibles: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _navigate({
    required String? vehicle,
    required String? subtype,
    required String? service,
  }) {
    setState(() {
      _filter = _filter.navigate(
        query: _searchCtrl.text,
        vehicle: vehicle,
        subtype: subtype,
        service: service,
      );
    });
  }

  Future<void> _openFilters() async {
    final result = await showMotorFilterSheet(context, _filter);
    if (result != null && mounted) setState(() => _filter = result);
  }

  @override
  Widget build(BuildContext context) {
    final f = _filter;
    final vehicle = MotorCatalog.vehicle(f.vehicle);
    final service = MotorCatalog.service(f.service);
    final results = _all.where(f.matches).toList();
    final count = f.detailCount;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: motorAppBar(
        service?.label ?? vehicle?.label ?? 'Annonces Moteur',
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: MotorSearchField(
                    controller: _searchCtrl,
                    hint: 'Marque, modèle, pièce…',
                    onChanged: (_) => _navigate(
                      vehicle: f.vehicle,
                      subtype: f.subtype,
                      service: f.service,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: _openFilters,
                  icon: const Icon(Icons.tune, size: 18),
                  label: Text(count == 0 ? 'Filtres' : 'Filtres ($count)'),
                ),
              ],
            ),
          ),
          _ChipRow(
            options: {for (final v in MotorCatalog.vehicles) v.id: v.label},
            allLabel: 'Toutes catégories',
            selected: f.vehicle,
            onSelected: (id) =>
                _navigate(vehicle: id, subtype: f.subtype, service: f.service),
          ),
          if (vehicle != null)
            _ChipRow(
              key: ValueKey(vehicle.id),
              options: {for (final t in vehicle.subtypes) t: t},
              allLabel: 'Tous types',
              selected: f.subtype,
              onSelected: (t) =>
                  _navigate(vehicle: f.vehicle, subtype: t, service: f.service),
            ),
          _ChipRow(
            options: {for (final s in MotorCatalog.services) s.id: s.label},
            allLabel: 'Tous services',
            selected: f.service,
            onSelected: (id) =>
                _navigate(vehicle: f.vehicle, subtype: f.subtype, service: id),
          ),
          Expanded(child: _buildResults(results)),
        ],
      ),
    );
  }

  Widget _buildResults(List<MotorListing> results) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_failed) {
      return Center(
        child: SingleChildScrollView(
          child: MotorMessage(
            icon: Icons.cloud_off,
            title: 'Annonces indisponibles',
            subtitle: 'Vérifiez votre connexion puis réessayez.',
            actionLabel: 'Réessayer',
            onAction: _load,
          ),
        ),
      );
    }
    if (results.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: MotorMessage(
            icon: Icons.search_off,
            title: 'Aucune annonce trouvée',
            subtitle: 'Essayez d’élargir votre recherche.',
            actionLabel: 'Tout effacer',
            onAction: () {
              _searchCtrl.clear();
              setState(() => _filter = const MotorFilter());
            },
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: MotorProductGrid(
        listings: results,
        padding: const EdgeInsets.all(16),
      ),
    );
  }
}

class _ChipRow extends StatelessWidget {
  final Map<String, String> options;
  final String allLabel;
  final String? selected;
  final ValueChanged<String?> onSelected;

  const _ChipRow({
    super.key,
    required this.options,
    required this.allLabel,
    required this.selected,
    required this.onSelected,
  });

  Widget _chip(String label, String? value) {
    final active = selected == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        showCheckmark: false,
        selectedColor: AppTheme.primaryColor,
        backgroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFFD5E3D5)),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: active ? Colors.white : AppTheme.textPrimaryColor,
        ),
        onSelected: (_) => onSelected(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 46,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            _chip(allLabel, null),
            for (final e in options.entries) _chip(e.value, e.key),
          ],
        ),
      );
}
