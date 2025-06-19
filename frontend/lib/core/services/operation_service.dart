import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:prbd_2425_g01/models/operation.dart';
import 'package:prbd_2425_g01/models/repartition.dart';

class OperationService {

  static List<Repartition> _parseRepartitions(dynamic data) {
    if (data == null) return [];

    try {
      if (data is Map<String, dynamic>) {
        return data.entries.map((e) {
          return Repartition(user: int.parse(e.key), weight: e.value as int);
        }).toList();
      } else if (data is List) {
        return data.map((e) => Repartition.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Erreur lors du parsing des répartitions : $e');
      return [];
    }
  }


  static Future<Operation?> saveOperation({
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
      "id": operationId ?? 0,
      "title": title,
      "amount": amount,
      "operation_date": date.toIso8601String().substring(0, 10),
      "initiator": paidBy,
      "tricount_id": tricountId,
      "repartitions": ratios.entries.map((e) => {
        "user": e.key,
        "weight": e.value,
      }).toList(),
    };

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    print('Raw operation JSON: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Operation.fromJson(data);
    } else {
      print('Save operation failed: ${response.body}');
      return null;
    }
  }


  static Future<void> deleteOperation({
    required int operationId,
    required String token,
  }) async {
    final url = Uri.parse('http://localhost:3000/rpc/delete_operation');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'id': operationId}),
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception('Erreur Supabase: ${error['message'] ?? response.body}');
    }
  }
}
