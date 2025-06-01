import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:http/http.dart' as http;
import 'package:prbd_2425_g01/providers/tricount_provider.dart';

/// Fonction qui fait la requête HTTP et retourne la map des users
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

/// Provider Riverpod qui expose la liste des users sous forme de FutureProvider
final usersProvider = FutureProvider<Map<int, String>>((ref) async {
  final authState = ref.watch(securityProvider);

  if (authState is! AsyncData || authState.value == null) {
    throw Exception("Utilisateur non authentifié");
  }

  final token = authState.value!;
  return fetchAllUsers(token: token);
});

class TricountListPage extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tricountsAsync = ref.watch(tricountsProvider);
    final usersMapAsync = ref.watch(usersProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        leading: IconButton(
          icon: Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            // action menu
          },
        ),
        title: Text('Your Tricounts', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            onPressed: () => ref.refresh(tricountsProvider),
            icon: Icon(Icons.refresh, color: Colors.white),
          ),
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/add_tricount');
            },
            icon: Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
      body: tricountsAsync.when(
        loading: () => Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
        data: (tricounts) {
          if (tricounts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.all(24),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'No tricount yet!',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Create your first tricount now!',
                            style: TextStyle(fontSize: 16, color: Colors.black54),
                          ),
                          SizedBox(height: 16),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                            onPressed: () {
                              Navigator.pushNamed(context, '/add_tricount');
                            },
                            child: Text('Create tricount', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return usersMapAsync.when(
            loading: () => Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Erreur chargement users : $e')),
            data: (usersMap) => ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: tricounts.length,
              separatorBuilder: (_, __) => SizedBox(height: 8),
              itemBuilder: (context, index) {
                final t = tricounts[index];
                final description = t.description?.isNotEmpty == true ? t.description! : 'No description';
                final creatorName = usersMap[t.creator] ?? 'Unknown user';
                final friendsText = _getFriendsText(t.nbParticipants);

                return InkWell(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/view_tricount',
                      arguments: t, // Passe l'objet tricount complet
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              SizedBox(height: 4),
                              Text(description, style: TextStyle(color: Colors.black54, fontStyle: FontStyle.italic)),
                              SizedBox(height: 2),
                              Text("by $creatorName", style: TextStyle(color: Colors.black54, fontSize: 12)),
                            ],
                          ),
                        ),
                        Text(friendsText, style: TextStyle(color: Colors.black54)),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _getFriendsText(int? nbParticipants) {
    if (nbParticipants == null || nbParticipants <= 1) return "you're alone";
    if (nbParticipants == 2) return 'with 1 friend';
    return 'with ${nbParticipants - 1} friends';
  }
}
