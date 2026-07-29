import 'package:flutter/material.dart';

class QuickActionData {
  const QuickActionData(this.icon, this.label, {required this.routeName});

  final IconData icon;
  final String label;
  final String routeName;
}
