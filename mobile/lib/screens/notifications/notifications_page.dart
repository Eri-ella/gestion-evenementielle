// Notifications : statut lu/non lu et marquage comme lu via ApiService.
import 'package:evenement_app/models/notification_item.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/widgets/app_bottom_nav.dart';
import 'package:evenement_app/widgets/ticket_widgets.dart';
import 'package:flutter/material.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final _api = ApiService();
  List<NotificationItem> _notifications = [];
  bool _loading = true;
  int? _busyId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  // silent = true : on rafraîchit sans remplacer la liste par un spinner.
  Future<void> _loadNotifications({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final items = await _api.getNotifications();
      final notifications = items
          .map(
            (item) => NotificationItem.fromJson(item as Map<String, dynamic>),
          )
          .toList();
      if (!mounted) return;
      setState(() {
        _notifications = notifications;
        _loading = false;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Notifications indisponibles.';
        _loading = false;
      });
    }
  }

  Future<void> _markAsRead(NotificationItem notification) async {
    setState(() => _busyId = notification.id);

    try {
      await _api.markNotificationRead(notification.id);
      await _loadNotifications(silent: true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notification marquée comme lue.')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Action impossible pour le moment.')),
      );
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  String _formatDate(String? value) {
    if (value == null) return '';
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: colorAppBar('Notifications'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _loadNotifications,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            )
          : _notifications.isEmpty
          ? const Center(child: Text('Aucune notification.'))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: RefreshIndicator(
                  onRefresh: () => _loadNotifications(silent: true),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(8),
                    itemCount: _notifications.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final notification = _notifications[index];
                      final busy = _busyId == notification.id;
                      return Card(
                        // Les non lues ressortent sur un fond jaune clair.
                        color: notification.isRead
                            ? Colors.white
                            : const Color(0xFFFFF4D9),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: notification.isRead
                                ? AppTheme.background
                                : AppTheme.accent,
                            foregroundColor: notification.isRead
                                ? const Color(0xFF667085)
                                : Colors.white,
                            child: Icon(
                              notification.isRead
                                  ? Icons.notifications_none
                                  : Icons.notifications_active,
                            ),
                          ),
                          title: Text(
                            notification.message,
                            style: TextStyle(
                              fontWeight: notification.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            '${notification.isRead ? 'Lu' : 'Non lu'} • '
                            '${_formatDate(notification.createdAt)}',
                          ),
                          trailing: notification.isRead
                              ? const Icon(
                                  Icons.check_circle,
                                  color: AppTheme.success,
                                )
                              : TextButton(
                                  onPressed: busy
                                      ? null
                                      : () => _markAsRead(notification),
                                  child: Text(
                                    busy ? 'Patientez...' : 'Marquer comme lu',
                                  ),
                                ),
                          onTap: notification.isRead
                              ? null
                              : () => _markAsRead(notification),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
      bottomNavigationBar: const AppBottomNav(selectedIndex: 2),
    );
  }
}
