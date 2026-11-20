import 'package:athar_portfolio/features/portfolio/domain/entities/project.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/mocks/chat_consultation_mock.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/mocks/ride_map_mock.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/mocks/salon_booking_mock.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/mocks/stores_shopping_mock.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/mocks/trip_planner_mock.dart';
import 'package:flutter/widgets.dart';

/// Turns the domain's [ProjectMock] enum into the animation that illustrates
/// it. The mapping lives here so the domain never references widgets.
class ProjectMockView extends StatelessWidget {
  const ProjectMockView({required this.mock, required this.accent, super.key});

  final ProjectMock mock;
  final Color accent;

  @override
  Widget build(BuildContext context) => switch (mock) {
        ProjectMock.chat => ChatConsultationMock(accent: accent),
        ProjectMock.map => RideMapMock(accent: accent),
        ProjectMock.trip => TripPlannerMock(accent: accent),
        ProjectMock.booking => SalonBookingMock(accent: accent),
        ProjectMock.shop => StoresShoppingMock(accent: accent),
      };
}
