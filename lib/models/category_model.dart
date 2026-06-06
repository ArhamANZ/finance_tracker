import 'package:hive/hive.dart';

part 'category_model.g.dart';

@HiveType(typeId: 1)
class CategoryModel extends HiveObject {
  @HiveField(0)
  late String name;

  @HiveField(1)
  late int iconCode;

  @HiveField(2)
  late int colorValue;

  @HiveField(3)
  late String type; // 'income' or 'expense'

  CategoryModel({
    required this.name,
    required this.iconCode,
    required this.colorValue,
    required this.type,
  });
}
