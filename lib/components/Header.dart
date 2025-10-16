import 'package:flutter/material.dart';
import '../globals.dart';
import 'Auth.dart';

class Header extends StatefulWidget {
  const Header({super.key});

  @override
  State<Header> createState() => _HeaderState();
}

class _HeaderState extends State<Header> {
  void _showAuthDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (context) => const AuthDialog(),
    );

    // 👇 After dialog closes, rebuild so Header shows correct button
    setState(() {});
  }

  
  @override
Widget build(BuildContext context) {
  return Container(
    decoration: const BoxDecoration(
      color: Colors.white,
    ),
    padding: const EdgeInsets.only(left: 20, right: 20, top: 0, bottom: 18),
    child: SafeArea(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logo on the left
          Image.asset("assets/logo-desktop-black.png", height: 35),

          // (your account/login button logic here)
          // Account Icon on the right
            // if (authToken != null && authToken!.length > 10)
            //   IconButton(
            //     icon: const Icon(
            //       Icons.account_circle,
            //       color: Colors.white,
            //       size: 32,
            //     ),
            //     onPressed: () {
            //       // account actions
            //     },
            //   )
            // else
            //   ElevatedButton(
            //     onPressed: () => _showAuthDialog(context),
            //     style: ElevatedButton.styleFrom(
            //       backgroundColor: Colors.blueAccent,
            //       foregroundColor: Colors.white,
            //       padding: const EdgeInsets.symmetric(
            //         horizontal: 12,
            //         vertical: 1,
            //       ),
            //       shape: RoundedRectangleBorder(
            //         borderRadius: BorderRadius.circular(8),
            //       ),
            //     ),
            //     child: const Text("Login/Sign Up"),
            //   ),
        ],
      ),
    ),
  );
}
}