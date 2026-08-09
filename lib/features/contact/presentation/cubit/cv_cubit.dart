import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/contact/domain/entities/cv_source.dart';
import 'package:athar_portfolio/features/contact/domain/usecases/check_cv_availability.dart';
import 'package:athar_portfolio/features/contact/domain/usecases/open_cv.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class CvState {
  const CvState();
}

final class CvUnknown extends CvState {
  const CvUnknown();

  @override
  bool operator ==(Object other) => other is CvUnknown;

  @override
  int get hashCode => (CvUnknown).hashCode;
}

final class CvReady extends CvState {
  const CvReady();

  @override
  bool operator ==(Object other) => other is CvReady;

  @override
  int get hashCode => (CvReady).hashCode;
}

final class CvUnavailable extends CvState {
  const CvUnavailable();

  @override
  bool operator ==(Object other) => other is CvUnavailable;

  @override
  int get hashCode => (CvUnavailable).hashCode;
}

final class CvOpenFailed extends CvState {
  const CvOpenFailed(this.message);

  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is CvOpenFailed && other.message == message);

  @override
  int get hashCode => Object.hash(CvOpenFailed, message);
}

/// Decides whether the "Download CV" action can be offered at all, and runs it.
class CvCubit extends Cubit<CvState> {
  CvCubit({
    required CheckCvAvailability checkCvAvailability,
    required OpenCv openCv,
  })  : _checkCvAvailability = checkCvAvailability,
        _openCv = openCv,
        super(const CvUnknown());

  final CheckCvAvailability _checkCvAvailability;
  final OpenCv _openCv;

  Future<void> check(CvSource source) async {
    final result = await _checkCvAvailability(source);
    switch (result) {
      case Success<bool>(:final data):
        emit(data ? const CvReady() : const CvUnavailable());
      case Failed<bool>():
        emit(const CvUnavailable());
    }
  }

  Future<void> open(CvSource source) async {
    final result = await _openCv(source);
    if (result case Failed<void>(:final failure)) {
      emit(CvOpenFailed(failure.userMessage));
      // Keep the button usable after a one-off failure.
      emit(const CvReady());
    }
  }
}
