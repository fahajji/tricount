import 'repartition.dart';
import 'dart:convert';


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

  static List<Repartition> _parseRepartitions(dynamic data) {
    if (data == null) return [];

    try {
      final list = data is String
          ? List<Map<String, dynamic>>.from(
          (jsonDecode(data) as List).map((e) => e as Map<String, dynamic>))
          : List<Map<String, dynamic>>.from(
          (data as List).map((e) => Map<String, dynamic>.from(e)));

      return list.map(Repartition.fromJson).toList();
    } catch (e) {
      print('Erreur lors du parsing des répartitions : $e');
      return [];
    }
  }


  factory Operation.fromJsonWhitoutRepartitions(Map<String, dynamic> json) => Operation(
    id: json['id'],
    title: json['title'],
    amount: (json['amount'] as num).toDouble(),
    operationDate: DateTime.parse(json['operation_date']),
    initiator: json['initiator'],
    tricountId: json['tricount_id'],
    repartitions: [],
  );

  factory Operation.fromJson(Map<String, dynamic> json) {
    try {
      return Operation(
        id: json['id'] ?? -1,
        title: json['title'] ?? 'Untitled',
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        operationDate: DateTime.tryParse(json['operation_date'] ?? '') ?? DateTime.now(),
        initiator: json['initiator'] ?? -1,
        tricountId: json['tricount_id'] ?? -1,
        repartitions: _parseRepartitions(json['repartitions']),
      );
    } catch (e) {
      print('Erreur dans Operation.fromJson: $e');
      rethrow;
    }
  }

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


