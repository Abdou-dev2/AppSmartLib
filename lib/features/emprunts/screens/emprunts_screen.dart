import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../../shared/models/models.dart'; // EmpruntModel

class EmpruntsScreen extends StatefulWidget {
  const EmpruntsScreen({super.key});

  @override
  State<EmpruntsScreen> createState() => _EmpruntsScreenState();
}

class _EmpruntsScreenState extends State<EmpruntsScreen> {
  final ApiClient _api = ApiClient.instance;

  Future<List<EmpruntModel>> _fetchEmprunts() async {
    final response = await _api.get(AppConstants.mesEmpruntsEndpoint);
    final List data = response.data is List ? response.data : response.data['results'] ?? [];
    return data.map((json) => EmpruntModel.fromJson(json)).toList();
  }

  Future<void> _prolongerEmprunt(EmpruntModel emprunt) async {
    try {
      final url = '${AppConstants.loansBase}${emprunt.id}/prolonger/';
      await _api.post(url);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Emprunt prolongé de 7 jours')),
      );
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Erreur : ${e.toString()}'), backgroundColor: AppColors.red),
      );
    }
  }

  Future<void> _retournerEmprunt(EmpruntModel emprunt) async {
    try {
      await _api.post(AppConstants.retournerEndpoint, data: {'emprunt_id': emprunt.id});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Livre retourné avec succès')),
      );
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Erreur retour : ${e.toString()}'), backgroundColor: AppColors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Mes Emprunts 📖')),
      body: RefreshableDataView<List<EmpruntModel>>(
        fetchData: _fetchEmprunts,
        builder: (context, emprunts) {
          final actifs = emprunts.where((e) => e.statut == 'EN_COURS').toList();

          int nbActifs = actifs.length;
          int joursRestants = actifs.fold(0, (sum, e) => sum + (e.joursRestants.clamp(0, 999)));
          int penalites = emprunts.fold(0, (sum, e) => sum + (e.enRetard ? 10 * AppDateUtils.joursRetard(e.dateRetourPrevue) : 0));

          return Column(
            children: [
              Container(
                color: AppColors.white,
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Expanded(child: StatMiniCard(icon: '📖', label: 'En cours', value: '$nbActifs', color: AppColors.primary)),
                  const SizedBox(width: 10),
                  Expanded(child: StatMiniCard(icon: '⏰', label: 'Restants', value: '$joursRestants j', color: AppColors.green)),
                  const SizedBox(width: 10),
                  Expanded(child: StatMiniCard(icon: '💰', label: 'Pénalités', value: '$penalites DA', color: AppColors.textMuted)),
                ]),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: emprunts.isEmpty
                    ? const EmptyState(
                  icon: '📭',
                  title: 'Aucun emprunt',
                  subtitle: 'Empruntez un livre via le scanner QR',
                )
                    : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: emprunts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _EmpruntCard(
                    emprunt: emprunts[i],
                    onProlonger: () => _prolongerEmprunt(emprunts[i]),
                    onRetourner: () => _retournerEmprunt(emprunts[i]),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmpruntCard extends StatelessWidget {
  final EmpruntModel emprunt;
  final VoidCallback onProlonger;
  final VoidCallback onRetourner;

  const _EmpruntCard({
    required this.emprunt,
    required this.onProlonger,
    required this.onRetourner,
  });

  @override
  Widget build(BuildContext context) {
    final isRetard = emprunt.enRetard;
    final peutProlonger = emprunt.peutProlonger && !isRetard;
    final dateEmprunt = AppDateUtils.format(emprunt.dateEmprunt);
    final dateRetour = AppDateUtils.format(emprunt.dateRetourPrevue);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isRetard ? AppColors.red.withAlpha(76) : AppColors.border, // ≈ 0.3 * 255 = 76
        ),
        boxShadow: [BoxShadow(color: AppColors.shadowColor, blurRadius: 8)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            // CORRECTION : borderRadius déplacé dans decoration
            Container(
              width: 48,
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(colors: [Color(0xFF4361EE), Color(0xFF7B2FF7)]),
              ),
              child: const Center(child: Text('💻', style: TextStyle(fontSize: 24))),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(emprunt.livreTitre, style: const TextStyle(
                  fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.textPrimary)),
              const SizedBox(height: 3),
              Text(emprunt.codeInventaire, style: const TextStyle(
                  fontSize: 12, color: AppColors.textMuted, fontFamily: 'Courier')),
              const SizedBox(height: 6),
              StatusPill.fromStatus(emprunt.statut),
            ])),
          ]),
          const Divider(height: 20),
          Row(children: [
            _DateChip(label: 'Emprunté', value: dateEmprunt),
            const SizedBox(width: 12),
            _DateChip(
              label: 'Retour prévu',
              value: dateRetour,
              color: isRetard ? AppColors.red : AppColors.textPrimary,
            ),
            const Spacer(),
            Text('${emprunt.nbProlongations}/2 prolongation(s)',
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: peutProlonger ? onProlonger : null,
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10)),
                child: const Text('+7 jours', style: TextStyle(fontSize: 12)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: onRetourner,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10)),
                child: const Text('↩ Retourner', style: TextStyle(fontSize: 12)),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  final String label, value;
  final Color? color;
  const _DateChip({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
    const SizedBox(height: 2),
    Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color ?? AppColors.textPrimary)),
  ]);
}