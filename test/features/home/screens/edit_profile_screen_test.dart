import 'package:flutter/material.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/profile/screens/edit_profile_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('prefills an optional multiline bio field', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'user_id': '1',
      'user_name': 'yuri',
      'first_name': 'Yu',
      'last_name': 'Ri',
      'bio': 'Building useful things.',
    });
    final authProvider = AuthProvider();
    await authProvider.loadSavedUser();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authProvider,
        child: const MaterialApp(home: EditProfileScreen()),
      ),
    );

    final bioFinder = find.ancestor(
      of: find.text('Bio'),
      matching: find.byType(TextFormField),
    );
    final bioField = tester.widget<TextFormField>(bioFinder);
    expect(bioField.controller?.text, 'Building useful things.');

    final textField = tester.widget<TextField>(
      find.descendant(of: bioFinder, matching: find.byType(TextField)),
    );
    expect(textField.minLines, 2);
    expect(textField.maxLines, 4);
    expect(textField.maxLength, 160);
    expect(find.byIcon(Icons.notes_outlined), findsNothing);
    expect(find.text('Change profile photo'), findsOneWidget);
    final photoLabel = tester.widget<Text>(find.text('Change profile photo'));
    expect(photoLabel.style?.color, const Color(0xFF111827));
    expect(
      find.ancestor(
        of: find.text('Change profile photo'),
        matching: find.byType(TextButton),
      ),
      findsNothing,
    );
  });
}
