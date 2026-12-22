// Administration : tous les événements de la plateforme, avec suppression (modération).
import 'package:evenement_app/models/parse.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/utils/format.dart';
import 'package:evenement_app/widgets/app_bottom_nav.dart';
import 'package:flutter/material.dart';

class AdminEventsPage extends StatefulWidget {
  const AdminEventsPage({super.key});

  @override
  State<AdminEventsPage> createState() => _AdminEventsPageState();
}

class _AdminEventsPageState extends State<AdminEventsPage> {
  final _api = ApiService();
  List<Map<String, dynamic>> _events = [];
  bool _loading = true;
  int? _busyId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final items = await _api.getAdminEvents();
      final events = items.map((item) => item as Map<String, dynamic>).toList();
      if (!mounted) return;
      setState(() {
        _events = events;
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
        _error = 'Liste indisponible.';
        _loading = false;
      });
    }
  }

  Future<void> _delete(Map<String, dynamic> event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cet événement ?'),
        content: Text(
          '« ${event['title']} » sera supprimé définitivement, '
          'avec ses réservations et ses annonces.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final id = event['id'] as int;
    setState(() => _busyId = id);
    try {
      await _api.deleteAdminEvent(id);
      await _load(silent: true);
      if (!mounted) return;
      _showMessage('Événement supprimé.');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Suppression impossible pour le moment.');
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Événements')),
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
                      onPressed: _load,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            )
          : _events.isEmpty
          ? const Center(child: Text('Aucun événement.'))
          : RefreshIndicator(
              onRefresh: () => _load(silent: true),
              child: ListView.separated(
                padding: const EdgeInsets.all(8),
                itemCount: _events.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final event = _events[index];
                  final busy = _busyId == event['id'];
                  return Card(
                    child: ListTile(
                      title: Text(
                        '${event['title']}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${event['organizer_name'] ?? 'Organisateur inconnu'} • ${event['city']}\n'
                        '${parseInt(event['tickets_sold'])} vendu(s) • '
                        '${parseInt(event['tickets_available'])} restant(s) • '
                        '${formatPrice(parseDouble(event['price']))}',
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        tooltip: 'Supprimer',
                        onPressed: busy ? null : () => _delete(event),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppTheme.accent,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
      bottomNavigationBar: const AppBottomNav(selectedIndex: 2),
    );
  }
}
