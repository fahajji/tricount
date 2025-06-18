import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/core/tools/validating_text_editing_controller.dart';
import 'package:prbd_2425_g01/models/user.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';

class SignupPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  late ValidatingTextEditingController _emailController;
  late ValidatingTextEditingController _fullNameController;
  late ValidatingTextEditingController _ibanController;
  late ValidatingTextEditingController _passwordController;
  late ValidatingTextEditingController _confirmPasswordController;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();

    _emailController = ValidatingTextEditingController(
      validator: User.validateEmail,
      asyncValidator: User.validateEmailUnicity,
    )..onAfterValidated = _refresh;

    _fullNameController = ValidatingTextEditingController(
      validator: User.validateFullName,
      asyncValidator: User.validateFullNameUnicity,
    )..onAfterValidated = _refresh;

    _ibanController = ValidatingTextEditingController(
      validator: User.validateIban,
    )..onAfterValidated = _refresh;

    _passwordController = ValidatingTextEditingController(
      validator: User.validatePassword,
    )..onAfterValidated = _refresh;

    _confirmPasswordController = ValidatingTextEditingController(
      validator: (value) => User.validateConfirmPassword(value, _passwordController.text),
    )..onAfterValidated = _refresh;

    _passwordController.addListener(() {
      _confirmPasswordController.validate(); // Revalide si mot de passe change
    });
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _emailController.dispose();
    _fullNameController.dispose();
    _ibanController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool get _isFormValid =>
      _emailController.isValid == true &&
          _fullNameController.isValid == true &&
          _passwordController.isValid == true &&
          _confirmPasswordController.isValid == true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text(
          'Signup',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 60, 0, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: min(MediaQuery.of(context).size.width * 0.8, 250),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildTextField(_emailController, 'Email (*)', TextInputType.emailAddress),
                      const SizedBox(height: 16),
                      _buildTextField(_fullNameController, 'Full Name (*)', TextInputType.name),
                      const SizedBox(height: 16),
                      _buildTextField(_ibanController, 'IBAN', TextInputType.text),
                      const SizedBox(height: 16),
                      _buildTextField(_passwordController, 'Password (*)', TextInputType.visiblePassword, obscure: true),
                      const SizedBox(height: 16),
                      _buildTextField(_confirmPasswordController, 'Confirm your password (*)', TextInputType.visiblePassword, obscure: true),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: (_isFormValid && !_isSubmitting)
                      ? () async => await _submitForm(context)
                      : null,
                  child: _isSubmitting
                      ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('Signup'),
                  
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      ValidatingTextEditingController controller,
      String label,
      TextInputType type, {
        bool obscure = false,
      }) {
    return TextFormField(
      controller: controller,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: type,
      obscureText: obscure,
      obscuringCharacter: '*',
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        errorText: controller.errorText,
      ),
    );
  }

  Future<void> _submitForm(BuildContext context) async {
    setState(() => _isSubmitting = true);
    final valid = await _validateForm();
    if (!valid) {
      setState(() => _isSubmitting = false);
      return;
    }

    await ref.read(securityProvider.notifier).signup(
      email: _emailController.text.trim(),
      fullName: _fullNameController.text.trim(),
      iban: _ibanController.text.trim(),
      password: _passwordController.text,
    );

    if (context.mounted) {
      setState(() => _isSubmitting = false);
      Navigator.pushNamedAndRemoveUntil(context, '/tricounts', (route) => false);
    }
  }

  Future<bool> _validateForm() async {
    await Future.wait([
      _emailController.validateAndWait(),
      _fullNameController.validateAndWait(),
      _ibanController.validateAndWait(),
      _passwordController.validateAndWait(),
      _confirmPasswordController.validateAndWait(),
    ]);
    return _isFormValid;
  }
}
