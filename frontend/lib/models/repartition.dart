class Repartition {
  final int user;
  final int weight;

  Repartition({required this.user, required this.weight});

  factory Repartition.fromJson(Map<String, dynamic> json) {
    if (json['users'] == null || json['weight'] == null) {
      throw Exception("Champ null dans Repartition: $json");
    }

    return Repartition(
      user: json['users'],    
      weight: json['weight'],
    );
  }
  
  Map<String, dynamic> toJson() => {
    'user': user,
    'weight': weight,
  };
}
