import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/contact/domain/entities/cv_source.dart';
import 'package:athar_portfolio/features/contact/domain/repositories/contact_repository.dart';

class OpenCv {
  const OpenCv(this._repository);

  final ContactRepository _repository;

  Future<ApiResult<void>> call(CvSource source) => _repository.openCv(source);
}
