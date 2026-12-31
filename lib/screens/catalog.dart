import 'package:material_ui/material_ui.dart';
import '../services.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});
  @override
  State<CatalogScreen> createState() => _CatalogState();
}

class _CatalogState extends State<CatalogScreen> {
  String query = '';
  String? category;
  final cats = categories.snapshots();
  final prods = products.snapshots();

  @override
  Widget build(BuildContext context) => Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
              onChanged: (v) => setState(() => query = v.toLowerCase()),
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Rechercher un produit')),
        ),
        SizedBox(
          height: 48,
          child: live(cats, (snap) => ListView(scrollDirection: Axis.horizontal, children: [
                for (final c in [null, ...snap.docs])
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                        label: Text(c == null ? 'Tout' : c['name']),
                        selected: category == c?.id,
                        onSelected: (_) => setState(() => category = c?.id)),
                  ),
              ])),
        ),
        Expanded(
          child: live(prods, (snap) {
            final list = snap.docs
                .where((p) =>
                    (category == null || p['categoryId'] == category) &&
                    '${p['name']}'.toLowerCase().contains(query))
                .toList();
            if (list.isEmpty) return const Center(child: Text('Aucun produit'));
            return GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220, childAspectRatio: .68, mainAxisSpacing: 12, crossAxisSpacing: 12),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final p = list[i];
                final int stock = p['stock'];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => showModalBottomSheet(
                        context: context,
                        showDragHandle: true,
                        builder: (_) => ListView(padding: const EdgeInsets.all(20), children: [
                              SizedBox(height: 180, child: photo(p['imageUrl'])),
                              Text(p['name'], style: Theme.of(context).textTheme.headlineSmall),
                              Text(p['description']),
                              Text('${money(p['price'])} · Stock : $stock'),
                            ])),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: photo(p['imageUrl'])),
                      ListTile(
                        title: Text(p['name'], maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(money(p['price'])),
                      ),
                      Center(
                        child: FilledButton.tonal(
                            onPressed: stock == 0
                                ? null
                                : () async {
                                    await addToCart(p.id, stock);
                                    if (context.mounted) toast(context, 'Panier mis à jour');
                                  },
                            child: Text(stock == 0 ? 'Épuisé' : 'Ajouter')),
                      ),
                      const SizedBox(height: 8),
                    ]),
                  ),
                );
              },
            );
          }),
        ),
      ]);
}
