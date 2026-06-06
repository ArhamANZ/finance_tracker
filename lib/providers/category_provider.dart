import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/database_service.dart';

class CategoryProvider extends ChangeNotifier {
  List<CategoryModel> _categories = [];

  List<CategoryModel> get categories => _categories;

  List<CategoryModel> get expenseCategories =>
      _categories.where((c) => c.type == 'expense').toList();

  List<CategoryModel> get incomeCategories =>
      _categories.where((c) => c.type == 'income').toList();

  Future<void> loadCategories() async {
    await DatabaseService.seedDefaultCategories();
    _categories = DatabaseService.getAllCategories();
    notifyListeners();
  }

  Future<void> addCategory(CategoryModel category) async {
    await DatabaseService.addCategory(category);
    _categories = DatabaseService.getAllCategories();
    notifyListeners();
  }

  CategoryModel? getCategoryByName(String name) {
    try {
      return _categories.firstWhere((c) => c.name == name);
    } catch (_) {
      return null;
    }
  }

  List<CategoryModel> getCategoriesByType(String type) {
    return _categories.where((c) => c.type == type).toList();
  }
}
