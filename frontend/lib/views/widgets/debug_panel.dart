import 'package:flutter/material.dart';

class DebugPanel extends StatelessWidget {
  final void Function(BuildContext context, String user) loginAction;
  final List<String> users;
  final String reset;

  const DebugPanel({
    Key? key,
    required this.loginAction,
    required this.users,
    required this.reset,
  }) : super(key: key);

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
