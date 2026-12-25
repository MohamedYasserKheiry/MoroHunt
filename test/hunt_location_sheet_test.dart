import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morohunt/models/hunt_catch.dart';
import 'package:morohunt/widgets/hunt_location_sheet.dart';

void main() {
  testWidgets('location sheet lists hunts with hunter names and dates',
      (tester) async {
    tester.view.physicalSize = const Size(420, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final catches = [
      _catch('1', 'hunter-1', PreyType.perdrix, DateTime(2026, 12, 20)),
      _catch('2', 'hunter-2', PreyType.sanglier, DateTime(2026, 12, 19)),
    ];

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showHuntLocationSheet(
                    context,
                    catches: catches,
                    hunterNames: Future.value({
                      'hunter-1': 'Hunter One',
                      'hunter-2': 'Hunter Two',
                    }),
                    onPhotoTap: (_) {},
                  ),
                  child: const Text('Open location'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open location'));
    await tester.pumpAndSettle();
    expect(find.text('2 طرائد في هذا الموقع'), findsOneWidget);
    expect(find.text('الحجل البربري'), findsOneWidget);
    expect(find.text('الخنزير البري'), findsOneWidget);
    expect(find.text('Hunter One'), findsOneWidget);
    expect(find.text('Hunter Two'), findsOneWidget);
    expect(find.textContaining('2026'), findsNWidgets(2));
  });
}

HuntCatch _catch(
  String id,
  String userId,
  PreyType preyType,
  DateTime createdAt,
) {
  return HuntCatch(
    id: id,
    userId: userId,
    preyType: preyType,
    lat: 31.7,
    lng: -7.1,
    createdAt: createdAt,
  );
}
