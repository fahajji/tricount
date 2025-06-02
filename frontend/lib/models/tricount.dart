import 'package:prbd_2425_g01/models/security.dart';

class Tricount {
  final int id;
  final String title;
  final String? description;
  final DateTime createdAt;
  final int creator;
  final int? nbParticipants;
  final List<int> participantIds; // ✅ Ajouté

  Tricount({
    required this.id,
    required this.title,
    this.description,
    required this.createdAt,
    required this.creator,
    this.nbParticipants,
    required this.participantIds, // ✅ Ajouté
  });

  factory Tricount.fromJson(Map<String, dynamic> json) => Tricount(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    createdAt: DateTime.parse(json['created_at']),
    creator: json['creator'],
    nbParticipants: json['nb_participants'],
    participantIds: List<int>.from(json['participant_ids'] ?? []), // ✅ Ajouté
  );

  static String? validateTitle(String? title) {
    if (title == null || title.trim().isEmpty) return 'required';
    if (title.trim().length < 3) return 'must be at least 3 characters';
    return null;
  }

  static Future<String?> validateTitleUnicity(String? value) async {
    if (value == null || value.trim().isEmpty) return 'required';

    bool available = await Security.checkTricountTitleAvailable(
      title: value.trim(),
    );
    return available ? null : 'title already exists';
  }

  static String? validateDescription(String? description) {
    if (description == null || description.trim().isEmpty) return 'required';
    return null;
  }
}
