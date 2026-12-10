import 'package:material_ui/material_ui.dart';

import '../../services/firestore_service.dart';
import '../../widgets/common.dart';

/// Gestion des catégories de produits : ajouter, renommer, supprimer.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key, required this.db});

  final FirestoreService db;

  /// Boîte de dialogue avec un champ texte (ajout ou renommage).
  Future<String?> _askName(BuildContext context, {String? initial}) {
    final ctrl = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(initial == null ? 'Nouvelle catégorie' : 'Renommer la catégorie'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Nom'),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(context, ctrl.text),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  Future<void> _add(BuildContext context, List<String> existing) async {
    final name = (await _askName(context))?.trim();
    if (name == null || name.isEmpty || !context.mounted) return;
    if (existing.any((c) => c.toLowerCase() == name.toLowerCase())) {
      showSnack(context, 'Cette catégorie existe déjà', error: true);
      return;
    }
    await db.addCategory(name);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<String>>(
      stream: db.watchCategories(),
      builder: (context, snapshot) {
        final categories = snapshot.data ?? [];
        return Scaffold(
          appBar: AppBar(title: const Text('Catégories')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _add(context, categories),
            icon: const Icon(Icons.add),
            label: const Text('Catégorie'),
          ),
          body: !snapshot.hasData
              ? const Center(child: CircularProgressIndicator())
              : categories.isEmpty
                  ? const EmptyState(icon: Icons.category_outlined, title: 'Aucune catégorie')
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      children: [
                        Card(
                          child: Column(
                            children: [
                              for (final name in categories)
                                ListTile(
                                  leading: const Icon(Icons.sell_outlined),
                                  title: Text(name),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Renommer',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () async {
                                          final newName = (await _askName(context, initial: name))?.trim();
                                          if (newName != null && newName.isNotEmpty && newName != name) {
                                            await db.renameCategory(name, newName);
                                          }
                                        },
                                      ),
                                      IconButton(
                                        tooltip: 'Supprimer',
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () async {
                                          final ok = await confirmDialog(context,
                                              title: 'Supprimer « $name » ?',
                                              message: 'Les produits de cette catégorie passeront en « Sans catégorie ».',
                                              confirmLabel: 'Supprimer');
                                          if (ok) await db.deleteCategory(name);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
        );
      },
    );
  }
}
