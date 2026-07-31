import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:valence_mobile/core/theme/app_theme.dart';
import 'package:valence_mobile/features/maps/domain/nearby_location.dart';
import 'package:valence_mobile/features/maps/presentation/pages/branches_page.dart';
import 'package:valence_mobile/features/maps/presentation/widgets/branch_card.dart';
import 'package:valence_mobile/features/maps/presentation/widgets/location_details_bottom_sheet.dart';

void main() {
  const atm = NearbyLocation(
    name: 'Valence ATM',
    address: 'Main avenue 100',
    latitude: 21.16,
    longitude: -86.85,
    type: 'atm',
    distanceKm: 1.4,
  );
  const branch = NearbyLocation(
    name: 'Valence Branch',
    address: 'Central street 200',
    latitude: 21.17,
    longitude: -86.84,
    type: 'branch',
    distanceKm: 2.1,
  );

  testWidgets('ATM card exposes its real type and accessible tap target',
      (tester) async {
    await tester.pumpWidget(_cardApp(atm));

    expect(find.text('Valence ATM'), findsOneWidget);
    expect(find.text('ATM'), findsOneWidget);
    expect(find.byIcon(Icons.local_atm_rounded), findsOneWidget);
  });

  testWidgets('Branch card exposes its real type', (tester) async {
    await tester.pumpWidget(_cardApp(branch));

    expect(find.text('Valence Branch'), findsOneWidget);
    expect(find.text('Branch'), findsOneWidget);
    expect(find.byIcon(Icons.account_balance_rounded), findsOneWidget);
  });

  testWidgets('tapping the card opens the reusable details sheet',
      (tester) async {
    await tester.pumpWidget(_cardApp(atm));
    await tester.tap(find.byType(BranchCard));
    await tester.pumpAndSettle();

    expect(find.byType(LocationDetailsBottomSheet), findsOneWidget);
    expect(find.text('Address'), findsOneWidget);
    expect(find.text('Main avenue 100'), findsWidgets);
  });

  testWidgets('tapping the arrow opens the same details sheet', (tester) async {
    await tester.pumpWidget(_cardApp(branch));
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(LocationDetailsBottomSheet), findsOneWidget);
    expect(find.text('Valence Branch'), findsWidgets);
  });

  testWidgets('unavailable values are omitted instead of rendered',
      (tester) async {
    const limited = NearbyLocation(
      name: 'Limited ATM',
      address: '',
      latitude: 21.16,
      longitude: -86.85,
      type: 'atm',
      distanceKm: double.nan,
    );
    await tester.pumpWidget(_sheetApp(limited));

    expect(find.text('Address'), findsNothing);
    expect(find.text('Distance'), findsNothing);
    expect(find.textContaining('null'), findsNothing);
    expect(find.text('Coordinates'), findsOneWidget);
  });

  testWidgets('long address wraps without overflow on a small screen',
      (tester) async {
    tester.view.physicalSize = const Size(320, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final location = NearbyLocation(
      name: 'Small Screen Branch',
      address: List.filled(
        10,
        'A very long real address segment',
      ).join(' '),
      latitude: 21.16,
      longitude: -86.85,
      type: 'branch',
      distanceKm: 1,
    );
    await tester.pumpWidget(_sheetApp(location));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('details modal is vertically scrollable', (tester) async {
    await tester.pumpWidget(_sheetApp(branch));
    expect(
      find.byKey(const Key('location-details-scroll-view')),
      findsOneWidget,
    );
    expect(find.byType(ListView), findsOneWidget);
  });

  testWidgets('tapping the map does not open location details', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const BranchesPage()),
    );
    await tester.pump();

    await tester.tap(find.byType(GoogleMap));
    await tester.pump();
    expect(find.byType(LocationDetailsBottomSheet), findsNothing);
  });
}

Widget _cardApp(NearbyLocation location) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: Builder(
        builder: (context) => BranchCard(
          location: location,
          onTap: () => LocationDetailsBottomSheet.show(context, location),
        ),
      ),
    ),
  );
}

Widget _sheetApp(NearbyLocation location) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: LocationDetailsBottomSheet(location: location),
    ),
  );
}
