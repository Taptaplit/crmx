import 'package:flutter/material.dart';
import 'package:mobileapp/main.dart';
import 'dart:async';
import 'api_service.dart';

class FinalSignUpForm extends StatefulWidget {
  const FinalSignUpForm({super.key});

  @override
  State<FinalSignUpForm> createState() => _FinalSignUpFormState();
}

class _FinalSignUpFormState extends State<FinalSignUpForm> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Timer? _debounce;

  @override
  void dispose() {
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
      "howHeard": "_howHeard",
      "employer": "_employer",
    };

    final hasUppercase = data["password"]?.contains(RegExp(r'[A-Z]'));
    final hasLowercase = data["password"]?.contains(RegExp(r'[a-z]'));
    final hasDigit = data["password"]?.contains(RegExp(r'[0-9]'));
    final hasMinLength = data["password"]!.length >= 8;

    if (!hasUppercase! || !hasLowercase! || !hasDigit! || !hasMinLength!) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Password must be at least 8 chars, include upper, lower, and a number",
          ),
        ),
      );
      return;
    }

    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        final results = await ApiService.createAccount(
          data["firstName"] ?? "",
          data["lastName"] ?? "",
          data["email"] ?? "",
          data["phone"] ?? "",
          data["password"] ?? "",
        );

        if (!mounted) return;

        // ✅ Success
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Account created successfully!")),
        );

        // Close the dialog
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const MyHomePage(title: "CompareMedsRX"),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Something went wrong. Please check if your email is already used.")));
      }
    });
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool isPassword = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey[100],
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.black54),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.lightGreen, width: 2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Logo + progress bar (full since this is last step)
            Image.asset("assets/logo-desktop-black.png", height: 40),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: LinearProgressIndicator(
                value: 1.0,
                color: Colors.lightGreen,
                backgroundColor: Colors.grey[200],
                minHeight: 6,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 32),

            // Title
            const Text(
              "Create your account",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),

            // Fields
            _buildTextField(
              controller: _firstNameController,
              hint: "First Name",
            ),
            _buildTextField(controller: _lastNameController, hint: "Last Name"),
            _buildTextField(controller: _phoneController, hint: "Phone"),
            _buildTextField(controller: _emailController, hint: "Email"),
            _buildTextField(
              controller: _passwordController,
              hint: "Password",
              isPassword: true,
            ),

            const SizedBox(height: 32),

            // Submit button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _submit,
                  child: const Text(
                    "Sign Up",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
