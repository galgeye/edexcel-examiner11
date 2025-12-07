import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/exam_paper.dart';

class ApiService {
  final String baseUrl = "http://10.0.2.2:8000"; // Android Emulator localhost

  Future<GradeResponse?> gradeSubmission(Submission submission) async {
    final url = Uri.parse('$baseUrl/grade');
    
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(submission.toJson()),
      );

      if (response.statusCode == 200) {
        return GradeResponse.fromJson(jsonDecode(response.body));
      } else {
        // print("Error: ${response.statusCode} - ${response.body}");
        return null;
      }
    } catch (e) {
      // print("Exception: $e");
      return null;
    }
  }
}
