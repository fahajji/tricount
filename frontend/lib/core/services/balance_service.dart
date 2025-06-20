import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:prbd_2425_g01/models/user_balance.dart';

class BalanceService {
  static Future<List<UserBalance>> fetchBalance(int tricountId, String token) async {
    final response = await http.post(
      Uri.parse('http://localhost:3000/rpc/get_tricount_balance'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'tricount_id': tricountId}),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data
          .map((e) => UserBalance.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Failed to load balances: ${response.statusCode}');
    }
  }
}
