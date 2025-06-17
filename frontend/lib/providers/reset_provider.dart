import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/core/services/reset_service.dart';

final resetProvider = FutureProvider<void>((ref) async {
  await ResetService.resetDatabase();
});
