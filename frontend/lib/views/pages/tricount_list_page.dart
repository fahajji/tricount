import 'package:flutter/material.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/providers/tricount_provider.dart';

class TricountListPage extends StatefulWidget {
  @override
  _TricountListPageState createState() => _TricountListPageState();
}

class _TricountListPageState extends State<TricountListPage> {
  late Future<List<Tricount>> _tricountsFuture;

  @override
  void initState() {
    super.initState();
    _tricountsFuture = fetchTricounts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mes Tricounts')),
      body: FutureBuilder<List<Tricount>>(
        future: _tricountsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Aucun tricount trouvé.'));
          }
          final tricounts = snapshot.data!;
          return ListView.builder(
            itemCount: tricounts.length,
            itemBuilder: (context, index) {
              final t = tricounts[index];
              return ListTile(
                title: Text(t.title),
                subtitle: Text(t.description ?? ''),
                trailing: Text(t.createdAt.toIso8601String().substring(0, 10)),
              );
            },
          );
        },
      ),
    );
  }
}
