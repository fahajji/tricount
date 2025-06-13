import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/views/pages/login_page.dart';
import 'package:prbd_2425_g01/views/pages/signup_page.dart';
import 'package:prbd_2425_g01/views/pages/tricount_list_page.dart';
import 'package:prbd_2425_g01/views/pages/view_tricount_page.dart';
import 'package:prbd_2425_g01/views/pages/add_edit_tricount_page.dart';
import 'package:prbd_2425_g01/views/pages/add_edit_operation_page.dart';
import 'package:prbd_2425_g01/models/operation.dart';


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
        // Supprime '/add_edit_tricount' ici
      },

      onGenerateRoute: (settings) {
        if (settings.name == '/view_tricount') {
          final tricount = settings.arguments as Tricount;
          return MaterialPageRoute(
            builder: (_) => ViewTricountPage(tricount: tricount),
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
        return null;
      },


    );
  }

}
