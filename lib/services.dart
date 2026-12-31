import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

final auth = FirebaseAuth.instance;
final db = FirebaseFirestore.instance;
String get uid => auth.currentUser!.uid;

CollectionReference<Map<String, dynamic>> get categories => db.collection('categories');
CollectionReference<Map<String, dynamic>> get products => db.collection('products');
CollectionReference<Map<String, dynamic>> get orders => db.collection('orders');
DocumentReference<Map<String, dynamic>> get userDoc => db.collection('users').doc(uid);
CollectionReference<Map<String, dynamic>> get cart => userDoc.collection('cart');

String money(num v) => '${v.toStringAsFixed(2)} DH';

void toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

Future<void> addToCart(String id, int stock) => db.runTransaction((t) async {
      final ref = cart.doc(id);
      final qty = (await t.get(ref)).data()?['qty'] ?? 0;
      if (qty < stock) t.set(ref, {'qty': qty + 1});
    });

/// Crée la commande et vide le panier en une seule écriture atomique.
Future<void> checkout(List<Map<String, dynamic>> items, num total) async {
  final batch = db.batch();
  batch.set(orders.doc(), {
    'userId': uid,
    'items': items,
    'total': total,
    'status': 'En attente',
    'createdAt': FieldValue.serverTimestamp(),
  });
  for (final d in (await cart.get()).docs) {
    batch.delete(d.reference);
  }
  await batch.commit();
}

/// StreamBuilder avec gestion du chargement et des erreurs.
Widget live<T>(Stream<T> stream, Widget Function(T data) build) => StreamBuilder<T>(
      stream: stream,
      builder: (_, s) {
        if (s.hasError) return Center(child: Text('Erreur : ${s.error}'));
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        return build(s.data as T);
      },
    );

Widget photo(String? url) => Image.network(url ?? '',
    fit: BoxFit.cover,
    width: double.infinity,
    errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.storefront, size: 40)));
