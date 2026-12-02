import 'package:flutter/material.dart';
import 'course_model.dart';
import 'page3_target.dart';

class GpaResultPage extends StatelessWidget {
  final List<Course> courses;
  final double previousGpa;
  final int previousCredits;

  const GpaResultPage({
    super.key,
    required this.courses,
    required this.previousGpa,
    required this.previousCredits,
  });

  double _calculateSemesterGpa() {
    double totalPoints = 0;
    int totalCredits = 0;
    for (var c in courses) {
      totalPoints += c.gradePoints * c.credits;
      totalCredits += c.credits;
    }
    return totalCredits > 0 ? totalPoints / totalCredits : 0.0;
  }

  double _calculateCumulativeGpa() {
    double semPoints = 0;
    int semCredits = 0;
    for (var c in courses) {
      semPoints += c.gradePoints * c.credits;
      semCredits += c.credits;
    }
    final totalPoints = (previousGpa * previousCredits) + semPoints;
    final totalCredits = previousCredits + semCredits;
    return totalCredits > 0 ? totalPoints / totalCredits : 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final semGpa = _calculateSemesterGpa();
    final cumGpa = _calculateCumulativeGpa();

    return Scaffold(
      appBar: AppBar(
        title: const Text('2. Current GPA Summary', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
                    ),
                    child: Column(
                      children: [
                        const Text('Semester GPA', style: TextStyle(fontSize: 14, color: Colors.grey)),
                        const SizedBox(height: 6),
                        Text(
                          '${semGpa.toStringAsFixed(2)} / 4.00',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color:Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
                    ),
                    child: Column(
                      children: [
                        const Text('Cumulative GPA', style: TextStyle(fontSize: 14, color: Colors.grey)),
                        const SizedBox(height: 6),
                        Text(
                          '${cumGpa.toStringAsFixed(2)} / 4.00',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.indigo),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Card(
                  child: DataTable(
                    columnSpacing: 18,
                    columns: const [
                      DataColumn(label: Text('Course', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Credits', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Grade', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Points', style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                    rows: courses.map((c) {
                      return DataRow(cells: [
                        DataCell(Text(c.name)),
                        DataCell(Text(c.credits.toString())),
                        DataCell(Text('${c.letterGrade} (${c.currentGrade.toStringAsFixed(0)}%)')),
                        DataCell(Text(c.gradePoints.toString())),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FinalTargetPage(
                            courses: courses,
                            previousGpa: previousGpa,
                            previousCredits: previousCredits,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('What Do I Need on Remaining?', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}