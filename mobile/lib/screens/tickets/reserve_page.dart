// Réservation d'un billet : choix de la quantité, total, puis POST /events/{id}/reserve.
// L'id de l'événement arrive en argument de la route : Navigator.pushNamed(context, '/reserve', arguments: id).
import 'package:evenement_app/models/event.dart';
import 'package:evenement_app/models/user.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/utils/format.dart';
import 'package:flutter/material.dart';

class ReservePage extends StatefulWidget {
  const ReservePage({super.key});

  @override
  State<ReservePage> createState() => _ReservePageState();
}

class _ReservePageState extends State<ReservePage> {
  static const int _maxPerOrder = 10;

  final _api = ApiService();
  int _id = 0;
  bool _started = false;
  Event? _event;
  User? _user;
  int _quantity = 1;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is int) _id = args;
    if (args is String) _id = int.tryParse(args) ?? 0;

    if (_id == 0) {
      _error = 'Événement introuvable.';
      _loading = false;
      return;
    }
    _load();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _retry() {
    setState(() {
      _loading = true;
      _error = null;
    });
    _load();
  }

  Future<void> _load() async {
    try {
      final eventResponse = await _api.getEvent(_id);
      final userResponse = await _api.me();
      final event = Event.fromJson(
        eventResponse['data'] as Map<String, dynamic>,
      );
      final user = User.fromJson(userResponse['data'] as Map<String, dynamic>);
      if (!mounted) return;
      setState(() {
        _event = event;
        _user = user;
        _quantity = 1;
        _loading = false;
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
        _error = 'Réservation indisponible.';
        _loading = false;
      });
    }
  }

  // Après un refus (stock insuffisant...), on remet le stock à jour.
  Future<void> _refreshEvent() async {
    try {
      final response = await _api.getEvent(_id);
      final event = Event.fromJson(response['data'] as Map<String, dynamic>);
      if (!mounted) return;
      setState(() {
        _event = event;
        if (_quantity > event.ticketsAvailable) {
          _quantity = event.ticketsAvailable < 1 ? 1 : event.ticketsAvailable;
        }
      });
    } catch (_) {}
  }

  Future<void> _reserve() async {
    final event = _event;
    if (event == null) return;

    setState(() => _busy = true);
    try {
      await _api.reserve(event.id, _quantity);
      if (!mounted) return;
      _showMessage('Réservation confirmée.');
      Navigator.pushReplacementNamed(context, '/my-tickets');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.errors['quantity'] ?? e.message);
      await _refreshEvent();
    } catch (_) {
      if (!mounted) return;
      _showMessage('Réservation impossible pour le moment.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Réserver un billet')),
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
                      onPressed: _retry,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            )
          : _buildForm(context),
    );
  }

  Widget _buildForm(BuildContext context) {
    final event = _event!;
    final isParticipant = _user!.role == 'participant';
    final soldOut = event.ticketsAvailable <= 0;
    final maxQuantity = event.ticketsAvailable < _maxPerOrder
        ? event.ticketsAvailable
        : _maxPerOrder;
    final total = event.price * _quantity;
    final canReserve = isParticipant && !soldOut && !_busy;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text('${formatDateTime(event.startDate)} • ${event.city}'),
                  const SizedBox(height: 4),
                  Text('Prix unitaire : ${formatPrice(event.price)}'),
                  const SizedBox(height: 4),
                  Text('${event.ticketsAvailable} place(s) disponible(s)'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (!isParticipant)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Seuls les participants peuvent réserver des billets.',
                ),
              ),
            )
          else if (soldOut)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Cet événement est complet.'),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Nombre de billets',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: _quantity > 1 && !_busy
                              ? () => setState(() => _quantity--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '$_quantity',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        IconButton(
                          onPressed: _quantity < maxQuantity && !_busy
                              ? () => setState(() => _quantity++)
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total'),
                        Text(
                          formatPrice(total),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: canReserve ? _reserve : null,
            child: _busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Confirmer la réservation'),
          ),
        ],
      ),
    );
  }
}
