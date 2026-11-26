import 'package:flutter/material.dart';

import 'note.dart';
import 'note_database.dart';

class NoteDetailsView extends StatefulWidget {
  const NoteDetailsView({super.key, this.note});
  final NoteModel? note;
  @override
  State<NoteDetailsView> createState() => _NoteDetailsViewState();
}

class _NoteDetailsViewState extends State<NoteDetailsView> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _content;
  late bool _favorite;
  bool _busy = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.note?.title);
    _content = TextEditingController(text: widget.note?.content);
    _favorite = widget.note?.isFavorite ?? false;
    _title.addListener(_changed);
    _content.addListener(_changed);
  }

  void _changed() {
    if (!_dirty) setState(() => _dirty = true);
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<bool> _confirm(String title, String message, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _leave() async {
    if (_busy) return;
    if (!_dirty ||
        await _confirm(
          '¿Descartar cambios?',
          'Los cambios sin guardar se perderán.',
          'Descartar',
        )) {
      if (mounted) {
        setState(() => _dirty = false);
        Navigator.pop(context);
      }
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await NoteDatabase.instance.save(
        NoteModel(
          id: widget.note?.id,
          number: widget.note?.number ?? 1,
          title: _title.text.trim(),
          content: _content.text.trim(),
          isFavorite: _favorite,
          createdTime: widget.note?.createdTime,
        ),
      );
      if (mounted) {
        setState(() {
          _dirty = false;
          _busy = false;
        });
        Navigator.pop(context);
      }
    } catch (_) {
      _failure('No se pudo guardar la nota. Inténtalo de nuevo.');
    }
  }

  void _failure(String message) {
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _delete() async {
    if (!await _confirm(
      '¿Eliminar nota?',
      'Esta acción eliminará la nota de este dispositivo.',
      'Eliminar',
    )) {
      return;
    }
    setState(() => _busy = true);
    try {
      await NoteDatabase.instance.delete(widget.note!.id!);
      if (mounted) {
        setState(() {
          _dirty = false;
          _busy = false;
        });
        Navigator.pop(context);
      }
    } catch (_) {
      _failure('No se pudo eliminar la nota.');
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_dirty && !_busy,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) _leave();
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'Nueva nota' : 'Editar nota'),
        actions: [
          IconButton(
            tooltip: _favorite ? 'Quitar de favoritas' : 'Marcar como favorita',
            onPressed: _busy
                ? null
                : () => setState(() {
                    _favorite = !_favorite;
                    _dirty = true;
                  }),
            icon: Icon(_favorite ? Icons.favorite : Icons.favorite_border),
          ),
          if (widget.note != null)
            IconButton(
              tooltip: 'Eliminar nota',
              onPressed: _busy ? null : _delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  TextFormField(
                    controller: _title,
                    enabled: !_busy,
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 120,
                    style: Theme.of(context).textTheme.headlineSmall,
                    decoration: const InputDecoration(
                      labelText: 'Título',
                      hintText: 'Dale un título a tu idea',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Escribe un título.'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _content,
                    enabled: !_busy,
                    minLines: 8,
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Contenido',
                      alignLabelWithHint: true,
                      hintText: 'Escribe tu nota aquí…',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Escribe el contenido de la nota.'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _busy ? null : _save,
                    icon: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: const Text('Guardar nota'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
