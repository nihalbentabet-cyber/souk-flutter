import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import '../services.dart';

const statuses = ['En attente', 'Expédiée', 'Livrée', 'Annulée'];

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, this.admin = false});
  final bool admin;
  @override
  Widget build(BuildContext context) => live(
        (admin ? orders : orders.where('userId', isEqualTo: uid)).snapshots(),
        (snap) {
          final now = Timestamp.now();
          // Tri local : évite de créer un index composite.
          final list = [...snap.docs]..sort((a, b) =>
              (b.data()['createdAt'] as Timestamp? ?? now).compareTo(a.data()['createdAt'] as Timestamp? ?? now));
          if (list.isEmpty) return const Center(child: Text('Aucune commande'));
          return ListView(children: [
            for (final o in list)
              ExpansionTile(
                key: ValueKey(o.id),
                title: Text('${money(o['total'])} · ${o['status']}'),
                subtitle: Text('${(o.data()['createdAt'] as Timestamp? ?? now).toDate()}'.substring(0, 16)),
                children: [
                  for (final i in o['items'])
                    ListTile(dense: true, title: Text('${i['qty']} × ${i['name']}'), trailing: Text(money(i['price']))),
                  if (admin)
                    DropdownButton<String>(
                        value: o['status'],
                        items: [for (final s in statuses) DropdownMenuItem(value: s, child: Text(s))],
                        onChanged: (s) => o.reference.update({'status': s})),
                ],
              ),
          ]);
        },
      );
}
