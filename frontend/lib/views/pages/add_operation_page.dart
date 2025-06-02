import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/providers/users_provider.dart';
import 'package:prbd_2425_g01/providers/tricount_provider.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';

// Fonction de formatage personnalisée sans package intl
String formatDate(DateTime date) {
  return "${date.day.toString().padLeft(2, '0')}/"
      "${date.month.toString().padLeft(2, '0')}/"
      "${date.year}";
}

class AddOperationPage extends ConsumerStatefulWidget {
  final Tricount tricount;

  AddOperationPage({required this.tricount});

  @override
  ConsumerState<AddOperationPage> createState() => _AddOperationPageState();
}

class _AddOperationPageState extends ConsumerState<AddOperationPage> {
  final _formKey = GlobalKey<FormState>();
  String title = '';
  double amount = 0;
  DateTime selectedDate = DateTime.now();
  int? paidBy;
  final Map<int, int> ratios = {}; 

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(usersProvider);
    final currentUserId = ref.read(securityProvider.notifier).userId;

    return Scaffold(
      appBar: AppBar(title: Text("Add Operation")),
      body: usersAsync.when(
        loading: () => Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (usersMap) {
          final participants = usersMap.entries
              .where((entry) => widget.tricount.participantIds.contains(entry.key))
              .toList()
            ..sort((a, b) => a.value.compareTo(b.value));

          paidBy ??= currentUserId;

          return Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.all(16),
              children: [
                TextFormField(
                  decoration: InputDecoration(labelText: 'Title'),
                  onChanged: (val) => title = val,
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Amount'),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => amount = double.tryParse(val) ?? 0,
                  validator: (val) => val == null || double.tryParse(val) == null ? 'Required' : null,
                ),
                ListTile(
                  title: Text("Operation Date: ${formatDate(selectedDate)}"),
                  trailing: Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => selectedDate = picked);
                  },
                ),
                DropdownButtonFormField<int>(
                  decoration: InputDecoration(labelText: 'Paid by'),
                  value: paidBy,
                  items: participants.map((entry) => DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  )).toList(),
                  onChanged: (val) => setState(() => paidBy = val),
                ),
                SizedBox(height: 20),
                Text("From whom", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Divider(),
                ...participants.map((entry) {
                  final id = entry.key;
                  final name = entry.value;
                  final ratio = ratios[id] ?? 1;
                  final ratioTotal = ratios.values.fold<int>(0, (a, b) => a + b);
                  final ratioAmount = ratioTotal == 0 ? 0.0 : amount * ratio / ratioTotal;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: CheckboxListTile(
                        title: Text(name),
                        value: ratios.containsKey(id),
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) ratios[id] = 1;
                            else ratios.remove(id);
                          });
                        },
                      )),
                      Column(
                        children: [
                          Text("${ratio}X"),
                          Text("${ratioAmount.toStringAsFixed(2)} €"),
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.remove),
                                onPressed: ratios.containsKey(id) && ratio > 1
                                    ? () => setState(() => ratios[id] = ratio - 1)
                                    : null,
                              ),
                              IconButton(
                                icon: Icon(Icons.add),
                                onPressed: ratios.containsKey(id)
                                    ? () => setState(() => ratios[id] = ratio + 1)
                                    : null,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  );
                }).toList(),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate() && paidBy != null && ratios.isNotEmpty) {
                      // TODO: envoyer vers backend
                    }
                  },
                  child: Text("Save Operation"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
