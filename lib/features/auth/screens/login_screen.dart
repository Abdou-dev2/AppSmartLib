import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../home/home_screen.dart';   // ← Vérifie que ce chemin est correct

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<Locale> onLocaleChanged;

  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onThemeChanged,
    required this.onLocaleChanged,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _storage = const FlutterSecureStorage();

  bool _obscure = true;
  bool _loading = false;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim, _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween(begin: 0.04, end: 0.0).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic),
    );
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final response = await ApiClient.instance.post(
        AppConstants.loginEndpoint,
        data: {
          'email': _emailCtrl.text.trim(),
          'password': _passCtrl.text,
        },
      );

      await _storage.write(key: AppConstants.tokenKey, value: response.data['access']);
      await _storage.write(key: AppConstants.refreshTokenKey, value: response.data['refresh']);
      await _storage.write(key: AppConstants.userIdKey, value: response.data['user_id'].toString());
      await _storage.write(key: AppConstants.userNomKey, value: response.data['user_nom']);
      await _storage.write(key: AppConstants.userPrenomKey, value: response.data['user_prenom']);
      await _storage.write(key: AppConstants.userRoleKey, value: response.data['user_role']);

      if (!mounted) return;

      widget.onLoginSuccess();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(
            onThemeChanged: widget.onThemeChanged,
            onLocaleChanged: widget.onLocaleChanged,
            onLogout: () {},
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      String message = 'Erreur de connexion. Veuillez réessayer.';

      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError) {
          message = 'Problème de connexion réseau. Vérifiez votre Wi-Fi.';
        } else if (e.response != null) {
          final statusCode = e.response!.statusCode;
          final data = e.response!.data;

          if (statusCode == 401) {
            message = 'Email ou mot de passe incorrect.';
          } else if (statusCode == 400 || statusCode == 422) {
            if (data is Map && data.containsKey('detail')) {
              message = data['detail'];
            } else if (data is Map && data.containsKey('non_field_errors')) {
              message = (data['non_field_errors'] as List).join(', ');
            } else {
              message = 'Données invalides. Vérifiez votre saisie.';
            }
          } else if (statusCode == 500) {
            message = 'Erreur interne du serveur. Réessayez plus tard.';
          } else {
            message = 'Erreur ${statusCode ?? ""} : ${data?['detail'] ?? 'Inconnue'}';
          }
        }
      } else {
        message = 'Erreur technique : ${e.toString()}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AnimatedBuilder(
        animation: _animCtrl,
        builder: (_, child) => Opacity(
          opacity: _fadeAnim.value,
          child: Transform.translate(
            offset: Offset(0, MediaQuery.of(context).size.height * _slideAnim.value),
            child: child,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 48),

                  // Logo
                  Center(
                    child: Column(
                      children: [
                        Hero(
                          tag: 'app_logo',
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: AppColors.gradientPrimary,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withAlpha(89), // 0.35 * 255 ≈ 89
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Text('📚', style: TextStyle(fontSize: 34)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'BiblioSmart',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w900,
                            fontSize: 28,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Bibliothèque Universitaire',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),

                  const Text(
                    'Connexion',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const SizedBox(height: 28),

                  const Text(
                    'Email universitaire',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Email requis';
                      if (!v.contains('@')) return 'Email invalide';
                      return null;
                    },
                    decoration: const InputDecoration(
                      hintText: 'prenom.nom@univ.dz',
                      prefixIcon: Icon(
                        Icons.email_outlined,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Mot de passe',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Mot de passe requis';
                      if (v.length < 6) return 'Minimum 6 caractères';
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: '••••••••',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text(
                        'Mot de passe oublié ?',
                        style: TextStyle(fontSize: 12, color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  GradientButton(
                    label: 'Se connecter',
                    icon: '🔐',
                    onPressed: _login,
                    loading: _loading,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}