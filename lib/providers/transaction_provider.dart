import 'dart:convert';
import 'package:saees_cards/providers/base_provider.dart';
import 'package:saees_cards/models/transaction_model.dart'; 

class TransactionsProvider extends BaseProvider {

  List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => _transactions;

  Future<void> fetchTransactions() async {
    setBusy(true);
    
    try {
      final response = await api.get("/vendor/transactions");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['data'] != null) {
          _transactions = (responseData['data'] as List)
              .map((item) => TransactionModel.fromJson(item))
              .toList();
        }
        setBusy(false);
      } else {
        _transactions = [];
        setErrorMessage("Failed to fetch data from server");
        setBusy(false);
      }
    } catch (e) {
      
      print("Error in TransactionsProvider: $e");
      _transactions = [];
      setBusy(false);
    }
  }
}