// WalletRepository - return WalletModel
import 'package:swaptime_app/data/models/wallet_model.dart';
import 'package:swaptime_app/data/providers/api_client.dart';

class WalletRepository {
  final _dio = ApiClient.instance;

  Future<WalletModel> getWallet() async {
    final res = await _dio.get('/wallet');
    return WalletModel.fromJson(res.data);
  }
}
