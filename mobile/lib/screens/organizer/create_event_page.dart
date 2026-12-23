// Formulaire événement : création (POST /events) ou modification (PUT /events/{id}).
// Pour modifier : Navigator.pushNamed(context, '/create-event', arguments: event).
// Renvoie true à l'écran précédent quand l'enregistrement a réussi.
import 'package:evenement_app/models/event.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/widgets/ticket_widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class CreateEventPage extends StatefulWidget {
  const CreateEventPage({super.key});

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _city = TextEditingController();
  final _category = TextEditingController();
  final _price = TextEditingController();
  final _tickets = TextEditingController();
  final _api = ApiService();

  Event? _editing;
  bool _started = false;
  bool _busy = false;
  DateTime? _date;
  TimeOfDay? _time;
  String? _dateError;
  Uint8List? _image;
  String _imageName = 'affiche.jpg';

  Future<void> _pickImage() async {
    // Image réduite pour rester sous la limite de 4 Mo du serveur.
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    if (bytes.length > 4 * 1024 * 1024) {
      _showMessage('Image trop lourde (4 Mo maximum).');
      return;
    }
    setState(() {
      _image = bytes;
      _imageName = file.name;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Event) {
      _editing = args;
      _title.text = args.title;
      _description.text = args.description;
      _city.text = args.city;
      _category.text = args.category;
      _price.text = args.price == args.price.roundToDouble()
          ? args.price.toStringAsFixed(0)
          : args.price.toString();
      _tickets.text = args.ticketsAvailable.toString();
      final local = DateTime.tryParse(args.startDate)?.toLocal();
      if (local != null) {
        _date = DateTime(local.year, local.month, local.day);
        _time = TimeOfDay(hour: local.hour, minute: local.minute);
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _city.dispose();
    _category.dispose();
    _price.dispose();
    _tickets.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 18, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState!.validate();
    final hasDate = _date != null && _time != null;
    setState(() => _dateError = hasDate ? null : 'Date et heure requises.');
    if (!valid || !hasDate) return;

    final local = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );
    if (_editing == null && !local.isAfter(DateTime.now())) {
      setState(() => _dateError = 'La date doit être dans le futur.');
      return;
    }

    final data = <String, dynamic>{
      'title': _title.text.trim(),
      'description': _description.text.trim(),
      'city': _city.text.trim(),
      'category': _category.text.trim(),
      'start_date': local.toUtc().toIso8601String(),
      'price': double.parse(_price.text.trim().replaceAll(',', '.')),
      'tickets_available': int.parse(_tickets.text.trim()),
    };

    setState(() => _busy = true);
    try {
      final editing = _editing;
      if (editing == null) {
        await _api.createEvent(data, _image, _imageName);
      } else {
        await _api.updateEvent(editing.id, data, _image, _imageName);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(
        e.errors.values.isNotEmpty ? e.errors.values.first : e.message,
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Enregistrement impossible pour le moment.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _required(String? value, String message) =>
      value == null || value.trim().isEmpty ? message : null;

  @override
  Widget build(BuildContext context) {
    final editing = _editing != null;

    return Scaffold(
      appBar: colorAppBar(
        editing ? 'Modifier l’événement' : 'Créer un événement',
      ),
      // Couleurs communes aux champs et aux boutons de ce formulaire.
      body: Theme(
        data: Theme.of(context).copyWith(
          inputDecorationTheme: Theme.of(context).inputDecorationTheme.copyWith(
            filled: true,
            fillColor: AppTheme.organizerColor.withValues(alpha: 0.06),
            prefixIconColor: AppTheme.organizerColor,
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.organizerColor,
              side: const BorderSide(color: AppTheme.organizerColor),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_image != null)
                    Image.memory(_image!, height: 180, fit: BoxFit.contain)
                  else if (_editing?.imageUrl != null)
                    Image.network(
                      _editing!.imageUrl!,
                      height: 180,
                      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                    ),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _pickImage,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: const Text(
                      'Ajouter une affiche, une photo ou un logo',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _title,
                    decoration: const InputDecoration(
                      labelText: 'Titre',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (value) => _required(value, 'Titre requis.'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _description,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      alignLabelWithHint: true,
                    ),
                    validator: (value) =>
                        _required(value, 'Description requise.'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _city,
                    decoration: const InputDecoration(
                      labelText: 'Ville',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    validator: (value) => _required(value, 'Ville requise.'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _category,
                    decoration: const InputDecoration(
                      labelText: 'Catégorie (Musique, Tech, Cuisine...)',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    validator: (value) =>
                        _required(value, 'Catégorie requise.'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _busy ? null : _pickDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            _date == null
                                ? 'Date'
                                : '${_two(_date!.day)}/${_two(_date!.month)}/${_date!.year}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _busy ? null : _pickTime,
                          icon: const Icon(Icons.schedule),
                          label: Text(
                            _time == null
                                ? 'Heure'
                                : '${_two(_time!.hour)}:${_two(_time!.minute)}',
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_dateError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 12),
                      child: Text(
                        _dateError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Prix en FCFA (0 = gratuit)',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                    validator: (value) {
                      final text = value?.trim().replaceAll(',', '.') ?? '';
                      if (text.isEmpty) return 'Prix requis.';
                      final price = double.tryParse(text);
                      if (price == null || price < 0) return 'Prix invalide.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _tickets,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de places',
                      prefixIcon: Icon(Icons.event_seat_outlined),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Nombre de places requis.';
                      final tickets = int.tryParse(text);
                      if (tickets == null || tickets < 0) {
                        return 'Nombre de places invalide.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.organizerColor,
                      foregroundColor: AppTheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Enregistrer'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
