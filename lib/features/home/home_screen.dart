import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';
import '../catalogue/screens/catalogue_screen.dart';
import '../scanner/screens/scanner_screen.dart';
import '../reservations/screens/reservations_screen.dart';
import '../profil/screens/profil_screen.dart';
import 'home_tab.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<Locale> onLocaleChanged;
  final VoidCallback onLogout;

  const HomeScreen({
    super.key,
    required this.onThemeChanged,
    required this.onLocaleChanged,
    required this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  late final List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      const HomeTab(),
      const CatalogueScreen(),
      const ScannerScreen(),
      const ReservationsScreen(),
      ProfilScreen(
        onThemeChanged: widget.onThemeChanged,
        onLocaleChanged: widget.onLocaleChanged,
        onLogout: widget.onLogout,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));

    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: _BottomNav(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [BoxShadow(color: AppColors.shadowColor, blurRadius: 20, offset: Offset(0, -4))],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: '🏠', label: 'Accueil',     index: 0, current: currentIndex, onTap: onTap),
              _NavItem(icon: '📚', label: 'Catalogue',   index: 1, current: currentIndex, onTap: onTap),
              _ScannerNavItem(index: 2, current: currentIndex, onTap: onTap),
              _NavItem(icon: '🔖', label: 'Réservations',index: 3, current: currentIndex, onTap: onTap),
              _NavItem(icon: '👤', label: 'Profil',      index: 4, current: currentIndex, onTap: onTap),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon, label;
  final int index, current;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.icon, required this.label,
    required this.index, required this.current, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final active = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 60,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(icon, style: TextStyle(fontSize: active ? 22 : 20)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(
            fontSize: 9,
            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
            color: active ? AppColors.primary : AppColors.textMuted,
          )),
          if (active) ...[
            const SizedBox(height: 3),
            Container(width: 4, height: 4,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
          ],
        ]),
      ),
    );
  }
}

class _ScannerNavItem extends StatelessWidget {
  final int index, current;
  final ValueChanged<int> onTap;

  const _ScannerNavItem({required this.index, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        width: 52, height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: AppColors.gradientPrimary,
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 12, offset: const Offset(0, 4),
          )],
        ),
        child: const Center(child: Text('📷', style: TextStyle(fontSize: 22))),
      ),
    );
  }
}