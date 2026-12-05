import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/motor_catalog.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/motor_listing.dart';
import '../../../../data/services/product_service.dart';
import '../widgets/motor_widgets.dart';

/// Accueil de la rubrique Moteur : recherche, catégories et services.
class MotorCategoryPage extends StatefulWidget {
  final MotorLoader? loader;

  const MotorCategoryPage({super.key, this.loader});

  @override
  State<MotorCategoryPage> createState() => _MotorCategoryPageState();
}

class _MotorCategoryPageState extends State<MotorCategoryPage> {
  final _searchCtrl = TextEditingController();
  List<MotorListing> _recent = [];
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
        _recent = products.take(6).map(MotorListing.new).toList();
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

  void _openListings({String? vehicle, String? service, String? query}) {
    final params = {
      if (vehicle != null) 'vehicle': vehicle,
      if (service != null) 'service': service,
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
    };
    context.push(
      Uri(
        path: '/customer/motor/listings',
        queryParameters: params.isEmpty ? null : params,
      ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: motorAppBar('Moteur'),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            MotorSearchField(
              controller: _searchCtrl,
              hint: 'Véhicule, pièce, service, marque…',
              onSubmitted: (value) => _openListings(query: value),
            ),
            const SizedBox(height: 24),
            const MotorSectionTitle('Catégories'),
            Row(
              children: [
                for (final (i, v) in MotorCatalog.vehicles.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: _VehicleTile(
                      vehicle: v,
                      onTap: () => _openListings(vehicle: v.id),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),
            const MotorSectionTitle('Explorer les services'),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 140,
                mainAxisExtent: 104,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              children: [
                for (final s in MotorCatalog.services)
                  _ServiceTile(
                    icon: s.icon,
                    label: s.id == 'vente' ? 'Acheter / Vendre' : s.label,
                    onTap: () => _openListings(service: s.id),
                  ),
                _ServiceTile(
                  icon: Icons.engineering_outlined,
                  label: 'Professionnels',
                  onTap: () => context.push('/customer/motor/professionals'),
                ),
                _ServiceTile(
                  icon: Icons.request_quote_outlined,
                  label: 'Demande de devis',
                  highlighted: true,
                  onTap: () =>
                      context.push('/customer/motor/professionals?devis=1'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(child: MotorSectionTitle('Annonces récentes')),
                TextButton(
                  onPressed: () => _openListings(),
                  child: const Text('Tout voir'),
                ),
              ],
            ),
            _buildRecent(),
          ],
        ),
      ),
    );
  }

  Widget _buildRecent() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_failed) {
      return MotorMessage(
        icon: Icons.cloud_off,
        title: 'Annonces indisponibles',
        subtitle: 'Vérifiez votre connexion puis réessayez.',
        actionLabel: 'Réessayer',
        onAction: _load,
      );
    }
    if (_recent.isEmpty) {
      return const MotorMessage(
        icon: Icons.directions_car,
        title: 'Aucune annonce pour le moment',
        subtitle: 'Les nouvelles annonces apparaîtront ici.',
      );
    }
    return MotorProductGrid(listings: _recent, shrinkWrap: true);
  }
}

class _VehicleTile extends StatelessWidget {
  final MotorVehicle vehicle;
  final VoidCallback onTap;

  const _VehicleTile({required this.vehicle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.primaryColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 4),
          child: Column(
            children: [
              Icon(vehicle.icon, color: Colors.white, size: 34),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  vehicle.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  const _ServiceTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted ? const Color(0xFFE8F5E9) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: highlighted ? AppTheme.primaryColor : const Color(0xFFE6EEE6),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppTheme.primaryColor, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
