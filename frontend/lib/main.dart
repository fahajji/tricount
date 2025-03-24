import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:prbd_2425_g01/app/my_app.dart';
import 'package:prbd_2425_g01/core/tools/params.dart';

void main() async {
  await Params.init();
  runApp(
    ProviderScope(
      child: MyApp(),
    ),
  );
}