import 'package:flutter/material.dart';
import 'package:project/Reusable/color.dart';
import 'package:project/UI/Chatbot/chatbot.dart';
import 'package:project/UI/Home_screen/home_screen.dart';
import 'package:project/UI/schemes_screen/schemes.dart';
import 'package:project/UI/Profile/profile_screen.dart';
import 'package:project/UI/Suggest/suggest.dart';

import '../Feedback/feedback.dart';

class DashboardScreen extends StatefulWidget {
  // 1. Add a final variable to store the user data
  final Map<String, dynamic> user;

  // 2. Update the constructor to require and store the user data
  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  // 3. Create a list of pages dynamically
  List<Widget> get _pages => [
    const HomeScreen(isDarkMode: false),
    const SchemesScreen(isDarkMode: false),
    SuggestScreen(user: widget.user),
    FeedbackScreen(userEmail: widget.user['email'] ?? ''),
    // 4. Pass the user data to the ProfilePage
    ProfilePage(user: widget.user),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return WillPopScope(
      onWillPop: () async {
        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
          return false;
        }
        return true;
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: CustomBottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          isDarkMode: isDarkMode,
        ),
      ),
    );
  }
}

class CustomBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isDarkMode;

  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.isDarkMode,
  });

  final List<BottomNavigationBarItem> navItems = const [
    BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
    BottomNavigationBarItem(icon: Icon(Icons.help), label: 'Schemes'),
    BottomNavigationBarItem(icon: Icon(Icons.post_add), label: 'Suggest'),
    BottomNavigationBarItem(icon: Icon(Icons.feedback_outlined), label: 'Feedback'),
    BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      showUnselectedLabels: true,
      selectedFontSize: 14,
      unselectedFontSize: 12,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: isDarkMode ? Colors.amber : appPrimaryColor,
      unselectedItemColor: isDarkMode ? Colors.grey[600] : blackColor.withOpacity(0.5),
      backgroundColor: isDarkMode ? Colors.grey[800] : whiteColor,
      onTap: onTap,
      items: navItems,
    );
  }
}