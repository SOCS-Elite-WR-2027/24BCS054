import '../models/guide_item.dart';

const List<GuideItem> litterHabitsSeed = <GuideItem>[
  GuideItem(
    id: 'lt_normal_clumps',
    category: GuideCategory.litter,
    title: 'Steady, Well-Formed Clumps',
    summary: 'Consistent daily urine clumps and firm, log-shaped stools.',
    signalCue: 'Roughly 2–4 urine visits and 1–2 stools per day',
    moodOrMeaning:
        'Healthy baseline digestion and hydration for most adult indoor cats.',
    recommendedAction:
        'Scoop once or twice daily and log your cat’s usual count so future shifts stand out early.',
    severity: GuideSeverity.normal,
    tags: <String>['normal', 'healthy', 'baseline', 'clumps'],
  ),
  GuideItem(
    id: 'lt_clean_burying',
    category: GuideCategory.litter,
    title: 'Prompt Burying & Calm Exit',
    summary: 'Enters, digs briefly, eliminates comfortably, covers, and leaves.',
    signalCue: 'Relaxed posture, no vocalizing, minimal lingering',
    moodOrMeaning:
        'Your cat feels comfortable with the box size, litter texture, and quiet location.',
    recommendedAction:
        'Keep the box clean, unscented, and in a low-traffic spot (general rule: 1 box per cat plus 1 extra).',
    severity: GuideSeverity.normal,
    tags: <String>['normal', 'comfort', 'setup', 'burying'],
  ),
  GuideItem(
    id: 'lt_soft_stool',
    category: GuideCategory.litter,
    title: 'Soft Stool or Loose Diarrhea',
    summary: 'Unformed, mushy, or watery stools inside the box.',
    signalCue: 'Sticks to litter/fur, stronger odor, possibly more frequent trips',
    moodOrMeaning:
        'Often triggered by sudden diet switches, treats, hairballs, stress, or mild gut upset — sometimes parasites or infection.',
    recommendedAction:
        'Ensure fresh water is available, avoid new treats, and note any recent food changes in your tracker.',
    vetFlag:
        'Contact a vet if diarrhea persists over 48 hours, contains blood, or pairs with vomiting or low energy.',
    severity: GuideSeverity.watch,
    tags: <String>['stool', 'diarrhea', 'digestion', 'diet'],
  ),
  GuideItem(
    id: 'lt_hard_small_stool',
    category: GuideCategory.litter,
    title: 'Hard, Dry, Small Stools',
    summary: 'Marble-like dry pellets or going 48+ hours between stools.',
    signalCue: 'Extra digging, smaller clumps, dry texture',
    moodOrMeaning:
        'Possible mild dehydration, low fiber, hairball buildup, or early constipation.',
    recommendedAction:
        'Encourage hydration with a water fountain or wet food, and brush regularly to cut down swallowed fur.',
    vetFlag:
        'Check with a vet if your cat skips bowel movements for more than 48–72 hours or appears uncomfortable.',
    severity: GuideSeverity.watch,
    tags: <String>['constipation', 'hydration', 'stool', 'dry'],
  ),
  GuideItem(
    id: 'lt_outside_box',
    category: GuideCategory.litter,
    title: 'Going Outside the Litter Box',
    summary: 'Urinating or defecating on rugs, beds, or near the box.',
    signalCue: 'Avoiding the box suddenly despite clean habits before',
    moodOrMeaning:
        'Rarely “spite.” Usually caused by a dirty/covered box, stress from household changes, arthritis, or urinary discomfort.',
    recommendedAction:
        'Clean spots with an enzyme cleaner, add an open low-entry box, and review recent routine changes.',
    vetFlag:
        'Always rule out urinary tract infection, crystals, or joint pain with a vet before assuming it is purely behavioral.',
    severity: GuideSeverity.watch,
    tags: <String>['avoidance', 'stress', 'uti', 'behavior'],
  ),
  GuideItem(
    id: 'lt_frequent_small',
    category: GuideCategory.litter,
    title: 'Frequent Trips with Tiny Clumps',
    summary: 'Visiting the box far more often than usual for very small drops.',
    signalCue: 'Repeated back-to-back trips, licking hindquarters',
    moodOrMeaning:
        'Classic sign of bladder irritation, UTI, feline idiopathic cystitis (stress-linked), or crystals.',
    recommendedAction:
        'Log every trip closely and verify whether urine is actually passing each time.',
    vetFlag:
        'Schedule a prompt vet visit — bladder inflammation is painful and can worsen quickly into a blockage.',
    severity: GuideSeverity.watch,
    tags: <String>['frequent', 'bladder', 'uti', 'urine'],
  ),
  GuideItem(
    id: 'lt_large_clumps',
    category: GuideCategory.litter,
    title: 'Unusually Large Clumps & Thirst',
    summary: 'Bigger, heavier urine clumps alongside noticeably emptier water bowls.',
    signalCue: 'Increased drinking plus more urine volume over several days',
    moodOrMeaning:
        'Can indicate early kidney changes, diabetes, or thyroid imbalance — especially in middle-aged and senior cats.',
    recommendedAction:
        'Track water refills and daily litter count for a few days so you have clear facts to share.',
    vetFlag:
        'Sustained extra thirst and large urine output warrants routine blood and urine lab work with your vet.',
    severity: GuideSeverity.watch,
    tags: <String>['thirst', 'volume', 'kidney', 'senior'],
  ),
  GuideItem(
    id: 'lt_straining',
    category: GuideCategory.litter,
    title: 'Straining with Little or No Output',
    summary: 'Squatting repeatedly with effort, crying, or producing nothing.',
    signalCue: 'Tense back, repeated trips every few minutes, vocalizing',
    moodOrMeaning:
        'Potential urinary obstruction (life-threatening, especially in male cats) or severe constipation.',
    recommendedAction:
        'Do NOT wait to see if it passes overnight. Check immediately for wet clumps and keep your cat calm.',
    vetFlag:
        'EMERGENCY: Contact an emergency veterinarian right away if your cat strains without passing urine.',
    severity: GuideSeverity.urgent,
    tags: <String>['straining', 'emergency', 'blockage', 'urgent'],
  ),
  GuideItem(
    id: 'lt_blood',
    category: GuideCategory.litter,
    title: 'Pink, Red, or Dark Blood in Litter',
    summary: 'Visible blood tinting urine clumps or streaked in stool.',
    signalCue: 'Pinkish/red clumps, dark tarry stool, or spotting on white litter',
    moodOrMeaning:
        'Possible urinary tract infection, bladder stones/crystals, inflammation, or gastrointestinal bleeding.',
    recommendedAction:
        'Take a quick photo for your vet (do not dispose of the evidence before noting details) and log the time.',
    vetFlag:
        'Contact a veterinarian promptly the same day — immediately if paired with straining, vomiting, or lethargy.',
    severity: GuideSeverity.urgent,
    tags: <String>['blood', 'urgent', 'uti', 'emergency'],
  ),
  GuideItem(
    id: 'lt_no_output_24h',
    category: GuideCategory.litter,
    title: 'No Urine Output for 24+ Hours',
    summary: 'Zero urine clumps in the box over a full day or longer.',
    signalCue: 'Empty dry box, lethargy, hiding, or vomiting',
    moodOrMeaning:
        'Severe dehydration, urinary obstruction, or acute kidney distress.',
    recommendedAction:
        'Double-check around the home for hidden spots, then seek veterinary guidance right away.',
    vetFlag:
        'URGENT: Going 24–36 hours without urinating requires immediate veterinary evaluation.',
    severity: GuideSeverity.urgent,
    tags: <String>['no-output', 'urgent', 'blockage', 'emergency'],
  ),
];
