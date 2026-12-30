import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StudentModel {
  final String name;
  final String initial;
  final String classAndSubjects;
  final String shortClass;
  final String phone;
  final String institution;
  final int dueAmount;
  final int totalEarned;
  final int classesTaken;
  final int cycleClasses;
  final int ratePerClass;
  final Color avatarBg;
  final Color avatarText;
  final Color progressColor;

  const StudentModel({
    required this.name,
    required this.initial,
    required this.classAndSubjects,
    required this.shortClass,
    required this.phone,
    required this.institution,
    required this.dueAmount,
    required this.totalEarned,
    required this.classesTaken,
    required this.cycleClasses,
    required this.ratePerClass,
    required this.avatarBg,
    required this.avatarText,
    required this.progressColor,
  });

  bool get isPaid => dueAmount <= 0;
  int get extraClasses => classesTaken > cycleClasses ? classesTaken - cycleClasses : 0;
}

const List<StudentModel> sampleStudents = [
  StudentModel(
    name: 'Rahim',
    initial: 'R',
    classAndSubjects: 'Class 10 · Physics, Chemistry',
    shortClass: 'Class 10 · Science',
    phone: '01XXXXXXXXX',
    institution: 'BUET',
    dueAmount: 2800,
    totalEarned: 2800,
    classesTaken: 14,
    cycleClasses: 12,
    ratePerClass: 200,
    avatarBg: AppColors.redLight,
    avatarText: AppColors.red,
    progressColor: AppColors.red,
  ),
  StudentModel(
    name: 'Karim',
    initial: 'K',
    classAndSubjects: 'Class 9 · Mathematics',
    shortClass: 'Class 9 · Mathematics',
    phone: '017XXXXXXXX',
    institution: 'Notre Dame',
    dueAmount: 0,
    totalEarned: 1600,
    classesTaken: 8,
    cycleClasses: 12,
    ratePerClass: 200,
    avatarBg: AppColors.greenLight,
    avatarText: AppColors.green,
    progressColor: AppColors.green,
  ),
  StudentModel(
    name: 'Sakib',
    initial: 'S',
    classAndSubjects: 'Class 11 · Physics',
    shortClass: 'Class 11 · Physics',
    phone: '018XXXXXXXX',
    institution: 'Dhaka College',
    dueAmount: 1200,
    totalEarned: 1200,
    classesTaken: 6,
    cycleClasses: 12,
    ratePerClass: 200,
    avatarBg: AppColors.purpleLight,
    avatarText: AppColors.purple,
    progressColor: AppColors.orange,
  ),
];
