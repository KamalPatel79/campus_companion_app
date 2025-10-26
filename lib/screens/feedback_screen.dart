import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController _feedbackController = TextEditingController();

  bool get isAdmin =>
      FirebaseAuth.instance.currentUser?.email == 'kamaladmin@123.com';

  Future<void> _submitFeedback() async {
    final message = _feedbackController.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    if (message.isEmpty) return;

    await FirebaseFirestore.instance.collection('feedbacks').add({
      'message': message,
      'userEmail': user?.email ?? 'Anonymous',
      'timestamp': Timestamp.now(),
    });

    _feedbackController.clear();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Feedback submitted')));
  }

  Future<void> _clearAllFeedbacks(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete all feedbacks?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final feedbacks = await FirebaseFirestore.instance
          .collection('feedbacks')
          .get();
      for (final doc in feedbacks.docs) {
        await doc.reference.delete();
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('All feedbacks deleted')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedbacks'),
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _clearAllFeedbacks(context),
              tooltip: 'Clear All Feedbacks',
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('feedbacks')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Something went wrong!'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final feedbackDocs = snapshot.data!.docs;

                if (feedbackDocs.isEmpty) {
                  return const Center(child: Text('No feedbacks yet.'));
                }

                return ListView.builder(
                  itemCount: feedbackDocs.length,
                  itemBuilder: (context, index) {
                    final feedback =
                        feedbackDocs[index].data() as Map<String, dynamic>;

                    final message = feedback['message'] ?? '';
                    final email = feedback['userEmail'] ?? 'Anonymous';
                    final timestamp = feedback['timestamp'] as Timestamp?;
                    final date = timestamp != null
                        ? DateFormat.yMMMd().add_jm().format(timestamp.toDate())
                        : 'Unknown time';

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        title: Text(message),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              'From: $email',
                              style: const TextStyle(fontSize: 13),
                            ),
                            Text(
                              'At: $date',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          if (!isAdmin) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _feedbackController,
                      decoration: const InputDecoration(
                        hintText: 'Enter your feedback...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _submitFeedback,
                    child: const Text('Submit'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
