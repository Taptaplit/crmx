import 'package:flutter/material.dart';

class CustomSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode searchFocus;
  final VoidCallback onLocationPressed;

  const CustomSearchBar({
    super.key,
    required this.controller,
    required this.searchFocus,
    required this.onLocationPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: searchFocus,
            decoration: InputDecoration(
              hintText: "Search medicines...",
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.grey[200],
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.my_location, color: Colors.blue),
          onPressed: onLocationPressed,
        ),
      ],
    );
  }
}