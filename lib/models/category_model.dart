import 'package:flutter/material.dart';

class CategoryModel {
  final int? id;
  final String name;
  final IconData icon;
  final Color color;

  CategoryModel({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconCode': icon.codePoint,
      'colorValue': color.value,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'],
      name: map['name'],
      icon: IconData(map['iconCode'], fontFamily: 'MaterialIcons'),
      color: Color(map['colorValue']),
    );
  }
}

// Default categories
final List<CategoryModel> defaultCategories = [
  CategoryModel(name: 'Food & Dining', icon: Icons.restaurant, color: Colors.orange),
  CategoryModel(name: 'Shopping', icon: Icons.shopping_cart, color: Colors.pink),
  CategoryModel(name: 'Transportation', icon: Icons.directions_car, color: Colors.blue),
  CategoryModel(name: 'Bills & Utilities', icon: Icons.receipt_long, color: Colors.red),
  CategoryModel(name: 'Entertainment', icon: Icons.movie, color: Colors.purple),
  CategoryModel(name: 'Healthcare', icon: Icons.local_hospital, color: Colors.green),
  CategoryModel(name: 'Education', icon: Icons.school, color: Colors.indigo),
  CategoryModel(name: 'Travel', icon: Icons.flight, color: Colors.cyan),
  CategoryModel(name: 'Groceries', icon: Icons.local_grocery_store, color: Colors.teal),
  CategoryModel(name: 'Salary', icon: Icons.attach_money, color: Colors.greenAccent),
  CategoryModel(name: 'Investment', icon: Icons.trending_up, color: Colors.blueAccent),
  CategoryModel(name: 'Other', icon: Icons.category, color: Colors.grey),
];
