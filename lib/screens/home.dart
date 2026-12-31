import 'package:material_ui/material_ui.dart';
import '../services.dart';
import 'admin.dart';
import 'catalog.dart';
import 'cart.dart';
import 'orders.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  int i = 0;
  final user = userDoc.snapshots();

  @override
  Widget build(BuildContext context) => StreamBuilder(
        stream: user,
        builder: (_, s) {
          final data = s.data?.data() ?? {};
          final admin = data['role'] == 'admin';
          final pages = [
            const CatalogScreen(),
            const CartScreen(),
            const OrdersScreen(),
            Profile(data: data),
            if (admin) const AdminScreen(),
          ];
          final index = i < pages.length ? i : 0;
          return Scaffold(
            body: SafeArea(child: pages[index]),
            bottomNavigationBar: NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (v) => setState(() => i = v),
              destinations: [
                const NavigationDestination(icon: Icon(Icons.grid_view), label: 'Catalogue'),
                const NavigationDestination(icon: Icon(Icons.shopping_bag), label: 'Panier'),
                const NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Commandes'),
                const NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
                if (admin) const NavigationDestination(icon: Icon(Icons.settings), label: 'Admin'),
              ],
            ),
          );
        },
      );
}

class Profile extends StatelessWidget {
  const Profile({super.key, required this.data});
  final Map<String, dynamic> data;
  @override
  Widget build(BuildContext context) {
    var name = '${data['name'] ?? ''}';
    return ListView(padding: const EdgeInsets.all(24), children: [
      const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
      const SizedBox(height: 12),
      Text('${auth.currentUser?.email}', textAlign: TextAlign.center),
      const SizedBox(height: 20),
      TextFormField(
          key: ValueKey(name),
          initialValue: name,
          onChanged: (v) => name = v,
          decoration: const InputDecoration(labelText: 'Nom')),
      const SizedBox(height: 12),
      FilledButton(
          onPressed: () async {
            await userDoc.update({'name': name.trim()});
            if (context.mounted) toast(context, 'Profil mis à jour');
          },
          child: const Text('Enregistrer')),
      TextButton(onPressed: auth.signOut, child: const Text('Se déconnecter')),
    ]);
  }
}
