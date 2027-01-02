import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/modules.dart';
import '../../../core/network/api_client.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _register = false;
  bool _busy = false;
  bool _hide = true;

  String? _error;

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;

    final auth = context.read<Authentication>();

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      if (_register) {
        await auth.register(_name.text, _email.text, _password.text);
      } else {
        await auth.login(_email.text, _password.text);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e is ApiError ? e.message : 'Autentikasi gagal. Coba lagi.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'SPARK',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: const Color(0xffea580c),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text('Spot My Park', textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                  Text(
                    _register ? 'Daftar akun' : 'Selamat datang kembali!',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),

                  if (_register) ...[
                    TextFormField(
                      controller: _name,
                      enabled: !_busy,
                      decoration: const InputDecoration(labelText: 'Nama'),
                      validator: (v) =>
                          v == null || v.trim().isEmpty || v.trim().length > 100
                          ? 'Isi nama (maksimal 100 karakter).'
                          : null,
                    ),
                    const SizedBox(height: 12),
                  ],

                  TextFormField(
                    controller: _email,
                    enabled: !_busy,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) =>
                        v == null ||
                            !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                .hasMatch(v.trim())
                        ? 'Email tidak valid.'
                        : null,
                  ),

                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _password,
                    enabled: !_busy,
                    obscureText: _hide,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() => _hide = !_hide);
                        },
                        icon: Icon(
                          _hide ? Icons.visibility : Icons.visibility_off,
                        ),
                      ),
                    ),
                    validator: (v) =>
                        v == null ||
                            v.isEmpty ||
                            (_register && v.length < 8) ||
                            utf8.encode(v).length > 72
                        ? 'Password tidak valid '
                              '(daftar: min. 8 karakter, maks. 72 byte).'
                        : null,
                  ),

                  const SizedBox(height: 16),

                  if (_error != null)
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),

                  if (_busy) const LinearProgressIndicator(),

                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: Text(_register ? 'Daftar' : 'Masuk'),
                  ),

                  TextButton(
                    onPressed: _busy
                        ? null
                        : () {
                            setState(() {
                              _register = !_register;
                              _error = null;
                            });
                          },
                    child: Text(
                      _register
                          ? 'Sudah punya akun? Masuk'
                          : 'Belum punya akun? Daftar',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
