import 'package:athar_portfolio/core/error/exceptions.dart';
import 'package:athar_portfolio/core/error/failures.dart';
import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/contact/data/datasources/cv_asset_data_source.dart';
import 'package:athar_portfolio/features/contact/data/datasources/link_launcher_data_source.dart';
import 'package:athar_portfolio/features/contact/data/utils/mailto_builder.dart';
import 'package:athar_portfolio/features/contact/domain/entities/contact_message.dart';
import 'package:athar_portfolio/features/contact/domain/entities/cv_source.dart';
import 'package:athar_portfolio/features/contact/domain/repositories/contact_repository.dart';

class ContactRepositoryImpl implements ContactRepository {
  const ContactRepositoryImpl({
    required LinkLauncherDataSource launcher,
    required CvAssetDataSource cvAssets,
    required bool isWebPlatform,
  })  : _launcher = launcher,
        _cvAssets = cvAssets,
        _isWebPlatform = isWebPlatform;

  final LinkLauncherDataSource _launcher;
  final CvAssetDataSource _cvAssets;

  /// Injected rather than read from `kIsWeb` directly so both branches are
  /// testable on the VM.
  final bool _isWebPlatform;

  @override
  Future<ApiResult<void>> sendMessage({
    required ContactMessage message,
    required String recipient,
  }) async {
    if (recipient.trim().isEmpty) {
      return const Failed<void>(LinkLaunchFailure('No recipient configured'));
    }
    return _guard(
      () => _launcher
          .open(MailtoBuilder.build(recipient: recipient, message: message)),
    );
  }

  @override
  Future<ApiResult<void>> openLink(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (url.trim().isEmpty || uri == null || !uri.hasScheme) {
      return Failed<void>(LinkLaunchFailure('Not a launchable link: "$url"'));
    }
    final isHttp = uri.scheme == 'http' || uri.scheme == 'https';
    return _guard(() => _launcher.open(uri, newTab: isHttp));
  }

  @override
  Future<ApiResult<bool>> isCvAvailable(CvSource source) async {
    try {
      final uri = await _resolveCv(source);
      return Success<bool>(uri != null);
    } catch (error) {
      return Failed<bool>(UnknownFailure(error.toString()));
    }
  }

  @override
  Future<ApiResult<void>> openCv(CvSource source) async {
    final Uri? uri;
    try {
      uri = await _resolveCv(source);
    } catch (error) {
      return Failed<void>(UnknownFailure(error.toString()));
    }
    if (uri == null) {
      return const Failed<void>(
        LinkLaunchFailure('No CV file or URL is configured'),
      );
    }
    if (_isWebPlatform && source.hasAsset && uri.scheme.isEmpty) {
      final filename = source.assetPath.split('/').last;
      return _guard(() => _launcher.download(uri!, filename: filename));
    }
    return _guard(() => _launcher.open(uri!, newTab: true));
  }

  /// Web builds serve bundled assets under `assets/<asset path>`; other
  /// platforms cannot hand an asset to an external viewer, so they need the
  /// hosted copy.
  Future<Uri?> _resolveCv(CvSource source) async {
    if (_isWebPlatform &&
        source.hasAsset &&
        await _cvAssets.exists(source.assetPath)) {
      return Uri.parse('assets/${source.assetPath}');
    }
    if (source.hasExternalUrl) return Uri.tryParse(source.externalUrl.trim());
    return null;
  }

  Future<ApiResult<void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Success<void>(null);
    } on LaunchException catch (error) {
      return Failed<void>(LinkLaunchFailure(error.message));
    } catch (error) {
      return Failed<void>(UnknownFailure(error.toString()));
    }
  }
}
