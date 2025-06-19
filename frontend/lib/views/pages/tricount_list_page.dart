import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/providers/reset_provider.dart';
import 'package:prbd_2425_g01/providers/tricount_provider.dart';
import 'package:prbd_2425_g01/providers/user_provider.dart';
import 'package:prbd_2425_g01/providers/security_provider.dart';
import 'package:prbd_2425_g01/core/services/reset_service.dart';
import 'package:prbd_2425_g01/providers/theme_provider.dart';

class TricountListPage extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tricountsAsync = ref.watch(tricountsProvider);
    final usersMapAsync = ref.watch(usersProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu, color: colorScheme.onPrimary),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text('Your Tricounts', style: TextStyle(color: colorScheme.onPrimary)),
        actions: [
          IconButton(
            onPressed: () => ref.refresh(tricountsProvider),
            icon: Icon(Icons.refresh, color: colorScheme.onPrimary),
          ),
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/add_edit_tricount');
            },
            icon: Icon(Icons.add, color: colorScheme.onPrimary),
          ),
        ],
      ),

      drawer: Drawer(
        child: Column(
          children: [
            Container(
              height: 120,
              width: double.infinity,
              color: colorScheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              alignment: Alignment.bottomLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    ref.watch(securityProvider.notifier).fullName ?? 'Utilisateur inconnu',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: colorScheme.onPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ref.watch(securityProvider.notifier).email ?? 'Email non disponible',
                    style: TextStyle(fontSize: 14, color: colorScheme.onPrimary.withOpacity(0.7)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                color: colorScheme.surface,
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    ListTile(
                      leading: Icon(Icons.nightlight_sharp, color: colorScheme.onSurface),
                      title: Text(
                        isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                        style: TextStyle(color: colorScheme.onSurface),
                      ),
                      onTap: () {
                        ref.read(themeModeProvider.notifier).state =
                        isDarkMode ? ThemeMode.light : ThemeMode.dark;
                      },
                      selected: isDarkMode,
                    ),
                    ListTile(
                      leading: Icon(Icons.logout, color: colorScheme.onSurface),
                      title: Text('Logout', style: TextStyle(color: colorScheme.onSurface)),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.recycling, color: colorScheme.onSurface),
                      title: Text('Reset Database', style: TextStyle(color: colorScheme.onSurface)),
                      onTap: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text('Confirmation'),
                            content: Text('Are you sure you want to reset the database?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: Text('Yes'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text('No'),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          try {
                            await ref.read(resetProvider.future);
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/login',
                                  (route) => false,
                            );
                          } catch (e, stacktrace) {
                            debugPrint('Reset error: $e');
                            debugPrint('$stacktrace');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Reset failed: $e')),
                            );
                          }
                        }
                      },
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      body: tricountsAsync.when(
        loading: () => Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
        data: (tricounts) {
          if (tricounts.isEmpty) {
            return Center(
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.all(24),
                color: colorScheme.surface,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'No tricount yet!',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Create your first tricount now!',
                        style: TextStyle(fontSize: 16, color: colorScheme.onSurface.withOpacity(0.7)),
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: colorScheme.primary),
                        onPressed: () {
                          Navigator.pushNamed(context, '/add_edit_tricount');
                        },
                        child: Text('Create tricount', style: TextStyle(color: colorScheme.onPrimary)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return usersMapAsync.when(
            loading: () => Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Erreur chargement users : $e')),
            data: (usersMap) => ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: tricounts.length,
              separatorBuilder: (_, __) => SizedBox(height: 8),
              itemBuilder: (context, index) {
                final t = tricounts[index];
                final description = (t.description?.isNotEmpty == true) ? t.description! : 'No description';
                final creatorName = usersMap[t.creator] ?? 'Unknown user';

                return InkWell(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/view_tricount',
                      arguments: t,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colorScheme.onSurface)),
                              SizedBox(height: 4),
                              Text(description, style: TextStyle(color: colorScheme.onSurface.withOpacity(0.7), fontStyle: FontStyle.italic)),
                              SizedBox(height: 2),
                              Text("by $creatorName", style: TextStyle(color: colorScheme.onSurface.withOpacity(0.6), fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
