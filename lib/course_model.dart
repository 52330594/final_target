class AssessmentItem {
  final String title;
  final double weight; // Weight % (e.g., 35)
  final double? scoreOutOf100; // Score out of 100 (null if not taken yet)

  AssessmentItem({
    required this.title,
    required this.weight,
    this.scoreOutOf100,
  });

  bool get isCompleted => scoreOutOf100 != null;

  // Earned points toward the final 100% course total
  double get weightedEarned =>
      isCompleted ? (scoreOutOf100! / 100.0) * weight : 0.0;
}

class Course {
  final String name;
  final int credits;
  final List<AssessmentItem> items;

  Course({
    required this.name,
    required this.credits,
    required this.items,
  });

  double get completedWeight =>
      items.where((i) => i.isCompleted).fold(0.0, (sum, i) => sum + i.weight);

  double get earnedMarks =>
      items.where((i) => i.isCompleted).fold(0.0, (sum, i) => sum + i.weightedEarned);

  double get remainingWeight =>
      items.where((i) => !i.isCompleted).fold(0.0, (sum, i) => sum + i.weight);

  List<AssessmentItem> get remainingItems =>
      items.where((i) => !i.isCompleted).toList();

  // Current standing out of 100 based on completed assessments
  double get currentGrade =>
      completedWeight > 0 ? (earnedMarks / completedWeight) * 100.0 : 0.0;

  double get gradePoints {
    if (currentGrade >= 90) return 4.0;
    if (currentGrade >= 85) return 3.7;
    if (currentGrade >= 80) return 3.3;
    if (currentGrade >= 75) return 3.0;
    if (currentGrade >= 70) return 2.7;
    if (currentGrade >= 65) return 2.3;
    if (currentGrade >= 60) return 2.0;
    if (currentGrade >= 50) return 1.0;
    return 0.0;
  }

  String get letterGrade {
    if (currentGrade >= 90) return 'A';
    if (currentGrade >= 85) return 'A-';
    if (currentGrade >= 80) return 'B+';
    if (currentGrade >= 75) return 'B';
    if (currentGrade >= 70) return 'B-';
    if (currentGrade >= 65) return 'C+';
    if (currentGrade >= 60) return 'C';
    if (currentGrade >= 50) return 'D';
    return 'F';
  }
}