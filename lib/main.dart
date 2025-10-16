import 'package:flutter/material.dart';
import 'components/Header.dart';
import 'components/search_section/search_section.dart';
import 'components/SplashScreen.dart';
import 'HomePageScreen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CompareMedsRX',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  final String title;
  const MyHomePage({super.key, required this.title});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final FocusNode searchFocus = FocusNode();

  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void dispose() {
    searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        body: Column(
          children: [
            const Header(),
            if (_selectedIndex == 2) SearchSection(searchFocus: searchFocus),
            if (_selectedIndex == 0) Expanded(child: HomePageScreen()),

            if (_selectedIndex == 1)
              const Center(child: Text("📦 Providers Page")),

            if (_selectedIndex == 3)
              const Center(child: Text("💊 Medicine Cabinet")),

            if (_selectedIndex == 4)
              const Center(child: Text("👤 Account Page")),
          ],
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.only(top: 8), // increase black area
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: _selectedIndex,
            selectedItemColor: Colors.lightGreen,
            unselectedItemColor: Colors.black,
            onTap: _onItemTapped,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
              BottomNavigationBarItem(
                icon: Icon(Icons.sell),
                label: "Providers",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.search),
                label: "Search",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.medication),
                label: "Cabinet",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.account_circle),
                label: "Account",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
