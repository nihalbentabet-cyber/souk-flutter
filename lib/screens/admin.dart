import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import '../services.dart';
import 'orders.dart';

typedef Doc = DocumentSnapshot<Map<String, dynamic>>;

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});
  @override
  Widget build(BuildContext context) => const DefaultTabController(
        length: 3,
        child: Column(children: [
          TabBar(tabs: [Tab(text: 'Produits'), Tab(text: 'Catégories'), Tab(text: 'Commandes')]),
          Expanded(
            child: TabBarView(children: [
              CrudList(isProduct: true),
              CrudList(isProduct: false),
              OrdersScreen(admin: true),
            ]),
          ),
        ]),
      );
}

class CrudList extends StatelessWidget {
  const CrudList({super.key, required this.isProduct});
  final bool isProduct;

  Future<void> edit(BuildContext context, [Doc? doc]) async {
    final cats = isProduct ? (await categories.get()).docs : [];
    if (!context.mounted) return;
    final old = doc?.data() ?? {};
    final fields = {
      'name': 'Nom',
      if (isProduct) ...{'description': 'Description', 'price': 'Prix', 'stock': 'Stock', 'imageUrl': "URL de l'image"}
    };
    final ctl = {for (final k in fields.keys) k: TextEditingController(text: '${old[k] ?? ''}')};
    String? cat = cats.any((c) => c.id == old['categoryId']) ? old['categoryId'] : null;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(doc == null ? 'Ajouter' : 'Modifier'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final f in fields.entries)
              TextField(controller: ctl[f.key], decoration: InputDecoration(labelText: f.value)),
            if (isProduct)
              DropdownButtonFormField<String>(
                  value: cat,
                  hint: const Text('Catégorie'),
                  items: [for (final c in cats) DropdownMenuItem<String>(value: c.id, child: Text(c['name']))],
                  onChanged: (v) => cat = v),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          FilledButton(
              onPressed: () async {
                final data = <String, dynamic>{for (final e in ctl.entries) e.key: e.value.text.trim()};
                if (data['name'] == '') return toast(context, 'Nom obligatoire');
                if (isProduct) {
                  final price = double.tryParse(data['price'].replaceAll(',', '.'));
                  final stock = int.tryParse(data['stock']);
                  if (price == null || price < 0 || stock == null || stock < 0 || cat == null) {
                    return toast(context, 'Prix, stock ou catégorie invalide');
                  }
                  data.addAll({'price': price, 'stock': stock, 'categoryId': cat});
                }
                final col = isProduct ? products : categories;
                await (doc == null ? col.add(data) : col.doc(doc.id).set(data));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Enregistrer')),
        ],
      ),
    );
  }

  Future<void> remove(BuildContext context, Doc doc) async {
    if (!isProduct) {
      final used = await products.where('categoryId', isEqualTo: doc.id).limit(1).get();
      if (used.docs.isNotEmpty) {
        if (context.mounted) toast(context, 'Catégorie utilisée par des produits');
        return;
      }
    }
    await doc.reference.delete();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        floatingActionButton: FloatingActionButton(
            heroTag: null, onPressed: () => edit(context), child: const Icon(Icons.add)),
        body: live((isProduct ? products : categories).snapshots(), (snap) => ListView(children: [
              for (final d in snap.docs)
                ListTile(
                  title: Text(d['name']),
                  onTap: () => edit(context, d),
                  trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => remove(context, d)),
                ),
            ])),
      );
}
