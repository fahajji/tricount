import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:prbd_2425_g01/models/user.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

Future<User> fetchCurrentUser({required String token}) async {
  final users = await fetchAllUsers(token: token);
  final decodedToken = JwtDecoder.decode(token);
  final userId = int.tryParse(decodedToken['sub'].toString());

  if (userId == null) {
    throw Exception('Invalid user ID in token');
  }

  final fullName = users[userId];
  if (fullName == null) {
    throw Exception('Full name not found for user ID $userId');
  }

  return User(id: userId, fullName: fullName, email: '');
}

Future<Map<int, String>> fetchAllUsers({required String token}) async {
  final response = await http.post(
    Uri.parse('http://localhost:3000/rpc/get_all_users'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode == 200) {
    final List<dynamic> data = json.decode(response.body);
    return {
      for (var user in data) user['id'] as int: user['full_name'] as String,
    };
  } else {
    throw Exception('Failed to load users');
  }
}
