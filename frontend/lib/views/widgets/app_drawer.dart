import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/security_provider.dart';
import '../../providers/theme_provider.dart';
import 'package:http/http.dart' as http;

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(securityProvider);
    final bool isLoggedIn = (authState is AsyncData && authState.value != null);

    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            child: isLoggedIn ? Text("Connecté") : Text("Bienvenue !"),
          ),
          ListTile(
            leading: Icon(Icons.nightlight_round),
            title: Text('Dark Mode'),
            trailing: Switch(
              value: ref.watch(themeProvider) == ThemeMode.dark,
              onChanged: (_) => ref.read(themeProvider.notifier).toggle(),
            ),
          ),
          if (isLoggedIn)
            ListTile(
              leading: Icon(Icons.logout),
              title: Text('Logout'),
              onTap: () {
                ref.read(securityProvider.notifier).logout();
                Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
              },
            ),
          Divider(),
          ListTile(
            leading: Icon(Icons.refresh),
            title: Text('Reset Database'),
            onTap: () async {
              final response = await http.post(
                Uri.parse('http://localhost:3000/rpc/reset_database'),
                headers: {'Content-Type': 'application/json'},
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(response.statusCode == 204
                        ? 'Base de données réinitialisée !'
                        : 'Erreur lors du reset !'),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
