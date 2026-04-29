import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../../shared/models/models.dart'; // NotificationModel

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ApiClient _api = ApiClient.instance;

  Future<List<NotificationModel>> _fetchNotifications() async {
    final response = await _api.get(AppConstants.notificationsEndpoint);
    final List data = response.data is List ? response.data : response.data['results'] ?? [];
    return data.map((json) => NotificationModel.fromJson(json)).toList();
  }

  Future<void> _markAllAsRead() async {
    try {
      await _api.post(AppConstants.markAllReadEndpoint);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Toutes les notifications ont été marquées comme lues')),
      );
      setState(() {}); // rafraîchit la liste
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Erreur : ${e.toString()}'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _markAsRead(String notificationId) async {
    try {
      await _api.post('${AppConstants.notificationsEndpoint}$notificationId/lire/');
      if (!mounted) return;
      setState(() {});
    } catch (e) {
      // silence, on ne casse pas l'expérience utilisateur
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications 🔔'),
        actions: [
          TextButton(
            onPressed: _markAllAsRead,
            child: const Text('Tout lire'),
          ),
        ],
      ),
      body: RefreshableDataView<List<NotificationModel>>(
        fetchData: _fetchNotifications,
        builder: (context, notifications) {
          final nonLues = notifications.where((n) => !n.lu).length;
          if (notifications.isEmpty) {
            return const EmptyState(
              icon: '🔕',
              title: 'Aucune notification',
              subtitle: 'Vous serez informé des retours, réservations et pénalités ici.',
            );
          }
          return ListView.separated(
            itemCount: notifications.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final n = notifications[i];
              return ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _backgroundColor(n.type),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(child: Text(n.emoji, style: const TextStyle(fontSize: 20))),
                ),
                title: Text(
                  n.contenu,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: n.lu ? FontWeight.w400 : FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  AppDateUtils.timeAgo(n.dateEnvoi),
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
                trailing: n.lu
                    ? null
                    : Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                ),
                tileColor: n.lu ? null : AppColors.primaryLight.withOpacity(0.3),
                onTap: () => _markAsRead(n.id),
              );
            },
          );
        },
      ),
    );
  }

  Color _backgroundColor(String type) {
    switch (type) {
      case 'RETARD':
        return AppColors.redLight;
      case 'EMPRUNT_CONFIRME':
        return AppColors.greenLight;
      default:
        return AppColors.primaryLight;
    }
  }
}