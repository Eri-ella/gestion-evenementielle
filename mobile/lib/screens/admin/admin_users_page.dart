// Administration : valider ou retirer la validation des organisateurs.
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/widgets/app_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:evenement_app/widgets/ticket_widgets.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  final _api = ApiService();
  List<Map<String, dynamic>> _users = [];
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
      final items = await _api.getAdminUsers(role: 'organizer');
      final users = items.map((item) => item as Map<String, dynamic>).toList();
      if (!mounted) return;
      setState(() {
        _users = users;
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

  Future<void> _toggle(Map<String, dynamic> user, bool verified) async {
    final id = user['id'] as int;
    setState(() => _busyId = id);
    try {
      await _api.setOrganizerVerified(id, verified);
      await _load(silent: true);
      if (!mounted) return;
      _showMessage(verified ? 'Organisateur validé.' : 'Validation retirée.');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(
        e.errors.values.isNotEmpty ? e.errors.values.first : e.message,
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Action impossible pour le moment.');
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: colorAppBar('Organisateurs'),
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
          : _users.isEmpty
          ? const Center(child: Text('Aucun organisateur inscrit.'))
          : RefreshIndicator(
              onRefresh: () => _load(silent: true),
              child: ListView.separated(
                padding: const EdgeInsets.all(8),
                itemCount: _users.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final user = _users[index];
                  final verified = user['is_verified'] == true;
                  final busy = _busyId == user['id'];
                  // Vert si validé, orange si en attente.
                  final color = verified
                      ? AppTheme.success
                      : const Color(0xFFB54708);
                  return Card(
                    color: verified ? null : const Color(0xFFFFF4E5),
                    child: SwitchListTile(
                      secondary: CircleAvatar(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        child: Icon(
                          verified ? Icons.verified : Icons.hourglass_top,
                        ),
                      ),
                      value: verified,
                      activeThumbColor: AppTheme.adminColor,
                      onChanged: busy ? null : (value) => _toggle(user, value),
                      title: Text(
                        '${user['name']}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text.rich(
                        TextSpan(
                          text: '${user['email']}\n',
                          children: [
                            TextSpan(
                              text: verified
                                  ? 'Validé'
                                  : 'En attente de validation',
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
            ),
      bottomNavigationBar: const AppBottomNav(selectedIndex: 1),
    );
  }
}
