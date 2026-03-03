import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isIncome;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.isIncome = false,
  });
}

class AppCategories {
  static const List<Category> expenseCategories = [
    Category(
      id: 'food',
      name: 'Food',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFFF6B6B),
    ),
    Category(
      id: 'transport',
      name: 'Transport',
      icon: Icons.directions_bus_rounded,
      color: Color(0xFF50B5FF),
    ),
    Category(
      id: 'shopping',
      name: 'Shopping',
      icon: Icons.shopping_bag_rounded,
      color: Color(0xFFAB7BFF),
    ),
    Category(
      id: 'bills',
      name: 'Bills',
      icon: Icons.receipt_long_rounded,
      color: Color(0xFFFFB344),
    ),
    Category(
      id: 'health',
      name: 'Health',
      icon: Icons.favorite_rounded,
      color: Color(0xFFFF87B2),
    ),
    Category(
      id: 'education',
      name: 'Education',
      icon: Icons.school_rounded,
      color: Color(0xFF5CC8FF),
    ),
    Category(
      id: 'entertainment',
      name: 'Fun',
      icon: Icons.movie_rounded,
      color: Color(0xFF78DD72),
    ),
    Category(
      id: 'other_exp',
      name: 'Other',
      icon: Icons.more_horiz_rounded,
      color: Color(0xFFA0AEB2),
    ),
  ];

  static const List<Category> incomeCategories = [
    Category(
      id: 'salary',
      name: 'Salary',
      icon: Icons.work_rounded,
      color: Color(0xFF00D09E),
      isIncome: true,
    ),
    Category(
      id: 'freelance',
      name: 'Freelance',
      icon: Icons.laptop_rounded,
      color: Color(0xFF00A87E),
      isIncome: true,
    ),
    Category(
      id: 'business',
      name: 'Business',
      icon: Icons.store_rounded,
      color: Color(0xFF50B5FF),
      isIncome: true,
    ),
    Category(
      id: 'investment',
      name: 'Investment',
      icon: Icons.trending_up_rounded,
      color: Color(0xFFAB7BFF),
      isIncome: true,
    ),
    Category(
      id: 'gift',
      name: 'Gift',
      icon: Icons.card_giftcard_rounded,
      color: Color(0xFFFF87B2),
      isIncome: true,
    ),
    Category(
      id: 'other_inc',
      name: 'Other',
      icon: Icons.more_horiz_rounded,
      color: Color(0xFFA0AEB2),
      isIncome: true,
    ),
  ];

  static Category? findById(String id) {
    final all = [...expenseCategories, ...incomeCategories];
    try {
      return all.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
