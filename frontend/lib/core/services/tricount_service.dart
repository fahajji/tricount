import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:prbd_2425_g01/models/tricount.dart';

class TricountService {
  static Future<List<Tricount>> fetchTricounts(String token) async {
    final response = await http.get(
      Uri.parse('http://localhost:3000/rpc/get_my_tricounts'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => Tricount.fromJson(e)).toList();
    } else {
      final errorBody = json.decode(response.body);
      throw Exception('Erreur ${response.statusCode} : ${errorBody['message'] ?? response.body}');
    }
  }

  static Future<bool> saveOperation({
    required int tricountId,
    required String title,
    required double amount,
    required DateTime date,
    required int paidBy,
    required Map<int, int> ratios,
    required String token,
  }) async {
    final url = Uri.parse('http://localhost:3000/rpc/save_operation');

    final body = {
      "id": 0, 
      "title": title,
      "amount": amount,
      "operation_date": date.toIso8601String().substring(0,10), 
      "tricount_id": tricountId,
      "initiator": paidBy,
      "repartitions": ratios.entries
          .map((e) => {"user": e.key, "weight": e.value})
          .toList(),
    };

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Save operation failed: ${response.body}');
      return false;
    }
  }
}
