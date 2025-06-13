import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/providers/operations_provider.dart';
import 'package:prbd_2425_g01/providers/users_provider.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/core/services/tricount_service.dart';


class ViewTricountPage extends ConsumerWidget {
  final Tricount tricount;

  ViewTricountPage({required this.tricount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final operationsAsync = ref.watch(operationsProvider(tricount.id));
    final usersMapAsync = ref.watch(usersProvider);
    final authState = ref.watch(securityProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(tricount.title, style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              ref.refresh(operationsProvider(tricount.id));
              ref.refresh(usersProvider);
            },
          ),
          IconButton(
            icon: Icon(Icons.edit, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/add_edit_tricount',
                arguments: tricount,
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.delete, color: Colors.white),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text('Confirmer la suppression'),
                  content: Text('Voulez-vous vraiment supprimer ce tricount ?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Annuler')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Supprimer')),
                  ],
                ),
              );

              if (confirm == true) {
                try {
                  final token = await ref.read(securityProvider.future);
                  if (token == null) throw Exception("Non authentifié");

                  await TricountService.deleteTricount(id: tricount.id, token: token);

                  // Mettre à jour la liste localement ou rafraîchir
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Tricount supprimé')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur lors de la suppression : $e')),
                  );
                }
              }
            },
          )
        ],
      ),
      body: operationsAsync.when(
        loading: () => Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
        data: (operationsUnsorted) {
          final userId = ref.watch(securityProvider.notifier);

          final operations = operationsUnsorted
            ..sort((a, b) => b.operationDate.compareTo(a.operationDate) != 0
                ? b.operationDate.compareTo(a.operationDate)
                : b.id.compareTo(a.id));

          final totalExpenses = operations.fold<double>(0, (sum, op) => sum + op.amount);
/*
          final myTotal = operations.fold<double>(0, (sum, op) => sum + (op.split[userId] ?? 0));
*/

          final hasOperations = operations.isNotEmpty;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: GestureDetector(
                  onTap: hasOperations ? () {
                    // TODO: Naviguer vers la page de balance
                  } : null,
                  child: Card(
                    color: hasOperations ? Colors.green : Colors.grey[300],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      width: double.infinity,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.compare_arrows, color: hasOperations ? Colors.blue : Colors.grey),
                          const SizedBox(width: 10),
                          Text(
                            "View Balance",
                            style: TextStyle(
                              color: hasOperations ? Colors.white : Colors.grey[600],
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              Expanded(
                child: hasOperations
                    ? ListView.builder(
                  itemCount: operations.length,
                  itemBuilder: (_, index) {
                    final op = operations[index];
                    final initiatorName = usersMapAsync.maybeWhen(
                      data: (usersMap) => usersMap[op.initiator] ?? 'Unknown',
                      orElse: () => 'Loading...',
                    );

                    return InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/add_edit_operation',
                          arguments: {
                            'tricount': tricount,
                            'operation': op,
                          },
                        );
                      },
                      child: Card(
                        elevation: 2,
                        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      op.title,
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        "${op.amount.toStringAsFixed(2)} €",
                                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        _formatDate(op.operationDate),
                                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 6),
                              Text("Paid by $initiatorName", style: TextStyle(color: Colors.grey[700])),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                )
                    : Center(
                  child: Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                    margin: EdgeInsets.symmetric(horizontal: 24),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Your tricount is empty!",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text("Click below to add your first expense!"),
                          SizedBox(height: 16),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            ),
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                '/add_operation',
                                arguments: tricount,
                              );
                            },
                            child: Text("Add an expense", style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                color: Colors.grey[200],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("MY TOTAL", style: TextStyle(fontWeight: FontWeight.bold)),
/*
                        Text("${myTotal.toStringAsFixed(2)} €"),
*/
                      ],
                    ),
                    FloatingActionButton(
                      backgroundColor: Colors.blue,
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          '/add_operation',
                          arguments: tricount,
                        );
                      },
                      child: Icon(Icons.add, color: Colors.white),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text("TOTAL EXPENSES", style: TextStyle(fontWeight: FontWeight.bold)),
                        Text("${totalExpenses.toStringAsFixed(2)} €"),
                      ],
                    ),
                  ],
                ),
              )
            ],
          );
        },
      ),
    );
  }

  String _formatDate(DateTime d) {
    return "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}";
  }
}