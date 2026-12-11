import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth_provider.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();

  bool _obscurePassword = true;

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    if (auth.isSubmitting) return;

    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    await auth.signIn(
      username: _usernameController.text,
      password: _passwordController.text,
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isSubmitting = auth.isSubmitting;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _usernameController,
            enabled: !isSubmitting,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(
              labelText: 'Username',
              border: OutlineInputBorder(),
            ),
            validator: AuthProvider.validateUsername,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: (_) => auth.clearError(),
            onFieldSubmitted: (_) => _passwordFocusNode.requestFocus(),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            focusNode: _passwordFocusNode,
            enabled: !isSubmitting,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: isSubmitting
                    ? null
                    : () => setState(() {
                        _obscurePassword = !_obscurePassword;
                      }),
              ),
            ),
            validator: AuthProvider.validatePassword,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: (_) => auth.clearError(),
            onFieldSubmitted: (_) => _submit(),
          ),
          if (auth.errorMessage case final message?) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: isSubmitting ? null : _submit,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            child: isSubmitting
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 8),
                      Flexible(child: Text('Signing in…')),
                    ],
                  )
                : const Text('Sign in'),
          ),
        ],
      ),
    );
  }
}
