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
      if (data is Map<String, dynamic>) {
        return data.entries.map((e) {
          return Repartition(user: int.parse(e.key), weight: e.value as int);
        }).toList();
      } else if (data is List) {
        return data.map((e) => Repartition.fromJson(e)).toList();
      } else if (data is String) {
        final decoded = jsonDecode(data);
        if (decoded is List) {
          return decoded.map((e) => Repartition.fromJson(e)).toList();
        } else if (decoded is Map<String, dynamic>) {
          return decoded.entries.map((e) {
            return Repartition(user: int.parse(e.key), weight: e.value as int);
          }).toList();
        }
      }
      return [];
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


String? validateTitle(String? val) {
  if (val == null || val.trim().isEmpty) {
    return 'Required';
  }
  if (val.trim().length < 3) {
    return 'Must be at least 3 characters long';
  }
  return null;
}


String? validateAmount(String? val) {
  final value = double.tryParse(val?.replaceAll(',', '.') ?? '');
  if (val == null || value == null || value <= 0) return 'Enter a valid amount';
  return null;
}

String? validatePaidBy(int? val) {
  if (val == null) return 'Select a payer';
  return null;
}

String? validateDate(DateTime? val) {
  if (val == null) return 'Date required';
  return null;
}
