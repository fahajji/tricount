import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/views/pages/balance_page.dart';
import 'package:prbd_2425_g01/views/pages/login_page.dart';
import 'package:prbd_2425_g01/views/pages/signup_page.dart';
import 'package:prbd_2425_g01/views/pages/tricount_list_page.dart';
import 'package:prbd_2425_g01/views/pages/view_tricount_page.dart';
import 'package:prbd_2425_g01/views/pages/add_edit_tricount_page.dart';
import 'package:prbd_2425_g01/views/pages/add_edit_operation_page.dart';
import 'package:prbd_2425_g01/models/operation.dart';
import 'package:prbd_2425_g01/providers/theme_provider.dart';


void main() => runApp(ProviderScope(child: MyApp()));

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Tricount App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: Colors.blue,
          onPrimary: Colors.white,
          surface: Colors.white,
          onSurface: Colors.black87,
          surfaceVariant: Color(0xFFE0E0E0),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Colors.black12,
          onPrimary: Colors.white,
          surface: Color(0xFF121212),
          onSurface: Colors.white70,
          surfaceVariant: Color(0xFF1E1E1E),
        ),
      ),
      themeMode: themeMode,
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginPage(),
        '/signup': (context) => SignupPage(),
        '/tricounts': (context) => TricountListPage(),
        '/add_tricount': (context) => AddEditTricountPage(),
      },

      onGenerateRoute: (settings) {
        if (settings.name == '/view_tricount') {
          final tricount = settings.arguments as Tricount;
          return MaterialPageRoute(
            builder: (_) => ViewTricountPage(tricountId: tricount.id),
          );
        }


        if (settings.name == '/add_edit_tricount') {
          final tricount = settings.arguments as Tricount?;
          return MaterialPageRoute(
            builder: (_) => AddEditTricountPage(initialTricount: tricount),
          );
        }

        if (settings.name == '/add_edit_operation') {
          final args = settings.arguments as Map<String, dynamic>;
          final tricount = args['tricount'] as Tricount;
          final operation = args['operation'] as Operation?;
          return MaterialPageRoute(
            builder: (_) => AddEditOperationPage(
              tricount: tricount,
              operation: operation,
            ),
          );
        }

        if (settings.name == '/balance') {
          final tricountId = settings.arguments as int;
          return MaterialPageRoute(
            builder: (_) => BalancePage(tricountId: tricountId),
          );
        }
        
        return null;
      },

    );
  }
}
