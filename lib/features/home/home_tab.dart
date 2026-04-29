import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../shared/widgets/app_widgets.dart';
import '../../shared/models/models.dart'; // LivreModel, EmpruntModel, CategorieModel
import '../catalogue/screens/catalogue_screen.dart';
import '../emprunts/screens/emprunts_screen.dart';
import '../catalogue/widgets/book_card.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final ApiClient _api = ApiClient.instance;
  String selectedCategorie = 'Tous';
  List<CategorieModel> categories = [];

  // Futures chargés une seule fois
  late final Future<List<LivreModel>> _livresFuture;
  late final Future<List<EmpruntModel>> _empruntsFuture;

  @override
  void initState() {
    super.initState();
    _livresFuture = _fetchLivres();
    _empruntsFuture = _fetchEmprunts();
    _loadCategories();
  }

  // Force le rechargement (utilisé par le RefreshIndicator)
  Future<void> _refresh() async {
    setState(() {
      _livresFuture = _fetchLivres();
      _empruntsFuture = _fetchEmprunts();
      _loadCategories();
    });
  }

  Future<void> _loadCategories() async {
    try {
      final response = await _api.get(AppConstants.categoriesEndpoint);
      final List data = response.data is List ? response.data : response.data['results'] ?? [];
      setState(() {
        categories = data.map((json) => CategorieModel.fromJson(json)).toList();
      });
    } catch (e) {
      debugPrint('Erreur chargement catégories: $e');
    }
  }

  Future<List<LivreModel>> _fetchLivres() async {
    try {
      final response = await _api.get(AppConstants.livresEndpoint);
      final List data = response.data['results'] ?? [];
      return data.map((json) => LivreModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Erreur fetch livres: $e');
      return []; // Retourne liste vide en cas d'erreur
    }
  }

  Future<List<EmpruntModel>> _fetchEmprunts() async {
    try {
      final response = await _api.get(AppConstants.mesEmpruntsEndpoint);
      final List data = response.data is List ? response.data : response.data['results'] ?? [];
      return data.map((json) => EmpruntModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Erreur fetch emprunts: $e');
      return [];
    }
  }

  BookCardData _toBookCardData(LivreModel livre) {
    return BookCardData(
      emoji: _getEmojiForCategorie(livre.categorieNom),
      title: livre.titre,
      author: livre.auteursStr.isNotEmpty ? livre.auteursStr : 'Auteur inconnu',
      badge: livre.disponible ? 'Dispo' : 'Indispo',
      badgeColor: livre.disponible ? AppColors.green : AppColors.red,
      gradient: AppColors.gradientPrimary,
      stars: 4,
    );
  }

  String _getEmojiForCategorie(String? cat) {
    switch (cat?.toLowerCase()) {
      case 'informatique': return '💻';
      case 'sciences': return '🔬';
      case 'mathématiques': return '📐';
      case 'littérature': return '📖';
      case 'physique': return '⚛️';
      default: return '📚';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _PromoBanner(),
                  const SizedBox(height: 20),
                  _buildStatsRow(),
                  const SizedBox(height: 24),
                  _buildCategoriesRow(),
                  const SizedBox(height: 20),
                  _buildActiveLoans(),
                  const SizedBox(height: 24),
                  _buildBooksByCategory(),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // AppBar
  // ------------------------------------------------------------
  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      backgroundColor: AppColors.white,
      elevation: 0,
      pinned: true,
      title: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Bonjour, 👋', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
          const Text('BiblioSmart', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
        ]),
        const Spacer(),
        const CircleAvatar(child: Text('AB')),
      ]),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogueScreen())),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(children: [
                const Icon(Icons.search, color: AppColors.textMuted, size: 18),
                const SizedBox(width: 10),
                const Expanded(child: Text('Rechercher un livre...', style: TextStyle(color: AppColors.textMuted, fontSize: 13))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
                  child: const Text('Filtres', style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // Statistiques (emprunts actifs, jours restants, pénalités)
  // ------------------------------------------------------------
  Widget _buildStatsRow() {
    return FutureBuilder<List<EmpruntModel>>(
      future: _empruntsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Row(children: const [
            Expanded(child: AppShimmer(width: double.infinity, height: 80, radius: 14)),
            SizedBox(width: 10),
            Expanded(child: AppShimmer(width: double.infinity, height: 80, radius: 14)),
            SizedBox(width: 10),
            Expanded(child: AppShimmer(width: double.infinity, height: 80, radius: 14)),
          ]);
        }
        if (snapshot.hasError) {
          return Row(children: [
            Expanded(child: StatMiniCard(icon: '📖', label: 'Emprunts', value: '?', color: AppColors.primary)),
            const SizedBox(width: 10),
            Expanded(child: StatMiniCard(icon: '🔖', label: 'Réservations', value: '?', color: AppColors.orange)),
            const SizedBox(width: 10),
            Expanded(child: StatMiniCard(icon: '⏰', label: 'Jours rest.', value: '?', color: AppColors.green)),
          ]);
        }
        final emprunts = snapshot.data ?? [];
        final actifs = emprunts.where((e) => e.statut == 'EN_COURS').toList();
        final joursRestants = actifs.fold(0, (sum, e) => sum + e.joursRestants.clamp(0, 999));
        return Row(children: [
          Expanded(child: StatMiniCard(icon: '📖', label: 'Emprunts', value: actifs.length.toString(), color: AppColors.primary)),
          const SizedBox(width: 10),
          Expanded(child: StatMiniCard(icon: '🔖', label: 'Réservations', value: '0', color: AppColors.orange)), // À connecter
          const SizedBox(width: 10),
          Expanded(child: StatMiniCard(icon: '⏰', label: 'Jours rest.', value: joursRestants.toString(), color: AppColors.green)),
        ]);
      },
    );
  }

  // ------------------------------------------------------------
  // Catégories (filtres)
  // ------------------------------------------------------------
  Widget _buildCategoriesRow() {
    if (categories.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    return SizedBox(
      height: 45,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          CategoryPill(
            label: 'Tous',
            active: selectedCategorie == 'Tous',
            onTap: () => setState(() => selectedCategorie = 'Tous'),
          ),
          const SizedBox(width: 8),
          ...categories.map((cat) => CategoryPill(
            label: cat.nom,
            active: selectedCategorie == cat.nom,
            onTap: () => setState(() => selectedCategorie = cat.nom),
          )),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // Emprunts actifs (2 premiers)
  // ------------------------------------------------------------
  Widget _buildActiveLoans() {
    return FutureBuilder<List<EmpruntModel>>(
      future: _empruntsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const SizedBox.shrink();
        if (snapshot.hasError || !snapshot.hasData) return const SizedBox.shrink();
        final actifs = snapshot.data!.where((e) => e.statut == 'EN_COURS').toList();
        if (actifs.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: '📚 Mes emprunts',
              actionLabel: 'Voir tout',
              onAction: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const EmpruntsScreen()));
              },
            ),
            const SizedBox(height: 12),
            ...actifs.take(2).map((loan) => _LoanCard(loan: loan)),
          ],
        );
      },
    );
  }

  // ------------------------------------------------------------
  // Livres groupés par catégorie
  // ------------------------------------------------------------
  Widget _buildBooksByCategory() {
    return FutureBuilder<List<LivreModel>>(
      future: _livresFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Column(
            children: [
              const AppShimmer(width: 160, height: 18, radius: 6),
              const SizedBox(height: 12),
              _BooksShimmer(),
            ],
          );
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              children: [
                const Icon(Icons.error, color: Colors.red, size: 48),
                const SizedBox(height: 8),
                Text('Erreur : ${snapshot.error}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _livresFuture = _fetchLivres();
                    });
                  },
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const EmptyState(
            icon: '📭',
            title: 'Aucun livre disponible',
            subtitle: 'Aucun livre n’a été trouvé dans le catalogue.',
          );
        }
        final livres = snapshot.data!;
        // Grouper par catégorie
        final Map<String, List<LivreModel>> grouped = {};
        for (final livre in livres) {
          final cat = livre.categorieNom ?? 'Autres';
          grouped.putIfAbsent(cat, () => []).add(livre);
        }
        return Column(
          children: grouped.entries.map((entry) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: '${_getEmojiForCategorie(entry.key)} ${entry.key}',
                  actionLabel: 'Voir tout',
                  onAction: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogueScreen()));
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 190,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: entry.value.length,
                    itemBuilder: (_, idx) => Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: BookCard(data: _toBookCardData(entry.value[idx])),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            );
          }).toList(),
        );
      },
    );
  }

  // Shimmer pour les livres (pendant chargement)
  Widget _BooksShimmer() {
    return SizedBox(
      height: 190,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        itemBuilder: (_, __) => const Padding(
          padding: EdgeInsets.only(right: 12),
          child: AppShimmer(width: 130, height: 190, radius: 14),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// Widgets locaux (PromoBanner, LoanCard, etc.)
// ------------------------------------------------------------
class _PromoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: AppColors.gradientPrimary, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(76), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
            child: const Text('Nouveau', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 8),
          const Text('Découvrez le\ncatalogue en ligne', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 16, color: Colors.white, height: 1.3)),
          const SizedBox(height: 6),
          const Text('Réservez depuis l\'app, empruntez en bibliothèque', style: TextStyle(fontSize: 11, color: Colors.white70)),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogueScreen())),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: const Text('Explorer →', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ),
        ])),
        const Text('📚', style: TextStyle(fontSize: 56)),
      ]),
    );
  }
}

class _LoanCard extends StatelessWidget {
  final EmpruntModel loan;
  const _LoanCard({required this.loan});

  @override
  Widget build(BuildContext context) {
    final isRetard = loan.enRetard;
    final retardJours = isRetard ? AppDateUtils.joursRetard(loan.dateRetourPrevue) : 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isRetard ? AppColors.red.withAlpha(76) : AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadowColor, blurRadius: 8)],
      ),
      child: Row(children: [
        Container(
          width: 44, height: 60,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: isRetard ? [AppColors.red, AppColors.secondary] : AppColors.gradientPrimary),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(child: Text('📚', style: TextStyle(fontSize: 22))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(loan.livreTitre, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(loan.codeInventaire, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          const SizedBox(height: 6),
          Row(children: [
            StatusPill.fromStatus(loan.statut),
            const SizedBox(width: 8),
            if (isRetard)
              Text('$retardJours j de retard', style: const TextStyle(fontSize: 10, color: AppColors.red, fontWeight: FontWeight.w600))
            else
              Text('${loan.joursRestants} j restants', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          ]),
        ])),
      ]),
    );
  }
}