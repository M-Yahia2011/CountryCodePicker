import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('dialog uses inset card and selects a filtered country', (
    tester,
  ) async {
    CountryCode? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CountryCodePicker(
            showFlag: false,
            favorite: const ['+966'],
            emptySearchBuilder: (context) =>
                const Center(child: Text('No matching country')),
            countryList: const [
              {'name': 'Egypt', 'code': 'EG', 'dial_code': '+20'},
              {'name': 'Saudi Arabia', 'code': 'SA', 'dial_code': '+966'},
            ],
            onChanged: (country) => selected = country,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(CountryCodePicker));
    await tester.pumpAndSettle();

    final selection = find.byType(SelectionDialog);
    expect(selection, findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    final card = find
        .descendant(of: selection, matching: find.byType(Container))
        .first;
    expect(tester.getSize(card).width, closeTo(560, 1));
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Atlantis');
    await tester.pumpAndSettle();
    expect(find.text('No matching country'), findsOneWidget);
    expect(find.byType(Divider), findsNothing);

    await tester.enterText(find.byType(TextField), 'Egypt');
    await tester.pumpAndSettle();
    expect(find.byType(Divider), findsNothing);
    expect(find.textContaining('Saudi Arabia'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.byType(Divider), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Egypt');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Egypt').last);
    await tester.pumpAndSettle();
    expect(selected?.dialCode, '+20');
    expect(selection, findsNothing);
  });
}
