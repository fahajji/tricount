import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/core/tools/validating_text_editing_controller.dart';
import 'package:prbd_2425_g01/core/widgets/dialog_box.dart';
import 'package:prbd_2425_g01/models/user.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/views/widgets/debug_panel.dart';

class LoginPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _emailController = ValidatingTextEditingController(
    validator: User.validateEmail,
    initialValue: '',
  );
  final _passwordController = ValidatingTextEditingController(
    validator: User.validatePassword,
    initialValue: '',
  );

  @override
  void initState() {
    _emailController.onAfterValidated = () => setState(() {});
    _passwordController.onAfterValidated = () => setState(() {});
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text('Login'),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 60, 0, 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: min(MediaQuery.of(context).size.width * 0.8, 250),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      TextFormField(
                        autofocus: true,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        controller: _emailController,
                        onFieldSubmitted: (_) => _submitForm(context),
                        decoration: InputDecoration(
                          labelText: 'Email (*)',
                          border: OutlineInputBorder(),
                          errorText: _emailController.errorText,
                        ),
                      ),
                      SizedBox(height: 10),
                      TextFormField(
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        controller: _passwordController,
                        onFieldSubmitted: (_) => _submitForm(context),
                        decoration: InputDecoration(
                          labelText: 'Password (*)',
                          border: OutlineInputBorder(),
                          errorText: _passwordController.errorText,
                        ),
                        obscureText: true,
                      ),
                      SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => _submitForm(context),
                        child: Text('Login'),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/signup'),
                  child: Text('Don\'t have an account? Sign up here!'),
                ),
                if (kDebugMode) ...[
                  SizedBox(height: 30),
                  DebugPanel(
                    users: ['bepenelle@epfc.eu', 'boverhaegen@epfc.eu', 'gedielman@epfc.eu', 'admin@epfc.eu'],
                    loginAction: (context, email) => _login(context, email, password: 'Password1,'),
                    reset: 'Reset Database',
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  _submitForm(BuildContext context) {
    if (!_validateForm()) return;
    _login(context, _emailController.text, password: _passwordController.text);
  }

  bool _validateForm() {
    _emailController.validate();
    _passwordController.validate();
    return _isFormValid;
  }

  bool get _isFormValid =>
      _emailController.isValid == true && _passwordController.isValid == true;

  void _login(BuildContext context, String mail, {String? password}) async {
    await ref.read(securityProvider.notifier).login(mail, password ?? mail);
    var securityState = ref.read(securityProvider);

    if (!context.mounted) return;

    securityState.when(
      data: (_) => Navigator.pushReplacementNamed(context, '/tricounts'),
      error: (error, _) => DialogBox(
        title: 'Login failed',
        message: 'Bad email and/or password!',
        actions: ['OK'],
      ).show(context),
      loading: () {},
    );
  }
}
