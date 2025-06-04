class Repartition {
  final int userId;
  final int weight;

  Repartition({
    required this.userId,
    required this.weight,
  });

  factory Repartition.fromJson(Map<String, dynamic> json) => Repartition(
    userId: json['user_id'],
    weight: json['weight'],
  );

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'weight': weight,
  };
}
