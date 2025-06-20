import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:collection/collection.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/core/services/tricount_service.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';

/// Fournit la liste des tricounts de l'utilisateur authentifié
final tricountsProvider = FutureProvider<List<Tricount>>((ref) async {
  final authState = ref.watch(securityProvider);

  if (authState is! AsyncData || authState.value == null) {
    return [];
  }

  final token = authState.value!;
  return TricountService.fetchTricounts(token);
});

/// Fournit un tricount spécifique par son ID à partir de [tricountsProvider]
final tricountByIdProvider = Provider.family<Tricount?, int>((ref, tricountId) {
  final tricountsAsync = ref.watch(tricountsProvider);

  return tricountsAsync.maybeWhen(
    data: (tricounts) => tricounts.firstWhereOrNull((t) => t.id == tricountId),
    orElse: () => null,
  );
});

/// Permet de sauvegarder (ajouter/modifier) un tricount
final saveTricountProvider = Provider.autoDispose<Future<void> Function(Tricount)>((ref) {
  return (Tricount tricount) async {
    final authState = ref.read(securityProvider);
    if (authState is! AsyncData || authState.value == null) {
      throw Exception("Utilisateur non authentifié");
    }
    final token = authState.value!;

    final error = TricountService.validateTricount(tricount.title, tricount.description);
    if (error != null) throw Exception(error);

    await TricountService.saveTricount(
      id: tricount.id,
      title: tricount.title,
      description: tricount.description,
      participants: tricount.participants.map((p) => p.id).toList(),
      token: token,
    );

    // Rafraîchit la liste après modification
    ref.invalidate(tricountsProvider);
  };
});

/// Permet de supprimer un tricount
final deleteTricountProvider = Provider.autoDispose<Future<void> Function(int)>((ref) {
  return (int tricountId) async {
    final authState = ref.read(securityProvider);
    if (authState is! AsyncData || authState.value == null) {
      throw Exception("Utilisateur non authentifié");
    }
    final token = authState.value!;
    await TricountService.deleteTricount(id: tricountId, token: token);
    ref.invalidate(tricountsProvider);
  };
});
