import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/core/services/tricount_service.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/providers/users_provider.dart';
import 'package:prbd_2425_g01/core/services/user_service.dart';

class AddEditTricountPage extends ConsumerStatefulWidget {
  final Tricount? initialTricount;

  const AddEditTricountPage({Key? key, this.initialTricount}) : super(key: key);

  @override
  ConsumerState<AddEditTricountPage> createState() => _TricountFormPageState();
}

class _TricountFormPageState extends ConsumerState<AddEditTricountPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  String? _titleError;
  bool _saving = false;

  List<String> participants = [];
  Map<int, String> allUsers = {};
  String? currentUser;
  int? currentUserId;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTricount?.title ?? '');
    _descriptionController = TextEditingController(text: widget.initialTricount?.description ?? '');
    _loadUsers();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    try {
      final token = await ref.read(securityProvider.future);
      if (token == null) return;

      final userMap = await ref.read(usersProvider.future);
      final myId = await ref.read(currentUserIdProvider.future);
      final myName = userMap[myId];

      if (myName == null) throw Exception("Utilisateur courant introuvable");

      setState(() {
        currentUser = myName;
        currentUserId = myId;
        allUsers = Map.of(userMap)..remove(myId);

        if (widget.initialTricount != null) {
          participants = widget.initialTricount!.participants
              .map((p) => p.fullName) 
              .toList();

          if (!participants.contains(myName)) {
            participants.insert(0, myName);
          } else if (participants[0] != myName) {
            participants.remove(myName);
            participants.insert(0, myName);
          }
        } else {
          participants = [myName];
        }

      });
    } catch (e) {
      print('Erreur de chargement des utilisateurs: $e');
    }
  }

  Future<void> _saveTricount() async {
    final token = await ref.read(securityProvider.future);
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Utilisateur non authentifié")),
      );
      return;
    }

    if (title.isEmpty || title.length < 3) {
      setState(() {
        _titleError = 'Le titre doit comporter au moins 3 caractères';
      });
      return;
    }

    setState(() {
      _titleError = null;
      _saving = true;
    });

    try {
      final participantIds = await _fetchParticipantIds(participants);

      final tricountId = widget.initialTricount?.id ?? 0;

      final savedTricount = await TricountService.saveTricount(
        id: tricountId,
        title: title,
        description: description.isEmpty ? null : description,
        participants: participantIds,
        token: token,
      );

      setState(() {
        _saving = false;
      });

      Navigator.pop(context, savedTricount);
    } catch (e) {
      setState(() {
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la sauvegarde: $e')),
      );
    }
  }

  Future<List<int>> _fetchParticipantIds(List<String> names) async {
    final userMap = await ref.read(usersProvider.future);
    final nameToId = {for (var entry in userMap.entries) entry.value: entry.key};

    return names.map((name) {
      if (!nameToId.containsKey(name)) {
        throw Exception('Nom introuvable: $name');
      }
      return nameToId[name]!;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    // On filtre allUsers pour retirer ceux déjà participants
    final availableUsers = allUsers.entries
        .where((entry) => !participants.contains(entry.value))
        .toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    final isEditing = widget.initialTricount != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier un Tricount' : 'Ajouter un Tricount', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: _saving
                ? SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            )
                : Icon(Icons.save, color: Colors.white),
            onPressed: _saving ? null : _saveTricount,
            tooltip: 'Enregistrer',
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Titre',
                  errorText: _titleError,
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              SizedBox(height: 20),
              Text('Participants', style: TextStyle(fontSize: 18)),
              SizedBox(height: 10),
              ...participants.map((p) {
                final isCreator = p == currentUser;
                return ListTile(
                  leading: Icon(
                    isCreator ? Icons.account_circle : Icons.person,
                    color: isCreator ? Colors.blue : null,
                  ),
                  title: Text(p),
                  trailing: isCreator
                      ? Icon(Icons.remove_circle_outline, color: Colors.grey) // Non supprimable
                      : IconButton(
                    icon: Icon(Icons.remove_circle_outline),
                    onPressed: () {
                      setState(() {
                        participants.remove(p);
                      });
                    },
                  ),
                );
              }).toList(),
              SizedBox(height: 10),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  hintText: 'Ajouter un participant',
                  border: OutlineInputBorder(),
                ),
                items: availableUsers
                    .map((entry) => DropdownMenuItem<String>(
                  value: entry.value,
                  child: Text(entry.value),
                ))
                    .toList(),
                onChanged: (val) {
                  if (val != null && !participants.contains(val)) {
                    setState(() {
                      // Insérer en deuxième position (après le créateur)
                      participants.insert(1, val);
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
