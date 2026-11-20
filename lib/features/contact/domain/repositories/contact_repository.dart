import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/contact/domain/entities/contact_message.dart';
import 'package:athar_portfolio/features/contact/domain/entities/cv_source.dart';

abstract interface class ContactRepository {
  /// Hands the message to the visitor's mail client, pre-filled.
  Future<ApiResult<void>> sendMessage({
    required ContactMessage message,
    required String recipient,
  });

  /// Opens an arbitrary contact link (tel:, https:, mailto:).
  Future<ApiResult<void>> openLink(String url);

  /// Whether a CV can actually be opened on this platform.
  Future<ApiResult<bool>> isCvAvailable(CvSource source);

  Future<ApiResult<void>> openCv(CvSource source);
}
