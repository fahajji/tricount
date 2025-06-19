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

  static Future<Tricount> saveTricount({
    required int? id,
    required String title,
    required String? description,
    required List<int> participants,
    required String token,
  }) async {
    final url = Uri.parse('http://localhost:3000/rpc/save_tricount');

    final body = {
      "id": id ?? 0,
      "title": title,
      "description": description,
      "participants": participants,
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
      final data = json.decode(response.body);
      final Map<String, dynamic> tricountJson = (data is List) ? data[0] : data;
      return Tricount.fromJson(tricountJson);
    } else {
      final errorBody = json.decode(response.body);
      throw Exception('Erreur ${response.statusCode} : ${errorBody['message'] ?? response.body}');
    }
  }

  static Future<bool> saveOperation({
    int? operationId,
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
      "operation_date": date.toIso8601String().substring(0, 10),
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

  static Future<void> deleteTricount({
    required int id,
    required String token,
  }) async {
    final response = await http.post(
      Uri.parse('http://localhost:3000/rpc/delete_tricount'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'tricount_id': id}),
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception('Erreur Supabase: ${error['message'] ?? response.body}');
    }
  }

  static String? validateTitle(String? title) => Tricount.validateTitle(title);

  static String? validateDescription(String? description) => Tricount.validateDescription(description);

  static String? validateTricount(String title, String? description) {
    return validateTitle(title) ?? validateDescription(description);
  }

  static Future<void> validateAndSaveTricount(Tricount tricount) async {
    final error = validateTricount(tricount.title, tricount.description);
    if (error != null) {
      throw Exception(error);
    }
  }
}
