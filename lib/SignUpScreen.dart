import 'package:flutter/material.dart';

import 'FinalSignUpForm.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  int? selectedAnswer;

  late final List<Question> questions;

  @override
  void initState() {
    super.initState();
    questions = [
      Question(
        text: "How would you describe your main goal?",
        options: [
          "Finding the absolute lowest price, no matter what.",
          "Convenience of finding a good price at a pharmacy I already use.",
          "Understanding my options before talking to my doctor.",
        ],
        icons: [Icons.attach_money, Icons.local_pharmacy, Icons.local_pharmacy],
      ),
      Question(
        text: "How do you usually pay for prescriptions?",
        options: [
          "With insurance",
          "Paying completely out-of-pocket (no insurance)",
          "Using a discount card or coupon",
          "I'm not sure",
        ],
        icons: [
          Icons.health_and_safety,
          Icons.wallet,
          Icons.percent,
          Icons.help,
        ],
      ),
      Question(
        text: "How many prescription medications do you typically manage?",
        options: ["None right now", "1-2 medications", "3 or more medications"],
        icons: [Icons.block, Icons.medication, Icons.medication_liquid],
      ),
    ];
  }

  void nextQuestion() {
    if (currentIndex < questions.length - 1) {
      setState(() {
        selectedAnswer = null;
        currentIndex++;
      });
    } else {
      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const FinalSignUpForm(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    }
  }

  @override
Widget build(BuildContext context) {
  final q = questions[currentIndex];

  return Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: Stack(
        children: [
          // 🌿 Background image
          Positioned.fill(
            child: Image.asset(
              "assets/survey-screen.png", // <-- make sure this file is in your assets folder
              fit: BoxFit.cover,
            ),
          ),

          // 🌿 Main content overlay
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: Column(
              key: ValueKey(currentIndex),
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (currentIndex > 0) {
                            setState(() {
                              currentIndex--;
                            });
                          } else {
                            Navigator.pop(context);
                          }
                        },
                        child: const Text(
                          "Back",
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        "${currentIndex + 1} of ${questions.length} questions",
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Image.asset("assets/logo-desktop-black.png", height: 40),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: LinearProgressIndicator(
                        value: (currentIndex + 1) / questions.length,
                        color: Colors.lightGreen,
                        backgroundColor: Colors.grey[200],
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    q.text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Spacer(),
                ...List.generate(q.options.length, (index) {
                  final isSelected = selectedAnswer == index;
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedAnswer = index;
                        });
                        Future.delayed(
                          const Duration(milliseconds: 200),
                          nextQuestion,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? Colors.lightGreen
                                : Colors.black26,
                            width: 1.5,
                          ),
                          color: isSelected
                              ? Colors.lightGreen.withOpacity(0.2)
                              : Colors.white.withOpacity(0.9), // semi-transparent
                        ),
                        child: Row(
                          children: [
                            Icon(
                              q.icons[index],
                              color: isSelected
                                  ? Colors.lightGreen
                                  : Colors.black54,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                q.options[index],
                                style: TextStyle(
                                  fontSize: 16,
                                  color: isSelected
                                      ? Colors.lightGreen[800]
                                      : Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                TextButton(
                  onPressed: nextQuestion,
                  child: const Text(
                    "Skip question",
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
}

class Question {
  final String text;
  final List<String> options;
  final List<IconData> icons;

  Question({required this.text, required this.options, required this.icons});
}
