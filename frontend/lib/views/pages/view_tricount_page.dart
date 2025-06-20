import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/providers/operation_provider.dart';
import 'package:prbd_2425_g01/providers/tricount_provider.dart';
import 'package:prbd_2425_g01/providers/user_provider.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/core/services/tricount_service.dart';
import 'package:collection/collection.dart';

class ViewTricountPage extends ConsumerWidget {
  final int tricountId;

  const ViewTricountPage({required this.tricountId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tricountsAsync = ref.watch(tricountsProvider);

    return tricountsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Erreur: $e')),
      data: (tricounts) {
        final tricount = tricounts.firstWhereOrNull((t) => t.id == tricountId);
        
        if (tricount == null) {
          print("Tricount introuvable");
          return const SizedBox();
        }

        final operations = ref.watch(operationsProvider(tricount.id));
        final usersMapAsync = ref.watch(usersProvider);
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(tricount.title, style: TextStyle(color: colorScheme.onPrimary)),
            backgroundColor: colorScheme.primary,
            actions: [
              IconButton(
                icon: Icon(Icons.refresh, color: colorScheme.onPrimary),
                onPressed: () {
                  ref.invalidate(tricountsProvider);
                },
              ),
              IconButton(
                icon: Icon(Icons.edit, color: colorScheme.onPrimary),
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/add_edit_tricount',
                    arguments: tricount,
                  );
                },
              ),
              IconButton(
                icon: Icon(Icons.delete, color: colorScheme.onPrimary),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Confirmation'),
                      content: const Text('Are you sure you want to delete this operation?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes')),
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    try {
                      final token = await ref.read(securityProvider.future);
                      if (token == null) throw Exception("Non authentifié");

                      await TricountService.deleteTricount(id: tricount.id, token: token);
                      ref.invalidate(tricountsProvider);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tricount supprimé')),
                      );

                      Navigator.pop(context); // Retour après suppression
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Erreur lors de la suppression : $e')),
                      );
                    }
                  }
                },
              ),
            ],
          ),
          body: operations.isEmpty
              ? Center(
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              margin: const EdgeInsets.symmetric(horizontal: 24),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Your tricount is empty!",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text("Click below to add your first expense!"),
                    const SizedBox(height: 16),
                    Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            '/add_edit_operation',
                            arguments: {
                              'tricount': tricount,
                              'operation': null,
                            },
                          );
                        },
                        child: Text(
                          "Add an expense",
                          style: TextStyle(color: colorScheme.onPrimary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
              : Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: GestureDetector(
                  onTap: () {
                    ref.invalidate(tricountsProvider);
                    Navigator.pushNamed(
                      context,
                      '/balance',
                      arguments: tricount.id,
                    );
                  },
                  child: Card(
                    color: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      width: double.infinity,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.compare_arrows, color: Colors.blue),
                          const SizedBox(width: 10),
                          Text(
                            "View Balance",
                            style: TextStyle(
                              color: Colors.white,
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
                child: ListView.builder(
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
                        key: ValueKey(op.id),
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        "${op.amount.toStringAsFixed(2)} €",
                                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        _formatDate(op.operationDate),
                                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text("Paid by $initiatorName", style: TextStyle(color: Colors.grey[700])),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "MY TOTAL",
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${(tricount.myTotal ?? 0).toStringAsFixed(2)} €\n',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    FloatingActionButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          '/add_edit_operation',
                          arguments: {
                            'tricount': tricount,
                            'operation': null,
                          },
                        );
                      },
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimary),
                      tooltip: "Ajouter une opération",
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "TOTAL EXPENSES",
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${(tricount.totalExpenses ?? 0).toStringAsFixed(2)} €\n',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(DateTime d) {
    return "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}";
  }
}
