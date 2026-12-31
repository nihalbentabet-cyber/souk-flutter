import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import '../services.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthState();
}

class _AuthState extends State<AuthScreen> {
  final name = TextEditingController(), email = TextEditingController(), pass = TextEditingController();
  bool signUp = false, busy = false;

  Future<void> submit() async {
    setState(() => busy = true);
    try {
      if (signUp) {
        final c = await auth.createUserWithEmailAndPassword(
            email: email.text.trim(), password: pass.text);
        await db.collection('users').doc(c.user!.uid).set(
            {'name': name.text.trim(), 'email': email.text.trim(), 'role': 'client'});
      } else {
        await auth.signInWithEmailAndPassword(email: email.text.trim(), password: pass.text);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) toast(context, e.message ?? e.code);
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(24), children: [
            Icon(Icons.storefront, size: 72, color: Theme.of(context).colorScheme.primary),
            Text('Souk', textAlign: TextAlign.center, style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 24),
            if (signUp) ...[
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Nom')),
              const SizedBox(height: 12),
            ],
            TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 12),
            TextField(controller: pass, obscureText: true, decoration: const InputDecoration(labelText: 'Mot de passe')),
            const SizedBox(height: 20),
            FilledButton(onPressed: busy ? null : submit, child: Text(signUp ? "S'inscrire" : 'Se connecter')),
            TextButton(
                onPressed: () => setState(() => signUp = !signUp),
                child: Text(signUp ? "J'ai déjà un compte" : 'Créer un compte')),
          ]),
        ),
      );
}
