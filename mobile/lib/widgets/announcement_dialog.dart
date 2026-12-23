// Boîte de dialogue d'une annonce : sert à la publier et à la modifier.
import 'package:evenement_app/models/announcement.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AnnouncementDialog extends StatefulWidget {
  final String eventTitle;

  // Renseignée pour une modification, absente pour une nouvelle annonce.
  final Announcement? announcement;

  const AnnouncementDialog({
    super.key,
    required this.eventTitle,
    this.announcement,
  });

  @override
  State<AnnouncementDialog> createState() => _AnnouncementDialogState();
}

class _AnnouncementDialogState extends State<AnnouncementDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.announcement?.title);
  late final _message = TextEditingController(
    text: widget.announcement?.message,
  );

  Uint8List? _image;
  String _imageName = 'affiche.jpg';

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _image = bytes;
      _imageName = file.name;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _message.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, (
      _title.text.trim(),
      _message.text.trim(),
      _image,
      _imageName,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Annonce : ${widget.eventTitle}'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Titre'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Titre requis.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _message,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Message'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Message requis.'
                    : null,
              ),
              const SizedBox(height: 12),
              // Largeur fixe : une AlertDialog ne sait pas mesurer une image seule.
              if (_image != null)
                SizedBox(
                  width: 260,
                  height: 140,
                  child: Image.memory(_image!, fit: BoxFit.contain),
                ),
              TextButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(
                  widget.announcement?.imageUrl == null
                      ? 'Ajouter une affiche'
                      : "Remplacer l'affiche",
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(widget.announcement == null ? 'Publier' : 'Enregistrer'),
        ),
      ],
    );
  }
}
