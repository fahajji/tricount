import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/models/operation.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/core/services/operation_service.dart';
import 'package:prbd_2425_g01/providers/tricount_provider.dart';


final operationsProvider = Provider.family<List<Operation>, int>((ref, tricountId) {
  final tricountsAsync = ref.watch(tricountsProvider);

  return tricountsAsync.maybeWhen(
    data: (tricounts) {
      final tricount = tricounts.firstWhere(
            (t) => t.id == tricountId,
        orElse: () => throw Exception('Tricount non trouvé'),
      );
      return tricount.operations;
    },
    orElse: () => [],
  );
});


Operation? findOperationById(List<Tricount> tricounts, int operationId) {
  for (final tricount in tricounts) {
    for (final operation in tricount.operations) {
      if (operation.id == operationId) {
        return operation;
      }
    }
  }
  return null;
}

final operationByIdProvider = Provider.family<Operation?, int>((ref, operationId) {
  final tricountsAsync = ref.watch(tricountsProvider);

  return tricountsAsync.maybeWhen(
    data: (tricounts) => findOperationById(tricounts, operationId),
    orElse: () => null,
  );
});


Future<void> deleteOperationById({
  required WidgetRef ref,
  required int operationId,
}) async {
  final auth = ref.read(securityProvider);

  if (auth is! AsyncData || auth.value == null) {
    throw Exception("Utilisateur non authentifié");
  }

  final token = auth.value!;

  await OperationService.deleteOperation(
    operationId: operationId,
    token: token,
  );
  ref.invalidate(tricountsProvider);
}

Future<Operation?> saveOperation({
  required WidgetRef ref,
  int? operationId,
  required int tricountId,
  required String title,
  required double amount,
  required DateTime date,
  required int paidBy,
  required Map<int, int> ratios, // c'est ce que tu passes
}) async {
  final auth = ref.read(securityProvider);

  if (auth is! AsyncData || auth.value == null) {
    throw Exception("Utilisateur non authentifié");
  }

  final token = auth.value!;

  return await OperationService.saveOperation(
    operationId: operationId,
    tricountId: tricountId,
    title: title,
    amount: amount,
    date: date,
    paidBy: paidBy,
    ratios: ratios, 
    token: token,
  );
}





