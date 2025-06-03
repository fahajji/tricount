import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/core/services/tricount_service.dart';
import 'package:prbd_2425_g01/providers/tricounts_provider.dart';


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
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _dateController = TextEditingController();

  double amount = 0;
  DateTime selectedDate = DateTime.now();
  int? paidBy;
  final Map<int, int> ratios = {};

  @override
  void initState() {
    super.initState();
    _dateController.text = formatDate(selectedDate);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentUserId = ref.read(securityProvider.notifier).userId;
      setState(() {
        paidBy = currentUserId;
        for (final p in widget.tricount.participants) {
          ratios[p.id] = 1; // initialiser avec 1x pour tous
        }
      });
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final participants = widget.tricount.participants
      ..sort((a, b) => a.fullName.compareTo(b.fullName));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("Add Operation", style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.save, color: Colors.white),
              onPressed: () async {
                if (_formKey.currentState!.validate() && paidBy != null && ratios.isNotEmpty) {
                  final token = ref.read(securityProvider).value;
                  if (token == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Utilisateur non authentifié.")),
                    );
                    return;
                  }

                  final success = await TricountService.saveOperation(
                    tricountId: widget.tricount.id,
                    title: _titleController.text.trim(),
                    amount: amount,
                    date: selectedDate,
                    paidBy: paidBy!,
                    ratios: ratios,
                    token: token,
                  );

                  if (success) {
                    // Refresh du provider tricountsProvider
                    ref.refresh(tricountsProvider);

                    // Retour à la liste
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Erreur lors de la sauvegarde de l'opération.")),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Please fill all required fields.")),
                  );
                }
              }
          )
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Title (*)',
                border: OutlineInputBorder(),
              ),
              validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: 'Amount (*)',
                prefixText: '€ ',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              onChanged: (val) => setState(() {
                amount = double.tryParse(val.replaceAll(',', '.')) ?? 0;
              }),
              validator: (val) =>
              val == null || double.tryParse(val.replaceAll(',', '.')) == null
                  ? 'Required'
                  : null,
            ),
            SizedBox(height: 16),
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setState(() {
                    selectedDate = picked;
                    _dateController.text = formatDate(picked);
                  });
                }
              },
              child: AbsorbPointer(
                child: TextFormField(
                  controller: _dateController,
                  decoration: InputDecoration(
                    labelText: 'Operation Date (*)',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            DropdownButtonFormField<int>(
              decoration: InputDecoration(
                labelText: 'Paid by (*)',
                border: OutlineInputBorder(),
              ),
              value: paidBy,
              items: participants
                  .map((p) => DropdownMenuItem(
                value: p.id,
                child: Text(p.fullName),
              ))
                  .toList(),
              onChanged: (val) => setState(() => paidBy = val),
            ),
            SizedBox(height: 24),
            Text("From whom?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Divider(),
            ...participants.map((p) {
              final id = p.id;
              final name = p.fullName;
              final ratio = ratios[id] ?? 0;
              final totalRatio = ratios.values.fold<int>(0, (a, b) => a + b);
              final ratioAmount = totalRatio == 0 ? 0.0 : amount * ratio / totalRatio;

              return Container(
                margin: EdgeInsets.symmetric(vertical: 6),
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey.shade100,
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: ratio > 0,
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            ratios[id] = 1;
                          } else {
                            ratios.remove(id);
                          }
                        });
                      },
                    ),
                    Expanded(
                      child: Text(name, style: TextStyle(fontSize: 16)),
                    ),
                    if (ratio > 0)
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                "${ratio}x",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text("${ratioAmount.toStringAsFixed(2)} €"),
                            ],
                          ),
                          SizedBox(width: 8),
                          IconButton(
                            icon: Icon(Icons.remove),
                            onPressed: ratio > 1
                                ? () => setState(() => ratios[id] = ratio - 1)
                                : null,
                          ),
                          IconButton(
                            icon: Icon(Icons.add),
                            onPressed: () => setState(() => ratios[id] = ratio + 1),
                          ),
                        ],
                      ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
