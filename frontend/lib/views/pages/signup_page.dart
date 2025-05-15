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

  @override
  void initState() {
    super.initState();

    _emailController = ValidatingTextEditingController(
      validator: User.validateEmail,
      asyncValidator: User.validateEmailUnicity,
    );
    _emailController.onAfterValidated = () => setState(() {});

    _fullNameController = ValidatingTextEditingController(
      validator: User.validateFullName,
      asyncValidator: User.validateFullNameUnicity,
    );
    _fullNameController.onAfterValidated = () => setState(() {});


    _ibanController = ValidatingTextEditingController(
      validator: User.validateIban); 
    _ibanController.onAfterValidated = () => setState(() {});
    
    _passwordController =
        ValidatingTextEditingController(validator: User.validatePassword);
    _passwordController.onAfterValidated = () => setState(() {});

    _confirmPasswordController = ValidatingTextEditingController(
        validator: (value) =>
            User.validateConfirmPassword(value, _passwordController.text));
    _confirmPasswordController.onAfterValidated = () => setState(() {});
  }

  @override
  void dispose() {
    _emailController.dispose();
    _fullNameController.dispose();
    _ibanController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          'Signup',
           style: TextStyle(
             color: Colors.white,
           ),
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
                      _emailFormField(context, (_) => _submitForm(context)),
                      SizedBox(height: 16),
                      _fullNameFormField(context, (_) => _submitForm(context)),
                      SizedBox(height: 16),
                      _ibanFormField(context, (_) => _submitForm(context)),
                      SizedBox(height: 16),
                      _passwordFormField(context, (_) => _submitForm(context)),
                      SizedBox(height: 16),
                      _confirmPasswordFormField(context, (_) => _submitForm(context)),
                      SizedBox(height: 16),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () async => await _submitForm(context),
                  child: Text('Signup'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emailFormField(
      BuildContext context, Future<void> Function(String) onFieldSubmitted) {
    return TextFormField(
      autofocus: true,
      controller: _emailController,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: TextInputType.name,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: 'Email (*)',
        border: OutlineInputBorder(),
        errorText: _emailController.errorText,
      ),
    );
  }

  Widget _fullNameFormField(
      BuildContext context, Future<void> Function(String) onFieldSubmitted) {
    return TextFormField(
      autofocus: true,
      controller: _fullNameController,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: TextInputType.name,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: 'Full Name (*)',
        border: OutlineInputBorder(),
        errorText: _fullNameController.errorText,
      ),
    );
  }

  Widget _ibanFormField(
      BuildContext context, Future<void> Function(String) onFieldSubmitted) {
    return TextFormField(
      autofocus: true,
      controller: _ibanController,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: TextInputType.name,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: 'IBAN',
        border: OutlineInputBorder(),
        errorText: _ibanController.errorText,
      ),
    );
  }

  Widget _passwordFormField(
      BuildContext context, Future<void> Function(String) onFieldSubmitted) {
    return TextFormField(
      controller: _passwordController,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: TextInputType.visiblePassword,
      obscureText: true,
      obscuringCharacter: '*',
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: 'Password (*)',
        border: OutlineInputBorder(),
        errorText: _passwordController.errorText,
      ),
    );
  }

  Widget _confirmPasswordFormField(
      BuildContext context, Future<void> Function(String) onFieldSubmitted) {
    return TextFormField(
      controller: _confirmPasswordController,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: TextInputType.visiblePassword,
      obscureText: true,
      obscuringCharacter: '*',
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: 'Confirm your password (*)',
        border: OutlineInputBorder(),
        errorText: _confirmPasswordController.errorText,
      ),
    );
  }

  Future<void> _submitForm(BuildContext context) async {
    if (!await _validateForm()) return;
    await ref.read(securityProvider.notifier).signup(
      email: _emailController.text.trim(),
      fullName: _fullNameController.text.trim(),
      iban: _ibanController.text.trim(),
      password: _passwordController.text,
    );
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    }
  }

  Future<bool> _validateForm() async {
    await _emailController.validateAndWait();
    await _fullNameController.validateAndWait();
    await _ibanController.validateAndWait();
    await _passwordController.validateAndWait();
    await _confirmPasswordController.validateAndWait();
    return _isFormValid;
  }

  bool get _isFormValid =>
      _emailController.isValid == true &&
          _passwordController.isValid == true &&
          _confirmPasswordController.isValid == true;
}
