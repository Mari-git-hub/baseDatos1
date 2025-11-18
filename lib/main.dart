import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_config.dart';
import 'firestone_service.dart';
import 'login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseConfig);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notas con Firebase',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
      home: const LoginPage(), // Pantalla inicial de login
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _categoriaController = TextEditingController();
  final List<String> _categorias = ['Deberes', 'Universidad', 'Ideas', 'Otro'];
  String? _selectedCategoria;

  final FirestoneService _service = FirestoneService();

  Future<void> _addNote() async {
    final text = _controller.text.trim();
    final categoria = _categoriaController.text.trim();
    if (text.isEmpty || categoria.isEmpty) return;
    await _service.addNote(text, categoria);
    _controller.clear();
    _categoriaController.clear();
  }

  Future<void> _editNote(String id, String oldText, String oldCategoria) async {
    final ctrl = TextEditingController(text: oldText);
    final ctrlCategoria = TextEditingController(text: oldCategoria);
    final newText = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Editar nota'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: ctrl),
            TextField(controller: ctrlCategoria),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Categoria'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (newText == null || newText.isEmpty || ctrlCategoria.text.trim().isEmpty)
      return;
    await _service.updateNote(id, newText, ctrlCategoria.text.trim());
  }

  Future<void> _deleteNote(String id) async {
    await _service.deleteNote(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notas con Firebase')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Escribe una nota...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addNote(),
                  ),
                ),
                const SizedBox(width: 8),
                TextField(
                  controller: _categoriaController,
                  decoration: const InputDecoration(
                    hintText: 'Categoría...',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _addNote(),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addNote,
                  child: const Text('Agregar'),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _service.getNotesStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final notes = snapshot.data!.docs;
                if (notes.isEmpty) {
                  return const Center(child: Text('Sin notas aún'));
                }

                return ListView.builder(
                  itemCount: notes.length,
                  itemBuilder: (context, i) {
                    final doc = notes[i];
                    final text = doc['text'];
                    final categoria = doc['categoria'];
                    return ListTile(
                      title: Text(text),
                      subtitle: Text(doc.id),
                      onTap: () => _editNote(doc.id, text, categoria),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteNote(doc.id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
