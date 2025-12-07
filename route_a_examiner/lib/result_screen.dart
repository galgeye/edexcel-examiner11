import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;

  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final int marks = result['marks_awarded'];
    final int maxMarks = result['max_marks'];
    final bool sowaDetected = result['sowa_detected'];
    final String comment = result['examiner_commentary'];
    final String improvement = result['improvement_area'];
    final String topic = result['topic_tag'];

    return Scaffold(
      appBar: AppBar(title: const Text("Grading Result")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Score Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white24),
              ),
              child: Column(
                children: [
                  const Text("MARKS AWARDED", style: TextStyle(color: Colors.grey, letterSpacing: 1.5)),
                  const SizedBox(height: 10),
                  Text(
                    "$marks / $maxMarks",
                    style: TextStyle(
                      fontSize: 48, 
                      fontWeight: FontWeight.bold,
                      color: marks == maxMarks ? Colors.greenAccent : Colors.amber,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // SOWA Warning Widget
            if (!sowaDetected && maxMarks >= 5) 
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.redAccent),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 30),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "MISSING SOWA DETECTED!\nMarks capped at 3/5.",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

            // Feedback
            _buildSectionTitle("Examiner Commentary"),
            Text(comment, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),

            _buildSectionTitle("Improvement Area"),
            Text(improvement, style: const TextStyle(fontSize: 16, color: Colors.blueAccent)),
            const SizedBox(height: 20),

            // Gap Analysis Mock
            _buildSectionTitle("Gap Analysis: $topic"),
            Container(
              height: 10,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                gradient: LinearGradient(
                  colors: marks > (maxMarks / 2) 
                   ? [Colors.green, Colors.greenAccent]
                   : [Colors.red, Colors.orange],
                ),
              ),
            ),
             const SizedBox(height: 5),
            Text(
              marks > (maxMarks / 2) ? "Performing at Grade 7+" : "Needs Revision",
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
              textAlign: TextAlign.right,
            ),
            
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
              child: const Text("SCAN NEXT SCRIPT"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 14, 
          fontWeight: FontWeight.bold, 
          color: Colors.grey,
        ),
      ),
    );
  }
}
