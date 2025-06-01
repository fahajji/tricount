import 'dart:convert';

import 'package:prbd_2425_g01/core/services/api_client.dart';

class Security {
  static Future<String?> login(String email, String password) async {
    final response = await ApiClient.post(
      'login',
      body: json.encode({'email': email, 'password': password}),
      anonymous: true,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to login');
    }
    final dynamic body = json.decode(response.body);
    String token = body['token'];
    return token;
  } 

  static Future<bool> checkEmailAvailable({
    String? email,
  }) async {
    final response = await ApiClient.post(
      'is_email_available',
      body: json.encode({'email': email}),
      anonymous: true,
    );
    final dynamic body = json.decode(response.body);
    if (response.statusCode != 200) {
      throw Exception('Failed to validate email\n\n${body['message']}');
    }
    return body;
  }
  
  static Future<bool> checkFullNameAvailable({
    String? fullName,
  }) async {
    final response = await ApiClient.post(
      'is_full_name_available',
      body: json.encode({'full_name': fullName}),
      anonymous: true,
    );
    final dynamic body = json.decode(response.body);
    if (response.statusCode != 200) {
      throw Exception('Failed to validate email\n\n${body['message']}');
    }
    return body;
  }

  static Future<void> signup({
    required String email,
    required String fullName,
    required String iban,
    required String password,
  }) async {
    final response = await ApiClient.post(
      'signup',
      body: json.encode({
        'email': email,
        'fullname': fullName,
        'iban': iban,
        'password': password,
      }),
      anonymous: true,
    );
    if (response.statusCode != 204) {
      throw Exception('Failed to signup\n\n${response.body}');
    }
  }

  static Future<bool> checkTricountTitleAvailable({
    required String title,
  }) async {
    final response = await ApiClient.post(
      'is_tricount_title_available',
      body: json.encode({'title': title}),
      anonymous: true,
    );
    final dynamic body = json.decode(response.body);
    if (response.statusCode != 200) {
      throw Exception('Failed to validate title\n\n${body['message']}');
    }
    return body; // Doit être un booléen : true = disponible
  }


}