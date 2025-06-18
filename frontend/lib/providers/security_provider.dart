import 'dart:async';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:prbd_2425_g01/core/tools/params.dart';
import 'package:prbd_2425_g01/models/security.dart';
import 'package:prbd_2425_g01/core/services/user_service.dart';

final securityProvider = AsyncNotifierProvider<SecurityNotifier, String?>(
      () => SecurityNotifier(),
);

class SecurityNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    state = AsyncData(Params.getValue('token'));
    return state.value;
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    try {
      final token = await Security.login(email, password);
      Params.setValue('token', token);
      state = AsyncData(token);
    } catch (e) {
      state = AsyncError(
        "Something went wrong!\nPlease try again later.",
        StackTrace.current,
      );
    }
  }

  void logout() {
    Params.clearValue('token');
    state = const AsyncData(null);
  }

  bool get isLoggedIn => email != null;

  String? get email => _decodeTokenField('sub');
  String? get fullName => _decodeTokenField('full_name');
  String? get role => _decodeTokenField('role');
  int? get userId {
    final raw = _decodeTokenField('user_id');
    return raw != null ? int.tryParse(raw.toString()) : null;
  }

  bool get isAdmin => role == 'admin';

  String? _decodeTokenField(String field) {
    final token = state.value;
    if (token == null) return null;
    try {
      final decoded = JwtDecoder.decode(token);
      return decoded[field]?.toString();
    } catch (_) {
      return null;
    }
  }

  Future<void> signup({
    required String email,
    required String fullName,
    String? iban,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      await UserService.signup(
        email: email,
        fullName: fullName,
        iban: iban ?? '',
        password: password,
      );
      await login(email, password);
    } catch (e, st) {
      state = AsyncError("Signup failed: ${e.toString()}", st);
    }

    try {
      await UserService.signup(email: email, fullName: fullName, password: password);
      print('Signup successful');
      await login(email, password);
      print('Login after signup successful');
    } catch (e, st) {
      print('Signup or login failed: $e');
      state = AsyncError("Signup failed: ${e.toString()}", st);
    }
  }
  
}
