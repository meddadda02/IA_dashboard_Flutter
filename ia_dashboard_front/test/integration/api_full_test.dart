import 'package:flutter_test/flutter_test.dart';
import 'package:ia_dashboard_front/services/api_service.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:typed_data';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  
  final apiService = ApiService();
  final String testUsername = 'user_${DateTime.now().millisecondsSinceEpoch}';
  const String testPassword = 'password123';


  group('Full Integration Test (Frontend -> Backend -> AI)', () {
    
    test('1. Registration and Login', () async {
      print('Testing Registration...');
      final regResp = await apiService.register(testUsername, testPassword);
      print('Registration response: ${regResp.statusCode} ${regResp.body}');

      print('Testing Login...');
      final loginResp = await apiService.login(testUsername, testPassword);
      expect(loginResp.statusCode, 200, reason: 'Login should succeed');
      
      final data = jsonDecode(loginResp.body);
      final token = data['token'];
      expect(token, isNotNull);
      
      // Save token for subsequent calls
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      
      print('Login Success, Token received.');
    });

    test('2. File Upload and Analysis Chain', () async {
      print('Creating dummy CSV file for analysis...');
      final csvContent = 'Product,Revenue,Date,Region,Category,Client\n'
          'Laptop,1200,2023-01-01,North,Electronics,JohnDoe\n'
          'Mouse,25,2023-01-02,South,Peripherals,JaneSmith\n'
          'Keyboard,50,2023-01-03,North,Peripherals,JohnDoe';
      
      final bytes = Uint8List.fromList(utf8.encode(csvContent));

      print('Uploading file and triggering AI analysis...');
      final uploadResp = await apiService.uploadFile(bytes, 'test_data.csv');
      
      if (uploadResp.statusCode != 200) {
        print('FILE UPLOAD FAILED: ${uploadResp.statusCode}');
        print('Body: ${uploadResp.body}');
      }
      
      expect(uploadResp.statusCode, 200, reason: 'File upload should return 200 OK');
      final fileData = jsonDecode(uploadResp.body);
      final int fileId = fileData['fileId']; // Current controller returns 'fileId'

      print('File uploaded with ID: $fileId');

      print('Waiting for AI analysis results (polling)...');
      // The analysis is usually triggered synchronously in the backend for small files
      
      final detailResp = await apiService.getFileDetails(fileId);
      expect(detailResp.statusCode, 200);
      
      final analyzedFile = jsonDecode(detailResp.body);
      expect(analyzedFile['analysisData'], isNotNull);
      
      final analysis = analyzedFile['analysisData'];
      print('--- AI Analysis Results ---');
      print('KPIs: ${analysis['kpis']}');
      print('Text Summary: ${analysis['analysisText']?.substring(0, 100)}...');
      
      expect(analysis['kpis'], isNotNull);
      expect(analysis['analysisText'], isNotNull);
    }, timeout: Timeout(Duration(minutes: 1)));
  });
}
