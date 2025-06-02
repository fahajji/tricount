import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/views/pages/login_page.dart';
import 'package:prbd_2425_g01/views/pages/signup_page.dart';
import 'package:prbd_2425_g01/views/pages/tricount_list_page.dart';
import 'package:prbd_2425_g01/views/pages/view_tricount_page.dart';
import 'package:prbd_2425_g01/views/pages/add_tricount_page.dart';
import 'package:prbd_2425_g01/views/pages/add_operation_page.dart';

void main() => runApp(ProviderScope(child: MyApp()));

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Tricount App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginPage(),
        '/signup': (context) => SignupPage(),
        '/tricounts': (context) => TricountListPage(),
        '/add_tricount': (context) => AddTricountPage(),
        // Ne pas déclarer /add_operation ici car elle a besoin d’un argument
      },
      onGenerateRoute: (settings) {
        // Route vers la page de détail d’un tricount
        if (settings.name == '/view_tricount') {
          final tricount = settings.arguments as Tricount;
          return MaterialPageRoute(
            builder: (_) => ViewTricountPage(tricount: tricount),
          );
        }

        // Route vers la page d’ajout d’une opération (besoin d’un Tricount)
        if (settings.name == '/add_operation') {
          final tricount = settings.arguments as Tricount;
          return MaterialPageRoute(
            builder: (_) => AddOperationPage(tricount: tricount),
          );
        }

        // Par défaut : null (route non reconnue)
        return null;
      },
    );
  }
}
