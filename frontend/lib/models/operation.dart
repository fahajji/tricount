import 'repartition.dart'; 

class Operation {
  final int id;
  final String title;
  final double amount;
  final DateTime operationDate;
  final int initiator;
  final int tricountId;
  final List<Repartition> repartitions;

  Operation({
    required this.id,
    required this.title,
    required this.amount,
    required this.operationDate,
    required this.initiator,
    required this.tricountId,
    required this.repartitions,
  });

  factory Operation.fromJsonWhitoutRepartitions(Map<String, dynamic> json) => Operation(
    id: json['id'],
    title: json['title'],
    amount: (json['amount'] as num).toDouble(),
    operationDate: DateTime.parse(json['operation_date']),
    initiator: json['initiator'],
    tricountId: json['tricount_id'],
    repartitions: [],
  );

  factory Operation.fromJson(Map<String, dynamic> json) => Operation(
    id: json['id'],
    title: json['title'],
    amount: (json['amount'] as num).toDouble(),
    operationDate: DateTime.parse(json['operation_date']),
    initiator: json['initiator'],
    tricountId: json['tricount_id'],
    repartitions: (json['repartitions'] as List<dynamic>)
        .map((e) => Repartition.fromJson(e))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'operation_date': operationDate.toIso8601String(),
    'initiator': initiator,
    'tricount_id': tricountId,
    'repartitions': repartitions.map((r) => r.toJson()).toList(),
  };
}
