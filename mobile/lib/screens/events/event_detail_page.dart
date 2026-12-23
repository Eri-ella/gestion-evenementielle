import 'package:evenement_app/models/announcement.dart';
import 'package:evenement_app/models/event.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/widgets/leaf_pattern.dart';
import 'package:flutter/material.dart';

class EventDetailPage extends StatefulWidget {
  final int eventId;

  const EventDetailPage({super.key, required this.eventId});

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  final _api = ApiService();
  Event? _event;
  List<Announcement> _announcements = [];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadEvent();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // silent = true : on rafraîchit sans remplacer la page par un spinner.
  Future<void> _loadEvent({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final response = await _api.getEvent(widget.eventId);
      final event = Event.fromJson(response['data'] as Map<String, dynamic>);

      // Les annonces sont secondaires : si elles échouent, le détail reste affiché.
      var announcements = _announcements;
      try {
        final rawAnnouncements = await _api.getAnnouncements(widget.eventId);
        announcements = rawAnnouncements
            .map((item) => Announcement.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (_) {}

      if (!mounted) return;
      setState(() {
        _event = event;
        _announcements = announcements;
        _loading = false;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (silent) {
        _showMessage(e.message);
        return;
      }
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      if (silent) {
        _showMessage('Détail indisponible.');
        return;
      }
      setState(() {
        _error = 'Détail indisponible.';
        _loading = false;
      });
    }
  }

  Future<void> _toggleSubscription() async {
    final event = _event;
    if (event == null) return;

    setState(() => _busy = true);
    final wasSubscribed = event.isSubscribed;

    try {
      if (wasSubscribed) {
        await _api.unsubscribe(event.id);
      } else {
        await _api.subscribe(event.id);
      }
      await _loadEvent(silent: true);
      if (!mounted) return;
      _showMessage(
        wasSubscribed ? 'Abonnement annulé.' : 'Abonnement confirmé.',
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Action impossible pour le moment.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = _event;

    return Scaffold(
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
                      onPressed: _loadEvent,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                _EventHeader(
                  event: event!,
                  busy: _busy,
                  onBack: () => Navigator.pop(context),
                  onToggleSubscription: _toggleSubscription,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        'À propos',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        event.description,
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(height: 1.5, color: AppTheme.muted),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Icon(Icons.event_seat_outlined),
                          const SizedBox(width: 8),
                          Text(
                            '${event.ticketsAvailable} places disponibles',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'Annonces',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 10),
                      if (_announcements.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('Aucune annonce pour cet événement.'),
                          ),
                        )
                      else
                        ..._announcements.map(
                          (announcement) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (announcement.imageUrl != null)
                                    Image.network(
                                      announcement.imageUrl!,
                                      height: 220,
                                      fit: BoxFit.contain,
                                      webHtmlElementStrategy:
                                          WebHtmlElementStrategy.fallback,
                                      errorBuilder: (_, _, _) => const Padding(
                                        padding: EdgeInsets.all(16),
                                        child: Text('Affiche indisponible.'),
                                      ),
                                    ),
                                  ListTile(
                                    leading: const CircleAvatar(
                                      backgroundColor: AppTheme.softSuccess,
                                      foregroundColor: AppTheme.success,
                                      child: Icon(Icons.campaign_outlined),
                                    ),
                                    title: Text(
                                      announcement.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    subtitle: Text(announcement.message),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Container(
                    color: AppTheme.surface,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: FilledButton(
                      onPressed: () => Navigator.pushNamed(
                        context,
                        '/reserve',
                        arguments: event.id,
                      ),
                      child: const Text('Réserver un billet'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _EventHeader extends StatelessWidget {
  final Event event;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback onToggleSubscription;

  const _EventHeader({
    required this.event,
    required this.busy,
    required this.onBack,
    required this.onToggleSubscription,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 190,
          child: Stack(
            fit: StackFit.expand,
            children: [
              LeafPattern(eventId: event.id),
              if (event.imageUrl != null)
                Image.network(
                  event.imageUrl!,
                  fit: BoxFit.cover,
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  errorBuilder: (_, _, _) => LeafPattern(eventId: event.id),
                ),
              SafeArea(
                bottom: false,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    onPressed: onBack,
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AppTheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        ColoredBox(
          color: AppTheme.surface,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  event.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _HeaderChip(
                      icon: Icons.calendar_today_outlined,
                      label: _formatDate(event.startDate),
                    ),
                    _HeaderChip(
                      icon: Icons.location_on_outlined,
                      label: event.city,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: AppTheme.onPrimary,
                      child: Icon(Icons.person_outline),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        event.organizerId == null
                            ? 'Organisateur'
                            : 'Organisateur ${event.organizerId}',
                        style: const TextStyle(
                          color: AppTheme.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    event.isSubscribed
                        ? OutlinedButton(
                            onPressed: busy ? null : onToggleSubscription,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.primary,
                              side: const BorderSide(color: AppTheme.primary),
                              minimumSize: const Size(120, 44),
                            ),
                            child: Text(
                              busy ? 'Patientez...' : 'Se désabonner',
                            ),
                          )
                        : FilledButton(
                            onPressed: busy ? null : onToggleSubscription,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.accent,
                              foregroundColor: AppTheme.onPrimary,
                              minimumSize: const Size(120, 44),
                            ),
                            child: Text(busy ? 'Patientez...' : "S'abonner"),
                          ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }
}

class _HeaderChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeaderChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.softPrimary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.primary),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(color: AppTheme.text)),
        ],
      ),
    );
  }
}
