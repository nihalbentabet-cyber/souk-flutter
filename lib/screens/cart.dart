import 'package:material_ui/material_ui.dart';
import '../services.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartState();
}

class _CartState extends State<CartScreen> {
  final lines = cart.snapshots();
  final prods = products.snapshots();
  bool busy = false;

  @override
  Widget build(BuildContext context) => live(lines, (c) => live(prods, (p) {
        final byId = {for (final d in p.docs) d.id: d.data()};
        final rows = c.docs.where((d) => byId.containsKey(d.id)).toList();
        final items = [
          for (final d in rows)
            {'productId': d.id, 'name': byId[d.id]!['name'], 'price': byId[d.id]!['price'], 'qty': d['qty']}
        ];
        final total = items.fold<num>(0, (s, e) => s + (e['price'] as num) * (e['qty'] as num));
        if (rows.isEmpty) return const Center(child: Text('Votre panier est vide'));
        return Column(children: [
          Expanded(
            child: ListView(children: [
              for (final d in rows)
                ListTile(
                  title: Text(byId[d.id]!['name']),
                  subtitle: Text(money(byId[d.id]!['price'])),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () => d['qty'] > 1
                            ? d.reference.update({'qty': d['qty'] - 1})
                            : d.reference.delete()),
                    Text('${d['qty']}'),
                    IconButton(icon: const Icon(Icons.add), onPressed: () => addToCart(d.id, byId[d.id]!['stock'])),
                    IconButton(icon: const Icon(Icons.delete_outline), onPressed: d.reference.delete),
                  ]),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        setState(() => busy = true);
                        try {
                          await checkout(items, total);
                          if (context.mounted) toast(context, 'Commande validée');
                        } catch (e) {
                          if (context.mounted) toast(context, 'Échec : $e');
                        }
                        if (mounted) setState(() => busy = false);
                      },
                child: Text('Commander · ${money(total)}')),
          ),
        ]);
      }));
}
