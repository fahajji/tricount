import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/core/services/tricount_service.dart'; 

class AddTricountPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<AddTricountPage> createState() => _AddTricountPageState();
}

class _AddTricountPageState extends ConsumerState<AddTricountPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _titleError;
  bool _checkingTitle = false;
  bool _saving = false;

  List<String> participants = [];
  List<String> allUsers = [];
  String? currentUser;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    final token = await ref.read(securityProvider.future);
    if (token == null) return;

    final response = await http.get(
      Uri.parse('http://localhost:3000/users'), // adapte ton endpoint
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as List;
      final me = data.firstWhere((e) => e['is_self'] == true)['full_name'];
      final userList = data.map((e) => e['full_name'] as String).toList();

      setState(() {
        currentUser = me;
        allUsers = userList.where((name) => name != me).toList();
        participants = [me]; // connecté ajouté automatiquement
      });
    }
  }

  Future<bool> isTitleUnique(String title, String token) async {
    final response = await http.post(
      Uri.parse('http://localhost:3000/rpc/title_exists'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({'title_input': title}),
    );

    if (response.statusCode == 200) {
      final exists = json.decode(response.body) as bool;
      return !exists;
    } else {
      throw Exception('Erreur de vérification du titre');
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

    if (title.isEmpty) {
      setState(() {
        _titleError = 'Title cannot be empty';
      });
      return;
    }

    setState(() {
      _checkingTitle = true;
      _titleError = null;
      _saving = true;
    });

    try {
      final isUnique = await isTitleUnique(title, token);

      if (!isUnique) {
        setState(() {
          _titleError = 'This title already exists';
          _checkingTitle = false;
          _saving = false;
        });
        return;
      }

      final participantIds = await _fetchParticipantIds(participants, token);

      // Appel à ton service pour enregistrer le tricount
      final newTricount = await TricountService.saveTricount(
        id: 0,
        title: title,
        description: description,
        participants: participantIds,
        token: token,
      );

      setState(() {
        _checkingTitle = false;
        _saving = false;
      });

      // Retour à la page liste en renvoyant le nouveau tricount
      Navigator.pop(context, newTricount);
    } catch (e) {
      setState(() {
        _checkingTitle = false;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la sauvegarde: $e')),
      );
    }
  }

  /// Fonction utilitaire pour récupérer les ids des participants depuis leurs noms
  Future<List<int>> _fetchParticipantIds(List<String> names, String token) async {
    final response = await http.get(
      Uri.parse('http://localhost:3000/users'), // même endpoint que fetchUsers
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as List;

      final Map<String, int> nameToId = {
        for (var u in data) u['full_name']: u['id'],
      };

      // Convertir les noms sélectionnés en ids
      return names.map((name) => nameToId[name]!).toList();
    } else {
      throw Exception('Impossible de récupérer les ids des utilisateurs');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Tricount', style: TextStyle(color: Colors.white)),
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
            tooltip: 'Save Tricount',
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
                  labelText: 'Title',
                  errorText: _titleError,
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 8),
              if (_checkingTitle && !_saving)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Center(child: CircularProgressIndicator()),
                ),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 1,
              ),
              SizedBox(height: 20),
              Text('Participants', style: TextStyle(fontSize: 18)),
              SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      items: allUsers.map((p) {
                        return DropdownMenuItem<String>(
                          value: p,
                          child: Text(p),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null && !participants.contains(val)) {
                          setState(() {
                            participants.insert(1, val);
                          });
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Add a new participant',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.group_add),
                    onPressed: () {},
                  )
                ],
              ),
              SizedBox(height: 10),
              for (var p in participants)
                ListTile(
                  leading: Icon(
                    p == currentUser ? Icons.star : Icons.person,
                    color: p == currentUser ? Colors.amber : null,
                  ),
                  title: Text(p),
                  trailing: p == currentUser
                      ? null
                      : IconButton(
                    icon: Icon(Icons.remove_circle_outline),
                    onPressed: () {
                      setState(() {
                        participants.remove(p);
                      });
                    },
                  ),
                ),
              SizedBox(height: 30),
              // Bouton "Create Tricount" retiré comme demandé
            ],
          ),
        ),
      ),
    );
  }
}
