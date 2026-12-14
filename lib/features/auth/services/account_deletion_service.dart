import 'package:vocabulaire/features/auth/services/auth_service.dart';
import 'package:vocabulaire/features/auth/services/local_data_deletion_service.dart';
import 'package:vocabulaire/features/auth/services/local_ownership_service.dart';

/// Deletes the signed-in account together with its local data.
class AccountDeletionService {
  AccountDeletionService._();

  static final AccountDeletionService instance = AccountDeletionService._();

  Future<void> deleteAccount({required String currentPassword}) async {
    final uid = LocalOwnershipService.instance.currentUid;
    await AuthService.instance.deleteAccount(currentPassword: currentPassword);
    await LocalDataDeletionService.instance.clearLocalData(uid);
  }
}
