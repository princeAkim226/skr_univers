import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/motor_catalog.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/motor_listing.dart';
import '../../../../data/services/product_service.dart';
import '../widgets/motor_quote_sheet.dart';
import '../widgets/motor_widgets.dart';

/// Annuaire des professionnels, construit à partir de leurs annonces Moteur.
class MotorProfessionalsPage extends StatefulWidget {
  /// Ouvert depuis « Demande de devis » : on choisit d'abord le prestataire.
  final bool forQuote;
  final MotorLoader? loader;

  const MotorProfessionalsPage({super.key, this.forQuote = false, this.loader});

  @override
  State<MotorProfessionalsPage> createState() => _MotorProfessionalsPageState();
}

class _MotorProfessionalsPageState extends State<MotorProfessionalsPage> {
  final _searchCtrl = TextEditingController();
  List<MotorProfessional> _all = [];
  String? _specialty;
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
        _all = MotorProfessional.fromListings(products.map(MotorListing.new));
        _loading = false;
      });
    } catch (e) {
      debugPrint('Professionnels indisponibles: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final results =
        _all.where((p) => p.matches(_searchCtrl.text, _specialty)).toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: motorAppBar(
        widget.forQuote ? 'Demande de devis' : 'Professionnels',
      ),
      body: Column(
        children: [
          if (widget.forQuote)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                'Choisissez le professionnel à qui envoyer votre demande.',
                style: TextStyle(color: AppTheme.textSecondaryColor),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: MotorSearchField(
              controller: _searchCtrl,
              hint: 'Nom, métier, ville…',
              onChanged: (_) => setState(() {}),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String?>(
              value: _specialty,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Spécialité',
                filled: true,
                fillColor: Colors.white,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('Toutes les spécialités'),
                ),
                for (final s in MotorCatalog.specialties)
                  DropdownMenuItem(value: s, child: Text(s)),
              ],
              onChanged: (v) => setState(() => _specialty = v),
            ),
          ),
          Expanded(child: _buildResults(results)),
        ],
      ),
    );
  }

  Widget _buildResults(List<MotorProfessional> results) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_failed || results.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: MotorMessage(
            icon: _failed ? Icons.cloud_off : Icons.engineering_outlined,
            title: _failed
                ? 'Professionnels indisponibles'
                : 'Aucun professionnel trouvé',
            subtitle: _failed
                ? 'Vérifiez votre connexion puis réessayez.'
                : 'Essayez une autre spécialité ou une autre ville.',
            actionLabel: _failed ? 'Réessayer' : null,
            onAction: _load,
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: results.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _ProfessionalCard(results[i]),
      ),
    );
  }
}

class _ProfessionalCard extends StatelessWidget {
  final MotorProfessional pro;

  const _ProfessionalCard(this.pro);

  Future<void> _call(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(Uri(scheme: 'tel', path: pro.phone));
    } catch (_) {
      // Pas d'application téléphone : on affiche le numéro.
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Téléphone : ${pro.phone}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = pro.merchant['business_image']?.toString() ?? '';
    final activity =
        (pro.specialties.isEmpty ? pro.types : pro.specialties).join(' · ');

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE6EEE6)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/customer/merchant/${pro.merchantId}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFFE8F5E9),
                    foregroundImage: image.isEmpty ? null : NetworkImage(image),
                    onForegroundImageError: image.isEmpty ? null : (_, __) {},
                    child: const Icon(
                      Icons.engineering_outlined,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                pro.name,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (pro.merchant['is_verified'] == true)
                              const Padding(
                                padding: EdgeInsets.only(left: 4),
                                child: Icon(
                                  Icons.verified,
                                  size: 16,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                          ],
                        ),
                        Text(activity, style: const TextStyle(fontSize: 13)),
                        Text(
                          [
                            if (pro.cities.isNotEmpty) pro.cities.join(', '),
                            '${pro.listingCount} annonce'
                                '${pro.listingCount > 1 ? 's' : ''}',
                          ].join(' · '),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (pro.phone != null) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _call(context),
                        icon: const Icon(Icons.phone, size: 18),
                        label: const Text('Appeler'),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => showMotorQuoteSheet(
                        context,
                        merchantId: pro.merchantId,
                        merchant: pro.merchant,
                      ),
                      icon: const Icon(Icons.request_quote_outlined, size: 18),
                      label: const Text('Devis'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
