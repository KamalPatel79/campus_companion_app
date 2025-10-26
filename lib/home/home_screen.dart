import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:campus_companion_app/screens/admin_feedback_screen.dart';
import 'package:campus_companion_app/screens/events_screen.dart';
import 'package:campus_companion_app/screens/feedback_screen.dart';
import 'package:campus_companion_app/screens/notice_board_screen.dart';
import 'package:campus_companion_app/screens/settings_screen.dart';
import '../notes/notes_screen.dart';
import '../screens/timetable_screen.dart';

class HomeScreen extends StatelessWidget {
  final void Function(bool)? onThemeChanged;
  final bool isDarkMode;

  const HomeScreen({super.key, this.onThemeChanged, this.isDarkMode = false});

  Future<User?> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return FirebaseAuth.instance.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: getCurrentUser(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data!;
        print("Current User UID: ${user.uid}");

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: true, // ✅ Show ☰ icon for drawer
            // leading: Icon(Icons.school, size: 35, color: Colors.blue.shade900),
            centerTitle: true,
            title: const Text(
              'Campus Companion App',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          drawer: Drawer(
            child: FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .get(),
              builder: (context, snapshot) {
                // Loading Spinner
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Error or no data found
                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return const Center(child: Text('User data not found.'));
                }

                final data = snapshot.data!.data() as Map<String, dynamic>;

                return ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    UserAccountsDrawerHeader(
                      accountName: Text(data['name'] ?? 'Name'),
                      accountEmail: Text(data['email'] ?? 'Email'),
                      currentAccountPicture: const CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person, size: 40),
                      ),
                      decoration: BoxDecoration(color: Colors.blue.shade800),
                    ),
                    ListTile(
                      leading: const Icon(Icons.info),
                      title: Text(
                        'Enrollment No: ${data['enrollmentNo'] ?? ''}',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.school),
                      title: Text('Semester: ${data['semester'] ?? ''}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.book),
                      title: Text('Department: ${data['department'] ?? ''}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.location_city),
                      title: Text('University: ${data['university'] ?? ''}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.verified_user),
                      title: Text(
                        'Verified: ${data['verified'] == true ? 'Yes' : 'No'}',
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: const Text('Logout'),
                      onTap: () async {
                        await FirebaseAuth.instance.signOut();
                        Navigator.pop(context);
                      },
                    ),
                  ],
                );
              },
            ),
          ),

          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  Text(
                    'Welcome, ${user.email ?? 'User'}!',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 24),
                  _buildCard(
                    icon: Icons.note,
                    iconColor: Colors.blue,
                    title: 'Notes',
                    subtitle: 'Create and manage your personal notes',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotesScreen()),
                      );
                    },
                  ),
                  _buildCard(
                    icon: Icons.calendar_today,
                    iconColor: Colors.green,
                    title: 'Timetable',
                    subtitle: 'View your weekly class schedule',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TimetableScreen(),
                        ),
                      );
                    },
                  ),
                  _buildCard(
                    icon: Icons.announcement,
                    iconColor: Colors.orange,
                    title: 'Notice Board',
                    subtitle: 'Stay updated with latest announcements',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NoticeBoardScreen(),
                        ),
                      );
                    },
                  ),
                  _buildCard(
                    icon: Icons.event,
                    iconColor: Colors.purple,
                    title: 'Events',
                    subtitle: 'View upcoming college events',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const EventsScreen()),
                      );
                    },
                  ),
                  _buildCard(
                    icon: Icons.feedback,
                    iconColor: Colors.deepOrange,
                    title: 'Feedback',
                    subtitle: 'Submit suggestions or issues',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FeedbackScreen(),
                        ),
                      );
                    },
                  ),
                  if (user.email == 'kamalpatel@gmail.com')
                    _buildCard(
                      icon: Icons.admin_panel_settings,
                      iconColor: Colors.red,
                      title: 'View Feedbacks (Admin)',
                      subtitle: 'See all user feedbacks',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AdminFeedbackScreen(),
                          ),
                        );
                      },
                    ),
                  _buildCard(
                    icon: Icons.settings,
                    iconColor: Colors.grey,
                    title: 'Settings',
                    subtitle: 'Dark mode & logout options',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SettingsScreen(
                            isDarkMode: isDarkMode,
                            onThemeChanged: onThemeChanged,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: Icon(icon, color: iconColor),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: onTap,
        ),
      ),
    );
  }
}
