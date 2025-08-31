import 'package:flutter/material.dart';
import 'package:project/Reusable/color.dart'; // Assuming this file contains appPrimaryColor

/// A placeholder screen for displaying saved schemes.
/// This screen is initially empty and can be filled with content later.
class SavedSchemesScreen extends StatelessWidget {
  const SavedSchemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Saved Schemes",
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Times New Roman',
          ),
        ),
        centerTitle: true,
        backgroundColor: appPrimaryColor,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_ios),
          color: whiteColor,
        ),
      ),
      // body: const Center(
      //   child: Text(
      //     "No saved schemes yet.",
      //     style: TextStyle(
      //       fontSize: 16,
      //       color: Colors.grey,
      //     ),
      //   ),
      // ),
    );
  }
}