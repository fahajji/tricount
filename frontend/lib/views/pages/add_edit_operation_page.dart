import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/providers/operation_provider.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/providers/user_provider.dart';
import 'package:prbd_2425_g01/models/operation.dart';

String formatDate(DateTime date) {
  return "${date.day.toString().padLeft(2, '0')}/"
      "${date.month.toString().padLeft(2, '0')}/"
      "${date.year}";
}

class AddEditOperationPage extends ConsumerStatefulWidget {
  final Tricount tricount;
  final Operation? operation;

  AddEditOperationPage({
    required this.tricount,
    this.operation,
  });

  @override
  ConsumerState<AddEditOperationPage> createState() => _AddEditOperationPageState();
}

class _AddEditOperationPageState extends ConsumerState<AddEditOperationPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _dateController = TextEditingController();

  double amount = 0;
  DateTime selectedDate = DateTime.now();
  int? paidBy;
  final Map<int, int> ratios = {};

  bool get isEditing => widget.operation != null;

  @override
  void initState() {
    super.initState();
    print("operation = ${widget.operation}");
    print("repartitions = ${widget.operation?.repartitions}");

    if (isEditing) {
      final op = widget.operation!;
      amount = op.amount;
      _titleController.text = op.title;
      _amountController.text = op.amount.toString();
      selectedDate = op.operationDate;
      _dateController.text = formatDate(selectedDate);
      paidBy = op.initiator;
      setState(() {
        for (var r in op.repartitions) {
          ratios[r.user] = r.weight;
        }
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final currentUserId = await ref.read(currentUserIdProvider);
        if (!isEditing) {
          setState(() {
            paidBy = currentUserId;
            for (final p in widget.tricount.participants) {
              ratios[p.id] = 1;
            }
          });
        }
      } catch (e) {
        debugPrint("Erreur récupération userId : $e");
      }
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
        title: Text(
          isEditing ? "Edit Operation" : "Add Operation",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.save, color: Colors.white),
            tooltip: 'Save operation',
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;

                final currentUserId = await ref.read(currentUserIdProvider);
                final tricountId = widget.tricount.id;
                final title = _titleController.text.trim();
                final parsedAmount = double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0;
                final date = selectedDate;
                final initiator = paidBy;

                if (initiator == null || ratios.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Veuillez remplir tous les champs obligatoires.")),
                  );
                  return;
                }

                try {
                  final success = await saveOperation(
                    ref: ref,
                    operationId: widget.operation?.id,
                    tricountId: tricountId,
                    title: title,
                    amount: parsedAmount,
                    date: date,
                    paidBy: initiator,
                    ratios: ratios,
                  );

                  ref.invalidate(operationsProvider(tricountId));
                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Échec de la sauvegarde de l'opération : $e")),
                  );
                }
              }
          ),
          if (isEditing)
            IconButton(
              icon: Icon(Icons.delete, color: Colors.white),
              tooltip: 'Delete operation',
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      title: Text(
                        "Confirmation",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                      ),
                      content: Text("Are you sure you want to delete this operation?"),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text("Yes", style: TextStyle(color: Colors.blue)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text("No", style: TextStyle(color: Colors.blue)),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true && widget.operation != null) {
                    try {
                      final auth = ref.read(securityProvider);
                      if (auth is! AsyncData || auth.value == null) {
                        throw Exception("Utilisateur non authentifié");
                      }

                      await deleteOperationById(
                        ref: ref,
                        operationId: widget.operation!.id,
                      );

                      ref.invalidate(operationsProvider(widget.tricount.id));

                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Erreur lors de la suppression : $e")),
                      );
                    }
                  }
                }
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(labelText: 'Title (*)', border: OutlineInputBorder()),
              validator: (val) => val == null || val.trim().isEmpty ? 'Requis' : null,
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
              validator: (val) => val == null || double.tryParse(val.replaceAll(',', '.')) == null
                  ? 'Requis'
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
                  .map((p) => DropdownMenuItem(value: p.id, child: Text(p.fullName)))
                  .toList(),
              onChanged: (val) => setState(() => paidBy = val),
            ),
            SizedBox(height: 24),
            Text("From whom?", style: TextStyle(fontSize: 22)),
            Divider(),
            ...participants.where((p) => ratios.containsKey(p.id)).map((p) {
              final id = p.id;
              final name = p.fullName;
              final ratio = ratios[id]!;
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
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Checkbox + nom
                    Checkbox(
                      value: true,
                      onChanged: (checked) {
                        setState(() {
                          if (checked == false) {
                            ratios.remove(id);
                          }
                        });
                      },
                    ),
                    Expanded(
                      child: Text(name, style: TextStyle(fontSize: 16)),
                    ),

                    // Ratio & Montant
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text("$ratio X", style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text("${ratioAmount.toStringAsFixed(2)} €", style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                      ],
                    ),
                    SizedBox(width: 8),

                    // Boutons - +
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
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
            })
          ],
        ),
      ),
    );
  }
}
