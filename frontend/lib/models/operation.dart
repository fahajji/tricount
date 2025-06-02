class Operation {
  final int id;
  final String title;
  final double amount;
  final DateTime operationDate;
  final int initiator;
  final int tricountId;

  Operation({
    required this.id,
    required this.title,
    required this.amount,
    required this.operationDate,
    required this.initiator,
    required this.tricountId,
  });

  factory Operation.fromJson(Map<String, dynamic> json) => Operation(
    id: json['id'],
    title: json['title'],
    amount: (json['amount'] as num).toDouble(),
    operationDate: DateTime.parse(json['operation_date']),
    initiator: json['initiator'],
    tricountId: json['tricount_id'],
  );

  /// Calcule un split égal entre les participants (map userId -> montant)
  Map<int, double> calculateSplit(List<int> participants) {
    final share = amount / participants.length;
    final split = <int, double>{};
    for (final p in participants) {
      split[p] = share;
    }
    return split;
  }
}
