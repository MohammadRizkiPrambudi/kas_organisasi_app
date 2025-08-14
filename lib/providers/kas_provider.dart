import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class KasProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  Map<String, dynamic>? _summaryData;
  bool _isLoading = false;

  List<dynamic> _dailyTransactions = [];
  bool _isTransactionsLoading = false;

  Map<String, dynamic>? get summaryData => _summaryData;
  bool get isLoading => _isLoading;

  List<dynamic> get dailyTransactions => _dailyTransactions;
  bool get isTransactionsLoading => _isTransactionsLoading;

  Future<void> fetchSummary(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.fetchDashboardSummary(token);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        _summaryData = jsonDecode(response.body);
      } else {
        _summaryData = null;
      }
    } catch (e) {
      _summaryData = null;
      print('Error fetching dashboard summary: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchDailyTransactions(String token) async {
    _isTransactionsLoading = true;
    notifyListeners();

    try {
      _dailyTransactions = await _apiService.getDailyTransactions(token);
    } catch (e) {
      print('Error fetching daily transactions: $e');
    } finally {
      _isTransactionsLoading = false;
      notifyListeners();
    }
  }
}
