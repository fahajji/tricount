import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/core/services/user_service.dart';
import 'package:prbd_2425_g01/models/user.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

final usersProvider = FutureProvider<Map<int, String>>((ref) async {
  final authState = ref.watch(securityProvider);
  if (authState is! AsyncData || authState.value == null) {
    throw Exception("Utilisateur non authentifié");
  }
  final token = authState.value!;
  return fetchAllUsers(token: token);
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
  return fetchCurrentUser(token: token);
});
