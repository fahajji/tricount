// lib/core/services/auth_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';

Future<int> fetchCurrentUserId({required String token}) async {
  final response = await http.post(
    Uri.parse('http://localhost:3000/rpc/id'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: json.encode({}), // corps vide requis
  );

  if (response.statusCode == 200) {
    final body = json.decode(response.body);

    // Cas 1 : l'ID est directement un entier
    if (body is int) return body;

    // Cas 2 : la réponse est une liste contenant un entier (ex: [5])
    if (body is List && body.isNotEmpty && body[0] is int) {
      return body[0];
    }

    // Cas 3 : la réponse est une liste d’objet (ex: [{'id': 5}])
    if (body is List &&
        body.isNotEmpty &&
        body[0] is Map &&
        body[0]['id'] != null) {
      return int.parse(body[0]['id'].toString());
    }

    throw Exception('Invalid user ID format: $body');
  } else {
    throw Exception('Failed to fetch user ID: ${response.body}');
  }
}

final currentUserIdProvider = FutureProvider<int>((ref) async {
  final authState = ref.watch(securityProvider);

  if (authState is! AsyncData || authState.value == null) {
    throw Exception("Utilisateur non authentifié");
  }

  final token = authState.value!;
  return fetchCurrentUserId(token: token);
});
