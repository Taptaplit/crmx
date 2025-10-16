import 'package:flutter/material.dart';
import 'api_service.dart'; // Make sure path matches your project

class HomePageScreen extends StatefulWidget {
  const HomePageScreen({super.key});

  @override
  State<HomePageScreen> createState() => _HomePageScreenState();
}

class _HomePageScreenState extends State<HomePageScreen> {
  String? userName;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserName();
  }

  Future<void> _fetchUserName() async {
    try {
      final name = await ApiService.getUserName();
      setState(() {
        userName = name.split(" ")[0]; // just first name
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        userName = "User";
        isLoading = false;
      });
    }
  }

  Widget _buildCard({
    required String title,
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 👋 Welcome text only (header removed)
          Text(
            isLoading ? "Welcome..." : "Welcome, ${userName ?? "User"}",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),

          // 🧩 Grid of 4 cards
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.95,
              children: [
                _buildCard(
                  title: "Search by Condition",
                  imagePath: "assets/search_condition.png",
                  onTap: () {},
                ),
                _buildCard(
                  title: "Search for a Pharmacy",
                  imagePath: "assets/search_pharmacy.png",
                  onTap: () {},
                ),
                _buildCard(
                  title: "Scan a Prescription",
                  imagePath: "assets/scan_prescription.png",
                  onTap: () {},
                ),
                _buildCard(
                  title: "View Saved Prescriptions",
                  imagePath: "assets/saved_prescriptions.png",
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
