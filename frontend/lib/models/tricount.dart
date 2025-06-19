import 'participant.dart';
import 'operation.dart';

class Tricount {
  final int id;
  final String title;
  final String? description;
  final DateTime createdAt;
  final int creator;
  final List<Participant> participants;
  final double? totalExpenses;
  final double? myTotal;
  final List<Operation> operations; 

  Tricount({
    required this.id,
    required this.title,
    this.description,
    required this.createdAt,
    required this.creator,
    required this.participants,
    required this.totalExpenses,
    required this.myTotal,
    required this.operations,
  });

  static String? validateTitle(String? title) {
    if (title == null || title.trim().isEmpty) return 'required';
    if (title.trim().length < 3) return 'at least 3 characters';
    return null;
  }

  static String? validateDescription(String? desc) {
    if (desc == null || desc.trim().isEmpty) return null;
    if (desc.trim().length < 3) return 'at least 3 characters';
    return null;
  }

  factory Tricount.fromJson(Map<String, dynamic> json) => Tricount(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    createdAt: DateTime.parse(json['created_at']),
    creator: json['creator'],
    participants: (json['participants'] as List<dynamic>?)
        ?.map((p) => Participant.fromJson(p))
        .toList() ?? [],
    totalExpenses: (json['total_expenses'] ?? 0).toDouble(),
    myTotal: (json['my_total'] ?? 0).toDouble(),
    operations: (json['operations'] as List<dynamic>?)
        ?.whereType<Map<String, dynamic>>()
        .map(Operation.fromJson)
        .toList() ?? [],
  );
}
