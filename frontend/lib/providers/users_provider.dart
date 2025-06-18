import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/core/services/user_service.dart'; // Import OK
import 'package:prbd_2425_g01/core/services/balance_service.dart';
import 'package:prbd_2425_g01/models/user.dart';
import 'package:prbd_2425_g01/models/user_balance.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

final usersProvider = FutureProvider<Map<int, String>>((ref) async {
  final authState = ref.watch(securityProvider);
  if (authState is! AsyncData || authState.value == null) {
    throw Exception("Utilisateur non authentifié");
  }
  final token = authState.value!;
  return UserService.fetchAllUsers(token: token);
});

final currentUserIdProvider = Provider<int?>((ref) {
  final authState = ref.watch(securityProvider);
  if (authState is! AsyncData || authState.value == null) {
    return null;
  }

  final token = authState.value!;
  final decodedToken = JwtDecoder.decode(token);
  return int.tryParse(decodedToken['sub'].toString());
});

final currentUserProvider = FutureProvider<User>((ref) async {
  final authState = ref.watch(securityProvider);
  if (authState is! AsyncData || authState.value == null) {
    throw Exception("Utilisateur non authentifié");
  }

  final token = authState.value!;
  return UserService.fetchCurrentUser(token: token);
});

final enrichedBalancesProvider = FutureProvider.family<List<UserBalance>, int>((ref, tricountId) async {
  final authState = ref.watch(securityProvider);
  if (authState is! AsyncData || authState.value == null) {
    throw Exception("Utilisateur non authentifié");
  }
  final token = authState.value!;

  final balances = await BalanceService.fetchBalance(tricountId, token);
  final users = await ref.watch(usersProvider.future); // Map<int, String>

  return balances.map((b) {
    final fullName = users[b.userId] ?? 'Utilisateur inconnu';
    return UserBalance(
      userId: b.userId,
      balance: b.balance,
      fullName: fullName,
    );
  }).toList();
});
