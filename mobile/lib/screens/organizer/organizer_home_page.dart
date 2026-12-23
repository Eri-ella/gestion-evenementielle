// Tableau de bord organisateur : chiffres clés et avancement des ventes par événement.
import 'package:evenement_app/models/parse.dart';
import 'package:evenement_app/models/user.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/utils/format.dart';
import 'package:evenement_app/widgets/app_bottom_nav.dart';
import 'package:evenement_app/widgets/role_badge.dart';
import 'package:evenement_app/widgets/stat_card.dart';
import 'package:evenement_app/widgets/ticket_widgets.dart';
import 'package:flutter/material.dart';

class OrganizerHomePage extends StatefulWidget {
  const OrganizerHomePage({super.key});

  @override
  State<OrganizerHomePage> createState() => _OrganizerHomePageState();
}

class _OrganizerHomePageState extends State<OrganizerHomePage> {
  final _api = ApiService();
  User? _user;
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // silent = true : tirer pour rafraîchir sans remplacer la page par un spinner.
  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final userResponse = await _api.me();
      final dashboard = await _api.getOrganizerDashboard();
      final user = User.fromJson(userResponse['data'] as Map<String, dynamic>);
      if (!mounted) return;
      setState(() {
        _user = user;
        _data = dashboard['data'] as Map<String, dynamic>;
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
        _error = 'Tableau de bord indisponible.';
        _loading = false;
      });
    }
  }

  Future<void> _create() async {
    final saved = await Navigator.pushNamed(context, '/create-event');
    if (saved == true && mounted) _load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: colorAppBar('Tableau de bord'),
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
          : _buildContent(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        backgroundColor: AppTheme.organizerColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Créer un événement'),
      ),
      bottomNavigationBar: const AppBottomNav(selectedIndex: 0),
    );
  }

  Widget _buildContent() {
    final user = _user!;
    final data = _data!;
    final events = (data['events'] as List<dynamic>)
        .map((item) => item as Map<String, dynamic>)
        .toList();
    const color = AppTheme.organizerColor;

    return RefreshIndicator(
      onRefresh: () => _load(silent: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: [color, Color.lerp(color, Colors.black, 0.35)!],
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white,
                  foregroundColor: color,
                  child: Text(
                    user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bonjour, ${user.name}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Fond blanc pour que le badge reste lisible.
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: RoleBadge(role: user.role),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!user.isVerified) ...[
            const SizedBox(height: 16),
            const Card(
              color: Color(0xFFFFF4E5),
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.hourglass_top, color: Color(0xFFB54708)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Compte en attente de validation par un administrateur : vous ne pouvez pas encore créer d'événement.",
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          StatGrid(
            children: [
              StatCard(
                icon: Icons.event_note_outlined,
                value: formatCount(parseInt(data['events_count'])),
                label: 'Événements',
                color: color,
              ),
              StatCard(
                icon: Icons.confirmation_number_outlined,
                value: formatCount(parseInt(data['tickets_sold'])),
                label: 'Billets vendus',
                color: AppTheme.accent,
              ),
              StatCard(
                icon: Icons.payments_outlined,
                value: formatPrice(parseDouble(data['revenue'])),
                label: 'Revenus',
                color: AppTheme.success,
              ),
              StatCard(
                icon: Icons.notifications_active_outlined,
                value: formatCount(parseInt(data['subscribers_count'])),
                label: 'Abonnés',
                color: AppTheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Mes événements',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (events.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Aucun événement pour le moment. Créez le premier !',
                ),
              ),
            )
          else
            for (final event in events)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _eventTile(event),
              ),
        ],
      ),
    );
  }

  Widget _eventTile(Map<String, dynamic> event) {
    final sold = parseInt(event['tickets_sold']);
    final available = parseInt(event['tickets_available']);
    final total = sold + available;
    final progress = total == 0 ? 0.0 : sold / total;

    final color = ticketColor(parseInt(event['id']));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: color, width: 6)),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${event['title']}',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${formatDateTime(event['start_date']?.toString())} • ${event['city']}',
              style: const TextStyle(color: Color(0xFF667085)),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('$sold / $total billets'),
                Text(
                  formatPrice(parseDouble(event['revenue'])),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              '${parseInt(event['subscribers_count'])} abonné(s)',
              style: const TextStyle(color: Color(0xFF667085), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
