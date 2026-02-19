import 'package:flutter/material.dart';

import 'budget_model.dart';

class ExpenseDataModel {
  final String? categoryName;
  final String? displayName;
  final dynamic? expenseAmount;
  final dynamic? totalExpenseAmount;
  final dynamic? budgetAmount;
  final dynamic? expensePercentage;
  final RowMetadata? metadata;
  final Color? color;
  final String? date;
  final String? id;
  final String? identifier;
  final String? categoryType;
  final String? accountNumber;
  final String? parentCategoryId;
  final String? budgetId;
  final bool? thirdParty;
  final double? count;
  final List<dynamic>? budgets;
  final DateTime? createdAt;

  // Helper getter to access budgets array data
  bool? get isRecurBudget {
    if (budgets != null && budgets!.isNotEmpty) {
      final firstBudget = budgets![0] as Map<String, dynamic>?;
      return firstBudget?['isRecurBudget'] as bool?;
    }
    return null;
  }

  ExpenseDataModel(
      {this.id,
      this.identifier,
      this.categoryType,
      this.accountNumber,
      this.thirdParty,
      this.parentCategoryId,
      this.budgetId,
      this.metadata,
      this.budgets,
      this.categoryName,
      this.displayName,
      this.expenseAmount,
      this.totalExpenseAmount,
      this.budgetAmount,
      this.expensePercentage,
      this.color,
      this.date,
      this.count,
      this.createdAt});
}

class IncomeDataModel {
  final String? categoryName;
  final String? displayName;
  final double? expenseAmount;
  final double? budgetAmount;
  final dynamic expensePercentage;
  final Color? color;
  final String? date;
  final String? id;
  final String? identifier;
  final double? incomeExpenseBalance;
  final double? count;

  IncomeDataModel(
      {this.id,
      this.identifier,
      this.categoryName,
      this.displayName,
      this.expenseAmount,
      this.budgetAmount,
      this.expensePercentage,
      this.color,
      this.date,
      this.incomeExpenseBalance,
      this.count});
}
