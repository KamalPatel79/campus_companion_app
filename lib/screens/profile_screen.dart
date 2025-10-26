import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser?.uid)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('No profile data found.'));
          }

          final rawData = snapshot.data?.data();
          if (rawData == null || rawData is! Map<String, dynamic>) {
            return const Center(
              child: Text('Invalid or missing profile data.'),
            );
          }

          final data = rawData;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                const Icon(Icons.account_circle, size: 100, color: Colors.blue),
                const SizedBox(height: 16),
                Text('Name: ${data['name'] ?? 'N/A'}', style: _style),
                Text('Email: ${data['email'] ?? 'N/A'}', style: _style),
                Text(
                  'Enrollment No: ${data['enrollmentNo'] ?? 'N/A'}',
                  style: _style,
                ),
                Text('Semester: ${data['semester'] ?? 'N/A'}', style: _style),
                Text(
                  'Department: ${data['department'] ?? 'N/A'}',
                  style: _style,
                ),
                Text(
                  'University: ${data['university'] ?? 'N/A'}',
                  style: _style,
                ),
                Text('Role: ${data['role'] ?? 'N/A'}', style: _style),
                Text(
                  'Verified: ${data['verified'] == true ? 'Yes' : 'No'}',
                  style: _style,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  TextStyle get _style => const TextStyle(fontSize: 16, height: 1.8);
}
