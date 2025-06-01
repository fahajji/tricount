import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:prbd_2425_g01/providers/security_provider.dart';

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
      Uri.parse('http://localhost:3000/users'), // À adapter selon ton endpoint
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as List;
      final me = data.firstWhere((e) => e['is_self'] == true)['full_name'];
      final userList = data.map((e) => e['full_name'] as String).toList();

      setState(() {
        currentUser = me;
        allUsers = userList.where((name) => name != me).toList();
        participants = [me]; // Ajout automatique du connecté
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

  Future<void> _submitForm() async {
    final token = await ref.read(securityProvider.future);
    final title = _titleController.text.trim();

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Utilisateur non authentifié")),
      );
      return;
    }

    setState(() {
      _checkingTitle = true;
      _titleError = null;
    });

    final isUnique = await isTitleUnique(title, token);

    if (!isUnique) {
      setState(() {
        _titleError = 'This title already exists';
        _checkingTitle = false;
      });
      return;
    }

    setState(() {
      _checkingTitle = false;
    });

    print('Tricount créé avec :');
    print('Title: $title');
    print('Description: ${_descriptionController.text}');
    print('Participants: $participants');

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Tricount'),
        backgroundColor: Colors.blue,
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
              if (_checkingTitle)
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
                maxLines: 1, // même taille que title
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
                            participants.insert(1, val); // au-dessus du dernier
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
              ElevatedButton(
                onPressed: _submitForm,
                child: Text('Create Tricount'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  textStyle: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
