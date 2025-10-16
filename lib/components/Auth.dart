import 'package:flutter/material.dart';
import '../api_service.dart';
import 'dart:async';

class AuthDialog extends StatefulWidget {
  const AuthDialog({super.key});

  @override
  State<AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<AuthDialog>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: "Login"),
                Tab(text: "Sign Up"),
              ],
            ),
            SizedBox(
              height: 500, // adjust depending on your forms
              child: TabBarView(
                controller: _tabController,
                children: const [LoginForm(), SignupForm()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // Example request data
    final loginData = {"email": email, "password": password};

    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        final email = loginData["email"] ?? "";
        final password = loginData["password"] ?? "";

        final results = await ApiService.logIn(email, password);

        if (!mounted) return; // works only in StatefulWidget
        print("Account logged in: $results");
        Navigator.of(context).pop();
      } catch (e) {
        print("API error: $e");
      }
    });

    // TODO: Replace print with an actual API request, e.g.:
    // final response = await http.post(
    //   Uri.parse("https://your-api.com/login"),
    //   headers: {"Content-Type": "application/json"},
    //   body: jsonEncode(loginData),
    // );
    // handle response...
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: "E-mail*"),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _passwordController,
            decoration: const InputDecoration(labelText: "Password*"),
            obscureText: true,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () {
                print(
                  "Forgot password pressed for email: ${_emailController.text}",
                );
              },
              child: const Text("Forgot Password?"),
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            onPressed: _login,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Login"),
                SizedBox(width: 8),
                Icon(Icons.login, size: 18),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.apple, size: 32),
              SizedBox(width: 16),
              Icon(Icons.g_mobiledata, size: 32),
              SizedBox(width: 16),
              Icon(Icons.facebook, size: 32),
            ],
          ),
        ],
      ),
    );
  }
}

class SignupForm extends StatefulWidget {
  const SignupForm({super.key});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  // Controllers for each field
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  Timer? _debounce;

  String? _howHeard;
  String? _employer;

  @override
  void dispose() {
    // Always dispose controllers when the widget is destroyed
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    final data = {
      "firstName": _firstNameController.text.trim(),
      "lastName": _lastNameController.text.trim(),
      "phone": _phoneController.text.trim(),
      "email": _emailController.text.trim(),
      "password": _passwordController.text,
      "howHeard": _howHeard,
      "employer": _employer,
    };

    final hasUppercase = data["password"]?.contains(RegExp(r'[A-Z]'));
    final hasLowercase = data["password"]?.contains(RegExp(r'[a-z]'));
    final hasDigit = data["password"]?.contains(RegExp(r'[0-9]'));
    final hasMinLength = data["password"]!.length >= 8;

    if (!hasUppercase! || !hasLowercase! || !hasDigit! || !hasMinLength!) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Password isn't valid")));
      return;
    }

    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        final firstName = data["firstName"] ?? "";
        final lastName = data["lastName"] ?? "";
        final email = data["email"] ?? "";
        final phone = data["phone"] ?? "";
        final password = data["password"] ?? "";

        final results = await ApiService.createAccount(
          firstName,
          lastName,
          email,
          phone,
          password,
        );

        if (!mounted) return; // works only in StatefulWidget
        print("Account created: $results");
      } catch (e) {
        print("API error: $e");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextFormField(
            controller: _firstNameController,
            decoration: const InputDecoration(labelText: "First Name*"),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _lastNameController,
            decoration: const InputDecoration(labelText: "Last Name*"),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _phoneController,
            decoration: const InputDecoration(labelText: "Phone Number*"),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: "Email*"),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _passwordController,
            decoration: const InputDecoration(labelText: "Password*"),
            obscureText: true,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField(
            items: const [
              DropdownMenuItem(value: "Google", child: Text("Google")),
              DropdownMenuItem(value: "Friend", child: Text("Friend")),
            ],
            onChanged: (value) => setState(() => _howHeard = value),
            decoration: const InputDecoration(
              labelText: "How Did You Hear About Us",
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField(
            items: const [
              DropdownMenuItem(value: "Employer1", child: Text("Employer 1")),
              DropdownMenuItem(value: "Employer2", child: Text("Employer 2")),
            ],
            onChanged: (value) => setState(() => _employer = value),
            decoration: const InputDecoration(
              labelText: "Employer (if applicable)",
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            onPressed: _submit,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Sign Up"),
                SizedBox(width: 8),
                Icon(Icons.person_add, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}