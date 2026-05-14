import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class CryptoProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<Map<String, dynamic>> _cryptos = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Map<String, dynamic>> get cryptos => _cryptos;

  CryptoProvider() {
    fetchCryptos();
  }

  Future<void> fetchCryptos() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(
            'https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum,binancecoin&vs_currencies=usd&include_24hr_change=true'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        
        _cryptos = [
          _buildCryptoData(
            id: 'bitcoin',
            name: 'Bitcoin',
            ticker: 'BTC',
            data: data,
          ),
          _buildCryptoData(
            id: 'ethereum',
            name: 'Ethereum',
            ticker: 'ETH',
            data: data,
          ),
          _buildCryptoData(
            id: 'binancecoin',
            name: 'Binance Coin',
            ticker: 'BNB',
            data: data,
          ),
        ];
      } else {
        _errorMessage = 'Failed to load crypto data (Status Code: ${response.statusCode})';
      }
    } catch (e) {
      _errorMessage = 'Network error or failed to parse data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Map<String, dynamic> _buildCryptoData({
    required String id,
    required String name,
    required String ticker,
    required Map<String, dynamic> data,
  }) {
    final coinData = data[id] ?? {};
    final price = coinData['usd']?.toDouble() ?? 0.0;
    final change24h = coinData['usd_24h_change']?.toDouble() ?? 0.0;
    
    return {
      'name': name,
      'ticker': ticker,
      'price': price,
      'change': change24h,
      'isPositive': change24h >= 0,
    };
  }
}
