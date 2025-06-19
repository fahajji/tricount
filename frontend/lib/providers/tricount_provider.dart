  import 'package:hooks_riverpod/hooks_riverpod.dart';
  import 'package:prbd_2425_g01/providers/security_provider.dart';
  import 'package:prbd_2425_g01/models/tricount.dart';
  import 'package:prbd_2425_g01/core/services/tricount_service.dart';
  import 'package:collection/collection.dart';
  
  final tricountsProvider = FutureProvider<List<Tricount>>((ref) async {
    final authState = ref.watch(securityProvider);
  
    if (authState is! AsyncData || authState.value == null) {
      return [];
    }
  
    final token = authState.value!;
    return TricountService.fetchTricounts(token);
  });
  
  final tricountByIdProvider = Provider.family<Tricount?, int>((ref, tricountId) {
    final tricountsAsync = ref.watch(tricountsProvider);
  
    return tricountsAsync.maybeWhen(
      data: (tricounts) => tricounts.firstWhereOrNull((t) => t.id == tricountId),
      orElse: () => null,
    );
  });
  
  Future<void> saveTricount(Tricount tricount) async {
    final error = Tricount.validateTitle(tricount.title) ?? Tricount.validateDescription(tricount.description);
    if (error != null) {
      throw Exception(error);
    }
  }
