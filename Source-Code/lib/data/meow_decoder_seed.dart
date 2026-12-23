import '../models/guide_item.dart';

const List<GuideItem> meowDecoderSeed = <GuideItem>[
  GuideItem(
    id: 'mw_chirp_trill',
    category: GuideCategory.meow,
    title: 'Chirp or Trill ("Mrrp!")',
    summary: 'Short, melodic rolling sound made with a closed mouth.',
    signalCue: 'Upward pitch, bright eyes, upright tail',
    moodOrMeaning:
        'Warm greeting or “follow me!” Mother cats use this to gather kittens; adult cats use it happily with humans.',
    recommendedAction:
        'Respond softly or follow briefly to see what your cat wants to show you (often a sunny spot or food bowl).',
    severity: GuideSeverity.normal,
    tags: <String>['trill', 'chirp', 'greeting', 'happy'],
  ),
  GuideItem(
    id: 'mw_short_greeting',
    category: GuideCategory.meow,
    title: 'Short, Soft Meow',
    summary: 'Quick, single moderate-pitch “mew.”',
    signalCue: 'Approaching you with loose posture',
    moodOrMeaning:
        'Polite hello or simple check-in — “Hey, I’m here” or “Time to play?”',
    recommendedAction:
        'Talk back calmly, offer gentle petting, or toss a favorite soft ball.',
    severity: GuideSeverity.normal,
    tags: <String>['greeting', 'soft', 'social'],
  ),
  GuideItem(
    id: 'mw_content_purr',
    category: GuideCategory.meow,
    title: 'Soft, Rhythmic Purr',
    summary: 'Low, steady vibrating hum during rest or cuddles.',
    signalCue: 'Loose limbs, slow blinking, warm relaxed posture',
    moodOrMeaning:
        'Contentment and relaxation. Often peaks during grooming, cuddling, or settling down for a nap.',
    recommendedAction:
        'Keep interactions calm and gentle; enjoy the bonding time.',
    severity: GuideSeverity.normal,
    tags: <String>['purr', 'calm', 'happy', 'bonding'],
  ),
  GuideItem(
    id: 'mw_chatter',
    category: GuideCategory.meow,
    title: 'Chattering / Chirping at Windows',
    summary: 'Rapid clicking teeth or high squeaky “ek-ek-ek” sounds.',
    signalCue: 'Fixed stare through a window, twitching tail tip',
    moodOrMeaning:
        'Hunting excitement mixed with slight frustration at not being able to reach a bird, squirrel, or bug.',
    recommendedAction:
        'Follow up with a 5-minute wand-toy session so your indoor cat gets to complete the hunt safely.',
    severity: GuideSeverity.normal,
    tags: <String>['chatter', 'hunting', 'window', 'indoor'],
  ),
  GuideItem(
    id: 'mw_silent_meow',
    category: GuideCategory.meow,
    title: 'Silent Meow',
    summary: 'Mouth opens as if meowing with little or no audible sound.',
    signalCue: 'Direct eye contact, calm posture, opening mouth gently',
    moodOrMeaning:
        'Often a subtle, polite request for attention or closeness — though rarely it can accompany throat irritation.',
    recommendedAction:
        'Check if your cat is simply asking for affection or a routine meal.',
    vetFlag:
        'If your normally loud cat suddenly loses their voice for more than 24–48 hours, schedule a vet check.',
    severity: GuideSeverity.normal,
    tags: <String>['silent', 'gentle', 'voice'],
  ),
  GuideItem(
    id: 'mw_long_demanding',
    category: GuideCategory.meow,
    title: 'Long, Drawn-Out Meow',
    summary: 'Persistent, louder meow repeated near doors or bowls.',
    signalCue: 'Pacing near food station, toy drawer, or closed door',
    moodOrMeaning:
        'Clear request or boredom — hungry, wanting dinner early, seeking play, or protesting a closed door.',
    recommendedAction:
        'Check water, meal timing, and litter cleanliness. Use puzzle feeders to prevent boredom-driven begging.',
    severity: GuideSeverity.watch,
    tags: <String>['hungry', 'bored', 'attention', 'routine'],
  ),
  GuideItem(
    id: 'mw_growl',
    category: GuideCategory.meow,
    title: 'Low Growl',
    summary: 'Deep, rumbling continuous throat sound.',
    signalCue: 'Stiff body, lowered head, staring straight ahead',
    moodOrMeaning:
        'Clear boundary warning: “Back off, I feel threatened or stressed.”',
    recommendedAction:
        'Give immediate space and eliminate stressors. Never punish a warning growl.',
    vetFlag:
        'Growling when touched in a specific spot may indicate localized pain or injury.',
    severity: GuideSeverity.watch,
    tags: <String>['growl', 'warning', 'stress', 'boundary'],
  ),
  GuideItem(
    id: 'mw_hiss',
    category: GuideCategory.meow,
    title: 'Hiss or Spit',
    summary: 'Sharp burst of air resembling steam escaping.',
    signalCue: 'Open mouth showing teeth, flattened ears, arched back',
    moodOrMeaning:
        'Fear-based defense — NOT necessarily aggression. Your cat feels cornered or startled.',
    recommendedAction:
        'Step back calmly, stop eye contact, and create an open escape route.',
    severity: GuideSeverity.watch,
    tags: <String>['hiss', 'fear', 'defensive', 'stress'],
  ),
  GuideItem(
    id: 'mw_night_yowl',
    category: GuideCategory.meow,
    title: 'Loud Nighttime Yowling / Howling',
    summary: 'Deep, echoing drawn-out calls, often in hallways at night.',
    signalCue: 'Pacing in dark rooms, carrying toys, or appearing disoriented',
    moodOrMeaning:
        'Can stem from boredom or mating instincts — or in older cats, hearing/vision loss, thyroid issues, or cognitive decline.',
    recommendedAction:
        'Add an evening play-and-feed routine and leave a soft nightlight on for senior cats.',
    vetFlag:
        'New or worsening yowling in adult or senior cats should be evaluated by a vet for hyperthyroidism, blood pressure, or discomfort.',
    severity: GuideSeverity.watch,
    tags: <String>['yowl', 'night', 'senior', 'discomfort'],
  ),
  GuideItem(
    id: 'mw_urgent_cry',
    category: GuideCategory.meow,
    title: 'Sharp, Repeated Distress Cry',
    summary: 'High-pitched yowl or painful cry, especially in the litter box.',
    signalCue: 'Restlessness, hiding, squatting repeatedly, rapid breathing',
    moodOrMeaning:
        'Acute pain, severe fear, or urinary/digestive distress requiring quick attention.',
    recommendedAction:
        'Observe immediately without forcing handling and check the litter box for urine output or blood.',
    vetFlag:
        'Crying out in the litter box — especially for male cats — is a potential urinary blockage emergency. Call a vet right away.',
    severity: GuideSeverity.urgent,
    tags: <String>['urgent', 'pain', 'litter', 'emergency'],
  ),
];
