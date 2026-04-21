import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'http://192.168.1.17:5191/api/Authentication';

  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/Login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final responseData = jsonDecode(response.body);

      final succeeded = responseData['succeeded'] ?? false;
      final token = responseData['token'];

      if (succeeded && token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', token);
      }

      return {
        'succeeded': succeeded,
        'message': responseData['message'] ?? 'Unknown response from server',
        'token': token,
      };
    } catch (e) {
      return {
        'succeeded': false,
        'message': 'Network error: Unable to connect to the server.',
      };
    }
  }

  Future<Map<String, dynamic>> signUp(
    String fullName,
    String email,
    String phone,
    String password,
    String confirmedPassword,
    bool agreeToTerms,
  ) async {
    final url = Uri.parse('$baseUrl/Register');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fullName': fullName,
          'email': email,
          'phone': phone,
          'accountType': 'Farmer', // Assuming the backend requires this based on the existing code
          'password': password,
          'confirmedPassword': confirmedPassword,
          'agreeToTerms': agreeToTerms,
        }),
      );

      print('SignUp Response Status: ${response.statusCode}');
      print('SignUp Response Body: ${response.body}');

      final responseData = jsonDecode(response.body);

      // Handle typical ASP.NET Core Validation errors or custom errors
      if (response.statusCode >= 400) {
        String errorMsg = responseData['message'] ?? responseData['title'] ?? 'HTTP Error ${response.statusCode}';
        if (responseData['errors'] != null) {
          errorMsg += ' - ' + responseData['errors'].toString();
        }
        return {
          'succeeded': false,
          'message': errorMsg,
          'token': null,
        };
      }

      return {
        'succeeded': responseData['succeeded'] ?? false,
        'message': responseData['message'] ?? 'Unknown response from server',
        'token': responseData['token'],
      };
    } catch (e) {
      print('SignUp Exception: $e');
      return {
        'succeeded': false,
        'message': 'Network error: $e',
      };
    }
  }

  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('jwt_token');
    } catch (e) {
      // Ignored
    }
  }

  /// Sends an authenticated DELETE request to remove the current account.
  /// Returns a map with 'succeeded' (bool) and 'message' (String).
  Future<Map<String, dynamic>> deleteAccount() async {
    final url = Uri.parse('$baseUrl/DeleteAccount');

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null || token.isEmpty) {
        return {
          'succeeded': false,
          'message': 'Not authenticated. Please sign in again.',
        };
      }

      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        await logout(); // Clear stored token on success
        return {
          'succeeded': true,
          'message': 'Account deleted successfully.',
        };
      }

      // Try to parse a server-side message
      String errorMsg = 'Failed to delete account (HTTP ${response.statusCode}).';
      try {
        final body = jsonDecode(response.body);
        errorMsg = body['message'] ?? body['title'] ?? errorMsg;
      } catch (_) {}

      return {'succeeded': false, 'message': errorMsg};
    } catch (e) {
      return {
        'succeeded': false,
        'message': 'Network error: Unable to connect to the server.',
      };
    }
  }
}
