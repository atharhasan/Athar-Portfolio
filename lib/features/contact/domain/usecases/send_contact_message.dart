import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/contact/domain/entities/contact_message.dart';
import 'package:athar_portfolio/features/contact/domain/repositories/contact_repository.dart';

class SendContactMessage {
  const SendContactMessage(this._repository);

  final ContactRepository _repository;

  Future<ApiResult<void>> call({
    required ContactMessage message,
    required String recipient,
  }) {
    return _repository.sendMessage(message: message, recipient: recipient);
  }
}
