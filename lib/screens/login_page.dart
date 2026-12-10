import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';
import 'register_page.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isRestoring = true;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _restoreSession();
      }
    });
  }

  Future<void> _restoreSession() async {
    try {
      final email = await SessionService.instance.getRememberedEmail();

      final user = await SessionService.instance.restoreSession();

      if (!mounted) return;

      if (email != null) {
        _emailController.text = email;
        _rememberMe = true;
      }

      if (user != null) {
        _emailController.text = user.email;

        setState(() => _isRestoring = false);

        await _openHome(user);
      }
    } catch (_) {
      if (!mounted) return;

      _showMessage('Connexion automatique indisponible', error: true);
    } finally {
      if (mounted) {
        setState(() => _isRestoring = false);
      }
    }
  }

  void _showMessage(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade800 : Colors.green.shade800,
      ),
    );
  }

  Future<void> _openHome(User user) async {
    _passwordController.clear();

    setState(() {
      _obscurePassword = true;
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => HomePage(user: user)),
    );

    if (!mounted) return;

    try {
      await SessionService.instance.clearSession();

      final email = await SessionService.instance.getRememberedEmail();

      if (!mounted) return;

      setState(() {
        _emailController.text = email ?? '';
        _rememberMe = email != null;
      });
    } catch (_) {
      if (!mounted) return;

      _showMessage('Impossible de supprimer la session mémorisée', error: true);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  Future<void> _login() async {
    if (_isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = await AuthService.instance.login(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (user == null) {
        _showMessage('Courriel ou mot de passe incorrect', error: true);

        return;
      }

      if (_rememberMe) {
        await SessionService.instance.saveSession(user);
      } else {
        await SessionService.instance.forgetAccount();
      }

      if (!mounted) return;

      await _openHome(user);
    } catch (_) {
      if (!mounted) return;

      _showMessage('Impossible de se connecter', error: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _openRegisterPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_stories_rounded,
                size: 80,
                color: AppTheme.secondary,
              ),
              SizedBox(height: 25),
              Text(
                'BibliOApp',
                style: TextStyle(
                  fontSize: 35,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.secondary,
                  letterSpacing: 3,
                ),
              ),
              SizedBox(height: 30),
              CircularProgressIndicator(color: AppTheme.secondary),
              SizedBox(height: 20),
              Text(
                'Vérification de votre session...',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isRestoring) {
      return _buildLoadingScreen();
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 460),
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: AppTheme.surface.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: AppTheme.secondary.withValues(alpha: 0.4),
                ),
                boxShadow: [
                  const BoxShadow(
                    color: Colors.black54,
                    blurRadius: 40,
                    offset: Offset(15, 20),
                  ),
                  BoxShadow(
                    color: AppTheme.secondary.withValues(alpha: 0.08),
                    blurRadius: 50,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldGradient,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.secondary.withValues(alpha: 0.3),
                            blurRadius: 25,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.auto_stories_rounded,
                        size: 50,
                        color: AppTheme.primary,
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      'BibliOApp',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.secondary,
                        letterSpacing: 2,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Bienvenue dans votre bibliothèque',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 15),
                    ),

                    const SizedBox(height: 35),

                    TextFormField(
                      controller: _emailController,
                      enabled: !_isLoading,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Adresse courriel',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Veuillez saisir votre courriel';
                        }

                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(value.trim())) {
                          return 'Adresse courriel invalide';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _passwordController,
                      enabled: !_isLoading,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez saisir votre mot de passe';
                        }

                        if (value.length < 6) {
                          return 'Minimum 6 caractères';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    CheckboxListTile(
                      value: _rememberMe,
                      onChanged: _isLoading
                          ? null
                          : (value) {
                              setState(() {
                                _rememberMe = value ?? false;
                              });
                            },
                      activeColor: AppTheme.secondary,
                      checkColor: AppTheme.primary,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Se souvenir de moi',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      subtitle: const Text(
                        'Rester connecté sur cet appareil',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        child: _isLoading
                            ? const SizedBox(
                                width: 25,
                                height: 25,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  color: AppTheme.primary,
                                ),
                              )
                            : const Text(
                                'Se connecter',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      'Vous n’avez pas encore de compte ?',
                      style: TextStyle(color: Colors.white70),
                    ),

                    TextButton(
                      onPressed: _isLoading ? null : _openRegisterPage,
                      child: const Text(
                        'Créer un compte',
                        style: TextStyle(
                          color: AppTheme.secondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 16,
                          color: Colors.greenAccent,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Connexion sécurisée',
                          style: TextStyle(color: Colors.white38, fontSize: 11),
                        ),
                      ],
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
}
