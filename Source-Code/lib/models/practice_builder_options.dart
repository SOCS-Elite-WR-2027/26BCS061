import 'scenario_category.dart';

/// Everyday settings available for building a personal practice session.
enum PracticeSetting {
  workplace(
    id: 'workplace',
    label: 'Workplace',
    description: 'Shifts, deadlines, team requests, and meetings.',
    defaultPartnerName: 'Alex',
    defaultCategory: ScenarioCategory.sayingNo,
  ),
  classroom(
    id: 'classroom',
    label: 'Classroom',
    description: 'Assignments, group projects, and talking with teachers.',
    defaultPartnerName: 'Prof. Rivera',
    defaultCategory: ScenarioCategory.askingForHelp,
  ),
  friendship(
    id: 'friendship',
    label: 'Friendship',
    description: 'Plans, favours, and honest conversations with friends.',
    defaultPartnerName: 'Priya',
    defaultCategory: ScenarioCategory.sayingNo,
  ),
  family(
    id: 'family',
    label: 'Family',
    description: 'Personal time, help, and repeated requests at home.',
    defaultPartnerName: 'Casey',
    defaultCategory: ScenarioCategory.handlingPushyPeople,
  ),
  community(
    id: 'community',
    label: 'Community',
    description: 'Clubs, volunteering, and local group activities.',
    defaultPartnerName: 'Robin',
    defaultCategory: ScenarioCategory.askingForHelp,
  );

  const PracticeSetting({
    required this.id,
    required this.label,
    required this.description,
    required this.defaultPartnerName,
    required this.defaultCategory,
  });

  final String id;
  final String label;
  final String description;
  final String defaultPartnerName;
  final ScenarioCategory defaultCategory;
}
