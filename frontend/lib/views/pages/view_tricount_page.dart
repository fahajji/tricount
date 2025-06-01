import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/providers/operations_provider.dart';
import 'package:prbd_2425_g01/providers/users_provider.dart';

class ViewTricountPage extends ConsumerWidget {
  final Tricount tricount;

  ViewTricountPage({required this.tricount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final operationsAsync = ref.watch(operationsProvider(tricount.id));
    final usersMapAsync = ref.watch(usersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(tricount.title),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              ref.refresh(operationsProvider(tricount.id));
              ref.refresh(usersProvider);
            },
          ),
        ],
      ),
      body: operationsAsync.when(
        loading: () => Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
        data: (operations) => usersMapAsync.when(
          loading: () => Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Erreur chargement users : $e')),
          data: (usersMap) => ListView.builder(
            itemCount: operations.length,
            itemBuilder: (_, index) {
              final op = operations[index];
              final initiatorName = usersMap[op.initiator] ?? 'Unknown';

              return ListTile(
                title: Text(op.title),
                subtitle: Text("Paid by $initiatorName • ${_formatDate(op.operationDate)}"),
                trailing: Text(
                  "${op.amount.toStringAsFixed(2)} €",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    return "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}";
  }
}
