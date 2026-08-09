import 'package:athar_portfolio/core/theme/app_theme.dart';
import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/contact/domain/usecases/open_external_link.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/contact_links_cubit.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/project.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/store_link.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/project_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockOpenExternalLink extends Mock implements OpenExternalLink {}

void main() {
  const lawyerUrl = 'https://play.google.com/store/apps/details?id=com.alguoaizani.lawyer';
  const clientUrl = 'https://play.google.com/store/apps/details?id=com.alguoaizani.client';

  const published = Project(
    id: 'legal_consultation',
    name: 'Legal Consultation Platform',
    tagline: 'Lawyer & Client apps',
    company: '8Com Limited',
    period: 'Feb 2026 — Present',
    mock: ProjectMock.chat,
    accentArgb: 0xFF22D3EE,
    description: 'Dual apps connecting clients with lawyers.',
    highlights: <String>['Real-time consultations'],
    tech: <String>['Flutter', 'Agora'],
    storeLinks: <StoreLink>[
      StoreLink(label: 'Lawyer app', store: AppStoreKind.googlePlay, url: lawyerUrl),
      StoreLink(label: 'Client app', store: AppStoreKind.googlePlay, url: clientUrl),
    ],
  );

  const unpublished = Project(
    id: 'ride_unity',
    name: 'Ride Unity',
    tagline: 'Multi-role transportation platform',
    company: 'SalamDev',
    period: 'Apr 2024 — Mar 2025',
    mock: ProjectMock.map,
    accentArgb: 0xFF8B5CF6,
    description: 'A transportation platform with live tracking.',
    highlights: <String>['Live tracking'],
    tech: <String>['Flutter'],
    storeLinks: <StoreLink>[],
  );

  late _MockOpenExternalLink openExternalLink;

  setUp(() {
    openExternalLink = _MockOpenExternalLink();
    when(() => openExternalLink(any()))
        .thenAnswer((_) async => const Success<void>(null));
  });

  /// Opens the sheet the way the carousel does — through a modal route, which
  /// is the part that can silently lose the cubit.
  Future<void> openSheet(WidgetTester tester, Project project) async {
    tester.view
      ..physicalSize = const Size(1440, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: BlocProvider<ContactLinksCubit>(
          create: (_) => ContactLinksCubit(openExternalLink: openExternalLink),
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showProjectDetail(context, project),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('lists every store listing for a published project', (tester) async {
    await openSheet(tester, published);

    expect(find.text('AVAILABLE ON'), findsOneWidget);
    expect(find.text('Lawyer app'), findsOneWidget);
    expect(find.text('Client app'), findsOneWidget);
  });

  testWidgets('launches the tapped listing', (tester) async {
    await openSheet(tester, published);

    await tester.tap(find.text('Client app'));
    await tester.pumpAndSettle();

    verify(() => openExternalLink(clientUrl)).called(1);
    verifyNever(() => openExternalLink(lawyerUrl));
  });

  testWidgets('omits the section for a project with no listing', (tester) async {
    await openSheet(tester, unpublished);

    expect(find.text('Ride Unity'), findsOneWidget);
    expect(find.text('AVAILABLE ON'), findsNothing);
  });
}
