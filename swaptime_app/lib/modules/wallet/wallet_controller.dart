import 'package:get/get.dart';
import 'package:swaptime_app/data/models/wallet_model.dart';
import '../../data/repositories/wallet_repository.dart';

class WalletController extends GetxController {
  final _repo = WalletRepository();
  final isLoading = false.obs;
  final walletData = Rxn<WalletModel>();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      isLoading.value = true;
      final data = await _repo.getWallet();
      walletData.value = data;
    } catch (e) {
      print('Error loading wallet: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
