import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/contact/domain/repositories/contact_repository.dart';

class OpenExternalLink {
  const OpenExternalLink(this._repository);

  final ContactRepository _repository;

  Future<ApiResult<void>> call(String url) => _repository.openLink(url);
}
