import 'participant.dart'; 

class Tricount {
  final int id;
  final String title;
  final String? description;
  final DateTime createdAt;
  final int creator;
  final List<Participant> participants; 

  Tricount({
    required this.id,
    required this.title,
    this.description,
    required this.createdAt,
    required this.creator,
    required this.participants, 
  });

  factory Tricount.fromJson(Map<String, dynamic> json) => Tricount(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    createdAt: DateTime.parse(json['created_at']),
    creator: json['creator'],
    participants: (json['participants'] as List<dynamic>?)
        ?.map((p) => Participant.fromJson(p))
        .toList() ?? [],
  );


}
