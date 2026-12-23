// Réservation d'un billet : choix de la quantité, total, puis POST /events/{id}/reserve.
// L'id de l'événement arrive en argument de la route : Navigator.pushNamed(context, '/reserve', arguments: id).
import 'package:evenement_app/models/event.dart';
import 'package:evenement_app/models/user.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/utils/format.dart';
import 'package:evenement_app/widgets/ticket_widgets.dart';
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
  int _typeIndex = 0;
  String _payment = 'momo';
  String _delivery = 'email';
  int? _agencyId;
  List<dynamic> _agencies = [];
  final _phone = TextEditingController();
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

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  // Sans types renvoyés (mode simulation), l'événement sert de billet standard.
  List<TicketType> get _types => _event!.ticketTypes.isNotEmpty
      ? _event!.ticketTypes
      : [
          TicketType(
            name: 'Standard',
            price: _event!.price,
            ticketsAvailable: _event!.ticketsAvailable,
          ),
        ];

  TicketType get _type => _types[_typeIndex < _types.length ? _typeIndex : 0];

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
      // Si les agences ne chargent pas, l'envoi par email reste possible.
      var agencies = <dynamic>[];
      try {
        agencies = await _api.getAgencies();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _agencies = agencies;
        final first = event.ticketTypes.indexWhere(
          (t) => t.ticketsAvailable > 0,
        );
        _typeIndex = first < 0 ? 0 : first;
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
        final left = _type.ticketsAvailable;
        if (_quantity > left) _quantity = left < 1 ? 1 : left;
      });
    } catch (_) {}
  }

  Future<void> _reserve() async {
    final event = _event;
    if (event == null) return;

    final paid = _type.price > 0;
    if (paid && _payment == 'momo' && _phone.text.trim().isEmpty) {
      _showMessage('Entrez votre numéro mobile money.');
      return;
    }
    if (_delivery == 'agency' && _agencyId == null) {
      _showMessage('Choisissez une agence de retrait.');
      return;
    }

    setState(() => _busy = true);
    try {
      await _api.reserve(event.id, _quantity, {
        if (_type.id != null) 'ticket_type_id': _type.id,
        if (paid) 'payment_method': _payment,
        if (paid && _payment == 'momo') 'phone': _phone.text.trim(),
        'delivery_method': _delivery,
        if (_delivery == 'agency') 'agency_id': _agencyId,
      });
      if (!mounted) return;
      _showMessage('Réservation confirmée.');
      Navigator.pushReplacementNamed(context, '/my-tickets');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.errors.values.isEmpty ? e.message : e.errors.values.first);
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
      appBar: colorAppBar('Réserver un billet'),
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

  Widget _section(
    String title,
    IconData icon,
    Color color,
    List<Widget> children,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: color.withValues(alpha: 0.12),
                  child: Icon(icon, size: 20, color: color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(color: color, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            if (children.isNotEmpty) const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    ),
  );

  Widget _choice(String label, bool selected, VoidCallback? onTap) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      enabled: onTap != null,
      onTap: onTap,
      selected: selected,
      selectedColor: AppTheme.primary,
      selectedTileColor: AppTheme.primary.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? AppTheme.primary : AppTheme.border),
      ),
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_off,
      ),
      title: Text(label),
    ),
  );

  // Bandeau coloré avec l'événement choisi.
  Widget _banner(Event event) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppTheme.primary,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          event.title,
          style: const TextStyle(
            color: AppTheme.onPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${formatDateTime(event.startDate)}, ${event.city}',
          style: const TextStyle(color: AppTheme.onPrimary),
        ),
      ],
    ),
  );

  Widget _buildForm(BuildContext context) {
    final event = _event!;
    final type = _type;
    final left = type.ticketsAvailable;
    final max = left < _maxPerOrder ? left : _maxPerOrder;
    final total = type.price * _quantity;
    final blocked = _user!.role != 'participant'
        ? 'Seuls les participants peuvent réserver des billets.'
        : event.isPast
        ? 'Cet événement est terminé.'
        : event.ticketsAvailable <= 0
        ? 'Cet événement est complet.'
        : null;

    final list = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _banner(event),
        if (blocked != null)
          _section(blocked, Icons.info_outline, AppTheme.accent, const [])
        else ...[
          _section(
            'Type de billet',
            Icons.local_activity_outlined,
            AppTheme.adminColor,
            [
              for (var i = 0; i < _types.length; i++)
                _choice(
                  _types[i].ticketsAvailable > 0
                      ? '${_types[i].name} : ${formatPrice(_types[i].price)}'
                      : '${_types[i].name} : complet',
                  i == _typeIndex,
                  _types[i].ticketsAvailable > 0 && !_busy
                      ? () => setState(() {
                          _typeIndex = i;
                          _quantity = 1;
                        })
                      : null,
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Retirer un billet',
                    onPressed: _quantity > 1 && !_busy
                        ? () => setState(() => _quantity--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      '$_quantity',
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Ajouter un billet',
                    onPressed: _quantity < max && !_busy
                        ? () => setState(() => _quantity++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Total : ${formatPrice(total)}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy || max < 1 ? null : _reserve,
                child: _busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(total > 0 ? 'Confirmer la réservation' : 'Réserver'),
              ),
            ],
          ),
          if (total > 0)
            _section(
              'Paiement (simulé)',
              Icons.payments_outlined,
              AppTheme.organizerColor,
              [
                _choice(
                  'Mobile money',
                  _payment == 'momo',
                  () => setState(() => _payment = 'momo'),
                ),
                _choice(
                  'Carte bancaire',
                  _payment == 'card',
                  () => setState(() => _payment = 'card'),
                ),
                if (_payment == 'momo')
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Numéro mobile money',
                      border: OutlineInputBorder(),
                      enabledBorder: OutlineInputBorder(),
                    ),
                  ),
              ],
            ),
          _section(
            'Recevoir vos billets',
            Icons.local_shipping_outlined,
            AppTheme.accent,
            [
              _choice(
                'Par email',
                _delivery == 'email',
                () => setState(() => _delivery = 'email'),
              ),
              if (_agencies.isNotEmpty)
                _choice(
                  'Retrait en agence',
                  _delivery == 'agency',
                  () => setState(() => _delivery = 'agency'),
                ),
              if (_delivery == 'agency')
                for (final agency in _agencies)
                  Padding(
                    padding: const EdgeInsets.only(left: 24),
                    child: _choice(
                      '${agency['name']}, ${agency['city']}',
                      _agencyId == agency['id'],
                      () => setState(() => _agencyId = agency['id'] as int),
                    ),
                  ),
            ],
          ),
        ],
      ],
    );

    // Sur Chrome, le formulaire reste étroit et centré.
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: list,
      ),
    );
  }
}
