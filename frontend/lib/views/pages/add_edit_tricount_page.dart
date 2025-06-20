import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/core/services/tricount_service.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/providers/tricount_provider.dart';
import 'package:prbd_2425_g01/providers/user_provider.dart';

class AddEditTricountPage extends ConsumerStatefulWidget {
  final Tricount? initialTricount;

  const AddEditTricountPage({Key? key, this.initialTricount}) : super(key: key);

  @override
  ConsumerState<AddEditTricountPage> createState() => _AddEditTricountPageState();
}

class _AddEditTricountPageState extends ConsumerState<AddEditTricountPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  String? _titleError;
  String? _descriptionError;
  bool _saving = false;

  List<String> participants = [];
  Map<int, String> allUsers = {};
  String? currentUser;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTricount?.title ?? '');
    _descriptionController = TextEditingController(text: widget.initialTricount?.description ?? '');

    // Initialize errors based on initial text (title is required)
    _titleError = (_titleController.text.trim().isEmpty) ? 'required' : null;
    _descriptionError = null; // Description is optional

    _loadUsersAndInitParticipants();

    _titleController.addListener(_validateTitle);
    _descriptionController.addListener(_validateDescription);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _validateTitle() {
    final text = _titleController.text.trim();
    String? error;
    if (text.isEmpty) {
      error = 'required';
    } else if (text.length < 3) {
      error = 'minimum 3 characters';
    }
    if (error != _titleError) {
      setState(() {
        _titleError = error;
      });
    }
  }

  void _validateDescription() {
    final text = _descriptionController.text.trim();
    String? error;
    if (text.isNotEmpty && text.length < 3) {
      error = 'minimum 3 characters';
    }
    if (error != _descriptionError) {
      setState(() {
        _descriptionError = error;
      });
    }
  }

  Future<void> _loadUsersAndInitParticipants() async {
    try {
      final token = await ref.read(securityProvider.future);
      if (token == null) return;

      final fullName = ref.read(securityProvider.notifier).fullName;
      if (fullName == null) throw Exception("User name not found");

      final userMap = await ref.read(usersProvider.future);

      setState(() {
        currentUser = fullName;
        allUsers = Map.of(userMap);

        // Use a Set to avoid duplicates, and add creator only once
        Set<String> tempParticipants = {};

        // Add current user first
        tempParticipants.add(fullName);

        // Add existing participants from the tricount (if editing)
        if (widget.initialTricount != null) {
          for (var p in widget.initialTricount!.participants) {
            if (p.fullName != fullName) {
              tempParticipants.add(p.fullName);
            }
          }
        }

        participants = tempParticipants.toList();

        // Sort participants except the creator who stays first
        if (participants.length > 1) {
          final creator = participants[0];
          final others = participants.sublist(1);
          others.sort((a, b) => a.compareTo(b));
          participants = [creator, ...others];
        }
      });
    } catch (e) {
      debugPrint('Error loading users: $e');
    }
  }

  Future<void> _saveTricount() async {
    final token = await ref.read(securityProvider.future);
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not authenticated")),
      );
      return;
    }

    _validateTitle();
    _validateDescription();

    if (_titleError != null || _descriptionError != null) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      // Defensive: Ensure currentUser is only once in participants, at index 0
      participants.removeWhere((p) => p == currentUser);
      participants.insert(0, currentUser!);

      // Remove duplicates while preserving order
      final seen = <String>{};
      final uniqueParticipants = <String>[];
      for (final p in participants) {
        if (seen.add(p)) {
          uniqueParticipants.add(p);
        }
      }

      final participantIds = await _fetchParticipantIds(uniqueParticipants);
      final tricountId = widget.initialTricount?.id ?? 0;

      final savedTricount = await TricountService.saveTricount(
        id: tricountId,
        title: title,
        description: description.isEmpty ? null : description,
        participants: participantIds,
        token: token,
      );

      ref.invalidate(tricountsProvider);

      setState(() {
        _saving = false;
      });

      Navigator.pushReplacementNamed(
        context,
        '/view_tricount',
        arguments: savedTricount,
      );
    } catch (e) {
      setState(() {
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving tricount: $e')),
      );
    }
  }

  Future<List<int>> _fetchParticipantIds(List<String> names) async {
    final userMap = await ref.read(usersProvider.future);
    final nameToId = {for (var entry in userMap.entries) entry.value: entry.key};

    return names.map((name) {
      if (!nameToId.containsKey(name)) {
        throw Exception('Name not found: $name');
      }
      return nameToId[name]!;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final availableUsers = allUsers.entries
        .where((entry) => !participants.contains(entry.value))
        .toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    final isEditing = widget.initialTricount != null;
    final hasErrors = (_titleError != null || _descriptionError != null);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Tricount' : 'Add Tricount', style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: _saving
                ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            )
                : const Icon(Icons.save, color: Colors.white),
            onPressed: (_saving || hasErrors) ? null : _saveTricount,
            tooltip: 'Save',
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: (currentUser == null)
            ? const Center(child: CircularProgressIndicator())
            : Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  errorText: _titleError,
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: _titleError != null ? Colors.red : Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: _titleError != null ? Colors.red : Colors.blue),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  errorText: _descriptionError,
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: _descriptionError != null ? Colors.red : Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: _descriptionError != null ? Colors.red : Colors.blue),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Participants', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 10),
              ...participants.map((p) {
                final isCreator = p == currentUser;
                return ListTile(
                  leading: Icon(
                    isCreator ? Icons.account_circle : Icons.person,
                    color: isCreator ? Colors.blue : null,
                  ),
                  title: Text(p),
                  trailing: isCreator
                      ? IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: Colors.grey),
                    onPressed: null,
                  )
                      : IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () {
                      setState(() {
                        participants.remove(p);
                      });
                    },
                  ),
                );
              }).toList(),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  hintText: 'Add a new Participant',
                  border: OutlineInputBorder(),
                ),
                value: null,
                items: availableUsers
                    .map((entry) => DropdownMenuItem<String>(
                  value: entry.value,
                  child: Text(entry.value),
                ))
                    .toList(),
                onChanged: (val) {
                  if (val != null && !participants.contains(val)) {
                    setState(() {
                      // Insert after creator at index 1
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
