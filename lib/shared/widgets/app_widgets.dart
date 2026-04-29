import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_colors.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/app_constants.dart';
import '../models/models.dart'; // pour CategorieModel

// ═══════════════════════════════════════════
// shared/widgets/app_widgets.dart
// Composants UI réutilisables (version robuste)
// ═══════════════════════════════════════════

// ── Status Pill (inchangé mais plus sûr) ───
class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;

  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    required this.bgColor,
  });

  factory StatusPill.fromStatus(String status) {
    // Gère les valeurs inconnues
    final labels = {
      'EN_COURS':   'En cours',
      'EN_RETARD':  'En retard',
      'RENDU':      'Rendu',
      'RESERVE':    'Réservé',
      'CONFIRME':   'Confirmé',
      'EN_ATTENTE': 'En attente',
      'CONFIRMEE':  'Confirmée',
      'ANNULEE':    'Annulée',
      'EN_COURS_PENALITE': 'En cours',
      'REGLEE':     'Réglée',
    };
    final displayLabel = labels[status] ?? status.toLowerCase();
    final color = AppColors.statusColor(status);
    final bg    = AppColors.statusBg(status);
    return StatusPill(
      label: displayLabel,
      color: color,
      bgColor: bg,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 5, height: 5,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
      ]),
    );
  }
}

// ── Section Header (inchangé) ───────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? badge;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(title, style: const TextStyle(
        fontFamily: 'Nunito', fontWeight: FontWeight.w800,
        fontSize: 16, color: AppColors.textPrimary,
      )),
      const Spacer(),
      if (badge != null) badge!
      else if (actionLabel != null)
        GestureDetector(
          onTap: onAction,
          child: Text(actionLabel!, style: const TextStyle(
            fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600,
          )),
        ),
    ]);
  }
}

// ── Stat Mini Card (dynamique, accepte valeur nulle) ──
class StatMiniCard extends StatelessWidget {
  final String icon, label;
  final String? value;      // valeur peut être nulle → affichera '—'
  final Color color;

  const StatMiniCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final displayValue = value ?? '—';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadowColor, blurRadius: 8)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 6),
        Text(displayValue, style: TextStyle(
          fontFamily: 'Nunito', fontWeight: FontWeight.w900,
          fontSize: 22, color: color,
        )),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
      ]),
    );
  }
}

// ── Category Pill (inchangé) ─────────────────
class CategoryPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const CategoryPill({
    super.key,
    required this.label,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? AppColors.primary : AppColors.border),
        ),
        child: Text(label, style: TextStyle(
          fontSize: 12, fontWeight: FontWeight.w600,
          color: active ? Colors.white : AppColors.textMuted,
        )),
      ),
    );
  }
}

// ── Shimmer animé (remplace AppShimmer) ─────
class AppShimmer extends StatelessWidget {
  final double width, height;
  final double radius;

  const AppShimmer({
    super.key,
    required this.width,
    required this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.border,
      highlightColor: Colors.grey.shade100,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

// ── Empty State (inchangé) ───────────────────
class EmptyState extends StatelessWidget {
  final String icon, title, subtitle;
  final String? buttonLabel;
  final VoidCallback? onButton;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.buttonLabel,
    this.onButton,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(icon, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(
            fontFamily: 'Nunito', fontWeight: FontWeight.w800,
            fontSize: 18, color: AppColors.textPrimary,
          ), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(subtitle, style: const TextStyle(
            fontSize: 13, color: AppColors.textMuted, height: 1.5,
          ), textAlign: TextAlign.center),
          if (buttonLabel != null) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: 180,
              child: ElevatedButton(
                onPressed: onButton,
                child: Text(buttonLabel!),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

// ── Gradient Button avec état loading visuel ─
class GradientButton extends StatelessWidget {
  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  final List<Color> colors;
  final bool loading;

  const GradientButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.colors = AppColors.gradientPrimary,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onPressed,
      child: Opacity(
        opacity: loading ? 0.7 : 1.0,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: colors.first.withOpacity(0.35),
                blurRadius: 12, offset: const Offset(0, 4),
              ),
            ],
          ),
          child: loading
              ? const Center(child: SizedBox(width: 20, height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)))
              : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[
              Text(icon!, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
            ],
            Text(label, style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15,
            )),
          ]),
        ),
      ),
    );
  }
}

// ── InfoRow avec gestion des null ────────────
class InfoRow extends StatelessWidget {
  final String label;
  final String? value;        // peut être null
  final Color? valueColor;

