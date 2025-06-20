import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/app/my_app.dart';
import 'package:prbd_2425_g01/core/tools/params.dart';
import 'package:prbd_2425_g01/core/tools/my_provider_observer.dart';

void main() async {
  await Params.init();
  runApp(
    ProviderScope(
      observers: [MyProviderObserver()],
      child: MyApp(),
    ),
  );
}