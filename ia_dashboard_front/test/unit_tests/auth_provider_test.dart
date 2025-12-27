import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ia_dashboard_front/providers/auth_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthProvider Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Initial state should be unauthenticated', () async {
      final authProvider = AuthProvider();
      // Need to wait for the internal _loadToken which is async
      await Future.delayed(Duration(milliseconds: 100));
      expect(authProvider.isAuthenticated, false);
      expect(authProvider.token, null);
    });

    test('logout() should clear the token', () async {
      SharedPreferences.setMockInitialValues({'auth_token': 'fake_token'});
      final authProvider = AuthProvider();
      await Future.delayed(Duration(milliseconds: 100));
      
      expect(authProvider.isAuthenticated, true);
      
      await authProvider.logout();
      expect(authProvider.isAuthenticated, false);
      expect(authProvider.token, null);
      
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('auth_token'), null);
    });
  });
}
