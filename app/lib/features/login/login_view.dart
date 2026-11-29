import 'package:flutter/material.dart';

import '../../app/afluencia_cafe_app.dart';
import '../session/session_view_model.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key, required this.viewModel});
  final SessionViewModel viewModel;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.viewModel.login(_emailController.text.trim(), _passwordController.text);
  }

  void _fillDemoEmail(String email) {
    _emailController.text = email;
    _passwordController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const CircleAvatar(
                          radius: 34,
                          backgroundColor: AfluenciaCafeApp.crema,
                          child: Icon(Icons.local_cafe, color: AfluenciaCafeApp.cafe, size: 34),
                        ),
                        const SizedBox(height: 16),
                        Text('Afluencia Café', textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        const Text('Registro y prediccion experimental de visitantes', textAlign: TextAlign.center),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(labelText: 'Correo', prefixIcon: Icon(Icons.email_outlined)),
                          validator: (value) => value == null || !value.contains('@') ? 'Escribe un correo valido.' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _hidePassword,
                          decoration: InputDecoration(
                            labelText: 'Contrasena',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _hidePassword = !_hidePassword),
                              icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            ),
                          ),
                          validator: (value) => value == null || value.isEmpty ? 'Escribe tu contrasena.' : null,
                          onFieldSubmitted: (_) => _submit(),
                        ),
                        ListenableBuilder(
                          listenable: widget.viewModel,
                          builder: (context, _) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (widget.viewModel.errorMessage != null) ...[
                                const SizedBox(height: 12),
                                Text(widget.viewModel.errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                              ],
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: widget.viewModel.isBusy ? null : _submit,
                                child: widget.viewModel.isBusy
                                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                    : const Text('Iniciar sesion'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text('Correos de demostración',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => _fillDemoEmail('cliente@afluenciacafe.local'),
                          icon: const Icon(Icons.person_outline),
                          label: const Text('Rellenar correo de cliente'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _fillDemoEmail('admin@afluenciacafe.local'),
                          icon: const Icon(Icons.admin_panel_settings_outlined),
                          label: const Text('Rellenar correo de administrador'),
                        ),
                        const SizedBox(height: 8),
                        Text('Los datos de ejemplo son sinteticos y solo para la demostracion.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
