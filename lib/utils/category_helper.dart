import 'package:flutter/material.dart';

class CategoryHelper {
  CategoryHelper._();

  static Color getBackgroundColor(String category) {
    switch (category) {
      case '📚 Belajar':
        return Colors.blue.shade100;
      case '💪 Olahraga':
        return Colors.orange.shade100;
      case '🕌 Ibadah':
        return Colors.green.shade100;
      case '💧 Kesehatan':
        return Colors.cyan.shade100;
      default:
        return Colors.grey.shade200;
    }
  }

  static Color getIconColor(String category) {
    switch (category) {
      case '📚 Belajar':
        return Colors.blue.shade900;
      case '💪 Olahraga':
        return Colors.orange.shade900;
      case '🕌 Ibadah':
        return Colors.green.shade900;
      case '💧 Kesehatan':
        return Colors.cyan.shade900;
      default:
        return Colors.grey.shade700;
    }
  }

  static IconData getDefaultIcon(String category) {
    switch (category) {
      case '📚 Belajar':
        return Icons.book;
      case '💪 Olahraga':
        return Icons.fitness_center;
      case '🕌 Ibadah':
        return Icons.self_improvement;
      case '💧 Kesehatan':
        return Icons.local_drink;
      default:
        return Icons.check_circle;
    }
  }
}
