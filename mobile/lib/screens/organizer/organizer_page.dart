// Espace organisateur : mes événements, publier une annonce, modifier, supprimer.
import 'package:evenement_app/config.dart';
import 'package:evenement_app/models/event.dart';
import 'package:evenement_app/models/user.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/utils/format.dart';
import 'package:evenement_app/widgets/announcement_dialog.dart';
import 'package:evenement_app/widgets/app_bottom_nav.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:evenement_app/widgets/ticket_widgets.dart';

class OrganizerPage extends StatefulWidget {
  const OrganizerPage({super.key});

  @override
  State<OrganizerPage> createState() => _OrganizerPageState();
}

class _OrganizerPageState extends State<OrganizerPage> {
  final _api = ApiService();
  List<Event> _events = [];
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

  // silent = true : on rafraîchit sans remplacer la liste par un spinner.
  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final userResponse = await _api.me();
      final user = User.fromJson(userResponse['data'] as Map<String, dynamic>);
      final items = await _api.getAllEvents();
      final events = items
          .map((item) => Event.fromJson(item as Map<String, dynamic>))
          // En mode mock les événements n'ont pas le bon organisateur : on affiche tout.
          .where((event) => useMock || event.organizerId == user.id)
          .toList();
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
        _error = 'Espace organisateur indisponible.';
        _loading = false;
      });
    }
  }

  Future<void> _create() async {
    final saved = await Navigator.pushNamed(context, '/create-event');
    if (saved == true && mounted) _load(silent: true);
  }

  Future<void> _edit(Event event) async {
    final saved = await Navigator.pushNamed(
      context,
      '/create-event',
      arguments: event,
    );
    if (saved == true && mounted) _load(silent: true);
  }

  Future<void> _announce(Event event) async {
    final result = await showDialog<(String, String, Uint8List?, String)>(
      context: context,
      builder: (_) => AnnouncementDialog(eventTitle: event.title),
    );
    if (result == null || !mounted) return;

    setState(() => _busyId = event.id);
    try {
      await _api.createAnnouncement(
        event.id,
        result.$1,
        result.$2,
        result.$3,
        result.$4,
      );
      if (!mounted) return;
      _showMessage('Annonce publiée. Les abonnés sont notifiés.');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(
        e.errors.values.isNotEmpty ? e.errors.values.first : e.message,
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Publication impossible pour le moment.');
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _delete(Event event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cet événement ?'),
        content: Text('« ${event.title} » sera supprimé définitivement.'),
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

    setState(() => _busyId = event.id);
    try {
      await _api.deleteEvent(event.id);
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
      appBar: colorAppBar('Mes événements'),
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
          ? const Center(
              child: Text("Vous n'avez pas encore créé d'événement."),
            )
          : RefreshIndicator(
              onRefresh: () => _load(silent: true),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
                itemCount: _events.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final event = _events[index];
                  final busy = _busyId == event.id;
                  final color = ticketColor(event.id);
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Bandeau à la couleur de l'événement.
                        Container(
                          color: color,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Text(
                            event.title,
                            style: const TextStyle(
                              color: AppTheme.onPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${formatDateTime(event.startDate)} • ${event.city}',
                              ),
                              Text(
                                '${event.ticketsAvailable} place(s) • '
                                '${formatPrice(event.price)}',
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  TextButton.icon(
                                    onPressed: busy
                                        ? null
                                        : () => _announce(event),
                                    style: TextButton.styleFrom(
                                      foregroundColor: color,
                                    ),
                                    icon: const Icon(Icons.campaign_outlined),
                                    label: Text(
                                      busy ? 'Patientez...' : 'Annonce',
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    tooltip: 'Modifier',
                                    color: AppTheme.primary,
                                    onPressed: busy ? null : () => _edit(event),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                  IconButton(
                                    tooltip: 'Supprimer',
                                    onPressed: busy
                                        ? null
                                        : () => _delete(event),
                                    color: AppTheme.error,
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        backgroundColor: AppTheme.accent,
        foregroundColor: AppTheme.primary,
        icon: const Icon(Icons.add),
        label: const Text('Créer un événement'),
      ),
      bottomNavigationBar: const AppBottomNav(selectedIndex: 1),
    );
  }
}
