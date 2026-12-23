/// Core BoundaryBuddy practice categories.
enum ScenarioCategory {
  sayingNo(
    id: 'saying_no',
    title: 'Saying No',
    subtitle: 'Decline requests clearly without guilt or over-explaining.',
    scenarioCount: 4,
  ),
  askingForHelp(
    id: 'asking_for_help',
    title: 'Asking for Help',
    subtitle: 'Speak up early and ask directly for what you need.',
    scenarioCount: 3,
  ),
  handlingPushyPeople(
    id: 'handling_pushy_people',
    title: 'Handling Pushy People',
    subtitle: 'Hold your boundary calmly when someone keeps pressing.',
    scenarioCount: 4,
  );

  const ScenarioCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.scenarioCount,
  });

  final String id;
  final String title;
  final String subtitle;
  final int scenarioCount;
}
