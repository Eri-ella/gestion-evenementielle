// Tableau de bord administrateur : chiffres globaux et organisateurs à valider.
import 'package:evenement_app/models/parse.dart';
import 'package:evenement_app/models/user.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/utils/format.dart';
import 'package:evenement_app/widgets/app_bottom_nav.dart';
import 'package:evenement_app/widgets/role_badge.dart';
import 'package:evenement_app/widgets/stat_card.dart';
import 'package:flutter/material.dart';
import 'package:evenement_app/widgets/ticket_widgets.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  final _api = ApiService();
  User? _user;
  Map<String, dynamic>? _stats;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final userResponse = await _api.me();
      final statsResponse = await _api.getAdminStats();
      final user = User.fromJson(userResponse['data'] as Map<String, dynamic>);
      if (!mounted) return;
      setState(() {
        _user = user;
        _stats = statsResponse['data'] as Map<String, dynamic>;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: colorAppBar('Administration'),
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
      bottomNavigationBar: const AppBottomNav(selectedIndex: 0),
    );
  }

  Widget _buildContent() {
    final user = _user!;
    final stats = _stats!;
    final pending = parseInt(stats['pending_organizers_count']);
    const color = AppTheme.adminColor;

    return RefreshIndicator(
      onRefresh: () => _load(silent: true),
      child: ListView(
        padding: const EdgeInsets.all(16),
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
                  child: const Icon(Icons.admin_panel_settings_outlined),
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
          if (pending > 0) ...[
            const SizedBox(height: 16),
            Card(
              color: const Color(0xFFFFF4E5),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                child: Row(
                  children: [
                    const Icon(Icons.hourglass_top, color: Color(0xFFB54708)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '$pending organisateur(s) en attente de validation',
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushReplacementNamed(
                        context,
                        '/admin-users',
                      ),
                      child: const Text('Voir'),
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
                icon: Icons.people_outline,
                value: formatCount(parseInt(stats['users_count'])),
                label: 'Utilisateurs',
                color: AppTheme.primary,
              ),
              StatCard(
                icon: Icons.badge_outlined,
                value: formatCount(parseInt(stats['organizers_count'])),
                label: 'Organisateurs',
                color: AppTheme.organizerColor,
              ),
              StatCard(
                icon: Icons.person_outline,
                value: formatCount(parseInt(stats['participants_count'])),
                label: 'Participants',
                color: AppTheme.accent,
              ),
              StatCard(
                icon: Icons.event_outlined,
                value: formatCount(parseInt(stats['events_count'])),
                label: 'Événements',
                color: color,
              ),
              StatCard(
                icon: Icons.confirmation_number_outlined,
                value: formatCount(parseInt(stats['tickets_sold'])),
                label: 'Billets vendus',
                color: AppTheme.primary,
              ),
              StatCard(
                icon: Icons.payments_outlined,
                value: formatPrice(parseDouble(stats['revenue'])),
                label: 'Revenus',
                color: AppTheme.success,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
