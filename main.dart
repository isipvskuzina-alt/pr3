import 'package:flutter/material.dart';

void main() => runApp(const Wel());

class Novik {
  String wel;
  String lolkek;
  bool seal;

  Novik({required this.wel, required this.lolkek, this.seal = false});
}

class Wel extends StatelessWidget {
  const Wel({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Заметки',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const Lolkek(),
    );
  }
}

class Lolkek extends StatefulWidget {
  const Lolkek({super.key});

  @override
  State<Lolkek> createState() => _LolkekState();
}

class _LolkekState extends State<Lolkek> {
  final List<Novik> novikList = [];

  Future<void> _add() async {
    final novikNew = await Navigator.push<Novik>(
      context,
      MaterialPageRoute(builder: (_) => const SealEdit()),
    );
    if (novikNew != null) {
      setState(() => novikList.add(novikNew));
    }
  }

  Future<void> _edit(Novik novik) async {
    final novikNew = await Navigator.push<Novik>(
      context,
      MaterialPageRoute(builder: (_) => SealEdit(novik: novik)),
    );
    if (novikNew != null) {
      setState(() {
        novik.wel = novikNew.wel;
        novik.lolkek = novikNew.lolkek;
      });
    }
  }

  void _view(Novik novik) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => Seal(novik: novik)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Заметки')),
      body: novikList.isEmpty
          ? const Center(child: Text('Заметок пока нет'))
          : ListView.builder(
              itemCount: novikList.length,
              itemBuilder: (context, index) {
                final novik = novikList[index];
                return Dismissible(
                  key: ObjectKey(novik),
                  background: Container(
                    color: Colors.green,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.restore, color: Colors.white),
                  ),
                  secondaryBackground: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (direction) async {
                    if (direction == DismissDirection.startToEnd) {
                      setState(() => novik.seal = false);
                      return false;
                    }
                    return true;
                  },
                  onDismissed: (_) {
                    setState(() => novikList.remove(novik));
                  },
                  child: Card(
                    color: novik.seal ? Colors.amber.shade100 : null,
                    child: InkWell(
                      onTap: () => _view(novik),
                      onDoubleTap: () => setState(() => novik.seal = true),
                      onLongPress: () => _edit(novik),
                      child: ListTile(
                        title: Text(novik.wel),
                        subtitle: Text(
                          novik.lolkek,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: novik.seal
                            ? const Icon(Icons.star, color: Colors.orange)
                            : null,
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class Seal extends StatelessWidget {
  final Novik novik;

  const Seal({super.key, required this.novik});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(novik.wel)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Text(novik.lolkek, style: const TextStyle(fontSize: 18)),
        ),
      ),
    );
  }
}

class SealEdit extends StatefulWidget {
  final Novik? novik;

  const SealEdit({super.key, this.novik});

  @override
  State<SealEdit> createState() => _SealEditState();
}

class _SealEditState extends State<SealEdit> {
  late final TextEditingController welController;
  late final TextEditingController lolkekController;

  @override
  void initState() {
    super.initState();
    welController = TextEditingController(text: widget.novik?.wel ?? '');
    lolkekController = TextEditingController(text: widget.novik?.lolkek ?? '');
  }

  @override
  void dispose() {
    welController.dispose();
    lolkekController.dispose();
    super.dispose();
  }

  void _save() {
    final wel = welController.text.trim();
    final lolkek = lolkekController.text.trim();
    if (wel.isEmpty && lolkek.isEmpty) return;
    Navigator.pop(
      context,
      Novik(wel: wel.isEmpty ? 'Без названия' : wel, lolkek: lolkek),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.novik == null ? 'Новая заметка' : 'Редактирование'),
        actions: [
          IconButton(onPressed: _save, icon: const Icon(Icons.check)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: welController,
              decoration: const InputDecoration(labelText: 'Заголовок'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: lolkekController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  labelText: 'Текст',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
