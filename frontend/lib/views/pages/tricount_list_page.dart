import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/providers/tricount_provider.dart';
import 'package:prbd_2425_g01/models/tricount.dart';

class TricountListPage extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tricountsAsync = ref.watch(tricountsProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,  // fond bleu
        leading: IconButton(
          icon: Icon(Icons.menu, color: Colors.white), // icône menu en blanc à gauche
          onPressed: () {
            // Action menu ici (par exemple ouvrir un drawer)
          },
        ),
        title: Text(
          'Tricount',
          style: TextStyle(color: Colors.white),  // titre blanc
        ),
        actions: [
          IconButton(
            onPressed: () => ref.refresh(tricountsProvider),
            icon: Icon(Icons.refresh, color: Colors.white), // icône blanche
          ),
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.add, color: Colors.white), // icône blanche
          ),
        ],
      ),

      body: tricountsAsync.when(
        loading: () => Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
        data: (tricounts) {
          if (tricounts.isEmpty) {
            return Center(child: Text('Aucun tricount trouvé.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: tricounts.length,
            separatorBuilder: (_, __) => SizedBox(height: 8),
            itemBuilder: (context, index) {
              final t = tricounts[index];
              final description = t.description?.isNotEmpty == true ? t.description! : 'No description';
              final creator = t.creator ?? 'Unknown';
              final friendsText = _getFriendsText(t.nbParticipants);

              return Container(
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
                          Text("by $creator", style: TextStyle(color: Colors.black54, fontSize: 12)),
                        ],
                      ),
                    ),
                    Text(
                      friendsText,
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              );
            },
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
