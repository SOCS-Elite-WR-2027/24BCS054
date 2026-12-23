import '../models/enrichment_idea.dart';

const List<EnrichmentIdea> enrichmentSeed = <EnrichmentIdea>[
  // --- Food Puzzles ---
  EnrichmentIdea(
    id: 'diy_cardboard_maze',
    title: 'Cardboard Treat Maze',
    summary: 'Turn a shoebox lid and paper rolls into a slow-foraging puzzle.',
    category: EnrichmentCategory.foodPuzzle,
    difficulty: EnrichmentDifficulty.easy,
    energyLevel: EnrichmentEnergy.calm,
    durationMinutes: 10,
    materials: <String>[
      'Clean cardboard shoebox or shallow lid',
      '4–6 empty toilet-paper rolls',
      'Non-toxic glue stick or paper tape',
      'Dry kibble or small crunchy treats',
    ],
    steps: <String>[
      'Cut 2–3 rolls in half lengthwise to create short walls and ramps.',
      'Arrange rolls upright and flat inside the box lid with gaps wide enough for a paw.',
      'Secure the base pieces lightly with paper tape so they do not tip immediately.',
      'Drop a few treats inside the tubes and corners, then let your cat sniff and scoop them out.',
    ],
    safetyTip:
        'Remove loose tape scraps before play and replace the cardboard once it gets chewed or damp.',
  ),
  EnrichmentIdea(
    id: 'diy_roll_pyramid',
    title: 'Toilet-Roll Pyramid Feeder',
    summary: 'A tilted foraging tower that challenges clever paws to fish out kibble.',
    category: EnrichmentCategory.foodPuzzle,
    difficulty: EnrichmentDifficulty.medium,
    energyLevel: EnrichmentEnergy.moderate,
    durationMinutes: 15,
    materials: <String>[
      '6–10 empty cardboard rolls',
      'Sturdy base box (optional for stability)',
      'Scissors',
      'Paper masking tape or non-toxic white glue',
    ],
    steps: <String>[
      'Stack 4 rolls side-by-side as the bottom row, then 3, then 2, then 1 on top.',
      'Tape the outer edges together securely or wedge the stack inside a shallow box.',
      'Optionally trim a few rolls shorter so your cat can reach different depths.',
      'Hide treats in the middle and lower rolls first while your cat learns the game.',
    ],
    safetyTip:
        'Keep scissors out of reach and discard any torn cardboard strips your cat tries to swallow.',
  ),
  EnrichmentIdea(
    id: 'diy_muffin_tin_forage',
    title: 'Muffin-Tin Foraging Game',
    summary: 'Hide kibble beneath crumpled paper balls inside a muffin pan.',
    category: EnrichmentCategory.foodPuzzle,
    difficulty: EnrichmentDifficulty.easy,
    energyLevel: EnrichmentEnergy.calm,
    durationMinutes: 5,
    materials: <String>[
      'Clean 6- or 12-cup muffin tin',
      '6–12 loosely crumpled plain paper balls or large ping-pong balls',
      'Favorite dry treats or regular kibble',
    ],
    steps: <String>[
      'Place 1–2 pieces of kibble in half of the muffin cups.',
      'Set a crumpled paper ball or ping-pong ball gently over every cup.',
      'Set the tray on a non-slip mat or rug at floor level.',
      'Cheer softly as your cat nudges and bats the covers aside to find dinner.',
    ],
    safetyTip:
        'Use balls far too large to swallow and choose plain unbleached paper without staples or glossy ink.',
  ),

  // --- Chase Toys ---
  EnrichmentIdea(
    id: 'diy_paper_soccer',
    title: 'Crumpled Paper Soccer',
    summary: 'A noisy, ultra-light ball for hallway sprints and goalie pounces.',
    category: EnrichmentCategory.chaseToy,
    difficulty: EnrichmentDifficulty.easy,
    energyLevel: EnrichmentEnergy.high,
    durationMinutes: 2,
    materials: <String>[
      '1 sheet of plain packing paper or clean scrap paper',
      'Optional pinch of dried catnip tucked inside',
    ],
    steps: <String>[
      'Fold a light pinch of catnip into the center of the sheet if your cat enjoys it.',
      'Crumple tightly into a walnut-to-golf-ball-sized sphere.',
      'Toss it down a clear hallway or bounce it gently off a wall.',
      'End the session with a tiny treat so your cat completes the “catch.”',
    ],
    safetyTip:
        'Avoid foil, plastic wrap, or glossy receipts that shred easily or irritate gums.',
  ),
  EnrichmentIdea(
    id: 'diy_safe_wand',
    title: 'Fleece-Strip Wand Chaser',
    summary: 'Swap frayed string toys for a wide, sturdy DIY fleece teaser.',
    category: EnrichmentCategory.chaseToy,
    difficulty: EnrichmentDifficulty.medium,
    energyLevel: EnrichmentEnergy.high,
    durationMinutes: 12,
    materials: <String>[
      'Smooth wooden dowel or sturdy cardboard tube handle',
      'Wide strip of soft fleece fabric (about 2–3 cm wide)',
      'Scissors',
    ],
    steps: <String>[
      'Cut a long fleece strip roughly 50–60 cm long and 2.5 cm wide.',
      'Tie one end tightly around the tip of the dowel with a double knot.',
      'Cut 2 short vertical slits into the trailing end so it flutters like a prey tail.',
      'Drag it along the floor in erratic bursts, hiding it behind cushions for stalking play.',
    ],
    safetyTip:
        'Always put wand toys away in a closed drawer after supervised play — never leave strings out unattended.',
  ),
  EnrichmentIdea(
    id: 'diy_sock_kicker',
    title: 'Crinkle-Sock Kicker Toy',
    summary: 'A soft bunny-kick pillow made from a single spare cotton sock.',
    category: EnrichmentCategory.chaseToy,
    difficulty: EnrichmentDifficulty.easy,
    energyLevel: EnrichmentEnergy.high,
    durationMinutes: 8,
    materials: <String>[
      '1 clean, thick adult cotton sock (no holes)',
      'Handful of crumpled plain kraft paper for crinkle sound',
      '1–2 teaspoons dried catnip or silvervine (optional)',
    ],
    steps: <String>[
      'Stuff the toe and foot of the sock with crumpled kraft paper until plump and squishy.',
      'Add a sprinkle of dried catnip near the middle if desired.',
      'Tie a firm double knot at the ankle cuff so no filling can escape.',
      'Toss it near your cat’s paws to redirect biting or hand-scratching onto the kicker.',
    ],
    safetyTip:
        'Skip rubber bands, bells, or plastic bags inside; inspect seams weekly and re-tie or replace if frayed.',
  ),

  // --- Climbing & Hiding ---
  EnrichmentIdea(
    id: 'diy_shoebox_castle',
    title: 'Two-Room Cardboard Hideout',
    summary: 'Link two sturdy delivery boxes for cozy ambush-and-nap zones.',
    category: EnrichmentCategory.climbingHiding,
    difficulty: EnrichmentDifficulty.medium,
    energyLevel: EnrichmentEnergy.moderate,
    durationMinutes: 15,
    materials: <String>[
      '2 medium sturdy cardboard boxes',
      'Box cutter or heavy scissors (adult use only)',
      'Wide paper masking tape',
      'Soft folded towel or blanket',
    ],
    steps: <String>[
      'Remove all packing staples, plastic tape, and loose foam peanuts.',
      'Cut a cat-sized arched doorway on one side and a small paw-peek window on another.',
      'Tape the two boxes side-by-side (or stack only if securely braced against a wall).',
      'Line the floor with a familiar blanket so it immediately feels safe and cozy.',
    ],
    safetyTip:
        'Never stack tall boxes free-standing where jumping could topple them onto your cat.',
  ),
  EnrichmentIdea(
    id: 'diy_blanket_tunnel',
    title: 'Chair & Blanket Tunnel',
    summary: 'Drape a light sheet over two dining chairs for an instant stalking cave.',
    category: EnrichmentCategory.climbingHiding,
    difficulty: EnrichmentDifficulty.easy,
    energyLevel: EnrichmentEnergy.moderate,
    durationMinutes: 3,
    materials: <String>[
      '2 sturdy dining chairs facing away or spaced apart',
      '1 lightweight breathable cotton sheet or throw',
      'A favorite ball or wand toy',
    ],
    steps: <String>[
      'Set the chairs roughly 60–90 cm apart on a non-slip rug.',
      'Drape the sheet evenly across the seat backs leaving both ends wide open.',
      'Roll a ball slowly through the tunnel or peek a toy around the edge.',
      'Leave it up for an hour as a calm low-stress retreat.',
    ],
    safetyTip:
        'Avoid heavy blankets or unstable chairs, and keep all cords/tassels tucked out of reach.',
  ),
  EnrichmentIdea(
    id: 'diy_window_perch_setup',
    title: 'Window “Cat TV” Station',
    summary: 'Arrange an existing chair or ottoman safely by a sunny window.',
    category: EnrichmentCategory.climbingHiding,
    difficulty: EnrichmentDifficulty.easy,
    energyLevel: EnrichmentEnergy.calm,
    durationMinutes: 5,
    materials: <String>[
      'Sturdy existing chair, ottoman, or low shelf',
      'Non-slip mat or folded fleece blanket',
      'Clear secure window latch/screen',
    ],
    steps: <String>[
      'Slide a stable perch near a window with daylight and views of trees or passing movement.',
      'Anchor a folded blanket on top with a non-slip liner underneath.',
      'Tie window blind cords completely high and out of reach.',
      'Follow intense bird-chattering sessions with 5 minutes of active toy play to relieve frustration.',
    ],
    safetyTip:
        'Keep windows latched or reinforced with pet-safe screens and remove looped blind cords completely.',
  ),

  // --- Sensory ---
  EnrichmentIdea(
    id: 'diy_paper_scent_box',
    title: 'Outdoor-Scent Discovery Box',
    summary: 'Swap in safe, fresh outdoor textures for nose-first indoor enrichment.',
    category: EnrichmentCategory.sensory,
    difficulty: EnrichmentDifficulty.easy,
    energyLevel: EnrichmentEnergy.calm,
    durationMinutes: 5,
    materials: <String>[
      'Shallow cardboard box or tray',
      'A few clean, pesticide-free dry leaves or crumpled kraft paper',
      '2–3 crunchy treats buried underneath',
    ],
    steps: <String>[
      'Fill the shallow tray loosely with crinkled brown paper.',
      'Add a couple of dry maple/oak leaves (only from a known pesticide-free spot) or a fresh herb sprig.',
      'Sprinkle a few dry treats so your cat smells and digs through the textures.',
      'Put the box away after 15 minutes so it stays novel next time.',
    ],
    safetyTip:
        'Never include lilies, eucalyptus, essential oils, or treated garden leaves — many plants are toxic to cats.',
  ),
  EnrichmentIdea(
    id: 'diy_ice_cube_bowl',
    title: 'Ice-Cube Batting Bowl',
    summary: 'A cooling splash-and-paw game that also encourages extra hydration.',
    category: EnrichmentCategory.sensory,
    difficulty: EnrichmentDifficulty.easy,
    energyLevel: EnrichmentEnergy.moderate,
    durationMinutes: 3,
    materials: <String>[
      'Wide shallow ceramic bowl or pie dish',
      'Large bath towel placed underneath',
      '2–3 plain water ice cubes',
    ],
    steps: <String>[
      'Lay the towel down in a tile or easy-wipe area.',
      'Fill the shallow dish with a thin layer of cool fresh water.',
      'Float 2–3 ice cubes on top and tap one gently to catch your cat’s eye.',
      'Replace with fresh room-temperature water afterward so drinking stays inviting.',
    ],
    safetyTip:
        'Skip food dyes or salted broths; monitor floor puddles so neither you nor your cat slips.',
  ),
  EnrichmentIdea(
    id: 'diy_cat_grass_station',
    title: 'Indoor Safe-Grass Sniff Corner',
    summary: 'Grow a small pot of pet-safe oat or wheatgrass for gentle grazing.',
    category: EnrichmentCategory.sensory,
    difficulty: EnrichmentDifficulty.medium,
    energyLevel: EnrichmentEnergy.calm,
    durationMinutes: 10,
    materials: <String>[
      'Heavy wide ceramic pot (tip-resistant)',
      'Organic potting soil (no chemical fertilizers)',
      'Pet-safe oat, wheat, or barley grass seeds',
    ],
    steps: <String>[
      'Fill the wide pot 3/4 full with moist soil and scatter seeds evenly across the top.',
      'Lightly cover with a thin layer of soil and place in bright indirect sunlight.',
      'Keep soil lightly damp until sprouts reach about 8–10 cm (usually 5–7 days).',
      'Offer supervised nibbling sessions and trim yellowing tips as needed.',
    ],
    safetyTip:
        'Only use certified cat-safe grass seeds and keep soil completely free of fertilizer beads or pesticides.',
  ),
];
