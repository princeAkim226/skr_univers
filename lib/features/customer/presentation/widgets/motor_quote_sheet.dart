import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/motor_catalog.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/motor_listing.dart';
import '../../../../data/services/messaging_service.dart';

/// Texte envoyé au professionnel dans la messagerie.
String buildMotorQuoteMessage({
  required MotorService service,
  required MotorVehicle vehicle,
  required String model,
  required String city,
  required String need,
  String? listingTitle,
}) =>
    [
      'DEMANDE DE DEVIS',
      if (listingTitle != null) 'Annonce : $listingTitle',
      'Service : ${service.label}',
      'Catégorie : ${vehicle.label}',
      if (model.isNotEmpty) 'Marque / modèle : $model',
      'Lieu : $city',
      'Besoin : $need',
    ].join('\n');

/// Formulaire de devis. Envoie la demande puis ouvre la conversation.
Future<void> showMotorQuoteSheet(
  BuildContext context, {
  required String merchantId,
  required Map<String, dynamic> merchant,
  MotorListing? listing,
}) async {
  final conversationId = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => _MotorQuoteSheet(
      merchantId: merchantId,
      merchantName: merchant['business_name']?.toString() ?? 'ce professionnel',
      listing: listing,
    ),
  );
  if (conversationId == null || !context.mounted) return;
  context.push(
    '/customer/chat/$conversationId',
    extra: <String, dynamic>{'merchant_id': merchantId, 'merchant': merchant},
  );
}

class _MotorQuoteSheet extends StatefulWidget {
  final String merchantId;
  final String merchantName;
  final MotorListing? listing;

  const _MotorQuoteSheet({
    required this.merchantId,
    required this.merchantName,
    this.listing,
  });

  @override
  State<_MotorQuoteSheet> createState() => _MotorQuoteSheetState();
}

class _MotorQuoteSheetState extends State<_MotorQuoteSheet> {
  final _formKey = GlobalKey<FormState>();
  late MotorService? _service = widget.listing?.service;
  late MotorVehicle? _vehicle = widget.listing?.vehicle;
  late final _model = TextEditingController(
    text: [widget.listing?.brand, widget.listing?.model]
        .whereType<String>()
        .join(' '),
  );
  final _city = TextEditingController();
  final _need = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _model.dispose();
    _city.dispose();
    _need.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      final messaging = MessagingService();
      final conversationId = await messaging.getOrCreateConversation(
        customerId: user.id,
        merchantId: widget.merchantId,
      );
      if (conversationId == null) {
        throw Exception('Impossible de créer la conversation');
      }
      await messaging.sendMessage(
        conversationId: conversationId,
        senderId: user.id,
        receiverId: widget.merchantId,
        content: buildMotorQuoteMessage(
          service: _service!,
          vehicle: _vehicle!,
          model: _model.text.trim(),
          city: _city.text.trim(),
          need: _need.text.trim(),
          listingTitle: widget.listing?.product['title']?.toString(),
        ),
      );
      if (mounted) Navigator.pop(context, conversationId);
    } catch (e) {
      debugPrint('Envoi du devis impossible: $e');
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = 'La demande n’a pas pu être envoyée. Réessayez.';
      });
    }
  }

  InputDecoration _decoration(String label, {String? hint}) => InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );

  String? _required(String? v) =>
      v == null || v.trim().isEmpty ? 'Champ obligatoire' : null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Demande de devis',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              Text(
                'Envoyée à ${widget.merchantName} par la messagerie.',
                style: const TextStyle(color: AppTheme.textSecondaryColor),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<MotorService>(
                value: _service,
                isExpanded: true,
                decoration: _decoration('Service'),
                items: [
                  for (final s in MotorCatalog.services)
                    DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: (v) => setState(() => _service = v),
                validator: (v) => v == null ? 'Choisissez un service' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<MotorVehicle>(
                value: _vehicle,
                isExpanded: true,
                decoration: _decoration('Catégorie'),
                items: [
                  for (final v in MotorCatalog.vehicles)
                    DropdownMenuItem(value: v, child: Text(v.label)),
                ],
                onChanged: (v) => setState(() => _vehicle = v),
                validator: (v) => v == null ? 'Choisissez une catégorie' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _model,
                decoration: _decoration('Marque / modèle (optionnel)'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _city,
                decoration: _decoration('Lieu', hint: 'Ville, quartier'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _need,
                minLines: 3,
                maxLines: 5,
                decoration: _decoration(
                  'Votre besoin',
                  hint: 'Panne, durée de location, date souhaitée…',
                ),
                validator: _required,
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: const TextStyle(color: AppTheme.errorColor),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                ),
                onPressed: _sending ? null : _send,
                child: Text(_sending ? 'Envoi…' : 'Envoyer la demande'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
