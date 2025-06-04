import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/models/tricount.dart';
import 'package:prbd_2425_g01/views/pages/login_page.dart';
import 'package:prbd_2425_g01/views/pages/signup_page.dart';
import 'package:prbd_2425_g01/views/pages/tricount_list_page.dart';
import 'package:prbd_2425_g01/views/pages/view_tricount_page.dart';
import 'package:prbd_2425_g01/views/pages/add_edit_tricount_page.dart';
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
        '/add_tricount': (context) => AddEditTricountPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/view_tricount') {
          final tricount = settings.arguments as Tricount;
          return MaterialPageRoute(
            builder: (_) => ViewTricountPage(tricount: tricount),
          );
        }

        if (settings.name == '/add_operation') {
          final tricount = settings.arguments as Tricount;
          return MaterialPageRoute(
            builder: (_) => AddOperationPage(tricount: tricount),
          );
        }

        return null;
      },
    );
  }
}
