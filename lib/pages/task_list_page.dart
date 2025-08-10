import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../store.dart';
import '../models/task.dart';
import 'login_page.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});
  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  final titleCtrl = TextEditingController();
  final notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final store = context.read<TaskStore>();
      await store.refresh();
      if (!mounted) return;
      if (store.lastError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(store.lastError!)),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskStore>();
    final auth = context.read<AuthStore>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Tarefas'),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            onPressed: () => context.read<TaskStore>().refresh(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (_) => false,
              );
            },
          )
        ],
      ),

      // === LISTA COM PULL-TO-REFRESH + CARDS ESTILIZADOS ===
      body: RefreshIndicator(
        onRefresh: () => context.read<TaskStore>().refresh(),
        child: tasks.loading
            ? ListView(
                // para o RefreshIndicator ter um scroll child
                children: [
                  SizedBox(height: 180),
                  Center(child: CircularProgressIndicator()),
                  SizedBox(height: 400),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.only(
                    top: 8, left: 8, right: 8, bottom: 90),
                itemCount: tasks.tasks.length,
                itemBuilder: (_, i) {
                  final t = tasks.tasks[i];
                  return _TaskCard(
                    t: t,
                    onToggle: () => tasks.toggle(t),
                    onEdit: () => _editTask(context, tasks, t),
                    onDelete: () => tasks.remove(t.id),
                  );
                },
              ),
      ),

      // === COMPOSER: NOVA TAREFA (botão cápsula) ===
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(color: Color(0x11000000), blurRadius: 10)
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: {
                Expanded(
                  child: TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Nova tarefa',
                    ),
                    onSubmitted: (_) => _addTask(tasks),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(8), // mesmo raio do TextField
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                  ),
                  onPressed: () async {
                    final title = titleCtrl.text.trim();
                    if (title.isEmpty) return;
                    await tasks.add(
                      title,
                      notes: notesCtrl.text.trim().isEmpty
                          ? null
                          : notesCtrl.text.trim(),
                    );
                    titleCtrl.clear();
                    notesCtrl.clear();
                  },
                  child: const Text('Adicionar'),
                ),
              }.toList(),
            ),
          ),
        ),
      ),

      // FAB com leve “vidro”
      floatingActionButton: PhysicalModel(
        color: Colors.transparent,
        elevation: 6,
        borderRadius: BorderRadius.circular(16),
        child: FloatingActionButton(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          onPressed: () => _showNotesDialog(context),
          child: const Icon(Icons.note_add),
        ),
      ),
    );
  }

  Future<void> _addTask(TaskStore tasks) async {
    final title = titleCtrl.text.trim();
    if (title.isEmpty) return;
    await tasks.add(
      title,
      notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
    );
    titleCtrl.clear();
    notesCtrl.clear();
  }

  Future<void> _showNotesDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Notas (opcional)'),
        content: TextField(controller: notesCtrl, maxLines: 3),
        actions: [
          TextButton(
            onPressed: () {
              notesCtrl.clear();
              Navigator.pop(context);
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _editTask(BuildContext context, TaskStore store, Task t) async {
    final title = TextEditingController(text: t.title);
    final notes = TextEditingController(text: t.notes ?? '');
    bool completed = t.completed;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Editar tarefa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Título')),
            const SizedBox(height: 8),
            TextField(
                controller: notes,
                decoration: const InputDecoration(labelText: 'Notas')),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Concluída'),
                Checkbox(
                  value: completed,
                  onChanged: (v) => setState(() => completed = v ?? false),
                ),
              ],
            )
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              await store.toggle(Task(
                id: t.id,
                title: title.text.trim().isEmpty ? t.title : title.text.trim(),
                notes: notes.text.trim().isEmpty ? null : notes.text.trim(),
                completed: completed,
                dueAt: t.dueAt,
              ));
              if (!mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}

/// ---------- Widgets “Duolingo-like” ----------

class _TaskCard extends StatelessWidget {
  final Task t;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TaskCard({
    required this.t,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final muted = t.completed ? Colors.black45 : Colors.black87;

    return Dismissible(
      key: ValueKey(t.id),
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.red.shade300,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DuoCheckbox(value: t.completed, onChanged: (_) => onToggle()),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: muted,
                        decoration:
                            t.completed ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if ((t.notes ?? '').isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        t.notes!,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black54),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                onSelected: (v) {
                  if (v == 'edit') onEdit();
                  if (v == 'del') onDelete();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Editar')),
                  PopupMenuItem(value: 'del', child: Text('Excluir')),
                ],
                icon: const Icon(Icons.more_vert, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DuoCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _DuoCheckbox({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: value ? color : Colors.white,
          border: Border.all(color: value ? color : Colors.black12, width: 2),
          boxShadow: value
              ? [
                  BoxShadow(
                      color: color.withOpacity(.35),
                      blurRadius: 10,
                      spreadRadius: 1)
                ]
              : [const BoxShadow(color: Color(0x11000000), blurRadius: 6)],
        ),
        child: value
            ? const Icon(Icons.check, size: 18, color: Colors.white)
            : const SizedBox.shrink(),
      ),
    );
  }
}
