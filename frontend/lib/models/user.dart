import 'package:prbd_2425_g01/models/security.dart';

class User {

  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) return 'required';
    return null;
  }

  static Future<String?> validateEmailUnicity(String? value) async {
    var res = await Security.checkEmailAvailable(
      email: value?.trim(),
    );
    return res ? null : 'not available';
  }
    
  
  static String? validateFullName(String? fullName) {
    if (fullName == null || fullName.isEmpty) {
      return 'required';
    } else if (fullName.length < 3) {
      return 'must be at least 3 characters';
    } else {
      return null;
    }
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'required';
    return null;
  }

  static String? validateConfirmPassword(String? value, String? password) {
    String? passwordError = validatePassword(value);
    if (passwordError != null) return passwordError;
    if (value != password) return 'passwords do not match';
    return null;
  }
}