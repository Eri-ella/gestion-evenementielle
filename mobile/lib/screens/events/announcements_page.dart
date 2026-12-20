// Annonces d'un événement : liste renvoyée par ApiService.
import 'package:evenement_app/models/announcement.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:flutter/material.dart';

class AnnouncementsPage extends StatefulWidget {
  final int eventId;

  const AnnouncementsPage({super.key, required this.eventId});

  @override
  State<AnnouncementsPage> createState() => _AnnouncementsPageState();
}

class _AnnouncementsPageState extends State<AnnouncementsPage> {
  final _api = ApiService();
  List<Announcement> _announcements = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  Future<void> _loadAnnouncements() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final items = await _api.getAnnouncements(widget.eventId);
      final announcements = items
          .map((item) => Announcement.fromJson(item as Map<String, dynamic>))
          .toList();
      if (!mounted) return;
      setState(() {
        _announcements = announcements;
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
        _error = 'Annonces indisponibles.';
        _loading = false;
      });
    }
  }

  String _formatDate(String? value) {
    if (value == null) return '';
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Annonces')),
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
                      onPressed: _loadAnnouncements,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            )
          : _announcements.isEmpty
          ? const Center(child: Text('Aucune annonce pour cet événement.'))
          : RefreshIndicator(
              onRefresh: _loadAnnouncements,
              child: ListView.separated(
                padding: const EdgeInsets.all(8),
                itemCount: _announcements.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final announcement = _announcements[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.campaign),
                      title: Text(announcement.title),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(announcement.message),
                          const SizedBox(height: 4),
                          Text(_formatDate(announcement.createdAt)),
                        ],
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
            ),
    );
  }
}
