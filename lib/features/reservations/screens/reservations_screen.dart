import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../../shared/models/models.dart'; // ReservationModel

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  final ApiClient _api = ApiClient.instance;

  Future<List<ReservationModel>> _fetchReservations() async {
    final response = await _api.get(AppConstants.mesReservationsEndpoint);
    final List data = response.data is List ? response.data : response.data['results'] ?? [];
    return data.map((json) => ReservationModel.fromJson(json)).toList();
  }

  Future<void> _cancelReservation(ReservationModel reservation) async {
    if (reservation.statut != 'EN_ATTENTE') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cette réservation ne peut plus être annulée'), backgroundColor: Colors.orange),
      );
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Annuler la réservation'),
        content: Text('Voulez-vous vraiment annuler la réservation pour "${reservation.livreTitre}" ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Non')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Oui', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await _api.post('${AppConstants.annulerReservationEndpoint}${reservation.id}/annuler/');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Réservation annulée'), backgroundColor: Colors.green),
      );
      // Recharge la liste
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Erreur : ${e.toString()}'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Mes Réservations 🔖')),
      body: RefreshableDataView<List<ReservationModel>>(
        fetchData: _fetchReservations,
        builder: (context, reservations) {
          if (reservations.isEmpty) {
            return const EmptyState(
              icon: '📭',
              title: 'Aucune réservation',
              subtitle: 'Vous n’avez pas encore réservé de livre.\nExplorez le catalogue et réservez !',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: reservations.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final r = reservations[index];
              return _ReservationCard(
                reservation: r,
                onCancel: () => _cancelReservation(r),
              );
            },
          );
        },
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  final ReservationModel reservation;
  final VoidCallback onCancel;

  const _ReservationCard({
    required this.reservation,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final isExpired = reservation.estExpiree;
    final isPending = reservation.statut == 'EN_ATTENTE';
    final dateResa = AppDateUtils.format(reservation.dateReservation);
    final dateExpire = reservation.dateExpiration != null
        ? AppDateUtils.format(reservation.dateExpiration)
        : '—';
    final positionLabel = reservation.positionFile != null ? '#${reservation.positionFile}' : '—';
    final priorityLabel = reservation.prioriteLabel;

    Color priorityColor;
    switch (reservation.priorite) {
      case 3:
        priorityColor = Colors.red;
        break;
      case 2:
        priorityColor = AppColors.orange;
        break;
      default:
        priorityColor = AppColors.primary;
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExpired ? AppColors.red.withAlpha(50) : AppColors.border,
        ),
        boxShadow: [BoxShadow(color: AppColors.shadowColor, blurRadius: 8)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Livre + badge priorité
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF4361EE), Color(0xFF7B2FF7)]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(child: Text('🔖', style: TextStyle(fontSize: 24))),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reservation.livreTitre,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (isPending) ...[
                            const Icon(Icons.access_time, size: 12, color: AppColors.orange),
                            const SizedBox(width: 4),
                            Text('En attente', style: TextStyle(fontSize: 11, color: AppColors.orange)),
                          ] else ...[
                            Icon(
                              reservation.statut == 'CONFIRMEE' ? Icons.check_circle : Icons.cancel,
                              size: 12,
                              color: reservation.statut == 'CONFIRMEE' ? AppColors.green : AppColors.red,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              reservation.statut == 'CONFIRMEE' ? 'Confirmée' : 'Annulée',
                              style: TextStyle(fontSize: 11, color: reservation.statut == 'CONFIRMEE' ? AppColors.green : AppColors.red),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                // Priorité
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: priorityColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: priorityColor.withAlpha(50)),
                  ),
                  child: Text(
                    priorityLabel,
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: priorityColor),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            // Informations
            Row(
              children: [
                _InfoChip(icon: '📅', label: 'Réservé le', value: dateResa),
                const SizedBox(width: 12),
                _InfoChip(icon: '⏱️', label: 'Position', value: positionLabel),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _InfoChip(icon: '⏳', label: 'Expire le', value: dateExpire, isExpired: isExpired),
                const SizedBox(width: 12),
                _InfoChip(icon: '📚', label: 'Priorité', value: priorityLabel),
              ],
            ),
            if (isExpired) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.red.withAlpha(15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning_amber, size: 14, color: AppColors.red),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Cette réservation a expiré. Vous ne pouvez plus l’emprunter.',
                        style: TextStyle(fontSize: 10, color: AppColors.red),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (isPending && !isExpired) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.red),
                      foregroundColor: AppColors.red,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                    child: const Text('Annuler la réservation', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String icon, label, value;
  final bool isExpired;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
    this.isExpired = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isExpired ? AppColors.red : AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}