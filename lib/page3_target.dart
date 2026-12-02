import 'package:flutter/material.dart';
import 'course_model.dart';

class FinalTargetPage extends StatefulWidget {
  final List<Course> courses;
  final double previousGpa;
  final int previousCredits;

  const FinalTargetPage({
    super.key,
    required this.courses,
    required this.previousGpa,
    required this.previousCredits,
  });

  @override
  State<FinalTargetPage> createState() => _FinalTargetPageState();
}

class _FinalTargetPageState extends State<FinalTargetPage> {
  final _targetGpaController = TextEditingController();
  double? _requiredSemesterGpa;
  double? _targetPercentage;

  double _convertGpaToPercentage(double gpa) {
    if (gpa >= 4.0) return 90.0;
    if (gpa >= 3.7) return 85.0;
    if (gpa >= 3.3) return 80.0;
    if (gpa >= 3.0) return 75.0;
    if (gpa >= 2.7) return 70.0;
    if (gpa >= 2.3) return 65.0;
    if (gpa >= 2.0) return 60.0;
    if (gpa >= 1.0) return 50.0;
    return 40.0;
  }

  void _calculate() {
    final targetCumGpa = double.tryParse(_targetGpaController.text.trim());
    if (targetCumGpa == null || targetCumGpa < 0 || targetCumGpa > 4.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid Target GPA between 0.0 and 4.0')),
      );
      return;
    }

    int semCredits = widget.courses.fold(0, (sum, c) => sum + c.credits);
    int totalCredits = widget.previousCredits + semCredits;

    // Calculate required Semester GPA to reach Target Cumulative GPA
    double reqSemGpa = ((targetCumGpa * totalCredits) - (widget.previousGpa * widget.previousCredits)) / semCredits;

    setState(() {
      _requiredSemesterGpa = reqSemGpa;
      _targetPercentage = _convertGpaToPercentage(reqSemGpa.clamp(0.0, 4.0));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('3. Target Grade Planner', style: TextStyle(fontWeight: FontWeight.bold)),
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
                  child: TextField(
                    controller: _targetGpaController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Target Cumulative GPA (e.g., 3.5)',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _calculate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                  ),
                  child: const Text('Calculate', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
            if (_requiredSemesterGpa != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _requiredSemesterGpa! > 4.0 ? Colors.red.shade50 : Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _requiredSemesterGpa! > 4.0
                      ? 'Impossible! Requires a ${_requiredSemesterGpa!.toStringAsFixed(2)} Semester GPA (Max is 4.00).'
                      : 'Required Semester GPA this term: ${_requiredSemesterGpa!.clamp(0.0, 4.0).toStringAsFixed(2)} / 4.00',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _requiredSemesterGpa! > 4.0 ? Colors.red : Colors.indigo,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Expanded(
              child: _targetPercentage == null
                  ? const Center(child: Text('Enter your Target Cumulative GPA and press Calculate', style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      itemCount: widget.courses.length,
                      itemBuilder: (context, index) {
                        final c = widget.courses[index];
                        final remWeight = c.remainingWeight;

                        if (remWeight <= 0) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                              subtitle: Text('Course completed with ${c.earnedMarks.toStringAsFixed(1)} / 100'),
                              trailing: const Text('Completed', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
                            ),
                          );
                        }

                        final neededMarksInRemaining = _targetPercentage! - c.earnedMarks;
                        final requiredAvgOutOf100 = (neededMarksInRemaining / remWeight) * 100.0;

                        String statusText;
                        Color statusColor;

                        if (_requiredSemesterGpa! > 4.0 || requiredAvgOutOf100 > 100) {
                          statusText = 'Impossible (${requiredAvgOutOf100.toStringAsFixed(1)}%)';
                          statusColor = Colors.red;
                        } else if (requiredAvgOutOf100 <= 0) {
                          statusText = 'Guaranteed';
                          statusColor = Colors.green;
                        } else {
                          statusText = 'Need Avg: ${requiredAvgOutOf100.toStringAsFixed(1)} / 100';
                          statusColor = Colors.indigo;
                        }

                        final remainingTitles = c.remainingItems.map((item) => '${item.title} (${item.weight.toInt()}%)').join(', ');

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(14.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                    Text(statusText, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: statusColor)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Earned so far: ${c.earnedMarks.toStringAsFixed(1)} / ${c.completedWeight.toInt()}%  |  Remaining: ${remWeight.toInt()}%',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                const Divider(height: 16),
                                Text(
                                  'Remaining Assessments: $remainingTitles',
                                  style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back to GPA Summary', style: TextStyle(fontSize: 16)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}