import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../dump/data/repositories/dump_repository.dart';

enum SyncStatus { idle, syncing, success, error }

class SyncState {
  final SyncStatus cloudStatus;
  final SyncStatus emailStatus;
  const SyncState({this.cloudStatus = SyncStatus.idle, this.emailStatus = SyncStatus.idle});
  SyncState copyWith({SyncStatus? cloudStatus, SyncStatus? emailStatus}) =>
      SyncState(cloudStatus: cloudStatus ?? this.cloudStatus, emailStatus: emailStatus ?? this.emailStatus);
}

class SyncNotifier extends Notifier<SyncState> {
  @override
  SyncState build() => const SyncState();

  Future<void> syncToCloud() async {
    state = state.copyWith(cloudStatus: SyncStatus.syncing);
    try {
      // TODO: Implement Google Drive API sync
      // 1. Get unsynced entries via dumpRepositoryProvider
      // 2. Serialize to JSON manifest
      // 3. Upload via googleapis package to App Data Folder
      // 4. Mark each entry as synced
      await Future.delayed(const Duration(seconds: 2)); // Placeholder
      state = state.copyWith(cloudStatus: SyncStatus.success);
    } catch (e) {
      state = state.copyWith(cloudStatus: SyncStatus.error);
    }
  }

  Future<void> sendLedgerEmail() async {
    state = state.copyWith(emailStatus: SyncStatus.syncing);
    try {
      // TODO: Implement Gmail Ledger
      // 1. Get unmailed entries via dumpRepositoryProvider
      // 2. Build MIME-formatted email with entry details + image attachments
      // 3. Send via mailer package (SMTP) to authenticated user email
      // 4. Mark each entry as emailed
      await Future.delayed(const Duration(seconds: 2)); // Placeholder
      state = state.copyWith(emailStatus: SyncStatus.success);
    } catch (e) {
      state = state.copyWith(emailStatus: SyncStatus.error);
    }
  }
}

final syncNotifierProvider = NotifierProvider<SyncNotifier, SyncState>(SyncNotifier.new);
