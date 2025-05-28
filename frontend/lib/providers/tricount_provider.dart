import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';

Future<List<Tricount>> fetchTricounts({String? token}) async {
  final response = await http.get(
    Uri.parse('http://localhost:3000/tricounts?select=id,title,description,created_at,creator'),
    headers: {
      if (token != null) 'Authorization': 'Bearer $token',
    },
  );
  if (response.statusCode == 200) {
    final List data = json.decode(response.body);
    return data.map((e) => Tricount.fromJson(e)).toList();
  } else {
    throw Exception('Erreur lors du chargement des tricounts');
  }
}

final tricountsProvider = FutureProvider<List<Tricount>>((ref) async {
  final token = ref.watch(securityProvider).value;
  if (token == null) {
    return [];
  }
  return fetchTricounts(token: token);
});

