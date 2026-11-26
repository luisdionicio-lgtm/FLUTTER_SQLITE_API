import 'package:flutter/material.dart';

import 'note.dart';
import 'note_database.dart';
import 'note_details_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Mis notas',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff516346)),
      scaffoldBackgroundColor: const Color(0xfff7f8f2),
      useMaterial3: true,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    ),
    home: const NotesView(),
  );
}

class NotesView extends StatefulWidget {
  const NotesView({super.key});
  @override
  State<NotesView> createState() => _NotesViewState();
}

class _NotesViewState extends State<NotesView> {
  List<NoteModel> _notes = [];
  bool _loading = true;
  bool _favorites = false;
  String _query = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final notes = await NoteDatabase.instance.readAll();
      if (mounted) {
        setState(() {
          _notes = notes;
          _loading = false;
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'No se pudieron cargar tus notas.';
        });
      }
    }
  }

  Future<void> _edit([NoteModel? note]) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => NoteDetailsView(note: note)),
    );
    if (mounted) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _notes
        .where(
          (n) =>
              (!_favorites || n.isFavorite) &&
              '${n.title} ${n.content}'.toLowerCase().contains(
                _query.toLowerCase(),
              ),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis notas'),
        centerTitle: false,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('Nueva nota'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Text(
                    'Un espacio para tus ideas',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_notes.length} notas · Guardadas en este dispositivo',
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: const InputDecoration(
                      hintText: 'Buscar en tus notas',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Todas'),
                        selected: !_favorites,
                        onSelected: (_) => setState(() => _favorites = false),
                      ),
                      ChoiceChip(
                        label: const Text('Favoritas'),
                        selected: _favorites,
                        onSelected: (_) => setState(() => _favorites = true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : _error != null
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(_error!),
                                TextButton(
                                  onPressed: _refresh,
                                  child: const Text('Reintentar'),
                                ),
                              ],
                            ),
                          )
                        : visible.isEmpty
                        ? Center(
                            child: Text(
                              _notes.isEmpty
                                  ? 'Aún no tienes notas.\nPulsa Nueva nota para comenzar.'
                                  : 'No hay notas que coincidan.',
                              textAlign: TextAlign.center,
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _refresh,
                            child: ListView.builder(
                              padding: const EdgeInsets.only(bottom: 100),
                              itemCount: visible.length,
                              itemBuilder: (context, index) {
                                final note = visible[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  clipBehavior: Clip.antiAlias,
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(16),
                                    title: Text(
                                      note.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 20,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        '${note.content}\n\n${note.createdTime.day}/${note.createdTime.month}/${note.createdTime.year}',
                                        maxLines: 5,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    trailing: Icon(
                                      note.isFavorite
                                          ? Icons.favorite
                                          : Icons.chevron_right,
                                      color: note.isFavorite
                                          ? Colors.redAccent
                                          : null,
                                    ),
                                    onTap: () => _edit(note),
                                  ),
                                );
                              },
                            ),
                          ),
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
