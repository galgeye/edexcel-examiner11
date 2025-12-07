import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'result_screen.dart';

class ReviewScreen extends StatefulWidget {
  final String scannedText;

  const ReviewScreen({super.key, required this.scannedText});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late TextEditingController _textController;
  bool _isLoading = false;

  // Emulator: 10.0.2.2. Real Device: Use PC IP (e.g., 192.168.1.x)
  static const String BACKEND_URL = 'http://10.0.2.2:8000/grade'; 

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.scannedText);
  }

  Future<void> _sendToBackend() async {
    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(BACKEND_URL),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'student_id': 'student_001', // Mock
          'question_id': 'q1',
          'question_type': 'c', // Hardcoded for demo/gap analysis
          'question_text': 'Explain two beliefs about the Trinity. (5 marks)',
          'student_answer': _textController.text,
          'max_marks': 5
        }),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ResultScreen(result: result),
            ),
          );
        }
      } else {
        _showError("Server Error: ${response.statusCode}");
      }

    } catch (e) {
      _showError("Connection Failed: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Review Answer")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                maxLines: null,
                expands: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Student Answer (Edit if OCR failed)',
                  alignLabelWithHint: true,
                ),
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 16),
             _isLoading 
             ? const CircularProgressIndicator()
             : SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _sendToBackend,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("GRADE NOW", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
