import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';


class ApiService {
  static const String baseUrl = 'http://localhost:8080/api';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> login(String username, String password) async {
    return await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
  }

  Future<http.Response> register(String username, String password) async {
    return await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
  }

  Future<http.Response> uploadFile(List<int> bytes, String filename) async {
    final token = await _getToken();
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/files/upload'));
    
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.files.add(http.MultipartFile.fromBytes(
      'file',
      bytes,
      filename: filename,
    ));

    final streamedResponse = await request.send();
    return await http.Response.fromStream(streamedResponse);
  }



  Future<http.Response> getUserFiles() async {
    return await http.get(
      Uri.parse('$baseUrl/files/user'),
      headers: await _getHeaders(),
    );
  }

  Future<http.Response> getFileDetails(int id) async {
    return await http.get(
      Uri.parse('$baseUrl/files/$id'),
      headers: await _getHeaders(),
    );
  }

  // Admin Methods
  Future<http.Response> getAllUsers() async {
    return await http.get(
      Uri.parse('$baseUrl/admin/users'),
      headers: await _getHeaders(),
    );
  }

  Future<http.Response> getAdminStats() async {
    return await http.get(
      Uri.parse('$baseUrl/admin/stats'),
      headers: await _getHeaders(),
    );
  }

  Future<http.Response> changeUserRole(int userId, String newRole) async {
    return await http.put(
      Uri.parse('$baseUrl/admin/users/$userId/role?newRole=$newRole'),
      headers: await _getHeaders(),
    );
  }

  Future<http.Response> deleteUser(int userId) async {
    return await http.delete(
      Uri.parse('$baseUrl/admin/users/$userId'),
      headers: await _getHeaders(),
    );
  }
}
