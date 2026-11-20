import 'dart:io';

import 'package:athar_portfolio/core/constants/app_assets.dart';
import 'package:athar_portfolio/core/error/exceptions.dart';
import 'package:athar_portfolio/features/portfolio/data/datasources/portfolio_local_data_source.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/project.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/store_link.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/portfolio_fixtures.dart';
import '../../../helpers/fake_asset_bundle.dart';

void main() {
  PortfolioLocalDataSourceImpl dataSourceWith(String? payload) {
    return PortfolioLocalDataSourceImpl(
      bundle: FakeAssetBundle(<String, String>{
        if (payload != null) AppAssets.portfolioData: payload,
      }),
    );
  }

  test('parses a valid payload into a portfolio model', () async {
    final portfolio = await dataSourceWith(validPortfolioJson).loadPortfolio();

    expect(portfolio.profile.name, 'Athar Hasan Hosny');
    expect(portfolio.experiences.single.company, '8Com Limited');
    expect(portfolio.projects.single.accentArgb, 0xFF22D3EE);
  });

  test('treats a project without storeLinks as unpublished', () async {
    // Ride Unity has no listing to link to; the field must stay optional.
    final portfolio = await dataSourceWith(validPortfolioJson).loadPortfolio();

    expect(portfolio.projects.single.storeLinks, isEmpty);
    expect(portfolio.projects.single.isPublished, isFalse);
  });

  test('throws AssetException when the asset is missing', () {
    expect(
      () => dataSourceWith(null).loadPortfolio(),
      throwsA(isA<AssetException>()),
    );
  });

  test('throws ParsingException when the payload is not valid JSON', () {
    expect(
      () => dataSourceWith('{ not json').loadPortfolio(),
      throwsA(isA<ParsingException>()),
    );
  });

  test('throws ParsingException when the root is not an object', () {
    expect(
      () => dataSourceWith('[1, 2, 3]').loadPortfolio(),
      throwsA(isA<ParsingException>()),
    );
  });

  test('throws ParsingException naming the field when a type is wrong', () {
    expect(
      () => dataSourceWith(malformedTypePortfolioJson).loadPortfolio(),
      throwsA(
        isA<ParsingException>().having(
          (exception) => exception.message,
          'message',
          contains('value'),
        ),
      ),
    );
  });

  test('the content shipped in assets/data parses', () async {
    // Guards against a typo in the real portfolio content reaching production.
    final raw = await File(AppAssets.portfolioData).readAsString();
    final portfolio = await dataSourceWith(raw).loadPortfolio();

    expect(portfolio.experiences, isNotEmpty);
    expect(portfolio.projects, isNotEmpty);
    expect(portfolio.skillGroups, isNotEmpty);
    expect(portfolio.contactChannels, isNotEmpty);
    expect(portfolio.profile.roles, isNotEmpty);
  });

  test('the configured CV file is actually in the repo', () async {
    // A renamed or missing PDF silently hides the hero's download button;
    // this fails loudly instead.
    final raw = await File(AppAssets.portfolioData).readAsString();
    final portfolio = await dataSourceWith(raw).loadPortfolio();
    final cvPath = portfolio.profile.cvAssetPath;

    expect(cvPath, isNotEmpty);
    expect(
      File(cvPath).existsSync(),
      isTrue,
      reason:
          'profile.cvAssetPath points at "$cvPath", which is not in the repo',
    );
  });

  test('the shipped store links are complete and well formed', () async {
    final raw = await File(AppAssets.portfolioData).readAsString();
    final portfolio = await dataSourceWith(raw).loadPortfolio();

    final published =
        portfolio.projects.where((project) => project.isPublished);
    expect(published, isNotEmpty);

    for (final project in published) {
      for (final link in project.storeLinks) {
        final uri = Uri.parse(link.url);
        expect(uri.scheme, 'https', reason: '${project.name}: ${link.label}');
        expect(
          uri.host,
          anyOf('play.google.com', 'apps.apple.com'),
          reason: '${project.name}: ${link.label}',
        );
        expect(link.label, isNotEmpty);
      }
    }

    // The LegalTech platform now lists both lawyer and client apps on both stores.
    final legal = portfolio.projects
        .firstWhere((project) => project.id == 'legal_consultation');
    expect(legal.storeLinks.length, 4);
    expect(legal.isOnAppStore, isTrue);
    expect(
      legal.storeLinks.any((link) => link.store == AppStoreKind.googlePlay),
      isTrue,
    );
    expect(
      legal.storeLinks.any(
        (link) =>
            link.label == 'Client · App Store' &&
            link.store == AppStoreKind.appStore &&
            Uri.parse(link.url).pathSegments.last == 'id6790777158',
      ),
      isTrue,
    );

    final trip =
        portfolio.projects.firstWhere((project) => project.id == 'aitripmate');
    expect(trip.isOnAppStore, isTrue);

    final stores = portfolio.projects
        .firstWhere((project) => project.id == 'eightcom_stores');
    expect(stores.mock, ProjectMock.shop);
    expect(stores.storeLinks.single.store, AppStoreKind.googlePlay);
    expect(stores.storeLinks.single.url, contains('com.eightcomstores.beauty'));
    expect(stores.isOnAppStore, isFalse);
  });
}
