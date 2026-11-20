import 'package:athar_portfolio/core/error/exceptions.dart';
import 'package:athar_portfolio/core/error/failures.dart';
import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/contact/data/datasources/cv_asset_data_source.dart';
import 'package:athar_portfolio/features/contact/data/datasources/link_launcher_data_source.dart';
import 'package:athar_portfolio/features/contact/data/repositories/contact_repository_impl.dart';
import 'package:athar_portfolio/features/contact/domain/entities/contact_message.dart';
import 'package:athar_portfolio/features/contact/domain/entities/cv_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLauncher extends Mock implements LinkLauncherDataSource {}

class _MockCvAssets extends Mock implements CvAssetDataSource {}

void main() {
  late _MockLauncher launcher;
  late _MockCvAssets cvAssets;

  const message = ContactMessage(
    name: 'Ada Lovelace',
    email: 'ada@analytical.dev',
    message: 'Can we talk about a Flutter build?',
  );

  ContactRepositoryImpl repository({bool isWeb = false}) =>
      ContactRepositoryImpl(
        launcher: launcher,
        cvAssets: cvAssets,
        isWebPlatform: isWeb,
      );

  setUpAll(() => registerFallbackValue(Uri()));

  setUp(() {
    launcher = _MockLauncher();
    cvAssets = _MockCvAssets();
    when(() => launcher.open(any(), newTab: any(named: 'newTab')))
        .thenAnswer((_) async {});
    when(() => launcher.download(any(), filename: any(named: 'filename')))
        .thenAnswer((_) async {});
  });

  group('sendMessage', () {
    test('hands a mailto URI to the launcher', () async {
      final result = await repository().sendMessage(
        message: message,
        recipient: 'athar_h12@yahoo.com',
      );

      final captured = verify(
        () => launcher.open(captureAny(), newTab: any(named: 'newTab')),
      ).captured.single as Uri;

      expect(result, isA<Success<void>>());
      expect(captured.scheme, 'mailto');
      expect(captured.path, 'athar_h12@yahoo.com');
    });

    test('fails without opening anything when no recipient is configured',
        () async {
      final result =
          await repository().sendMessage(message: message, recipient: '  ');

      expect((result as Failed<void>).failure, isA<LinkLaunchFailure>());
      verifyNever(() => launcher.open(any(), newTab: any(named: 'newTab')));
    });

    test('maps a launch refusal to LinkLaunchFailure', () async {
      when(() => launcher.open(any(), newTab: any(named: 'newTab')))
          .thenThrow(const LaunchException('no mail app'));

      final result = await repository().sendMessage(
        message: message,
        recipient: 'athar_h12@yahoo.com',
      );

      expect((result as Failed<void>).failure, isA<LinkLaunchFailure>());
    });
  });

  group('openLink', () {
    test('opens http links in a new tab', () async {
      await repository().openLink('https://github.com/atharhasan');

      verify(
        () => launcher.open(
          Uri.parse('https://github.com/atharhasan'),
          newTab: true,
        ),
      ).called(1);
    });

    test('opens tel links in place', () async {
      await repository().openLink('tel:+201126223833');

      verify(() => launcher.open(Uri.parse('tel:+201126223833'), newTab: false))
          .called(1);
    });

    test('rejects a link without a scheme', () async {
      final result = await repository().openLink('atharhasan.dev');

      expect((result as Failed<void>).failure, isA<LinkLaunchFailure>());
      verifyNever(() => launcher.open(any(), newTab: any(named: 'newTab')));
    });
  });

  group('CV availability', () {
    const bundled = CvSource(assetPath: 'assets/docs/cv.pdf', externalUrl: '');
    const hosted = CvSource(
      assetPath: 'assets/docs/cv.pdf',
      externalUrl: 'https://cdn.dev/cv.pdf',
    );
    const nothing = CvSource(assetPath: '', externalUrl: '');

    test('is available on web when the asset is bundled', () async {
      when(() => cvAssets.exists('assets/docs/cv.pdf'))
          .thenAnswer((_) async => true);

      final result = await repository(isWeb: true).isCvAvailable(bundled);

      expect((result as Success<bool>).data, isTrue);
    });

    test('is unavailable on Android when only a bundled asset exists',
        () async {
      when(() => cvAssets.exists(any())).thenAnswer((_) async => true);

      final result = await repository().isCvAvailable(bundled);

      expect((result as Success<bool>).data, isFalse);
    });

    test('falls back to the hosted URL on Android', () async {
      when(() => cvAssets.exists(any())).thenAnswer((_) async => true);

      final result = await repository().isCvAvailable(hosted);

      expect((result as Success<bool>).data, isTrue);
    });

    test('is unavailable when nothing is configured', () async {
      when(() => cvAssets.exists(any())).thenAnswer((_) async => false);

      final result = await repository(isWeb: true).isCvAvailable(nothing);

      expect((result as Success<bool>).data, isFalse);
    });

    test('openCv downloads the bundled asset with its filename on web',
        () async {
      when(() => cvAssets.exists(any())).thenAnswer((_) async => true);

      await repository(isWeb: true).openCv(bundled);

      verify(
        () => launcher.download(
          Uri.parse('assets/assets/docs/cv.pdf'),
          filename: 'cv.pdf',
        ),
      ).called(1);
    });

    test('openCv fails when there is nothing to open', () async {
      when(() => cvAssets.exists(any())).thenAnswer((_) async => false);

      final result = await repository().openCv(nothing);

      expect((result as Failed<void>).failure, isA<LinkLaunchFailure>());
    });
  });
}
