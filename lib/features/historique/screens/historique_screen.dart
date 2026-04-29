import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../../shared/models/models.dart'; // EmpruntModel

class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  final ApiClient _api = ApiClient.instance;

  Future<List<EmpruntModel>> _fetchHistorique() async {
    final response = await _api.get(AppConstants.historiqueEmpruntsEndpoint);
    final List data = response.data is List ? response.data : response.data['results'] ?? [];
    return data.map((json) => EmpruntModel.fromJson(json)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('📜 Historique des emprunts')),
      body: RefreshableDataView<List<EmpruntModel>>(
        fetchData: _fetchHistorique,
        builder: (context, historique) {
          if (historique.isEmpty) {
            return const EmptyState(
              icon: '📭',
              title: 'Aucun historique',
              subtitle: 'Les livres que vous aurez retournés apparaîtront ici.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: historique.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _HistoriqueCard(emprunt: historique[i]),
          );
        },
      ),
    );
  }
}

class _HistoriqueCard extends StatelessWidget {
  final EmpruntModel emprunt;
  const _HistoriqueCard({required this.emprunt});

  @override
  Widget build(BuildContext context) {
    final dateEmprunt = AppDateUtils.format(emprunt.dateEmprunt);
    final dateRetour = emprunt.dateRetourReelle != null
        ? AppDateUtils.format(emprunt.dateRetourReelle)
        : 'Non retourné';
    final aEteEnRetard = emprunt.enRetard;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadowColor, blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppColors.gradientPrimary),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(child: Text('📚', style: TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      emprunt.livreTitre,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    Text(
                      emprunt.codeInventaire,
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              if (aEteEnRetard)
                const Icon(Icons.warning_amber, color: AppColors.red, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '📅 Emprunté : $dateEmprunt',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ),
              Expanded(
                child: Text(
                  '↩ Retourné : $dateRetour',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}