// Espace organisateur : mes événements, publier une annonce, modifier, supprimer.
import 'package:evenement_app/config.dart';
import 'package:evenement_app/models/event.dart';
import 'package:evenement_app/models/user.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/utils/format.dart';
import 'package:evenement_app/widgets/app_bottom_nav.dart';
import 'package:flutter/material.dart';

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
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (_) => _AnnouncementDialog(eventTitle: event.title),
    );
    if (result == null || !mounted) return;

    setState(() => _busyId = event.id);
    try {
      await _api.createAnnouncement(event.id, result.$1, result.$2);
      if (!mounted) return;
      _showMessage('Annonce publiée. Les abonnés sont notifiés.');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.errors.values.isNotEmpty ? e.errors.values.first : e.message);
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
      appBar: AppBar(title: const Text('Mes événements')),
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
          ? const Center(child: Text("Vous n'avez pas encore créé d'événement."))
          : RefreshIndicator(
              onRefresh: () => _load(silent: true),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
                itemCount: _events.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final event = _events[index];
                  final busy = _busyId == event.id;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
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
                                onPressed: busy ? null : () => _announce(event),
                                icon: const Icon(Icons.campaign_outlined),
                                label: Text(busy ? 'Patientez...' : 'Annonce'),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Modifier',
                                onPressed: busy ? null : () => _edit(event),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'Supprimer',
                                onPressed: busy ? null : () => _delete(event),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: AppTheme.accent,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: const Text('Créer un événement'),
      ),
      bottomNavigationBar: const AppBottomNav(selectedIndex: 1),
    );
  }
}

// Boîte de dialogue de publication d'une annonce (titre + message).
class _AnnouncementDialog extends StatefulWidget {
  final String eventTitle;

  const _AnnouncementDialog({required this.eventTitle});

  @override
  State<_AnnouncementDialog> createState() => _AnnouncementDialogState();
}

class _AnnouncementDialogState extends State<_AnnouncementDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _message = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _message.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, (_title.text.trim(), _message.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Annonce : ${widget.eventTitle}'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Titre'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Titre requis.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _message,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Message'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Message requis.'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        TextButton(onPressed: _submit, child: const Text('Publier')),
      ],
    );
  }
}
