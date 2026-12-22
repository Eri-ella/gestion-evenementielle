// Mes billets : réservations de l'utilisateur connecté (GET /my-reservations).
import 'package:evenement_app/models/reservation.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/utils/format.dart';
import 'package:evenement_app/widgets/app_bottom_nav.dart';
import 'package:flutter/material.dart';

class MyTicketsPage extends StatefulWidget {
  const MyTicketsPage({super.key});

  @override
  State<MyTicketsPage> createState() => _MyTicketsPageState();
}

class _MyTicketsPageState extends State<MyTicketsPage> {
  final _api = ApiService();
  List<Reservation> _reservations = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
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
      final items = await _api.getMyReservations();
      final reservations = items
          .map((item) => Reservation.fromJson(item as Map<String, dynamic>))
          .toList();
      if (!mounted) return;
      setState(() {
        _reservations = reservations;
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
        _error = 'Billets indisponibles.';
        _loading = false;
      });
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'confirmed':
        return 'Confirmée';
      case 'cancelled':
        return 'Annulée';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes billets')),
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
          : _reservations.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Aucun billet réservé pour le moment.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => Navigator.pushNamed(context, '/tickets'),
                      child: const Text('Réserver un billet'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: () => _load(silent: true),
              child: ListView.separated(
                padding: const EdgeInsets.all(8),
                itemCount: _reservations.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final reservation = _reservations[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.confirmation_number_outlined,
                        color: AppTheme.primary,
                      ),
                      title: Text(
                        reservation.eventTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${reservation.quantity} billet(s) • '
                        '${formatPrice(reservation.totalPrice)}\n'
                        'Réservé le ${formatDateTime(reservation.createdAt)}',
                      ),
                      isThreeLine: true,
                      trailing: Text(
                        _statusLabel(reservation.status),
                        style: const TextStyle(
                          color: AppTheme.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/tickets'),
        icon: const Icon(Icons.add),
        label: const Text('Réserver'),
      ),
      bottomNavigationBar: const AppBottomNav(selectedIndex: 1),
    );
  }
}
