import 'package:flutter_test/flutter_test.dart';
import 'package:ia_dashboard_front/models/user.dart';
import 'package:ia_dashboard_front/models/file_model.dart';

void main() {
  group('Model Tests', () {
    test('User.fromJson should create a valid User object', () {
      final json = {
        'id': 1,
        'username': 'testuser',
        'role': 'ADMIN'
      };
      final user = User.fromJson(json);
      expect(user.id, 1);
      expect(user.username, 'testuser');
      expect(user.role, 'ADMIN');
    });

    test('FileModel.fromJson should create a valid FileModel object', () {
      final json = {
        'id': 101,
        'name': 'data.csv',
        'type': 'text/csv',
        'analysis': {'kpis': {'total': 100}}
      };
      final file = FileModel.fromJson(json);
      expect(file.id, 101);
      expect(file.name, 'data.csv');
      expect(file.analysis['kpis']['total'], 100);
    });
  });
}
