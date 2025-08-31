import 'package:flutter/material.dart';
import 'package:project/Reusable/color.dart';
import 'package:project/UI/Profile/edit_profile.dart';
import 'package:project/UI/Saved_Schemes/saved.dart';
import 'package:project/UI/Signup%20and%20login/login.dart';
import 'package:project/UI/Saved_Schemes/saved.dart'; // Make sure to use the correct path

class ProfilePage extends StatefulWidget {
  // 1. Store the user data
  final Map<String, dynamic> user;
  // 2. Update the constructor to receive the user data
  const ProfilePage({super.key, required this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Access user data from the widget property
  late final String userName;
  late final String userEmail;

  @override
  void initState() {
    super.initState();
    // 3. Initialize the variables from the user data passed in the constructor
    userName = widget.user['fullName'] ?? 'N/A';
    userEmail = widget.user['email'] ?? 'N/A';
  }

  // Function to show the logout confirmation dialog
  Future<void> _showLogoutDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Are you sure you want to logout?'),
          actions: <Widget>[
            TextButton(
              child: const Text('No'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Yes'),
              onPressed: () {
                // Navigate back to the login page on logout
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                      (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: appPrimaryColor,
        title: const Text(
          'Benefit Detection and Awareness',
          style: TextStyle(
            fontFamily: 'Times New Roman',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: appPrimaryColor,
                      child: Text(
                        userName.isNotEmpty ? userName[0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontSize: 40,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      userEmail,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        // Pass the user data to the edit profile screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditProfileScreen(user: widget.user),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: appPrimaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("Edit Profile", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Column(
                children: [
                  _buildOptionTile(
                    'Saved Schemes',
                    context,
                    // ADDED NAVIGATION HERE
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SavedSchemesScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(color: appPrimaryColor, height: 1),
                  _buildOptionTile('Feedback', context),
                  const Divider(color: appPrimaryColor, height: 1),
                  _buildOptionTile('Settings', context),
                  const Divider(color: appPrimaryColor, height: 1),
                  _buildOptionTile('Logout', context, onTap: () => _showLogoutDialog(context)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionTile(String title, BuildContext context, {VoidCallback? onTap}) {
    IconData iconData;
    switch (title) {
      case 'Saved Schemes':
        iconData = Icons.bookmark_border;
        break;
      case 'Feedback':
        iconData = Icons.feedback_outlined;
        break;
      case 'Settings':
        iconData = Icons.settings_outlined;
        break;
      case 'Logout':
        iconData = Icons.logout_outlined;
        break;
      default:
        iconData = Icons.info_outline;
    }

    return ListTile(
      leading: Icon(iconData, color: appPrimaryColor),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap ?? () {
        print('$title pressed');
      },
    );
  }
}