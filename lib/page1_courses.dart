import 'package:flutter/material.dart';
import 'course_model.dart';
import 'page2_gpa.dart';

class CoursesInputPage extends StatefulWidget {
  const CoursesInputPage({super.key});

  @override
  State<CoursesInputPage> createState() => _CoursesInputPageState();
}

class _CoursesInputPageState extends State<CoursesInputPage> {
  // Previous Cumulative GPA & Credits (Optional)
  final _prevGpaController = TextEditingController();
  final _prevCreditsController = TextEditingController();

  final _nameController = TextEditingController();
  final _creditsController = TextEditingController();

  final _midWeightCtrl = TextEditingController(text: '30');
  final _quizWeightCtrl = TextEditingController(text: '10');
  final _testWeightCtrl = TextEditingController(text: '0');
  final _p1WeightCtrl = TextEditingController(text: '10');
  final _p2WeightCtrl = TextEditingController(text: '10');
  final _finalWeightCtrl = TextEditingController(text: '40');

  final _midScoreCtrl = TextEditingController();
  final _quizScoreCtrl = TextEditingController();
  final _testScoreCtrl = TextEditingController();
  final _p1ScoreCtrl = TextEditingController();
  final _p2ScoreCtrl = TextEditingController();
  final _finalScoreCtrl = TextEditingController();

  final List<Course> _courses = [];
  int? _editingIndex; // لتحديد إذا كنا عم نعدّل مادة موجودة

  void _saveCourse() {
    final name = _nameController.text.trim();
    final credits = int.tryParse(_creditsController.text.trim());

    final midW = double.tryParse(_midWeightCtrl.text.trim()) ?? 0;
    final quizW = double.tryParse(_quizWeightCtrl.text.trim()) ?? 0;
    final testW = double.tryParse(_testWeightCtrl.text.trim()) ?? 0;
    final p1W = double.tryParse(_p1WeightCtrl.text.trim()) ?? 0;
    final p2W = double.tryParse(_p2WeightCtrl.text.trim()) ?? 0;
    final finW = double.tryParse(_finalWeightCtrl.text.trim()) ?? 0;

    if (name.isEmpty || credits == null || credits <= 0) {
      _showSnack('Please enter a valid course name and credits.');
      return;
    }

    final totalW = midW + quizW + testW + p1W + p2W + finW;
    if ((totalW - 100.0).abs() > 0.1) {
      _showSnack('Total weights must equal 100% (Current: ${totalW.toInt()}%)');
      return;
    }

    final items = <AssessmentItem>[];

    bool addIfValid(String title, double weight, TextEditingController scoreCtrl) {
      if (weight <= 0) return true;
      final txt = scoreCtrl.text.trim();
      if (txt.isEmpty) {
        items.add(AssessmentItem(title: title, weight: weight, scoreOutOf100: null));
        return true;
      }
      final sc = double.tryParse(txt);
      if (sc == null || sc < 0 || sc > 100) {
        _showSnack('$title score must be between 0 and 100.');
        return false;
      }
      items.add(AssessmentItem(title: title, weight: weight, scoreOutOf100: sc));
      return true;
    }

    if (!addIfValid('Midterm', midW, _midScoreCtrl)) return;
    if (!addIfValid('Quizzes', quizW, _quizScoreCtrl)) return;
    if (!addIfValid('Test', testW, _testScoreCtrl)) return;
    if (!addIfValid('Project 1', p1W, _p1ScoreCtrl)) return;
    if (!addIfValid('Project 2', p2W, _p2ScoreCtrl)) return;
    if (!addIfValid('Final', finW, _finalScoreCtrl)) return;

    if (items.where((i) => i.isCompleted).isEmpty) {
      _showSnack('Enter at least one completed score (out of 100).');
      return;
    }

    final newCourse = Course(name: name, credits: credits, items: items);

    setState(() {
      if (_editingIndex != null) {
        _courses[_editingIndex!] = newCourse;
        _editingIndex = null;
        _showSnack('Course updated successfully!');
      } else {
        _courses.add(newCourse);
      }
    });

    _clearForm();
  }

  void _startEditing(int index) {
    final c = _courses[index];
    setState(() {
      _editingIndex = index;
      _nameController.text = c.name;
      _creditsController.text = c.credits.toString();

      // تصفير الأوزان والعلامات قبل تعبئة بيانات المادة المختارة
      _midWeightCtrl.text = '0';
      _quizWeightCtrl.text = '0';
      _testWeightCtrl.text = '0';
      _p1WeightCtrl.text = '0';
      _p2WeightCtrl.text = '0';
      _finalWeightCtrl.text = '0';

      _midScoreCtrl.clear();
      _quizScoreCtrl.clear();
      _testScoreCtrl.clear();
      _p1ScoreCtrl.clear();
      _p2ScoreCtrl.clear();
      _finalScoreCtrl.clear();

      for (var item in c.items) {
        final wStr = item.weight.toInt().toString();
        final sStr = item.scoreOutOf100 != null ? item.scoreOutOf100.toString() : '';

        switch (item.title) {
          case 'Midterm':
            _midWeightCtrl.text = wStr;
            _midScoreCtrl.text = sStr;
            break;
          case 'Quizzes':
            _quizWeightCtrl.text = wStr;
            _quizScoreCtrl.text = sStr;
            break;
          case 'Test':
            _testWeightCtrl.text = wStr;
            _testScoreCtrl.text = sStr;
            break;
          case 'Project 1':
            _p1WeightCtrl.text = wStr;
            _p1ScoreCtrl.text = sStr;
            break;
          case 'Project 2':
            _p2WeightCtrl.text = wStr;
            _p2ScoreCtrl.text = sStr;
            break;
          case 'Final':
            _finalWeightCtrl.text = wStr;
            _finalScoreCtrl.text = sStr;
            break;
        }
      }
    });
  }

