import 'package:flutter/material.dart';

IconData getCategoryIcon(int codePoint) {
  if (codePoint == Icons.restaurant.codePoint) return Icons.restaurant;
  if (codePoint == Icons.directions_car.codePoint) return Icons.directions_car;
  if (codePoint == Icons.movie.codePoint) return Icons.movie;
  if (codePoint == Icons.shopping_bag.codePoint) return Icons.shopping_bag;
  if (codePoint == Icons.receipt_long.codePoint) return Icons.receipt_long;
  if (codePoint == Icons.local_hospital.codePoint) return Icons.local_hospital;
  if (codePoint == Icons.school.codePoint) return Icons.school;
  if (codePoint == Icons.more_horiz.codePoint) return Icons.more_horiz;
  if (codePoint == Icons.account_balance.codePoint) return Icons.account_balance;
  if (codePoint == Icons.laptop_mac.codePoint) return Icons.laptop_mac;
  if (codePoint == Icons.attach_money.codePoint) return Icons.attach_money;
  
  // Fallback icon if the codePoint doesn't match known default icons
  return Icons.category;
}
