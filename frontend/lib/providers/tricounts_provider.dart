import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';

/// Fonction pour récupérer les tricounts depuis l'API
Future<List<Tricount>> fetchTricounts({String? token}) async {
  final response = await http.get(
    Uri.parse('http://localhost:3000/rpc/get_my_tricounts'),
    headers: {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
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

final tricountsProvider = FutureProvider<List<Tricount>>((ref) async {
  final authState = ref.watch(securityProvider);

  if (authState is! AsyncData || authState.value == null) {
    return [];
  }

  final token = authState.value;
  return fetchTricounts(token: token);
});

final myTricountsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final url = Uri.parse('http://localhost:3000/rpc/get_my_tricounts');
  final response = await http.get(url);

  if (response.statusCode != 200) {
    throw Exception("Erreur lors du chargement des tricounts");
  }

  return List<Map<String, dynamic>>.from(jsonDecode(response.body));
});


