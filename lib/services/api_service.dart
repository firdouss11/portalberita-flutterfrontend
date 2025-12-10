import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/berita.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  static String? _token;

  static Future<void> _loadToken() async {
    if (_token == null) {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');
    }
  }

  static Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  static Map<String, String> _getHeaders() {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  // Auth endpoints
  static Future<Map<String, dynamic>> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'username': username,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          final token = data['token'] ?? data['data']?['token'] ?? '';
          final userData =
              data['user'] ?? data['data']?['user'] ?? data['data'];

          if (token.isNotEmpty && userData != null) {
            await _saveToken(token);
            try {
              final user = User.fromJson(
                userData is Map<String, dynamic> ? userData : {},
              );
              return {
                'success': true,
                'message': data['message'] ?? 'Registration successful',
                'user': user,
              };
            } catch (e) {
              return {
                'success': false,
                'message': 'Failed to parse user: ${e.toString()}',
              };
            }
          }
          return {'success': false, 'message': 'No token or user in response'};
        } catch (e) {
          return {
            'success': false,
            'message': 'Invalid server response: ${e.toString()}',
          };
        }
      } else {
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          return {
            'success': false,
            'message':
                errorData['message'] ??
                errorData['error'] ??
                'Registration failed',
            'errors': errorData['errors'],
          };
        } catch (_) {
          return {
            'success': false,
            'message': 'Server error: HTTP ${response.statusCode}',
          };
        }
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          final token = data['token'] ?? data['data']?['token'] ?? '';
          final userData =
              data['user'] ?? data['data']?['user'] ?? data['data'];

          if (token.isNotEmpty) {
            await _saveToken(token);
            return {
              'success': true,
              'message': data['message'] ?? 'Login successful',
              'user': User.fromJson(
                userData is Map<String, dynamic> ? userData : {},
              ),
            };
          }
          return {'success': false, 'message': 'No token in response'};
        } catch (_) {
          return {
            'success': false,
            'message': 'Invalid server response - server may be down',
          };
        }
      } else {
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          return {
            'success': false,
            'message':
                errorData['message'] ?? errorData['error'] ?? 'Login failed',
          };
        } catch (_) {
          return {
            'success': false,
            'message': 'Server error: HTTP ${response.statusCode}',
          };
        }
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> logout() async {
    await _loadToken();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        await clearToken();
        return {'success': true, 'message': 'Logout successful'};
      }
      return {'success': false, 'message': 'Logout failed'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> getCurrentUser() async {
    await _loadToken();
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final userData = data['user'] ?? data['data'] ?? data;
        return {
          'success': true,
          'user': User.fromJson(
            userData is Map<String, dynamic> ? userData : {},
          ),
        };
      }
      return {'success': false, 'message': 'Failed to get user'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // Berita endpoints
  static Future<Map<String, dynamic>> getBerita({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/berita?page=$page'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final beritaList = (data['data']['data'] as List)
            .map((x) => Berita.fromJson(x))
            .toList();
        return {
          'success': true,
          'data': beritaList,
          'pagination': {
            'current_page': data['data']['current_page'],
            'last_page': data['data']['last_page'],
            'total': data['data']['total'],
          },
        };
      }
      return {'success': false, 'message': 'Failed to get berita'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> getBeritaById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/berita/$id'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': Berita.fromJson(data['data'])};
      }
      return {'success': false, 'message': 'Berita not found'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> createBerita({
    required String judul,
    required String isi,
  }) async {
    await _loadToken();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/berita'),
        headers: _getHeaders(),
        body: jsonEncode({'judul': judul, 'isi': isi}),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'],
          'data': Berita.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to create berita',
          'errors': jsonDecode(response.body)['errors'],
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> deleteBerita(int id) async {
    await _loadToken();
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/berita/$id'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Berita deleted'};
      }
      return {'success': false, 'message': 'Failed to delete berita'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // Komentar endpoints
  static Future<Map<String, dynamic>> getKomentar({
    required int beritaId,
    int page = 1,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/berita/$beritaId/komentar?page=$page'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final komentarList = (data['data']['data'] as List)
            .map((x) => Komentar.fromJson(x))
            .toList();
        return {
          'success': true,
          'data': komentarList,
          'pagination': {
            'current_page': data['data']['current_page'],
            'last_page': data['data']['last_page'],
            'total': data['data']['total'],
          },
        };
      }
      return {'success': false, 'message': 'Failed to get komentar'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> addKomentar({
    required int beritaId,
    required String isi,
  }) async {
    await _loadToken();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/berita/$beritaId/komentar'),
        headers: _getHeaders(),
        body: jsonEncode({'isi': isi}),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'],
          'data': Komentar.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to add komentar',
          'errors': jsonDecode(response.body)['errors'],
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> deleteKomentar({
    required int beritaId,
    required int komentarId,
  }) async {
    await _loadToken();
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/berita/$beritaId/komentar/$komentarId'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Komentar deleted'};
      }
      return {'success': false, 'message': 'Failed to delete komentar'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  static Future<bool> isAuthenticated() async {
    await _loadToken();
    return _token != null;
  }
}
