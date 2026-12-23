// Fil d'annonces : les annonces de tous les événements, les plus récentes d'abord.
import 'package:evenement_app/models/announcement.dart';
import 'package:evenement_app/models/event.dart';
import 'package:evenement_app/models/user.dart';
import 'package:evenement_app/config.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/utils/format.dart';
import 'package:evenement_app/widgets/announcement_dialog.dart';
import 'package:evenement_app/widgets/app_bottom_nav.dart';
import 'package:flutter/foundation.dart';
import 'package:evenement_app/widgets/ticket_widgets.dart';
import 'package:flutter/material.dart';

class AnnouncementsFeedPage extends StatefulWidget {
  const AnnouncementsFeedPage({super.key});

  @override
  State<AnnouncementsFeedPage> createState() => _AnnouncementsFeedPageState();
}

class _AnnouncementsFeedPageState extends State<AnnouncementsFeedPage> {
  final _api = ApiService();
  List<(Event, Announcement)> _items = [];
  bool _loading = true;
  String? _error;
  int? _userId;
  List<Event> _myEvents = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<List<(Event, Announcement)>> _announcementsOf(Event event) async {
    final raw = await _api.getAnnouncements(event.id);
    return [
      for (final item in raw)
        (event, Announcement.fromJson(item as Map<String, dynamic>)),
    ];
  }

  // silent = true : tirer pour rafraîchir sans remplacer la liste par un spinner.
  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final me = await _api.me();
      final user = User.fromJson(me['data'] as Map<String, dynamic>);
      final events = (await _api.getAllEvents())
          .map((item) => Event.fromJson(item as Map<String, dynamic>))
          .toList();
      final items = <(Event, Announcement)>[];
      // L'API donne les annonces par événement : on les demande 5 par 5.
      for (var i = 0; i < events.length; i += 5) {
        final groups = await Future.wait(
          events.skip(i).take(5).map(_announcementsOf),
        );
        items.addAll(groups.expand((group) => group));
      }
      // Les dates sont au format ISO : l'ordre du texte est l'ordre du temps.
      items.sort(
        (a, b) => (b.$2.createdAt ?? '').compareTo(a.$2.createdAt ?? ''),
      );
      if (!mounted) return;
      setState(() {
        _items = items;
        _userId = user.id;
        _myEvents = events
            .where((event) => useMock || event.organizerId == user.id)
            .toList();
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
        _error = 'Annonces indisponibles.';
        _loading = false;
      });
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Exécute une action sur une annonce puis recharge la liste.
  Future<void> _run(Future<void> Function() action, String success) async {
    try {
      await action();
      if (!mounted) return;
      _showMessage(success);
      await _load(silent: true);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(
        e.errors.values.isNotEmpty ? e.errors.values.first : e.message,
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Action impossible pour le moment.');
    }
  }

  // Nouvelle annonce : on choisit l'événement, puis on remplit le formulaire.
  Future<void> _create() async {
    if (_myEvents.isEmpty) {
      _showMessage("Créez d'abord un événement.");
      return;
    }
    final event = await showDialog<Event>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Pour quel événement ?'),
        children: [
          for (final event in _myEvents)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, event),
              child: Text(event.title),
            ),
        ],
      ),
    );
    if (event == null || !mounted) return;
    final result = await showDialog<(String, String, Uint8List?, String)>(
      context: context,
      builder: (_) => AnnouncementDialog(eventTitle: event.title),
    );
    if (result == null || !mounted) return;
    await _run(
      () => _api.createAnnouncement(
        event.id,
        result.$1,
        result.$2,
        result.$3,
        result.$4,
      ),
      'Annonce publiée. Les abonnés sont notifiés.',
    );
  }

  Future<void> _edit(Event event, Announcement announcement) async {
    final result = await showDialog<(String, String, Uint8List?, String)>(
      context: context,
      builder: (_) => AnnouncementDialog(
        eventTitle: event.title,
        announcement: announcement,
      ),
    );
    if (result == null || !mounted) return;
    await _run(
      () => _api.updateAnnouncement(
        announcement.id,
        result.$1,
        result.$2,
        result.$3,
        result.$4,
      ),
      'Annonce modifiée.',
    );
  }

  Future<void> _delete(Announcement announcement) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cette annonce ?'),
        content: Text(
          '« ${announcement.title} » sera supprimée définitivement.',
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
    await _run(
      () => _api.deleteAnnouncement(announcement.id),
      'Annonce supprimée.',
    );
  }

  Widget _card(Event event, Announcement announcement) {
    // Seul le propriétaire de l'événement peut modifier ou supprimer.
    final mine = useMock || event.organizerId == _userId;
    final date = announcement.createdAt;
    // Une couleur par événement.
    final color = ticketColor(event.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, '/event-detail', arguments: event.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: color,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.campaign, color: AppTheme.onPrimary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        event.title,
                        style: const TextStyle(
                          color: AppTheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (announcement.imageUrl != null)
              Image.network(
                announcement.imageUrl!,
                height: 220,
                fit: BoxFit.contain,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, _, _) => const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Affiche indisponible.'),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    announcement.title,
                    style: TextStyle(
                      color: color,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(announcement.message),
                  if (date != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      formatDateTime(date),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  if (mine)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          tooltip: 'Modifier',
                          onPressed: () => _edit(event, announcement),
                          color: AppTheme.primary,
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          tooltip: 'Supprimer',
                          onPressed: () => _delete(announcement),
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: colorAppBar('Annonces'),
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
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: RefreshIndicator(
                  onRefresh: () => _load(silent: true),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    // Marge basse pour que le bouton ne cache pas la dernière annonce.
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                    children: [
                      if (_items.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 48),
                          child: Center(
                            child: Text('Aucune annonce pour le moment.'),
                          ),
                        ),
                      for (final (event, announcement) in _items)
                        _card(event, announcement),
                    ],
                  ),
                ),
              ),
            ),
      floatingActionButton: _loading || _error != null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: AppTheme.accent,
              foregroundColor: AppTheme.primary,
              onPressed: _create,
              icon: const Icon(Icons.add),
              label: const Text('Nouvelle annonce'),
            ),
      bottomNavigationBar: const AppBottomNav(selectedIndex: 2),
    );
  }
}
