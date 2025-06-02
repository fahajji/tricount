import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:prbd_2425_g01/providers/security_provider.dart';

/// MODELE
class Operation {
  final int id;
  final String title;
  final double amount;
  final DateTime operationDate;
  final int initiator;
  final int tricountId;

  Operation({
    required this.id,
    required this.title,
    required this.amount,
    required this.operationDate,
    required this.initiator,
    required this.tricountId,
  });

  factory Operation.fromJson(Map<String, dynamic> json) => Operation(
    id: json['id'],
    title: json['title'],
    amount: (json['amount'] as num).toDouble(),
    operationDate: DateTime.parse(json['operation_date']),
    initiator: json['initiator'],
    tricountId: json['tricount_id'],
  );
}

Future<List<Operation>> fetchOperationsByTricount(int tricountId, String token) async {
  final response = await http.post(
    Uri.parse('http://localhost:3000/rpc/get_operations_by_tricount'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: json.encode({'p_tricount_id': tricountId}),
  );

  if (response.statusCode == 200) {
    final List<dynamic> data = json.decode(response.body);
    return data.map((op) => Operation.fromJson(op)).toList();
  } else {
    throw Exception('Erreur chargement opérations');
  }
}

final operationsProvider = FutureProvider.family<List<Operation>, int>((ref, tricountId) async {
  final auth = ref.watch(securityProvider);

  if (auth is! AsyncData || auth.value == null) {
    throw Exception("Utilisateur non authentifié");
  }

  final token = auth.value!;
  return fetchOperationsByTricount(tricountId, token);
});




