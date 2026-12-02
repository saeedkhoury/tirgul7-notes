import 'package:flutter/material.dart';

import 'api.dart';

void main() {
  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const NotesScreen(),
    );
  }
}

// ---------- The notes screen ----------
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Note> _notes = [];
  bool _loading = true;
  String? _error;
  final _controller = TextEditingController();
  bool _saving = false;
  final Set<int> _deleting = {};

  bool get _busy => _loading || _saving || _deleting.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Ask the server for the notes
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final notes = await fetchNotes();
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'אין חיבור לשרת\n$serverUrl';
        _loading = false;
      });
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() => _saving = true);
    try {
      final note = await addNote(text);
      if (!mounted) return;
      _controller.clear();
      setState(() => _notes.add(note));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('השליחה נכשלה. השרת רץ?')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete(Note note) async {
    if (_busy) return;
    setState(() => _deleting.add(note.id));
    try {
      await deleteNote(note.id);
      if (!mounted) return;
      setState(() => _notes.remove(note));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('המחיקה נכשלה. השרת רץ?')));
    } finally {
      if (mounted) setState(() => _deleting.remove(note.id));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('הפתקים שלי'),
        backgroundColor: Colors.indigo.shade100,
        actions: [
          IconButton(
            tooltip: 'רענון',
            icon: const Icon(Icons.refresh),
            onPressed: _busy ? null : _load,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildBody()),
            _buildInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 64),
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: _load, child: const Text('נסו שוב')),
          ],
        ),
      );
    }
    return ListView(
      children: [
        for (final note in _notes)
          ListTile(
            leading: CircleAvatar(child: Text('${note.id}')),
            title: Text(note.text),
            trailing: IconButton(
              tooltip: 'מחיקת פתק',
              icon: const Icon(Icons.delete_outline),
              onPressed: _busy ? null : () => _delete(note),
            ),
          ),
      ],
    );
  }

  Widget _buildInput() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: !_saving,
              decoration: const InputDecoration(
                hintText: 'פתק חדש',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _send(),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: _busy ? null : _send,
            child: const Text('הוספה'),
          ),
        ],
      ),
    );
  }
}
