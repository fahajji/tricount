class Participant {
  final int id;
  final String email;
  final String fullName;
  final String? iban;
  final String role;

  Participant({
    required this.id,
    required this.email,
    required this.fullName,
    this.iban,
    required this.role,
  });

  factory Participant.fromJson(Map<String, dynamic> json) => Participant(
    id: json['id'],
    email: json['email'],
    fullName: json['full_name'],
    iban: json['iban'],
    role: json['role'],
  );
}
