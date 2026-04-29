import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../../shared/models/models.dart';
import '../widgets/book_card.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final ApiClient _api = ApiClient.instance;
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<CategorieModel> _categories = [];
  List<LivreModel> _books = [];
  String? _selectedCategorieId;
  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  bool _isFirstLoad = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadBooks(reset: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final response = await _api.get(AppConstants.categoriesEndpoint);
      final List data = response.data is List ? response.data : response.data['results'] ?? [];
      setState(() {
        _categories = data.map((json) => CategorieModel.fromJson(json)).toList();
      });
    } catch (e) {
      debugPrint('Erreur chargement catégories: $e');
    }
  }

  Future<void> _loadBooks({bool reset = false}) async {
    if (_isLoading) return;
    if (reset) {
      _currentPage = 1;
      _books.clear();
      _hasMore = true;
      setState(() {});
    }
    if (!_hasMore) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final query = {
        'page': _currentPage,
        'page_size': AppConstants.pageSize,
        'search': _searchCtrl.text.trim(),
        if (_selectedCategorieId != null) 'categorie_id': _selectedCategorieId,
      };

      final response = await _api.get(AppConstants.livresEndpoint, queryParams: query);
      final List newBooks = response.data['results'] ?? [];
      final int totalCount = response.data['count'] ?? 0;

      setState(() {
        if (reset) {
          _books = newBooks.map((j) => LivreModel.fromJson(j)).toList();
        } else {
          _books.addAll(newBooks.map((j) => LivreModel.fromJson(j)));
        }
        _currentPage++;
        _hasMore = _books.length < totalCount;
        _isLoading = false;
        _isFirstLoad = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
        _isFirstLoad = false;
      });
    }

  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadBooks();
    }
  }

  void _onSearch(String query) {
    _loadBooks(reset: true);
  }

  void _onCategorySelected(String? categorieId) {
    setState(() {
      _selectedCategorieId = categorieId;
    });
    _loadBooks(reset: true);
  }

  void _clearSearch() {
    _searchCtrl.clear();
    _onSearch('');
  }

  BookCardData _toBookCardData(LivreModel livre) {
    final badge = livre.disponible ? 'Dispo' : 'Indispo';
    final badgeColor = livre.disponible ? AppColors.green : AppColors.red;
    return BookCardData(
      emoji: _getEmojiForCategorie(livre.categorieNom),
      title: livre.titre,
      author: livre.auteursStr.isNotEmpty ? livre.auteursStr : 'Auteur inconnu',
      badge: badge,
      badgeColor: badgeColor,
      gradient: AppColors.gradientPrimary,
      stars: 4,
    );
  }

  String _getEmojiForCategorie(String? cat) {
    const map = {
      'informatique': '💻',
      'sciences': '🔬',
      'mathématiques': '📐',
      'littérature': '📖',
      'droit': '⚖️',
    };
    return map[cat?.toLowerCase()] ?? '📚';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Catalogue 📚'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () {
              // Filtres avancés optionnels
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Titre, auteur, ISBN...',
                prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textMuted),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: _clearSearch,
                )
                    : null,
              ),
              onSubmitted: (_) => _onSearch(_searchCtrl.text),
            ),
          ),
          // Catégories (filtres horizontaux)
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.only(bottom: 12),
            child: _categories.isEmpty
                ? const SizedBox.shrink()
                : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  CategoryPill(
                    label: 'Tous',
                    active: _selectedCategorieId == null,
                    onTap: () => _onCategorySelected(null),
                  ),
                  const SizedBox(width: 8),
                  ..._categories.map((cat) => CategoryPill(
                    label: cat.nom,
                    active: _selectedCategorieId == cat.id,
                    onTap: () => _onCategorySelected(cat.id),
                  )),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          // Grille des livres
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isFirstLoad && _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage.isNotEmpty && _books.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 48),
            const SizedBox(height: 8),
            Text('Erreur : $_errorMessage'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _loadBooks(reset: true),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }
    if (_books.isEmpty && !_isLoading) {
      return const EmptyState(
        icon: '📭',
        title: 'Aucun livre trouvé',
        subtitle: 'Modifiez vos critères de recherche',
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
        if (!_isLoading && _hasMore && scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200) {
          _loadBooks();
        }
        return false;
      },
      child: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
        ),
        itemCount: _books.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _books.length && _hasMore) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            );
          }
          final livre = _books[index];
          return BookCard(
            data: _toBookCardData(livre),
            onTap: () => _showBookDetail(context, livre),
          );
        },
      ),
    );
  }

  void _showBookDetail(BuildContext context, LivreModel livre) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BookDetailSheet(
        livre: livre,
        onReserver: () async {
          try {
            await _api.post(AppConstants.reserverEndpoint, data: {'livre_id': livre.id});
            if (context.mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('🔖 Réservation confirmée')),
              );
            }
          } catch (e) {
            if (context.mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
              );
            }
          }
        },
      ),
    );
  }
}

// ─────────────────────────────────────────
// Feuille de détail (sans bouton "Emprunter")
// ─────────────────────────────────────────
class _BookDetailSheet extends StatelessWidget {
  final LivreModel livre;
  final VoidCallback onReserver;

  const _BookDetailSheet({
    required this.livre,
    required this.onReserver,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = AppColors.gradientPrimary;
    final badgeText = livre.disponible ? 'Disponible' : 'Indisponible';
    final badgeColor = livre.disponible ? AppColors.green : AppColors.red;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 20),
          // Couverture
          Container(
            width: 120,
            height: 168,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: gradient[0].withAlpha(89), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Center(child: Text(_getEmojiForCategorie(livre.categorieNom), style: const TextStyle(fontSize: 50))),
          ),
          const SizedBox(height: 20),
          Text(
            livre.titre,
            style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, fontSize: 20, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            livre.auteursStr,
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(color: badgeColor.withAlpha(25), borderRadius: BorderRadius.circular(20)),
                child: Text(badgeText, style: TextStyle(color: badgeColor, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(20)),
                child: Text(
                  livre.categorieNom ?? 'Non classé',
                  style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            livre.resume ?? 'Aucun résumé disponible pour cet ouvrage.',
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          // Un seul bouton : Réserver
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onReserver,
              child: const Text('🔖 Réserver'),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _getEmojiForCategorie(String? cat) {
    const map = {
      'informatique': '💻',
      'sciences': '🔬',
      'mathématiques': '📐',
      'littérature': '📖',
      'droit': '⚖️',
    };
    return map[cat?.toLowerCase()] ?? '📚';
  }
}