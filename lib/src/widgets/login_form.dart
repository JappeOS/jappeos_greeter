//  jappeos_greeter, The login UI for JappeOS.
//  Copyright (C) 2026  The JappeOS team.
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU Affero General Public License as
//  published by the Free Software Foundation, either version 3 of the
//  License, or (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU Affero General Public License for more details.
//
//  You should have received a copy of the GNU Affero General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.

import 'package:shadcn_flutter/shadcn_flutter.dart';

class LoginForm extends StatefulWidget {
  final String displayName;
  final Future<void> Function(String) onLogin;
  final VoidCallback onActivity;

  const LoginForm({
    super.key,
    required this.displayName,
    required this.onLogin,
    required this.onActivity,
  });

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  bool _isLoggingIn = false;
  bool _loginFailed = false;

  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  Future<void> _submit(String password) async {
    if (_isLoggingIn) return;

    setState(() {
      _isLoggingIn = true;
      _loginFailed = false;
    });

    try {
      await widget.onLogin(password);
    } catch (_) {
      if (!mounted) return;

      _controller.clear();
      setState(() {
        _isLoggingIn = false;
        _loginFailed = true;
      });

      widget.onActivity();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scaling = theme.scaling;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Icon(
          Icons.account_circle_rounded,
          size: 100,
        ),
        Gap(8 * scaling),
        Text(widget.displayName).h3(),
        Gap(16 * scaling),
        SizedBox(
          width: 250,
          child: TextField(
            focusNode: _focusNode,
            controller: _controller,
            features: !_isLoggingIn ? [
              InputFeature.passwordToggle(
                visibility: InputFeatureVisibility.textNotEmpty,
                mode: PasswordPeekMode.hold,
              ),
              InputFeature.trailing(
                IconButton.text(
                  icon: Icon(Icons.arrow_forward),
                  onPressed: () => _submit(_controller.text),
                  density: ButtonDensity.compact,
                ),
                visibility: InputFeatureVisibility.textNotEmpty,
              ),
            ] : [
              InputFeature.trailing(
                const SizedBox.square(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ],
            hintText: "Password",
            placeholder: const Text("Password"),
            textAlign: TextAlign.left,
            enabled: !_isLoggingIn,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            filled: true,
            onChanged: (_) => widget.onActivity(),
            onSubmitted: _submit,
          ),
        ),
        Gap(6 * scaling),
        Text(
          _loginFailed ? "Login failed. Please try again." : "",
          style: theme.typography.small.copyWith(color: Colors.red),
        ),
      ],
    );
  }
}
