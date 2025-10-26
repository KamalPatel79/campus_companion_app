import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TimetableScreen extends StatelessWidget {
  const TimetableScreen({super.key});

  Future<Map<String, List<String>>> _fetchTimetable() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('timetable')
        .get();

    Map<String, List<String>> timetable = {};
    for (var doc in snapshot.docs) {
      final data = doc.data();
      final subjects = List<String>.from(data['subjects'] ?? []);
      timetable[doc.id.toLowerCase()] = subjects;
    }
    return timetable;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Timetable')),
      body: FutureBuilder<Map<String, List<String>>>(
        future: _fetchTimetable(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No timetable data found.'));
          }

          final timetable = snapshot.data!;
          final days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'];

          return ListView.builder(
            itemCount: days.length,
            itemBuilder: (context, index) {
              final day = days[index];
              final subjects = timetable[day] ?? [];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ExpansionTile(
                  title: Text(day[0].toUpperCase() + day.substring(1)),
                  children: subjects
                      .map(
                        (subject) => ListTile(
                          leading: const Icon(Icons.book),
                          title: Text(subject),
                        ),
                      )
                      .toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
