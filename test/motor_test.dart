import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skr_univers/core/constants/motor_catalog.dart';
import 'package:skr_univers/data/models/motor_listing.dart';
import 'package:skr_univers/features/customer/presentation/pages/motor_category_page.dart';
import 'package:skr_univers/features/customer/presentation/pages/motor_listings_page.dart';
import 'package:skr_univers/features/customer/presentation/pages/motor_professionals_page.dart';
import 'package:skr_univers/features/customer/presentation/widgets/motor_quote_sheet.dart';
import 'package:skr_univers/features/merchant/presentation/widgets/motor_listing_form.dart';

Map<String, dynamic> product(
  String title,
  Map<String, dynamic>? details, {
  num price = 0,
  String merchant = 'm1',
}) =>
    {
      'id': title,
      'title': title,
      'description': '',
      'price': price,
      'images': <String>[],
      'category': MotorCatalog.category,
      'merchant_id': merchant,
      'merchant': {'business_name': 'Boutique $merchant'},
      'motor_details': details,
    };

final corolla = product(
  'Corolla',
  {
    'vehicle': 'voitures',
    'service': 'vente',
    'subtype': 'Berlines',
    'brand': 'Toyota',
    'year': 2018,
    'usage': 90000,
    'condition': 'Occasion',
    'city': 'Ouagadougou',
    'seller_type': 'Particulier',
    'negotiable': true,
    'video_url': 'https://example.com/v',
  },
  price: 6500000,
);
final garage = product(
  'Réparation toutes marques',
  {
    'vehicle': 'voitures',
    'service': 'reparation',
    'city': 'Bobo-Dioulasso',
    'seller_type': 'Garage',
    'specialty': 'Garage automobile',
  },
  merchant: 'm2',
);
final legacy = product('Ancienne annonce', null, price: 1000);

bool match(MotorFilter f, Map<String, dynamic> p) => f.matches(MotorListing(p));

Future<void> pumpPhone(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: page));
  await tester.pumpAndSettle();
}

void main() {
  final all = [corolla, garage, legacy];
  Future<List<Map<String, dynamic>>> loader() async => all;

  test('sans filtre, toutes les annonces sont visibles, même les anciennes', () {
    expect(all.every((p) => match(const MotorFilter(), p)), isTrue);
  });

  test('filtres par caractéristique', () {
    expect(match(const MotorFilter(vehicle: 'voitures'), corolla), isTrue);
    expect(match(const MotorFilter(vehicle: 'voitures'), legacy), isFalse);
    expect(match(const MotorFilter(service: 'vente'), garage), isFalse);
    expect(match(const MotorFilter(brand: 'toyo'), corolla), isTrue);
    expect(match(const MotorFilter(minYear: 2019), corolla), isFalse);
    expect(match(const MotorFilter(maxUsage: 100000), corolla), isTrue);
    expect(match(const MotorFilter(city: 'ouaga'), corolla), isTrue);
    expect(match(const MotorFilter(professional: true), garage), isTrue);
    expect(match(const MotorFilter(professional: false), garage), isFalse);
    expect(match(const MotorFilter(withVideo: true), garage), isFalse);
    expect(match(const MotorFilter(withPhotos: true), corolla), isFalse);
  });

  test('une annonce sur devis sort des fourchettes de prix', () {
    expect(match(const MotorFilter(maxPrice: 7000000), corolla), isTrue);
    expect(match(const MotorFilter(maxPrice: 7000000), garage), isFalse);
  });

  test('recherche sans accents, sur plusieurs champs', () {
    expect(match(const MotorFilter(query: 'reparation bobo'), garage), isTrue);
    expect(match(const MotorFilter(query: 'toyota 2018'), corolla), isTrue);
    expect(match(const MotorFilter(query: 'yamaha'), corolla), isFalse);
  });

  test('changer de catégorie annule le type et l’usage', () {
    const f = MotorFilter(
      vehicle: 'voitures',
      subtype: 'Berlines',
      maxUsage: 5,
      brand: 'Toyota',
    );
    final next = f.navigate(
      query: '',
      vehicle: 'engins_lourds',
      subtype: 'Berlines',
      service: null,
    );
    expect(next.subtype, isNull);
    expect(next.maxUsage, isNull);
    expect(next.brand, 'Toyota');
  });

  test('seuls les liens vidéo web sont acceptés', () {
    expect(MotorListing.parseVideoUrl('https://youtu.be/x'), isNotNull);
    expect(MotorListing.parseVideoUrl('javascript:alert(1)'), isNull);
    expect(MotorListing.parseVideoUrl('youtube'), isNull);
  });

  test('annuaire : un particulier n’est pas un professionnel', () {
    final pros = MotorProfessional.fromListings(all.map(MotorListing.new));
    expect(pros.map((p) => p.merchantId), ['m2']);
    expect(pros.single.matches('garage bobo', 'Garage automobile'), isTrue);
  });

  test('formulaire : n’enregistre que les champs utiles', () {
    final data = MotorFormData()
      ..service = MotorCatalog.service('depannage')!
      ..condition = 'Neuf'
      ..sellerType = 'Particulier'
      ..specialty = 'Dépanneur';
    expect(data.toMap(), {
      'service': 'depannage',
      'vehicle': 'motocyclettes',
      'seller_type': 'Particulier',
      'negotiable': false,
    });
    data.dispose();
  });

  test('message de devis', () {
    expect(
      buildMotorQuoteMessage(
        service: MotorCatalog.service('reparation')!,
        vehicle: MotorCatalog.vehicle('voitures')!,
        model: '',
        city: 'Ouaga',
        need: 'Freins',
      ),
      'DEMANDE DE DEVIS\nService : Réparation\nCatégorie : Voitures\n'
      'Lieu : Ouaga\nBesoin : Freins',
    );
  });

  testWidgets('accueil Moteur sur petit écran', (tester) async {
    await pumpPhone(tester, MotorCategoryPage(loader: loader));
    for (final label in ['Motocyclettes', 'Voitures', 'Engins lourds']) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Demande de devis'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filtrer par catégorie puis par état', (tester) async {
    await pumpPhone(tester, MotorListingsPage(loader: loader));
    expect(find.text('Ancienne annonce'), findsOneWidget);

    await tester.drag(find.text('Motocyclettes'), const Offset(-200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voitures'));
    await tester.pumpAndSettle();
    expect(find.text('Ancienne annonce'), findsNothing);
    expect(find.text('Sur devis'), findsOneWidget);

    await tester.tap(find.text('Filtres'));
    await tester.pumpAndSettle();
    expect(find.text('Motorisation'), findsOneWidget);
    await tester.ensureVisible(find.text('Occasion'));
    await tester.tap(find.text('Occasion'));
    await tester.tap(find.text('Appliquer'));
    await tester.pumpAndSettle();
    expect(find.text('Corolla'), findsOneWidget);
    expect(find.text('Réparation toutes marques'), findsNothing);
    expect(find.text('Filtres (1)'), findsOneWidget);
  });

  testWidgets('annuaire puis formulaire de devis', (tester) async {
    await pumpPhone(
      tester,
      MotorProfessionalsPage(forQuote: true, loader: loader),
    );
    expect(find.text('Boutique m2'), findsOneWidget);
    await tester.tap(find.text('Devis'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Envoyer la demande'));
    await tester.tap(find.text('Envoyer la demande'));
    await tester.pumpAndSettle();
    expect(find.text('Choisissez un service'), findsOneWidget);
  });
}