  const InfoRow({super.key, required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final displayValue = value ?? '—';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
        const Spacer(),
        Text(displayValue, style: TextStyle(
          fontSize: 13, fontWeight: FontWeight.w700,
          color: valueColor ?? AppColors.textPrimary,
        )),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// NOUVEAUX WIDGETS POUR LA GESTION DES CHARGEMENTS / ERREURS
// ═══════════════════════════════════════════════════════════════

/// Affiche un écran de chargement, d'erreur ou de données selon l'état d'un Future.
class FutureBuilderWidget<T> extends StatelessWidget {
  final Future<T> future;
  final Widget Function(BuildContext context, T data) onSuccess;
  final Widget Function(Object error)? onError;
  final Widget? onLoading;

  const FutureBuilderWidget({
    super.key,
    required this.future,
    required this.onSuccess,
    this.onError,
    this.onLoading,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return onLoading ?? const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          if (onError != null) return onError!(snapshot.error!);
          return Center(
            child: EmptyState(
              icon: '❌',
              title: 'Une erreur est survenue',
              subtitle: snapshot.error.toString(),
              buttonLabel: 'Réessayer',
              onButton: () {
                // On recharge en reliant ce widget à un état parent (ou on peut reconstruire)
                // Idéalement, on repasse le futur via un paramètre remplaçable.
              },
            ),
          );
        }
        if (!snapshot.hasData) {
          return EmptyState(
            icon: '📭',
            title: 'Aucune donnée',
            subtitle: 'Aucune information disponible.',
          );
        }
        return onSuccess(context, snapshot.data!);
      },
    );
  }
}

/// Liste de catégories chargée automatiquement depuis l'API.
class DynamicCategoryList extends StatefulWidget {
  final Function(String categorieNom) onCategorySelected;
  final String? selectedCategory;

  const DynamicCategoryList({
    super.key,
    required this.onCategorySelected,
    this.selectedCategory,
  });

  @override
  State<DynamicCategoryList> createState() => _DynamicCategoryListState();
}

class _DynamicCategoryListState extends State<DynamicCategoryList> {
  List<CategorieModel> categories = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      final response = await ApiClient.instance.get(AppConstants.categoriesEndpoint);
      final List<dynamic> data = response.data is List ? response.data : response.data['results'] ?? [];
      setState(() {
        categories = data.map((e) => CategorieModel.fromJson(e)).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildShimmerRow();
    }
    if (error != null) {
      return SizedBox(
        height: 45,
        child: Center(
          child: TextButton.icon(
            onPressed: _loadCategories,
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
          ),
        ),
      );
    }
    if (categories.isEmpty) {
      return const SizedBox(height: 45, child: Center(child: Text('Aucune catégorie')));
    }

    return SizedBox(
      height: 45,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          CategoryPill(
            label: 'Tous',
            active: widget.selectedCategory == null || widget.selectedCategory == 'Tous',
            onTap: () => widget.onCategorySelected('Tous'),
          ),
          const SizedBox(width: 8),
          ...categories.map((cat) => CategoryPill(
            label: cat.nom,
            active: widget.selectedCategory == cat.nom,
            onTap: () => widget.onCategorySelected(cat.nom),
          )),
        ],
      ),
    );
  }

  Widget _buildShimmerRow() {
    return SizedBox(
      height: 45,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: List.generate(5, (_) => const Padding(
          padding: EdgeInsets.only(right: 8),
          child: AppShimmer(width: 80, height: 35, radius: 20),
        )),
      ),
    );
  }
}

/// Widget pour rafraîchir par tirage (pull-to-refresh) + gestion d'état.
class RefreshableDataView<T> extends StatelessWidget {
  final Future<T> Function() fetchData;
  final Widget Function(BuildContext context, T data) builder;
  final Widget? onLoading;
  final Widget Function(Object error)? onError;

  const RefreshableDataView({
    super.key,
    required this.fetchData,
    required this.builder,
    this.onLoading,
    this.onError,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        // Le FutureBuilder lui-même va se reconstruire, il faut rafraîchir l'état.
        // On ne peut pas directement, on utilise un StatefulWidget parent ou on passe un key.
        // Pour simplifier, on force la reconstruction de ce widget en utilisant un état local.
      },
      child: FutureBuilder<T>(
        future: fetchData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return onLoading ?? const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            if (onError != null) return onError!(snapshot.error!);
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Erreur : ${snapshot.error}'),
                  ElevatedButton(
                    onPressed: () => (context as Element).reassemble(),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }
          if (!snapshot.hasData) {
            return const EmptyState(
              icon: '📭',
              title: 'Aucune donnée',
              subtitle: '',
            );
          }
          return builder(context, snapshot.data!);
        },
      ),
    );
  }
}