import '../services/session_service.dart';

import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/loan_service.dart';
import '../services/favorite_service.dart';
import '../theme/app_theme.dart';

class ProfilePage extends StatefulWidget {
  final User user;

  const ProfilePage({super.key, required this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _profileFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  late User _user;

  late TextEditingController _nameController;
  late TextEditingController _emailController;

  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isChangingPassword = false;
  bool _showPasswords = false;

  int _totalLoans = 0;
  int _activeLoans = 0;
  int _totalFavorites = 0;

  @override
  void initState() {
    super.initState();

    _user = widget.user;

    _nameController = TextEditingController(text: _user.name);

    _emailController = TextEditingController(text: _user.email);

    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final user = await AuthService.instance.getUserById(_user.id!);

      final loans = await LoanService.instance.getLoans(_user.id!);

      final favorites = await FavoriteService.instance.getFavorites(_user.id!);

      if (!mounted) return;

      setState(() {
        _user = user ?? _user;

        _nameController.text = _user.name;
        _emailController.text = _user.email;

        _totalLoans = loans.length;

        _activeLoans = loans.where((loan) => loan['status'] == 'active').length;

        _totalFavorites = favorites.length;

        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      _showMessage('Impossible de charger le profil', error: true);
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

  Future<void> _saveProfile() async {
    if (_isSaving) return;

    if (!_profileFormKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      final updatedUser = await AuthService.instance.updateProfile(
        userId: _user.id!,
        name: _nameController.text,
        email: _emailController.text,
      );

      if (!mounted) return;

      setState(() {
        _user = updatedUser;
        _nameController.text = updatedUser.name;
        _emailController.text = updatedUser.email;
      });

      _showMessage('Profil modifié avec succès');
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        error.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _changePassword() async {
    if (_isChangingPassword) return;

    if (!_passwordFormKey.currentState!.validate()) {
      return;
    }

    setState(() => _isChangingPassword = true);

    try {
      await AuthService.instance.changePassword(
        userId: _user.id!,
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
      );

      if (!mounted) return;

      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();

      setState(() => _showPasswords = false);

      _showMessage('Mot de passe modifié avec succès');
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        error.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isChangingPassword = false);
      }
    }
  }

  String get _initials {
    final names = _user.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((name) => name.isNotEmpty)
        .toList();

    if (names.isEmpty) return 'U';

    if (names.length == 1) {
      return names.first[0].toUpperCase();
    }

    return '${names.first[0]}${names.last[0]}'.toUpperCase();
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);

    if (date == null) return value;

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    try {
      await SessionService.instance.clearSession();
    } catch (_) {
      if (!mounted) return;

      _showMessage('Impossible de supprimer la session', error: true);

      return;
    }

    if (!mounted) return;

    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF354052), Color(0xFF0F172A), Color(0xFF080F1E)],
        ),
        border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.goldGradient,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.secondary.withValues(alpha: 0.25),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Center(
              child: Text(
                _initials,
                style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _user.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: AppTheme.secondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _user.email,
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              _user.isAdmin ? 'ADMINISTRATEUR' : 'MEMBRE BIBLIOAPP',
              style: const TextStyle(
                color: AppTheme.secondary,
                fontSize: 11,
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Membre depuis le ${_formatDate(_user.createdAt)}',
            style: const TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(IconData icon, String label, int value, Color color) {
    return Container(
      width: 190,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 15),
          Text(
            '$value',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 20,
      runSpacing: 20,
      children: [
        _buildStat(
          Icons.auto_stories_outlined,
          'Total des emprunts',
          _totalLoans,
          AppTheme.secondary,
        ),
        _buildStat(
          Icons.bookmark_added_outlined,
          'Emprunts actifs',
          _activeLoans,
          Colors.greenAccent,
        ),
        _buildStat(
          Icons.favorite_outline,
          'Livres favoris',
          _totalFavorites,
          Colors.redAccent,
        ),
      ],
    );
  }

  Widget _buildPanel({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.secondary, size: 27),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          child,
        ],
      ),
    );
  }

  Widget _buildPersonalInformation() {
    return _buildPanel(
      title: 'Informations personnelles',
      icon: Icons.person_outline,
      child: Form(
        key: _profileFormKey,
        child: Column(
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nom complet',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Veuillez saisir votre nom';
                }

                return null;
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _emailController,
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
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveProfile,
                icon: const Icon(Icons.save_outlined),
                label: Text(
                  _isSaving
                      ? 'Enregistrement...'
                      : 'Enregistrer les modifications',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: !_showPasswords,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              _showPasswords = !_showPasswords;
            });
          },
          icon: Icon(_showPasswords ? Icons.visibility_off : Icons.visibility),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildSecurity() {
    return _buildPanel(
      title: 'Sécurité du compte',
      icon: Icons.shield_outlined,
      child: Form(
        key: _passwordFormKey,
        child: Column(
          children: [
            _buildPasswordField(
              controller: _currentPasswordController,
              label: 'Mot de passe actuel',
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Saisissez votre mot de passe actuel';
                }

                return null;
              },
            ),
            const SizedBox(height: 20),
            _buildPasswordField(
              controller: _newPasswordController,
              label: 'Nouveau mot de passe',
              validator: (value) {
                if (value == null || value.length < 6) {
                  return 'Minimum 6 caractères';
                }

                return null;
              },
            ),
            const SizedBox(height: 20),
            _buildPasswordField(
              controller: _confirmPasswordController,
              label: 'Confirmer le nouveau mot de passe',
              validator: (value) {
                if (value != _newPasswordController.text) {
                  return 'Les mots de passe sont différents';
                }

                return null;
              },
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isChangingPassword ? null : _changePassword,
                icon: const Icon(Icons.lock_reset),
                label: Text(
                  _isChangingPassword
                      ? 'Modification...'
                      : 'Modifier le mot de passe',
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: Colors.greenAccent,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Mot de passe protégé par PBKDF2-SHA256',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogout() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: OutlinedButton.icon(
        onPressed: _logout,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.redAccent,
          side: const BorderSide(color: Colors.redAccent),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: const Icon(Icons.logout),
        label: const Text('Se déconnecter'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.secondary),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 1000;

                  return SingleChildScrollView(
                    padding: EdgeInsets.all(wide ? 35 : 15),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1400),
                        child: Column(
                          children: [
                            _buildHeader(),
                            const SizedBox(height: 25),
                            _buildStatistics(),
                            const SizedBox(height: 30),
                            if (wide)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: _buildPersonalInformation()),
                                  const SizedBox(width: 25),
                                  Expanded(child: _buildSecurity()),
                                ],
                              )
                            else ...[
                              _buildPersonalInformation(),
                              const SizedBox(height: 25),
                              _buildSecurity(),
                            ],
                            const SizedBox(height: 30),
                            _buildLogout(),
                            const SizedBox(height: 25),
                            const Text(
                              'BibliOApp • Version 1.0.0',
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
