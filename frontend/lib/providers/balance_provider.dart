import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/user_balance.dart';
import 'package:prbd_2425_g01/core/services/balance_service.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/providers/users_provider.dart';

final balanceProvider = FutureProvider.family<List<UserBalance>, int>((ref, tricountId) async {
  final authState = ref.watch(securityProvider);
  if (authState is! AsyncData || authState.value == null) {
    throw Exception("Utilisateur non authentifié");
  }

  final token = authState.value!;
  final balances = await BalanceService.fetchBalance(tricountId, token);
  final users = await ref.watch(usersProvider.future); // Map<int, String>

  return balances.map((b) {
    return UserBalance(
      userId: b.userId,
      balance: b.balance,
      fullName: users[b.userId] ?? 'Inconnu',
    );
  }).toList();
});
