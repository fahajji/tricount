import 'package:flutter/material.dart';

class DebugPanel extends StatelessWidget {
  final Function loginAction;
  final List<String> users;
  final String reset;

  DebugPanel({
    required this.loginAction,
    required this.users,
    required this.reset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(5),
      ),
      padding: EdgeInsets.all(10),
      child: Column(
        children: [
          Text(
            'For debug purposes',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(
            width: 50,
            child: Divider(),
          ),
          for (var user in users)
            TextButton(
              onPressed: () => loginAction(context, user),
              child: Text(
                'Login as $user',
                style: TextStyle(color: Colors.red),
              ),
            ),
        ],
      ),
    );
  }
}
