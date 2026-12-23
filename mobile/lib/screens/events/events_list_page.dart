// Liste des événements : charge les données du ApiService en mock.
import 'package:evenement_app/models/event.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/widgets/app_bottom_nav.dart';
import 'package:evenement_app/widgets/event_card.dart';
import 'package:flutter/material.dart';

class EventsListPage extends StatefulWidget {
  const EventsListPage({super.key});

  @override
  State<EventsListPage> createState() => _EventsListPageState();
}

class _EventsListPageState extends State<EventsListPage> {
  final _api = ApiService();
  List<Event> _events = [];
  bool _loading = true;
  String? _error;
  final _search = TextEditingController();
  String _category = 'Tous';

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // silent = true : tirer pour rafraîchir sans remplacer la liste par un spinner.
  Future<void> _loadEvents({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      // Toutes les pages : l'API ne renvoie que 10 événements à la fois.
      final items = await _api.getAllEvents();
      final events = items
          .map((item) => Event.fromJson(item as Map<String, dynamic>))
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
        _error = 'Chargement impossible.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = <String>{
      'Tous',
      ..._events.map((event) => event.category),
    }.toList();
    final query = _search.text.trim().toLowerCase();
    final filtered =
        _events.where((event) {
          final matchesCity =
              query.isEmpty || event.city.toLowerCase().contains(query);
          final matchesCategory =
              _category == 'Tous' || event.category == _category;
          return matchesCity && matchesCategory;
        }).toList()..sort((a, b) {
          if (a.isPast == b.isPast) return 0;
          return a.isPast ? 1 : -1;
        });

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 96,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'ChillZie',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Sors. Vibre. Chill.',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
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
                      onPressed: _loadEvents,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Rechercher par ville',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final selected = category == _category;
                      return ChoiceChip(
                        label: Text(category),
                        selected: selected,
                        onSelected: (_) => setState(() => _category = category),
                        selectedColor: Theme.of(context).colorScheme.primary,
                        labelStyle: TextStyle(
                          color: selected
                              ? AppTheme.onPrimary
                              : Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(child: Text('Aucun événement trouvé.'))
                      : RefreshIndicator(
                          onRefresh: () => _loadEvents(silent: true),
                          child: GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 240,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 0.62,
                                ),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final event = filtered[index];
                              return EventCard(
                                event: event,
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  '/event-detail',
                                  arguments: event.id,
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
      bottomNavigationBar: const AppBottomNav(selectedIndex: 0),
    );
  }
}
