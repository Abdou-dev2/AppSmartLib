import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../../shared/models/models.dart';
import '../../auth/screens/login_screen.dart';
import '../../emprunts/screens/emprunts_screen.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../historique/screens/historique_screen.dart';

const String kThemePrefKey = 'app_theme_mode';
const String kLocalePrefKey = 'app_locale';
const String kIsLoggedInKey = 'is_logged_in';

class ProfilScreen extends StatefulWidget {
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<Locale> onLocaleChanged;
  final VoidCallback onLogout;

  const ProfilScreen({
    super.key,
    required this.onThemeChanged,
    required this.onLocaleChanged,
    required this.onLogout,
  });

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final ApiClient _api = ApiClient.instance;
  final _storage = const FlutterSecureStorage();

  ThemeMode _currentThemeMode = ThemeMode.system;
  Locale _currentLocale = const Locale('fr');

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final themeStr = prefs.getString(kThemePrefKey) ?? 'system';
    final localeStr = prefs.getString(kLocalePrefKey) ?? 'fr';
    setState(() {
      _currentThemeMode = _themeModeFromString(themeStr);
      _currentLocale = Locale(localeStr);
    });
  }

  Future<void> _setTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kThemePrefKey, _themeModeToString(mode));
    setState(() => _currentThemeMode = mode);
    widget.onThemeChanged(mode);
  }

  Future<void> _setLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kLocalePrefKey, locale.languageCode);
    setState(() => _currentLocale = locale);
    widget.onLocaleChanged(locale);
  }

  String _themeModeToString(ThemeMode mode) {
    if (mode == ThemeMode.light) return 'light';
    if (mode == ThemeMode.dark) return 'dark';
    return 'system';
  }

  ThemeMode _themeModeFromString(String str) {
    if (str == 'light') return ThemeMode.light;
    if (str == 'dark') return ThemeMode.dark;
    return ThemeMode.system;
  }

  Future<UtilisateurModel> _fetchUser() async {
    final response = await _api.get(AppConstants.profileEndpoint);
    return UtilisateurModel.fromJson(response.data);
  }

  Future<Map<String, int>> _fetchStats() async {
    try {
      final empruntsResp = await _api.get(AppConstants.mesEmpruntsEndpoint);
      final penalitesResp = await _api.get(AppConstants.mesPenalitesEndpoint);

      final empruntsData = empruntsResp.data is List
          ? empruntsResp.data
          : (empruntsResp.data['results'] as List? ?? []);
      final penalitesData = penalitesResp.data is List
          ? penalitesResp.data
          : (penalitesResp.data['results'] as List? ?? []);

      int totalEmprunts = empruntsData.length;
      int totalPenalites = penalitesData.fold<int>(
        0,
            (sum, p) => sum + ((p['montant'] as num?)?.toInt() ?? 0),
      );
      int nbPenalitesRetard = penalitesData.where((p) => p['type'] == 'RETARD').length;
      int empruntsOk = (totalEmprunts - nbPenalitesRetard).clamp(0, totalEmprunts);

      return {
        'total': totalEmprunts,
        'ok': empruntsOk,
        'penalites': totalPenalites,
      };
    } catch (e) {
      debugPrint('Erreur stats: $e');
      return {'total': 0, 'ok': 0, 'penalites': 0};
    }
  }

  Future<void> _logout() async {
    try {
      final refreshToken = await _storage.read(key: AppConstants.refreshTokenKey);
      if (refreshToken != null) {
        await _api.post(AppConstants.logoutEndpoint, data: {'refresh': refreshToken});
      }
    } catch (_) {}
    await _storage.deleteAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kIsLoggedInKey, false);
    if (!mounted) return;
    widget.onLogout(); // Notifier HomeScreen / main.dart
  }

  void _showThemeDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.brightness_auto),
            title: const Text('Système'),
            trailing: _currentThemeMode == ThemeMode.system
                ? const Icon(Icons.check, color: AppColors.primary)
                : null,
            onTap: () {
              _setTheme(ThemeMode.system);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.light_mode),
            title: const Text('Clair'),
            trailing: _currentThemeMode == ThemeMode.light
                ? const Icon(Icons.check, color: AppColors.primary)
                : null,
            onTap: () {
              _setTheme(ThemeMode.light);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.dark_mode),
            title: const Text('Sombre'),
            trailing: _currentThemeMode == ThemeMode.dark
                ? const Icon(Icons.check, color: AppColors.primary)
                : null,
            onTap: () {
              _setTheme(ThemeMode.dark);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  void _showLanguageDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          ListTile(
            title: const Text('Français'),
            trailing: _currentLocale.languageCode == 'fr'
                ? const Icon(Icons.check, color: AppColors.primary)
                : null,
            onTap: () {
              _setLocale(const Locale('fr'));
              Navigator.pop(context);
            },
          ),
          ListTile(
            title: const Text('العربية'),
            trailing: _currentLocale.languageCode == 'ar'
                ? const Icon(Icons.check, color: AppColors.primary)
                : null,
            onTap: () {
              _setLocale(const Locale('ar'));
              Navigator.pop(context);
            },
          ),
          ListTile(
            title: const Text('English'),
            trailing: _currentLocale.languageCode == 'en'
                ? const Icon(Icons.check, color: AppColors.primary)
                : null,
            onTap: () {
              _setLocale(const Locale('en'));
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildUserCard(UtilisateurModel user) {
    final nomComplet = user.nomComplet;
    final initiales = user.initiales;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppColors.gradientPrimary),
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(76), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: Center(child: Text(initiales, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800))),
          ),
          const SizedBox(height: 16),
          Text(nomComplet, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(user.email, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              if (user.role != 'ETUDIANT')
                _Tag(user.role, AppColors.orangeLight, AppColors.orange),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Mon Profil 👤')),
      body: RefreshIndicator(
        onRefresh: () async => setState(() {}),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ── Utilisateur ──
              FutureBuilderWidget<UtilisateurModel>(
                future: _fetchUser(),
                onLoading: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(20)),
                  child: const Center(child: CircularProgressIndicator()),
                ),
                onSuccess: (context, user) => _buildUserCard(user),
                onError: (error) => Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(height: 8),
                      Text('Erreur de chargement : ${error.toString()}'),
                      TextButton(onPressed: () => setState(() {}), child: const Text('Réessayer')),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Statistiques ──
              FutureBuilder<Map<String, int>>(
                future: _fetchStats(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Row(children: const [
                      Expanded(child: AppShimmer(width: double.infinity, height: 80)),
                      SizedBox(width: 10),
                      Expanded(child: AppShimmer(width: double.infinity, height: 80)),
                      SizedBox(width: 10),
                      Expanded(child: AppShimmer(width: double.infinity, height: 80)),
                    ]);
                  }
                  final stats = snapshot.data!;
                  return Row(children: [
                    Expanded(child: StatMiniCard(icon: '📖', label: 'Emprunts total', value: '${stats['total']}', color: AppColors.primary)),
                    const SizedBox(width: 10),
                    Expanded(child: StatMiniCard(icon: '✅', label: 'À temps', value: '${stats['ok']}', color: AppColors.green)),
                    const SizedBox(width: 10),
                    Expanded(child: StatMiniCard(icon: '💰', label: 'Pénalités', value: '${stats['penalites']} DA', color: AppColors.textMuted)),
                  ]);
                },
              ),
              const SizedBox(height: 16),

              // ── Menu principal ──
              _MenuCard(items: [
                _MenuItem(icon: '📊', label: 'Mes emprunts', onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const EmpruntsScreen()));
                }),
                _MenuItem(icon: '📜', label: 'Historique', onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoriqueScreen()));
                }),
                _MenuItem(icon: '🔔', label: 'Notifications', onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
                }),
              ]),
              const SizedBox(height: 12),

              // ── Préférences (thème + langue) ──
              _MenuCard(items: [
                _MenuItem(icon: '🌓', label: 'Thème', onTap: _showThemeDialog),
                _MenuItem(icon: '🌐', label: 'Langue', onTap: _showLanguageDialog),
              ]),
              const SizedBox(height: 12),

              // ── Autres paramètres ──
              _MenuCard(items: [
                _MenuItem(icon: '🔐', label: 'Changer mot de passe', onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fonctionnalité à venir')));
                }),
                _MenuItem(icon: '❓', label: 'Aide', onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fonctionnalité à venir')));
                }),
                _MenuItem(icon: '📋', label: 'Règlement', onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fonctionnalité à venir')));
                }),
              ]),
              const SizedBox(height: 12),

              // ── Déconnexion ──
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _logout,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    side: const BorderSide(color: AppColors.red),
                  ),
                  child: const Text('🚪 Se déconnecter'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Widgets auxiliaires ──
class _Tag extends StatelessWidget {
  final String label;
  final Color bg, color;
  const _Tag(this.label, this.bg, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
  );
}

class _MenuCard extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuCard({required this.items});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
    child: Column(children: items.asMap().entries.map((e) {
      final isLast = e.key == items.length - 1;
      return Column(children: [
        ListTile(
          leading: Text(e.value.icon, style: const TextStyle(fontSize: 20)),
          title: Text(e.value.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textMuted),
          onTap: e.value.onTap,
        ),
        if (!isLast) const Divider(height: 1, indent: 56),
      ]);
    }).toList()),
  );
}

class _MenuItem {
  final String icon, label;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label, required this.onTap});
}
