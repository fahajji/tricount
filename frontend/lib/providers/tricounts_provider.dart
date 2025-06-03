import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/core/services/tricount_service.dart';

final tricountsProvider = FutureProvider<List<Tricount>>((ref) async {
  final authState = ref.watch(securityProvider);

  if (authState is! AsyncData || authState.value == null) {
    return [];
  }

  final token = authState.value!;
  return TricountService.fetchTricounts(token);
});
