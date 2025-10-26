import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  String formatTimestamp(dynamic timestamp) {
    try {
      if (timestamp == null) return 'No Date';
      if (timestamp is Timestamp) {
        return DateFormat.yMMMEd().add_jm().format(timestamp.toDate());
      } else {
        debugPrint('⚠️ Timestamp is not of type Timestamp: $timestamp');
        return 'Invalid Date';
      }
    } catch (e) {
      debugPrint('❌ Error formatting timestamp: $e');
      return 'Error';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Events')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('events')
            .orderBy('eventDate', descending: true) // ✅ fixed here
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('❌ Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No events available.'));
          }

          final events = snapshot.data!.docs;

          return ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              final data = event.data();
              if (data is! Map<String, dynamic>) {
                debugPrint('❌ Invalid event data format: $data');
                return const SizedBox();
              }

              final title = data['title']?.toString() ?? 'No Title';
              final description = data['description']?.toString() ?? '';
              final timestamp = data['eventDate']; // ✅ fixed here

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(description),
                      const SizedBox(height: 4),
                      Text(
                        formatTimestamp(timestamp),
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
    );
  }
}