  void _clearForm() {
    _nameController.clear();
    _creditsController.clear();
    _midWeightCtrl.text = '30';
    _quizWeightCtrl.text = '10';
    _testWeightCtrl.text = '0';
    _p1WeightCtrl.text = '10';
    _p2WeightCtrl.text = '10';
    _finalWeightCtrl.text = '40';

    _midScoreCtrl.clear();
    _quizScoreCtrl.clear();
    _testScoreCtrl.clear();
    _p1ScoreCtrl.clear();
    _p2ScoreCtrl.clear();
    _finalScoreCtrl.clear();
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _buildAssessmentRow(String label, TextEditingController weightCtrl, TextEditingController scoreCtrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ),
          Expanded(
            flex: 2,
            child: TextField(
              controller: weightCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Weight %',
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextField(
              controller: scoreCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Score /100 (or empty)',
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editingIndex != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('1. Academic Standing & Courses', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          children: [
            // Previous Cumulative GPA Card
            Card(
              elevation: 2,
              color: Colors.indigo.shade50,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Previous Standing (Optional - leave empty if Freshman)',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _prevGpaController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Previous GPA (e.g., 3.2)',
                              isDense: true,
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _prevCreditsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Completed Credits (e.g., 90)',
                              isDense: true,
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Current Semester Courses Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: isEditing ? const BorderSide(color: Colors.orange, width: 2) : BorderSide.none,
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    if (isEditing)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Editing Course...',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                            ),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _editingIndex = null;
                                  _clearForm();
                                });
                              },
                              child: const Text('Cancel Edit', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Course Name (e.g., CSCI410)',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 1,
                          child: TextField(
                            controller: _creditsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Credits',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildAssessmentRow('Midterm', _midWeightCtrl, _midScoreCtrl),
                    _buildAssessmentRow('Quizzes', _quizWeightCtrl, _quizScoreCtrl),
                    _buildAssessmentRow('Test', _testWeightCtrl, _testScoreCtrl),
                    _buildAssessmentRow('Project 1', _p1WeightCtrl, _p1ScoreCtrl),
                    _buildAssessmentRow('Project 2', _p2WeightCtrl, _p2ScoreCtrl),
                    _buildAssessmentRow('Final', _finalWeightCtrl, _finalScoreCtrl),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saveCourse,
                        icon: Icon(isEditing ? Icons.check : Icons.add),
                        label: Text(
                          isEditing ? 'Update Course' : 'Add Course',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isEditing ? Colors.orange.shade700 : Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Added Courses List with Edit & Delete Buttons
            ..._courses.asMap().entries.map((entry) {
              final index = entry.key;
              final c = entry.value;
              final isBeingEdited = _editingIndex == index;

              return Card(
                color: isBeingEdited ? Colors.orange.shade50 : Colors.white,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text('${c.name} (${c.credits} Credits)', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    'Current Avg: ${c.currentGrade.toStringAsFixed(1)}%  |  Done: ${c.completedWeight.toInt()}%  |  Left: ${c.remainingWeight.toInt()}%',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        tooltip: 'Edit Course',
                        onPressed: () => _startEditing(index),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        tooltip: 'Delete Course',
                        onPressed: () {
                          setState(() {
                            if (_editingIndex == index) {
                              _editingIndex = null;
                              _clearForm();
                            } else if (_editingIndex != null && index < _editingIndex!) {
                              _editingIndex = _editingIndex! - 1;
                            }
                            _courses.removeAt(index);
                          });
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_courses.isEmpty) {
                    _showSnack('Add at least one course to continue.');
                    return;
                  }
                  final prevGpa = double.tryParse(_prevGpaController.text.trim()) ?? 0.0;
                  final prevCredits = int.tryParse(_prevCreditsController.text.trim()) ?? 0;

                  if (prevGpa < 0 || prevGpa > 4.0 || prevCredits < 0) {
                    _showSnack('Previous GPA must be 0.0 - 4.0 and Credits >= 0');
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GpaResultPage(
                        courses: _courses,
                        previousGpa: prevGpa,
                        previousCredits: prevCredits,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Next: Calculate Current GPA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}