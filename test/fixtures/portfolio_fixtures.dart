import 'package:athar_portfolio/features/portfolio/domain/entities/contact_channel.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/credential.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/education.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/experience.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/portfolio.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/profile.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/project.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/skill_group.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/store_link.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/stat.dart';

/// Smallest JSON payload the parser accepts — one of every collection.
const String validPortfolioJson = '''
{
  "profile": {
    "name": "Athar Hasan Hosny",
    "shortName": "Athar Hasan",
    "initials": "AH",
    "headline": "Senior Flutter Developer",
    "roles": ["Senior Flutter Developer"],
    "summary": "Builds cross-platform apps.",
    "focus": "Clean Architecture",
    "location": "Cairo, Egypt",
    "availability": "Open to remote roles",
    "email": "athar_h12@yahoo.com",
    "cvAssetPath": "assets/docs/cv.pdf",
    "cvUrl": ""
  },
  "stats": [{ "value": 4, "suffix": "+", "label": "Years of experience" }],
  "experiences": [
    {
      "role": "Senior Mobile Developer",
      "company": "8Com Limited",
      "location": "United Kingdom (Remote)",
      "period": "Feb 2026 — Present",
      "isCurrent": true,
      "highlights": ["Led two Flutter apps"],
      "tech": ["Flutter"]
    }
  ],
  "projects": [
    {
      "id": "legal",
      "name": "Legal Consultation Platform",
      "tagline": "Lawyer & Client apps",
      "company": "8Com Limited",
      "period": "Feb 2026 — Present",
      "mock": "chat",
      "accentHex": "0xFF22D3EE",
      "description": "Dual apps connecting clients with lawyers.",
      "highlights": ["Real-time consultations"],
      "tech": ["Flutter", "Agora"]
    }
  ],
  "skillGroups": [
    { "title": "State Management", "icon": "state", "skills": ["Bloc", "Cubit"] }
  ],
  "credentials": [
    { "title": "Software Engineering", "issuer": "ALX Africa", "period": "2023 — 2024", "note": "" }
  ],
  "education": [
    {
      "degree": "B.Sc. of Commerce",
      "school": "Assiut University",
      "location": "Assiut, Egypt",
      "period": "Jun 2010"
    }
  ],
  "contactChannels": [
    {
      "type": "email",
      "label": "Email",
      "value": "athar_h12@yahoo.com",
      "url": "mailto:athar_h12@yahoo.com"
    }
  ]
}
''';

/// Same shape, but `stats[0].value` is a string — used to prove the parser
/// rejects bad types loudly.
const String malformedTypePortfolioJson = '''
{
  "profile": {
    "name": "Athar", "shortName": "Athar", "initials": "AH",
    "headline": "Dev", "roles": ["Dev"], "summary": "s", "focus": "f",
    "location": "Cairo", "availability": "open", "email": "a@b.com",
    "cvAssetPath": "", "cvUrl": ""
  },
  "stats": [{ "value": "four", "suffix": "+", "label": "Years" }],
  "experiences": [], "projects": [], "skillGroups": [],
  "credentials": [], "education": [], "contactChannels": []
}
''';

/// The profile used by every fixture.
Profile buildFixtureProfile() => const Profile(
      name: 'Athar Hasan Hosny',
      shortName: 'Athar Hasan',
      initials: 'AH',
      headline: 'Senior Flutter Developer',
      roles: <String>['Senior Flutter Developer'],
      summary: 'Builds cross-platform apps.',
      focus: 'Clean Architecture',
      location: 'Cairo, Egypt',
      availability: 'Open to remote roles',
      email: 'athar_h12@yahoo.com',
      cvAssetPath: 'assets/docs/cv.pdf',
      cvUrl: '',
    );

/// A `Portfolio` built in memory, for tests above the data layer.
Portfolio buildPortfolioFixture() {
  return Portfolio(
    profile: buildFixtureProfile(),
    stats: const <Stat>[Stat(value: 4, suffix: '+', label: 'Years of experience')],
    experiences: const <Experience>[
      Experience(
        role: 'Senior Mobile Developer',
        company: '8Com Limited',
        location: 'United Kingdom (Remote)',
        period: 'Feb 2026 — Present',
        isCurrent: true,
        highlights: <String>['Led two Flutter apps'],
        tech: <String>['Flutter'],
      ),
    ],
    projects: const <Project>[
      Project(
        id: 'legal',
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
          StoreLink(
            label: 'Lawyer app',
            store: AppStoreKind.googlePlay,
            url: 'https://play.google.com/store/apps/details?id=com.alguoaizani.lawyer',
          ),
        ],
      ),
    ],
    skillGroups: const <SkillGroup>[
      SkillGroup(
        title: 'State Management',
        icon: SkillIcon.state,
        skills: <String>['Bloc', 'Cubit'],
      ),
    ],
    credentials: const <Credential>[
      Credential(
        title: 'Software Engineering',
        issuer: 'ALX Africa',
        period: '2023 — 2024',
        note: '',
      ),
    ],
    education: const <Education>[
      Education(
        degree: 'B.Sc. of Commerce',
        school: 'Assiut University',
        location: 'Assiut, Egypt',
        period: 'Jun 2010',
      ),
    ],
    contactChannels: const <ContactChannel>[
      ContactChannel(
        type: ContactChannelType.email,
        label: 'Email',
        value: 'athar_h12@yahoo.com',
        url: 'mailto:athar_h12@yahoo.com',
      ),
    ],
  );
}
