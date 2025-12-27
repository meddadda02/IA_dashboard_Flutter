import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ia_dashboard_front/providers/auth_provider.dart';
import 'package:ia_dashboard_front/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('LoginScreen should display title and login button', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();


    // Verify UI elements
    expect(find.text('IA Dashboard'), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);
    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(find.byIcon(Icons.lock), findsOneWidget);
    
    // Check for "Utilisateur" and "Mot de passe" labels
    expect(find.text('Utilisateur'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);
  });
}
