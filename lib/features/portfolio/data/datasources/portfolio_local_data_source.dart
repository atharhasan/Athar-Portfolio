import 'dart:convert';

import 'package:athar_portfolio/core/constants/app_assets.dart';
import 'package:athar_portfolio/core/error/exceptions.dart';
import 'package:athar_portfolio/features/portfolio/data/models/portfolio_model.dart';
import 'package:flutter/services.dart';

abstract interface class PortfolioLocalDataSource {
  /// Throws [AssetException] when the bundle entry is missing and
  /// [ParsingException] when its contents do not match the expected shape.
  Future<PortfolioModel> loadPortfolio();
}

class PortfolioLocalDataSourceImpl implements PortfolioLocalDataSource {
  const PortfolioLocalDataSourceImpl({required AssetBundle bundle}) : _bundle = bundle;

  final AssetBundle _bundle;

  @override
  Future<PortfolioModel> loadPortfolio() async {
    final String raw;
    try {
      raw = await _bundle.loadString(AppAssets.portfolioData);
    } catch (error) {
      throw AssetException('Could not read ${AppAssets.portfolioData}: $error');
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (error) {
      throw ParsingException('${AppAssets.portfolioData} is not valid JSON: ${error.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw ParsingException(
        'Expected a JSON object at the root of ${AppAssets.portfolioData}, '
        'got ${decoded.runtimeType}',
      );
    }

    return PortfolioModel.fromJson(decoded);
  }
}
