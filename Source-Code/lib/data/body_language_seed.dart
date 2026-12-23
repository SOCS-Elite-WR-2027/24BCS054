import '../models/guide_item.dart';

const List<GuideItem> bodyLanguageSeed = <GuideItem>[
  GuideItem(
    id: 'bl_upright_tail',
    category: GuideCategory.bodyLanguage,
    title: 'Upright Tail ("Question Mark")',
    summary: 'Tail held straight up with a gentle curl at the tip.',
    signalCue: 'High vertical tail, relaxed ears, soft gaze',
    moodOrMeaning:
        'Friendly, confident, and happy to see you. Often a greeting asking for attention, play, or a treat.',
    recommendedAction:
        'Greet softly, offer a hand for sniffing, or start a short wand-toy play session.',
    severity: GuideSeverity.normal,
    tags: <String>['tail', 'happy', 'greeting', 'confident'],
  ),
  GuideItem(
    id: 'bl_slow_blink',
    category: GuideCategory.bodyLanguage,
    title: 'Slow Blink',
    summary: 'Eyes narrow slowly and close for a moment before opening.',
    signalCue: 'Half-closed relaxed eyelids while facing you',
    moodOrMeaning:
        'Deep trust and affection. Known as a “cat kiss,” showing your cat feels completely safe around you.',
    recommendedAction:
        'Slow-blink back! It reinforces bonding and helps calm anxious or newly adopted cats.',
    severity: GuideSeverity.normal,
    tags: <String>['eyes', 'trust', 'affection', 'calm'],
  ),
  GuideItem(
    id: 'bl_kneading',
    category: GuideCategory.bodyLanguage,
    title: 'Kneading ("Making Biscuits")',
    summary: 'Rhythmically pushing paws in and out against soft surfaces.',
    signalCue: 'Alternating front paws, often paired with purring',
    moodOrMeaning:
        'Comfort and contentment carried over from kittenhood. Also gently marks favorite spots with paw scent glands.',
    recommendedAction:
        'Keep a soft blanket nearby to protect your lap and keep nails trimmed regularly.',
    severity: GuideSeverity.normal,
    tags: <String>['paws', 'comfort', 'relaxed', 'bonding'],
  ),
  GuideItem(
    id: 'bl_head_bunting',
    category: GuideCategory.bodyLanguage,
    title: 'Head Bunting & Cheek Rubbing',
    summary: 'Pressing forehead or cheeks gently against you or furniture.',
    signalCue: 'Firm rub along jawline, forehead, or side of body',
    moodOrMeaning:
        'Bonding and scent-sharing. Your cat is labeling you as part of their safe, trusted family group.',
    recommendedAction:
        'Offer gentle chin or cheek scratches if your cat leans in for more.',
    severity: GuideSeverity.normal,
    tags: <String>['head', 'scent', 'affection', 'social'],
  ),
  GuideItem(
    id: 'bl_belly_exposed',
    category: GuideCategory.bodyLanguage,
    title: 'Belly Roll (Tummy Exposed)',
    summary: 'Rolling onto the back to show the stomach.',
    signalCue: 'Loose limbs, relaxed face, soft tail',
    moodOrMeaning:
        'A sign of trust — NOT always an invitation for a belly rub! Many cats still instinctively guard their stomach.',
    recommendedAction:
        'Try petting the cheeks or under the chin instead of grabbing the belly.',
    severity: GuideSeverity.normal,
    tags: <String>['posture', 'trust', 'play', 'boundary'],
  ),
  GuideItem(
    id: 'bl_tail_flicking',
    category: GuideCategory.bodyLanguage,
    title: 'Rapid Tail Flicking / Thumping',
    summary: 'Sharp side-to-side tail lashes or tapping against the floor.',
    signalCue: 'Fast twitching tail, tense shoulders, pinned ears starting',
    moodOrMeaning:
        'Overstimulation, irritation, or intense focus before pouncing.',
    recommendedAction:
        'Pause petting immediately and give space. If playful, redirect energy onto a kicker toy rather than hands.',
    severity: GuideSeverity.watch,
    tags: <String>['tail', 'warning', 'overstimulated', 'play'],
  ),
  GuideItem(
    id: 'bl_ears_flat',
    category: GuideCategory.bodyLanguage,
    title: 'Flattened ("Airplane") Ears',
    summary: 'Ears pressed sideways or flat back against the head.',
    signalCue: 'Wide pupils, stiff posture, ears tucked low',
    moodOrMeaning:
        'Fear, stress, defensive readiness, or discomfort from noise, handling, or another pet.',
    recommendedAction:
        'Back off quietly, lower the noise level, and ensure your cat has a high perch or hiding box.',
    vetFlag:
        'If ears stay pinned during quiet rest or your cat shakes their head frequently, check for ear mites or infection.',
    severity: GuideSeverity.watch,
    tags: <String>['ears', 'stress', 'fear', 'defensive'],
  ),
  GuideItem(
    id: 'bl_crouched_hiding',
    category: GuideCategory.bodyLanguage,
    title: 'Low Crouch or Sudden Hiding',
    summary: 'Tucked tightly under furniture with tail wrapped closely.',
    signalCue: 'Crouched low, head withdrawn, reluctant to emerge',
    moodOrMeaning:
        'Anxiety, unfamiliar visitors, loud noises — or quietly coping with physical pain.',
    recommendedAction:
        'Speak softly without forcing your cat out. Offer quiet access to water, food, and a calm hideout.',
    vetFlag:
        'Sudden hiding lasting more than 24 hours, especially paired with skipped meals, warrants a vet check.',
    severity: GuideSeverity.watch,
    tags: <String>['posture', 'hiding', 'pain', 'anxiety'],
  ),
  GuideItem(
    id: 'bl_whiskers_forward',
    category: GuideCategory.bodyLanguage,
    title: 'Whiskers Pushed Forward',
    summary: 'Whiskers fanned wide and angled ahead of the face.',
    signalCue: 'Alert upright ears, locked gaze, slight crouch',
    moodOrMeaning:
        'High curiosity or hunting mode — locked onto a toy, window bird, or new smell.',
    recommendedAction:
        'Channel this drive with interactive stalking play followed by a tiny treat “catch.”',
    severity: GuideSeverity.normal,
    tags: <String>['whiskers', 'hunting', 'curious', 'play'],
  ),
  GuideItem(
    id: 'bl_arched_puffed',
    category: GuideCategory.bodyLanguage,
    title: 'Arched Back & Puffed ("Bottle-Brush") Tail',
    summary: 'Spine curved high with fur bristling along back and tail.',
    signalCue: 'Sideways stance, piloerection, dilated pupils',
    moodOrMeaning:
        'High fear or trying to look larger to deter a perceived threat.',
    recommendedAction:
        'Do not pick up or corner your cat. Remove the trigger and let them calm down in a quiet room.',
    severity: GuideSeverity.watch,
    tags: <String>['tail', 'posture', 'fear', 'stress'],
  ),
  GuideItem(
    id: 'bl_tense_purr',
    category: GuideCategory.bodyLanguage,
    title: 'Purring While Tense or Withdrawn',
    summary: 'Steady purring accompanied by hunched posture or squinting.',
    signalCue: 'Tight body, tucked paws, reluctant to move, rapid breathing',
    moodOrMeaning:
        'Self-soothing. Cats also purr when stressed, injured, or in pain — not solely when happy.',
    recommendedAction:
        'Check appetite, litter habits, and movement carefully rather than assuming contentment.',
    vetFlag:
        'Seek veterinary advice if tense purring pairs with labored breathing, lethargy, or refusal to eat.',
    severity: GuideSeverity.urgent,
    tags: <String>['purr', 'pain', 'stress', 'illness'],
  ),
  GuideItem(
    id: 'bl_open_mouth_pant',
    category: GuideCategory.bodyLanguage,
    title: 'Open-Mouth Breathing / Panting',
    summary: 'Breathing heavily with the mouth open like a dog.',
    signalCue: 'Rapid chest heaving, tongue visible, neck extended',
    moodOrMeaning:
        'Unlike dogs, panting in cats usually signals overheating, severe stress, or heart/respiratory distress.',
    recommendedAction:
        'Stop play immediately, move your cat to a cool quiet area, and observe breathing closely.',
    vetFlag:
        'Open-mouth breathing at rest or lasting more than a minute is a medical emergency — contact a vet immediately.',
    severity: GuideSeverity.urgent,
    tags: <String>['breathing', 'emergency', 'heat', 'urgent'],
  ),
];
