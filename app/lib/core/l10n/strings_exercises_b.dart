import 'app_locale.dart';

/// Localized coaching text for seeded exercises ex-051..ex-100.
/// Persian is the seed source, so [AppLanguage.fa] returns null and
/// callers fall back to the seed text.
class ExerciseTextB {
  const ExerciseTextB({
    required this.steps,
    required this.formTips,
    required this.commonMistakes,
  });
  final List<String> steps;
  final List<String> formTips;
  final List<String> commonMistakes;
}

ExerciseTextB? exerciseTextB(String id, AppLanguage language) {
  if (language == AppLanguage.fa) return null;
  return _byLanguage[language]?[id];
}

/// Arabic display names for ex-051..ex-100.
const Map<String, String> exerciseNamesArB = {
  'ex-051': 'ثني الذراع على مقعد بريتشر',
  'ex-052': 'ثني الذراع بالكابل',
  'ex-053': 'ثني الذراع المركّز',
  'ex-054': 'ثني الذراع بالدمبل على مقعد مائل',
  'ex-055': 'دفع الترايسبس بالكابل لأسفل',
  'ex-056': 'مدّ الترايسبس بالدمبل فوق الرأس',
  'ex-057': 'الضغط الفرنسي (سكال كراشر)',
  'ex-058': 'غطس المقعد',
  'ex-059': 'كيك باك الترايسبس بالدمبل',
  'ex-060': 'غطس المتوازي',
  'ex-061': 'الكرنش',
  'ex-062': 'الكرنش العكسي',
  'ex-063': 'البلانك',
  'ex-064': 'البلانك الجانبي',
  'ex-065': 'رفع الساقين مستلقيًا',
  'ex-066': 'رفع الساقين معلّقًا',
  'ex-067': 'عجلة البطن',
  'ex-068': 'الالتفاف الروسي',
  'ex-069': 'تسلّق الجبل',
  'ex-070': 'الحشرة الميتة',
  'ex-071': 'كرنش الكابل',
  'ex-072': 'قطع الخشب بالكابل',
  'ex-073': 'كيك باك الكابل للغلوت',
  'ex-074': 'إبعاد الورك بالجهاز',
  'ex-075': 'تقريب الورك بالجهاز',
  'ex-076': 'رفع السمانة جالسًا',
  'ex-077': 'رفع السمانة بساق واحدة',
  'ex-078': 'ثني الرسغ',
  'ex-079': 'ثني الرسغ العكسي',
  'ex-080': 'مشية المزارع',
  'ex-081': 'البربي',
  'ex-082': 'القفز النجمي',
  'ex-083': 'القرفصاء بوزن الجسم',
  'ex-084': 'القرفصاء مع القفز',
  'ex-085': 'الاندفاع بوزن الجسم',
  'ex-086': 'الضغط على الركبتين',
  'ex-087': 'الضغط الماسي',
  'ex-088': 'بلانك جاك',
  'ex-089': 'الجلوس الكامل',
  'ex-090': 'رفع الركب عاليًا في المكان',
  'ex-091': 'الجلوس على الحائط',
  'ex-092': 'سوبرمان',
  'ex-093': 'القفز بالحبل',
  'ex-094': 'الدراجة الثابتة',
  'ex-095': 'جهاز التجديف',
  'ex-096': 'دوائر الذراعين',
  'ex-097': 'الاندفاع مع الالتفاف',
  'ex-098': 'أرجحة الساق',
  'ex-099': 'قرفصاء خفيفة (إحماء)',
  'ex-100': 'تمدد القطة والبقرة',
};

const Map<AppLanguage, Map<String, ExerciseTextB>> _byLanguage = {
  AppLanguage.en: {
    'ex-051': ExerciseTextB(
      steps: [
        'Sit at the preacher bench with the backs of your upper arms on the pad.',
        'Grip the bar or dumbbell and straighten your arms.',
        'Curl the weight up to shoulder height.',
        'Lower slowly with control until your arms are almost straight.',
      ],
      formTips: [
        'Keep the backs of your upper arms on the pad throughout.',
        'Do not fully lock your elbows at the bottom.',
      ],
      commonMistakes: [
        'Lifting your arms off the pad at the top.',
        'Using too much weight and hurting your elbows.',
      ],
    ),
    'ex-052': ExerciseTextB(
      steps: [
        'Stand facing the low pulley and grip the bar.',
        'Keep your elbows fixed at your sides.',
        'Curl the bar up to your shoulders.',
        'Lower the bar slowly until your arms are almost straight.',
      ],
      formTips: [
        'Cable tension stays constant; lower slowly.',
        'Keep your body still; do not lean back.',
      ],
      commonMistakes: [
        'Swinging your body to raise the bar.',
        'Moving your elbows forward.',
      ],
    ),
    'ex-053': ExerciseTextB(
      steps: [
        'Sit on a bench and brace your elbow against your inner thigh.',
        'Hold the dumbbell with your arm hanging down.',
        'Curl the dumbbell slowly up to your shoulder.',
        'Lower slowly, then switch arms.',
      ],
      formTips: [
        'Keep your elbow braced on your thigh throughout.',
        'Move slowly and pause at the top.',
      ],
      commonMistakes: [
        'Using your shoulder and torso to help.',
        'Moving fast with no pause.',
      ],
    ),
    'ex-054': ExerciseTextB(
      steps: [
        'Sit on a 45-degree incline bench with dumbbells hanging at your sides.',
        'Curl the dumbbells to your shoulders, keeping elbows fixed.',
        'Pause briefly at the top.',
        'Lower slowly until you feel a full stretch.',
      ],
      formTips: [
        'Fully extend at the bottom to feel the biceps stretch.',
        'Choose a lighter weight than for standing curls.',
      ],
      commonMistakes: [
        'Moving your elbows forward at the top.',
        'Swinging your body.',
      ],
    ),
    'ex-055': ExerciseTextB(
      steps: [
        'Stand facing the high pulley and grip the bar.',
        'Keep your elbows fixed at your sides.',
        'Push the bar down until your arms are straight.',
        'Let the bar rise slowly to chest height.',
      ],
      formTips: [
        'Only your forearms move; keep upper arms still.',
        'Squeeze your triceps at the bottom.',
      ],
      commonMistakes: [
        'Moving your elbows forward and back.',
        'Leaning your torso forward to help.',
      ],
    ),
    'ex-056': ExerciseTextB(
      steps: [
        'Hold one dumbbell with both hands above your head.',
        'Keep your elbows close to your head.',
        'Bend your elbows to lower the dumbbell behind your head.',
        'Press it up with your triceps until your arms are straight.',
      ],
      formTips: [
        'Keep elbows close to your head; do not let them flare.',
        'Keep your back straight; do not arch.',
      ],
      commonMistakes: [
        'Letting your elbows flare out to the sides.',
        'Lowering too deep and hurting your elbows.',
      ],
    ),
    'ex-057': ExerciseTextB(
      steps: [
        'Lie on a bench and hold the bar above your chest.',
        'Bending only your elbows, lower the bar toward your forehead.',
        'Press it up with your triceps until your arms are straight.',
        'Keep your elbows fixed throughout.',
      ],
      formTips: [
        'Start light; this exercise stresses the elbows.',
        'Lower the bar slowly; do not bounce it.',
      ],
      commonMistakes: [
        'Moving your upper arms forward and back.',
        'Using too much weight and hurting your elbows.',
      ],
    ),
    'ex-058': ExerciseTextB(
      steps: [
        'Stand with your back to a bench, hands on its edge.',
        'Step your feet forward and move your hips off the bench.',
        'Bend your elbows to lower your hips slowly.',
        'Push through your palms to raise your body.',
      ],
      formTips: [
        'Elbows go back, not out to the sides.',
        'Keep your shoulders down.',
      ],
      commonMistakes: [
        'Going too low and hurting your shoulders.',
        'Swinging your body.',
      ],
    ),
    'ex-059': ExerciseTextB(
      steps: [
        'Hinge forward; keep your upper arm at your side, parallel to the floor.',
        'Hold the dumbbell with your elbow bent.',
        'Straighten only your elbow to take the dumbbell back.',
        'Return slowly to the start.',
      ],
      formTips: [
        'Keep your upper arm fixed and parallel to the floor.',
        'Squeeze your triceps at the end.',
      ],
      commonMistakes: [
        'Moving your upper arm up and down.',
        'Using too much weight and shortening the range.',
      ],
    ),
    'ex-060': ExerciseTextB(
      steps: [
        'Get on the parallel bars and support yourself with straight arms.',
        'Keep your torso upright and legs back.',
        'Bend your elbows to lower your body slowly.',
        'Push through your palms to raise your body.',
      ],
      formTips: [
        'An upright torso puts the load on the triceps.',
        'Keep shoulders down and away from your ears.',
      ],
      commonMistakes: [
        'Going too low and hurting your shoulders.',
        'Leaning far forward, turning it into a chest dip.',
      ],
    ),
    'ex-061': ExerciseTextB(
      steps: [
        'Lie on your back, knees bent, feet flat on the floor.',
        'Place your hands behind your head or on your chest.',
        'Contract your abs to lift your shoulders off the floor.',
        'Return slowly; keep your lower back on the floor.',
      ],
      formTips: [
        'Look at the ceiling; do not press your chin to your chest.',
        'Move from your abs, not by pulling your neck.',
      ],
      commonMistakes: [
        'Pulling your head with your hands and hurting your neck.',
        'Sitting all the way up instead of a short crunch.',
      ],
    ),
    'ex-062': ExerciseTextB(
      steps: [
        'Lie on your back, knees bent 90 degrees, shins parallel to the floor.',
        'Place your hands on the floor beside you.',
        'Use your abs to lift your hips and bring knees toward your chest.',
        'Lower your hips slowly.',
      ],
      formTips: [
        'Move with your abs, not by swinging your legs.',
        'Keep your lower back on the floor as you return.',
      ],
      commonMistakes: [
        'Swinging your legs to lift your hips.',
        'Lifting your hips too high and arching your back.',
      ],
    ),
    'ex-063': ExerciseTextB(
      steps: [
        'Rest on your forearms and toes, elbows under your shoulders.',
        'Keep your body in one straight line, head to heels.',
        'Brace your abs and glutes.',
        'Breathe normally and hold still until the time ends.',
      ],
      formTips: [
        'Hips neither high nor low; in line with your body.',
        'If your back hurts, shorten the time.',
      ],
      commonMistakes: [
        'Letting your hips sag and arching your back.',
        'Holding your hips high like a mountain.',
      ],
    ),
    'ex-064': ExerciseTextB(
      steps: [
        'Lie on your side on one forearm, elbow under your shoulder.',
        'Stack your feet and lift your body into one line.',
        'Brace your abs and keep your hips up.',
        'Hold still until the time ends, then switch sides.',
      ],
      formTips: [
        'Hips stay in line; do not drift forward or back.',
        'Rest your free hand on your hip or reach it to the ceiling.',
      ],
      commonMistakes: [
        'Letting your hips drop.',
        'Rotating your torso forward or back.',
      ],
    ),
    'ex-065': ExerciseTextB(
      steps: [
        'Lie on your back, hands at your sides, legs straight.',
        'Press your lower back into the floor.',
        'Raise your straight legs to about 90 degrees.',
        'Lower slowly; start the next rep before they touch the floor.',
      ],
      formTips: [
        'If your back arches, bend your knees slightly.',
        'Lower slowly; that is the key part of the move.',
      ],
      commonMistakes: [
        'Arching your back at the bottom.',
        'Dropping your legs fast with a bounce.',
      ],
    ),
    'ex-066': ExerciseTextB(
      steps: [
        'Hang from a bar, arms straight, body still.',
        'Raise your straight legs to hip height.',
        'Pause briefly at the top.',
        'Lower slowly; do not swing.',
      ],
      formTips: [
        'If it is hard, raise bent knees first.',
        'Keep your body still; swinging ruins the move.',
      ],
      commonMistakes: [
        'Swinging your body to raise your legs.',
        'Raising your legs with hip thrust instead of abs.',
      ],
    ),
    'ex-067': ExerciseTextB(
      steps: [
        'Kneel and hold the wheel with both hands on the floor in front of you.',
        'Brace your abs and roll the wheel slowly forward.',
        'Go only as far as you can without arching your back.',
        'Use your abs to roll back to the start.',
      ],
      formTips: [
        'Practice a short range first; going far arches the back.',
        'Keep your hips back; do not push them forward.',
      ],
      commonMistakes: [
        'Arching your back at the farthest point.',
        'Returning with arms and back instead of abs.',
      ],
    ),
    'ex-068': ExerciseTextB(
      steps: [
        'Sit on the floor, knees bent, feet on the floor or slightly raised.',
        'Lean your torso back slightly and keep your back straight.',
        'Hold your hands in front of your chest and rotate to one side.',
        'Rotate slowly to the other side and continue.',
      ],
      formTips: [
        'Rotate from your torso, not just your arms.',
        'Hold a light dumbbell to make it harder.',
      ],
      commonMistakes: [
        'Rounding your back and rotating only your arms.',
        'Moving too fast without control.',
      ],
    ),
    'ex-069': ExerciseTextB(
      steps: [
        'Get into a plank on your palms, body in one line.',
        'Bring one knee toward your chest.',
        'Switch legs quickly, like running in place in a plank.',
        'Keep your hips still and hold the rhythm.',
      ],
      formTips: [
        'Hips should not bounce up and down; keep your body still.',
        'Keep your breathing steady.',
      ],
      commonMistakes: [
        'Raising your hips on every rep.',
        'Moving too fast and losing form.',
      ],
    ),
    'ex-070': ExerciseTextB(
      steps: [
        'Lie on your back, arms toward the ceiling, knees at 90 degrees.',
        'Press your lower back into the floor.',
        'Slowly lower your right arm and left leg toward the floor.',
        'Return to the start and repeat with the opposite arm and leg.',
      ],
      formTips: [
        'Keep your lower back pressed to the floor throughout.',
        'Move slowly; speed does not matter.',
      ],
      commonMistakes: [
        'Arching your back as arm and leg lower.',
        'Moving fast without control.',
      ],
    ),
    'ex-071': ExerciseTextB(
      steps: [
        'Kneel facing the low pulley and hold the rope behind your head.',
        'Keep your hips back and your back straight.',
        'Use your abs to curl your torso down.',
        'Return slowly to the start and feel the stretch.',
      ],
      formTips: [
        'Move from your abs; hands only hold the rope.',
        'Keep your hips still; do not shift them back and forth.',
      ],
      commonMistakes: [
        'Hinging at the hips instead of curling the spine.',
        'Pulling the rope with your arms.',
      ],
    ),
    'ex-072': ExerciseTextB(
      steps: [
        'Stand beside the high pulley and grip the handle with both hands.',
        'Hold the handle above the shoulder nearest the pulley.',
        'Rotate your torso to bring it diagonally down to the opposite knee.',
        'Return slowly, then switch sides.',
      ],
      formTips: [
        'Rotate from torso and hips, not just arms.',
        'Keep your feet still; only your torso rotates.',
      ],
      commonMistakes: [
        'Bending your torso instead of rotating.',
        'Using too much weight and losing control.',
      ],
    ),
    'ex-073': ExerciseTextB(
      steps: [
        'Stand facing the low pulley with the strap on your ankle.',
        'Hold the machine and hinge slightly forward.',
        'Take your leg back with a nearly straight knee.',
        'Return slowly, then switch legs.',
      ],
      formTips: [
        'Squeeze your glute at the end.',
        'Keep your back straight; do not arch.',
      ],
      commonMistakes: [
        'Arching your back to raise your leg.',
        'Swinging your leg instead of moving with control.',
      ],
    ),
    'ex-074': ExerciseTextB(
      steps: [
        'Sit in the machine, legs inside the pads, back against the support.',
        'Open your legs until you feel tension in your outer thighs.',
        'Pause briefly at the end.',
        'Bring your legs back together slowly.',
      ],
      formTips: [
        'Move slowly; do not let the weight drop.',
        'Keep your back against the support.',
      ],
      commonMistakes: [
        'Using too much weight and shortening the range.',
        'Leaning your torso forward.',
      ],
    ),
    'ex-075': ExerciseTextB(
      steps: [
        'Sit in the machine, legs outside the pads, back against the support.',
        'Bring your legs together until you feel pressure in your inner thighs.',
        'Pause briefly at the end.',
        'Open your legs slowly.',
      ],
      formTips: [
        'Move slowly with control.',
        'Keep your back against the support.',
      ],
      commonMistakes: [
        'Using too much weight and banging the pads together.',
        'Leaning your torso forward.',
      ],
    ),
    'ex-076': ExerciseTextB(
      steps: [
        'Sit in the machine, balls of your feet on the platform, heels free.',
        'Place your knees under the pad.',
        'Rise onto your toes until your calves fully contract.',
        'Lower your heels slowly until you feel a stretch.',
      ],
      formTips: [
        'Pause at the top; get a full stretch at the bottom.',
        'Move slowly.',
      ],
      commonMistakes: [
        'Using momentum with no pause.',
        'Moving fast without full range.',
      ],
    ),
    'ex-077': ExerciseTextB(
      steps: [
        'Stand on one leg, ball of your foot on a step edge.',
        'Hold a wall for balance.',
        'Rise onto your toes until your calf fully contracts.',
        'Lower your heel slowly, then switch legs.',
      ],
      formTips: [
        'Get a full stretch at the bottom; heel below the edge.',
        'Hold a dumbbell to make it harder.',
      ],
      commonMistakes: [
        'Using momentum with no pause.',
        'Bending your knee to help.',
      ],
    ),
    'ex-078': ExerciseTextB(
      steps: [
        'Sit on a bench, forearm on your thigh, wrist free, palm up.',
        'Hold the dumbbell.',
        'Curl your wrist upward.',
        'Lower your wrist slowly until you feel a stretch.',
      ],
      formTips: [
        'Only your wrist moves; forearm stays fixed on your thigh.',
        'Choose a light weight.',
      ],
      commonMistakes: [
        'Moving your forearm and elbow.',
        'Using too much weight and hurting your wrist.',
      ],
    ),
    'ex-079': ExerciseTextB(
      steps: [
        'Sit on a bench, forearm on your thigh, wrist free, palm down.',
        'Hold the dumbbell.',
        'Curl your wrist upward.',
        'Lower your wrist slowly.',
      ],
      formTips: [
        'Only your wrist moves; forearm stays fixed.',
        'Choose a lighter weight than for wrist curls.',
      ],
      commonMistakes: [
        'Moving your forearm and elbow.',
        'Moving fast without control.',
      ],
    ),
    'ex-080': ExerciseTextB(
      steps: [
        'Hold two heavy dumbbells at your sides.',
        'Stand tall, shoulders back, abs braced.',
        'Walk forward with short, balanced steps.',
        'Grip firmly and keep your torso upright to the end.',
      ],
      formTips: [
        'Do not lean to one side; use equal dumbbells.',
        'Keep steps short and controlled.',
      ],
      commonMistakes: [
        'Leaning your body to one side.',
        'Walking fast and losing balance.',
      ],
    ),
    'ex-081': ExerciseTextB(
      steps: [
        'Stand tall, then squat down and place your hands on the floor.',
        'Jump your feet back into a plank.',
        'Do one push-up (optional for beginners).',
        'Jump your feet forward and jump up.',
      ],
      formTips: [
        'If push-ups are hard, start without one.',
        'Land softly with knees slightly bent.',
      ],
      commonMistakes: [
        'Arching your back in the plank.',
        'Landing stiffly on your heels.',
      ],
    ),
    'ex-082': ExerciseTextB(
      steps: [
        'Stand tall, arms at your sides, feet together.',
        'With a small jump, open your legs and raise your arms overhead.',
        'Jump back to the start.',
        'Keep the rhythm and breathe steadily.',
      ],
      formTips: [
        'Land softly on the balls of your feet.',
        'If your knees hurt, step instead of jumping.',
      ],
      commonMistakes: [
        'Landing stiffly on your heels.',
        'Leaning your torso forward.',
      ],
    ),
    'ex-083': ExerciseTextB(
      steps: [
        'Stand tall, feet slightly wider than shoulder width.',
        'Hold your arms in front of you.',
        'Push your hips back and lower until thighs are parallel.',
        'Push through your feet to stand up.',
      ],
      formTips: [
        'Knees track in line with your toes.',
        'Keep your heels on the floor.',
      ],
      commonMistakes: [
        'Letting your knees cave inward.',
        'Lifting your heels off the floor.',
      ],
    ),
    'ex-084': ExerciseTextB(
      steps: [
        'Lower into a squat, arms in front.',
        'Push through your feet and jump up.',
        'Land softly on the balls of your feet, straight into the next squat.',
        'Keep knees slightly bent on landing.',
      ],
      formTips: [
        'A soft landing is the most important part.',
        'If your knees hurt, do not do this exercise.',
      ],
      commonMistakes: [
        'Landing stiffly with straight knees.',
        'Arching your back during the jump.',
      ],
    ),
    'ex-085': ExerciseTextB(
      steps: [
        'Stand tall, hands on hips or at your sides.',
        'Take a long step forward.',
        'Bend both knees until the back knee nears the floor.',
        'Push through the front foot to return, then switch legs.',
      ],
      formTips: [
        'Front knee should not pass your toes.',
        'Keep your torso upright.',
      ],
      commonMistakes: [
        'Stepping too short, pressuring the front knee.',
        'Leaning your body to one side.',
      ],
    ),
    'ex-086': ExerciseTextB(
      steps: [
        'Get on your knees and palms, hands under your shoulders.',
        'Keep your body in one line from knees to head.',
        'Bend your elbows to lower your chest near the floor.',
        'Push through your palms to raise your body.',
      ],
      formTips: [
        'Keep hips back; body in one line.',
        'Elbows about 45 degrees from your body.',
      ],
      commonMistakes: [
        'Letting hips sag or holding them high.',
        'Going only halfway down.',
      ],
    ),
    'ex-087': ExerciseTextB(
      steps: [
        'Get into a plank, hands under your chest, close together.',
        'Touch thumbs and index fingers together to form a diamond.',
        'Bend your elbows to lower your chest near your hands.',
        'Push through your palms to raise your body.',
      ],
      formTips: [
        'Keep elbows close to your body.',
        'If it is hard, start on your knees.',
      ],
      commonMistakes: [
        'Letting elbows flare out to the sides.',
        'Letting your hips sag.',
      ],
    ),
    'ex-088': ExerciseTextB(
      steps: [
        'Get into a plank on forearms or palms.',
        'With a small jump, open your feet apart.',
        'Jump your feet back together.',
        'Keep hips still and hold the rhythm.',
      ],
      formTips: [
        'Hips should not bounce up and down.',
        'Keep abs braced throughout.',
      ],
      commonMistakes: ['Raising hips on every jump.', 'Arching your back.'],
    ),
    'ex-089': ExerciseTextB(
      steps: [
        'Lie on your back, knees bent, feet flat on the floor.',
        'Place your hands on your chest.',
        'Use your abs to raise your torso to a full sit.',
        'Return slowly to the floor.',
      ],
      formTips: [
        'Move with your abs, not by pulling your neck.',
        'Lower slowly.',
      ],
      commonMistakes: [
        'Using momentum to throw your torso up.',
        'Pulling your head with your hands.',
      ],
    ),
    'ex-090': ExerciseTextB(
      steps: [
        'Stand tall, arms at your sides.',
        'Run in place, raising knees alternately to hip height.',
        'Land on the balls of your feet and keep rhythm.',
        'Move your arms in time with your legs.',
      ],
      formTips: [
        'Land softly on the balls of your feet.',
        'Keep torso upright; do not lean back.',
      ],
      commonMistakes: [
        'Raising knees too low.',
        'Landing stiffly on your heels.',
      ],
    ),
    'ex-091': ExerciseTextB(
      steps: [
        'Stand with your back to a wall, feet slightly in front.',
        'Press your back to the wall and slide down until thighs are parallel.',
        'Knees above ankles; hands on thighs or at your sides.',
        'Hold the position until the time ends.',
      ],
      formTips: [
        'Keep your lower back pressed to the wall.',
        'Do not hold your breath; breathe normally.',
      ],
      commonMistakes: [
        'Going down too little, shortening the range.',
        'Lifting heels off the floor.',
      ],
    ),
    'ex-092': ExerciseTextB(
      steps: [
        'Lie face down, arms forward, legs straight.',
        'Lift arms and legs off the floor at the same time.',
        'Pause briefly at the top.',
        'Return slowly to the floor.',
      ],
      formTips: [
        'Move slowly; do not throw your limbs up.',
        'Look at the floor so your neck stays in line.',
      ],
      commonMistakes: [
        'Lifting arms and legs too high and hurting your back.',
        'Using momentum.',
      ],
    ),
    'ex-093': ExerciseTextB(
      steps: [
        'Hold the rope with both hands, elbows near your body.',
        'Swing the rope over your head.',
        'Jump over it with small hops on the balls of your feet.',
        'Keep knees slightly bent and hold rhythm.',
      ],
      formTips: [
        'Hops stay low; no need to jump high.',
        'Turn the rope from your wrists, not shoulders.',
      ],
      commonMistakes: [
        'Jumping high and landing stiffly.',
        'Turning the rope with your whole arms.',
      ],
    ),
    'ex-094': ExerciseTextB(
      steps: [
        'Set the seat so your knee stays slightly bent at the lowest point.',
        'Sit on the bike and grip the handlebars.',
        'Pedal at a steady rhythm.',
        'Increase resistance gradually.',
      ],
      formTips: [
        'Keep your back straight; do not lean on the handlebars.',
        'Knees track in line with your toes.',
      ],
      commonMistakes: [
        'Wrong seat height hurting your knees.',
        'Pedaling against very high resistance from the start.',
      ],
    ),
    'ex-095': ExerciseTextB(
      steps: [
        'Sit on the machine, strap in your feet, grip the handle.',
        'Push with your legs to move your body back.',
        'Then pull the handle toward your chest.',
        'Extend arms forward and bend knees to return to the start.',
      ],
      formTips: [
        'Right order: legs first, then arms; reverse on return.',
        'Keep your back straight; do not round it while pulling.',
      ],
      commonMistakes: [
        'Starting with arms instead of legs.',
        'Rounding your back at the farthest point.',
      ],
    ),
    'ex-096': ExerciseTextB(
      steps: [
        'Stand tall and open your arms out to the sides.',
        'Rotate your arms forward in small circles.',
        'After a few seconds, reverse direction.',
        'Gradually make the circles bigger.',
      ],
      formTips: [
        'Keep shoulders relaxed; movement stays smooth.',
        'This is a warm-up; no need for speed.',
      ],
      commonMistakes: [
        'Circling very fast and big from the start.',
        'Raising shoulders toward your ears.',
      ],
    ),
    'ex-097': ExerciseTextB(
      steps: [
        'Stand tall, hands in front of your chest.',
        'Step forward into a lunge.',
        'At the bottom, rotate your torso toward the front leg.',
        'Return to center and step with the other leg.',
      ],
      formTips: [
        'Rotate slowly with control.',
        'Front knee should not pass your toes.',
      ],
      commonMistakes: [
        'Rotating fast and losing balance.',
        'Bending torso forward instead of rotating.',
      ],
    ),
    'ex-098': ExerciseTextB(
      steps: [
        'Stand beside a wall and hold it with one hand.',
        'Swing one leg slowly forward and back.',
        'Gradually increase the swing range.',
        'Switch legs; you can also swing sideways.',
      ],
      formTips: [
        'Swing smoothly with control; do not throw your leg.',
        'Keep your back straight.',
      ],
      commonMistakes: [
        'Swinging fast without control.',
        'Rotating your hips with each swing.',
      ],
    ),
    'ex-099': ExerciseTextB(
      steps: [
        'Stand tall, feet slightly wider than shoulder width.',
        'Push hips back and lower slowly halfway.',
        'Push through your feet to stand up.',
        'Do a few slow reps to warm up.',
      ],
      formTips: [
        'This is a warm-up; full range is not needed.',
        'Keep breathing steady.',
      ],
      commonMistakes: [
        'Moving fast without control.',
        'Going deep with bad form before warming up.',
      ],
    ),
    'ex-100': ExerciseTextB(
      steps: [
        'Get on all fours, hands under shoulders, knees under hips.',
        'Inhaling, arch your back down and lift your head (cow).',
        'Exhaling, round your back up and lower your head (cat).',
        'Move slowly between positions, matching your breath.',
      ],
      formTips: [
        'Move slowly with your breath.',
        'Do not force it; the stretch stays gentle.',
      ],
      commonMistakes: [
        'Moving fast without matching breath.',
        'Arching your back too much.',
      ],
    ),
  },
  AppLanguage.ar: {
    'ex-051': ExerciseTextB(
      steps: [
        'اجلس على مقعد بريتشر وضع خلف ذراعيك على الوسادة المائلة.',
        'امسك البار أو الدمبل ومدّ ذراعيك.',
        'ارفع الوزن حتى ارتفاع الكتف.',
        'أنزله ببطء وتحكم حتى تكاد ذراعاك تستقيمان.',
      ],
      formTips: [
        'أبقِ خلف ذراعيك على الوسادة طوال الحركة.',
        'لا تقفل مرفقيك تمامًا في الأسفل.',
      ],
      commonMistakes: [
        'رفع الذراعين عن الوسادة في الأعلى.',
        'استخدام وزن ثقيل وإيذاء المرفقين.',
      ],
    ),
    'ex-052': ExerciseTextB(
      steps: [
        'قف مواجهًا البكرة السفلية وامسك البار.',
        'ثبّت مرفقيك بجانب جسمك.',
        'ارفع البار حتى كتفيك.',
        'أنزل البار ببطء حتى تكاد ذراعاك تستقيمان.',
      ],
      formTips: [
        'شدّ الكابل ثابت طوال المدى؛ أنزل ببطء.',
        'ثبّت جسمك ولا تنحنِ للخلف.',
      ],
      commonMistakes: ['أرجحة الجسم لرفع البار.', 'تحريك المرفقين للأمام.'],
    ),
    'ex-053': ExerciseTextB(
      steps: [
        'اجلس على مقعد واسند مرفقك إلى داخل فخذك.',
        'امسك الدمبل وذراعك متدلية.',
        'ارفع الدمبل ببطء حتى كتفك.',
        'أنزله ببطء ثم بدّل الذراع.',
      ],
      formTips: [
        'أبقِ مرفقك مسنودًا إلى فخذك طوال الحركة.',
        'تحرك ببطء وتوقف لحظة في الأعلى.',
      ],
      commonMistakes: ['الاستعانة بالكتف والجذع.', 'الحركة السريعة دون توقف.'],
    ),
    'ex-054': ExerciseTextB(
      steps: [
        'اجلس على مقعد مائل ٤٥ درجة والدمبلان متدليان بجانبك.',
        'ارفع الدمبلين حتى كتفيك مع تثبيت المرفقين.',
        'توقف لحظة في الأعلى.',
        'أنزلهما ببطء حتى تشعر بتمدد كامل.',
      ],
      formTips: [
        'مدّ ذراعيك تمامًا في الأسفل لتشعر بتمدد البايسبس.',
        'اختر وزنًا أخف من ثني الذراع واقفًا.',
      ],
      commonMistakes: ['تحريك المرفقين للأمام في الأعلى.', 'أرجحة الجسم.'],
    ),
    'ex-055': ExerciseTextB(
      steps: [
        'قف مواجهًا البكرة العلوية وامسك البار.',
        'ثبّت مرفقيك بجانب جسمك.',
        'ادفع البار لأسفل حتى تستقيم ذراعاك.',
        'دع البار يصعد ببطء حتى ارتفاع الصدر.',
      ],
      formTips: [
        'الساعدان فقط يتحركان؛ العضد ثابت.',
        'اعصر الترايسبس في الأسفل.',
      ],
      commonMistakes: [
        'تحريك المرفقين للأمام والخلف.',
        'إمالة الجذع للأمام للمساعدة.',
      ],
    ),
    'ex-056': ExerciseTextB(
      steps: [
        'امسك دمبلًا واحدًا بكلتا يديك فوق رأسك.',
        'أبقِ مرفقيك قرب رأسك.',
        'اثنِ مرفقيك لإنزال الدمبل خلف رأسك.',
        'ادفعه بالترايسبس حتى تستقيم ذراعاك.',
      ],
      formTips: [
        'المرفقان قرب الرأس طوال الحركة ولا ينفتحان.',
        'حافظ على استقامة ظهرك دون تقوّس.',
      ],
      commonMistakes: [
        'فتح المرفقين إلى الجانبين.',
        'الإنزال عميقًا جدًا وإيذاء المرفقين.',
      ],
    ),
    'ex-057': ExerciseTextB(
      steps: [
        'استلقِ على مقعد وامسك البار فوق صدرك.',
        'بثني المرفقين فقط، أنزل البار نحو جبهتك.',
        'ادفعه بالترايسبس حتى تستقيم ذراعاك.',
        'ثبّت مرفقيك طوال الحركة.',
      ],
      formTips: [
        'ابدأ بوزن خفيف؛ الحركة تضغط على المرفقين.',
        'أنزل البار ببطء دون ارتطام.',
      ],
      commonMistakes: [
        'تحريك العضدين للأمام والخلف.',
        'استخدام وزن ثقيل وإيذاء المرفقين.',
      ],
    ),
    'ex-058': ExerciseTextB(
      steps: [
        'قف وظهرك للمقعد وضع يديك على حافته.',
        'قدّم قدميك وأبعد وركيك عن المقعد.',
        'اثنِ مرفقيك لإنزال وركيك ببطء.',
        'ادفع براحتيك لرفع جسمك.',
      ],
      formTips: ['المرفقان للخلف لا للجانبين.', 'أبقِ كتفيك منخفضين.'],
      commonMistakes: ['النزول الزائد وإيذاء الكتفين.', 'أرجحة الجسم.'],
    ),
    'ex-059': ExerciseTextB(
      steps: [
        'انحنِ للأمام وأبقِ عضدك بجانبك موازيًا للأرض.',
        'امسك الدمبل ومرفقك مثني.',
        'بمدّ المرفق فقط، أعد الدمبل للخلف.',
        'عد ببطء إلى البداية.',
      ],
      formTips: [
        'العضد ثابت وموازٍ للأرض طوال الحركة.',
        'اعصر الترايسبس في النهاية.',
      ],
      commonMistakes: [
        'تحريك العضد لأعلى وأسفل.',
        'استخدام وزن ثقيل وتقصير المدى.',
      ],
    ),
    'ex-060': ExerciseTextB(
      steps: [
        'اصعد على المتوازي واسند نفسك بذراعين مستقيمتين.',
        'أبقِ جذعك عموديًا وساقيك للخلف.',
        'اثنِ مرفقيك لإنزال جسمك ببطء.',
        'ادفع براحتيك لرفع جسمك.',
      ],
      formTips: [
        'الجذع العمودي يضع الحمل على الترايسبس.',
        'أبقِ كتفيك منخفضين بعيدًا عن أذنيك.',
      ],
      commonMistakes: [
        'النزول الزائد وإيذاء الكتفين.',
        'الانحناء الشديد للأمام فيتحول لغطس صدر.',
      ],
    ),
    'ex-061': ExerciseTextB(
      steps: [
        'استلقِ على ظهرك، ركبتاك مثنيتان وقدماك على الأرض.',
        'ضع يديك خلف رأسك أو على صدرك.',
        'بقبض البطن، ارفع كتفيك عن الأرض.',
        'عد ببطء مع بقاء أسفل ظهرك على الأرض.',
      ],
      formTips: [
        'انظر للسقف ولا تلصق ذقنك بصدرك.',
        'الحركة من البطن لا من سحب الرقبة.',
      ],
      commonMistakes: [
        'سحب الرأس باليدين وإيذاء الرقبة.',
        'الجلوس الكامل بدل كرنش قصير.',
      ],
    ),
    'ex-062': ExerciseTextB(
      steps: [
        'استلقِ على ظهرك، ركبتاك مثنيتان ٩٠ درجة وساقاك موازيتان للأرض.',
        'يداك على الأرض بجانبك.',
        'بضغط البطن، ارفع وركيك وقرّب ركبتيك من صدرك.',
        'أنزل وركيك ببطء.',
      ],
      formTips: [
        'تحرك ببطنك لا بأرجحة ساقيك.',
        'أبقِ أسفل ظهرك على الأرض عند العودة.',
      ],
      commonMistakes: [
        'أرجحة الساقين لرفع الوركين.',
        'رفع الوركين عاليًا جدًا وتقويس الظهر.',
      ],
    ),
    'ex-063': ExerciseTextB(
      steps: [
        'استند على ساعديك وأطراف قدميك، المرفقان تحت الكتفين.',
        'أبقِ جسمك خطًا مستقيمًا من الرأس للكعبين.',
        'شدّ بطنك وغلوتك.',
        'تنفس طبيعيًا وثبّت حتى نهاية الوقت.',
      ],
      formTips: [
        'الوركان لا عاليان ولا منخفضان؛ في خط الجسم.',
        'إن آلمك ظهرك، قصّر الوقت.',
      ],
      commonMistakes: [
        'هبوط الوركين وتقوّس الظهر.',
        'رفع الوركين عاليًا كالجبل.',
      ],
    ),
    'ex-064': ExerciseTextB(
      steps: [
        'استلقِ على جانبك على ساعد واحد، المرفق تحت الكتف.',
        'ضع قدمًا فوق الأخرى وارفع جسمك خطًا واحدًا.',
        'شدّ بطنك وأبقِ وركيك مرتفعين.',
        'ثبّت حتى نهاية الوقت ثم بدّل الجانب.',
      ],
      formTips: [
        'الوركان في خط الجسم لا يتقدمان ولا يتأخران.',
        'اليد الحرة على الورك أو نحو السقف.',
      ],
      commonMistakes: ['هبوط الوركين لأسفل.', 'دوران الجذع للأمام أو الخلف.'],
    ),
    'ex-065': ExerciseTextB(
      steps: [
        'استلقِ على ظهرك، يداك بجانبك وساقاك مستقيمتان.',
        'الصق أسفل ظهرك بالأرض.',
        'ارفع ساقيك مستقيمتين حتى نحو ٩٠ درجة.',
        'أنزلهما ببطء وابدأ التكرار قبل لمس الأرض.',
      ],
      formTips: [
        'إن تقوّس ظهرك، اثنِ ركبتيك قليلًا.',
        'الإنزال البطيء هو الجزء الأهم.',
      ],
      commonMistakes: [
        'تقويس الظهر في الأسفل.',
        'إنزال الساقين بسرعة وارتطام.',
      ],
    ),
    'ex-066': ExerciseTextB(
      steps: [
        'تعلّق بالبار، ذراعاك مستقيمتان وجسمك ثابت.',
        'ارفع ساقيك مستقيمتين حتى مستوى الوركين.',
        'توقف لحظة في الأعلى.',
        'أنزلهما ببطء دون تأرجح.',
      ],
      formTips: [
        'إن كان صعبًا، ارفع ركبتيك مثنيتين أولًا.',
        'ثبّت جسمك؛ التأرجح يفسد الحركة.',
      ],
      commonMistakes: [
        'أرجحة الجسم لرفع الساقين.',
        'رفع الساقين بدفع الوركين بدل البطن.',
      ],
    ),
    'ex-067': ExerciseTextB(
      steps: [
        'اركع وامسك العجلة بكلتا يديك على الأرض أمامك.',
        'شدّ بطنك ودحرج العجلة ببطء للأمام.',
        'تقدّم فقط حتى لا يتقوّس ظهرك.',
        'بضغط البطن، أعد العجلة للبداية.',
      ],
      formTips: [
        'تمرّن بمدى قصير أولًا؛ التقدم الزائد يقوّس الظهر.',
        'أبقِ وركيك للخلف ولا تدفعهما للأمام.',
      ],
      commonMistakes: [
        'تقويس الظهر في أقصى نقطة.',
        'العودة بالذراعين والظهر بدل البطن.',
      ],
    ),
    'ex-068': ExerciseTextB(
      steps: [
        'اجلس على الأرض، ركبتاك مثنيتان وقدماك على الأرض أو مرفوعتان قليلًا.',
        'أمل جذعك للخلف قليلًا وحافظ على استقامة ظهرك.',
        'يداك أمام صدرك وأدر جذعك لجانب.',
        'أدر ببطء للجانب الآخر وتابع.',
      ],
      formTips: [
        'الدوران من الجذع لا من الذراعين فقط.',
        'امسك دمبلًا خفيفًا لزيادة الصعوبة.',
      ],
      commonMistakes: [
        'تقوّس الظهر والدوران بالذراعين فقط.',
        'الحركة السريعة جدًا دون تحكم.',
      ],
    ),
    'ex-069': ExerciseTextB(
      steps: [
        'اتخذ وضع البلانك على راحتيك وجسمك خط واحد.',
        'قرّب ركبة من صدرك.',
        'بدّل الساقين بسرعة كالجري في المكان بوضع البلانك.',
        'ثبّت وركيك وحافظ على الإيقاع.',
      ],
      formTips: [
        'الوركان لا يقفزان لأعلى وأسفل؛ الجسم ثابت.',
        'حافظ على تنفس منتظم.',
      ],
      commonMistakes: [
        'رفع الوركين في كل تكرار.',
        'الحركة السريعة جدًا وفقدان الشكل.',
      ],
    ),
    'ex-070': ExerciseTextB(
      steps: [
        'استلقِ على ظهرك، يداك نحو السقف وركبتاك ٩٠ درجة.',
        'الصق أسفل ظهرك بالأرض.',
        'أنزل يدك اليمنى وساقك اليسرى ببطء نحو الأرض.',
        'عد للبداية وكرر باليد والساق المقابلتين.',
      ],
      formTips: [
        'أسفل الظهر ملتصق بالأرض طوال الحركة.',
        'تحرك ببطء؛ السرعة لا تهم.',
      ],
      commonMistakes: [
        'تقويس الظهر عند إنزال اليد والساق.',
        'الحركة السريعة دون تحكم.',
      ],
    ),
    'ex-071': ExerciseTextB(
      steps: [
        'اركع مواجهًا البكرة السفلية وامسك الحبل خلف رأسك.',
        'أبقِ وركيك للخلف وظهرك مستقيمًا.',
        'بضغط البطن، اثنِ جذعك لأسفل.',
        'عد ببطء للبداية واشعر بالتمدد.',
      ],
      formTips: [
        'الحركة من البطن؛ اليدان تمسكان الحبل فقط.',
        'ثبّت وركيك ولا تحركهما ذهابًا وإيابًا.',
      ],
      commonMistakes: [
        'الثني من الوركين بدل ثني العمود الفقري.',
        'سحب الحبل بالذراعين.',
      ],
    ),
    'ex-072': ExerciseTextB(
      steps: [
        'قف بجانب البكرة العلوية وامسك المقبض بكلتا يديك.',
        'أبقِ المقبض فوق الكتف القريب من البكرة.',
        'بإدارة الجذع، أنزله قطريًا نحو الركبة المقابلة.',
        'عد ببطء للبداية ثم بدّل الجانب.',
      ],
      formTips: [
        'الدوران من الجذع والوركين لا الذراعين فقط.',
        'ثبّت قدميك؛ الجذع فقط يدور.',
      ],
      commonMistakes: [
        'ثني الجذع بدل إدارته.',
        'استخدام وزن ثقيل وفقدان التحكم.',
      ],
    ),
    'ex-073': ExerciseTextB(
      steps: [
        'قف مواجهًا البكرة السفلية واربط الحزام بكاحلك.',
        'اسند يديك للجهاز وانحنِ للأمام قليلًا.',
        'أعد ساقك للخلف بركبة شبه مستقيمة.',
        'أعدها ببطء للبداية ثم بدّل الساق.',
      ],
      formTips: ['اعصر الغلوت في النهاية.', 'حافظ على استقامة ظهرك دون تقوّس.'],
      commonMistakes: [
        'تقويس الظهر لرفع الساق.',
        'أرجحة الساق بدل حركة متحكم بها.',
      ],
    ),
    'ex-074': ExerciseTextB(
      steps: [
        'اجلس على الجهاز، ساقاك داخل الوسادتين وظهرك للمسند.',
        'افتح ساقيك حتى تشعر بشدّ في خارج الفخذين.',
        'توقف لحظة في النهاية.',
        'قرّب ساقيك ببطء.',
      ],
      formTips: ['تحرك ببطء ولا تترك الوزن يسقط.', 'الصق ظهرك بالمسند.'],
      commonMistakes: ['استخدام وزن ثقيل وتقصير المدى.', 'إمالة الجذع للأمام.'],
    ),
    'ex-075': ExerciseTextB(
      steps: [
        'اجلس على الجهاز، ساقاك خارج الوسادتين وظهرك للمسند.',
        'قرّب ساقيك حتى تشعر بضغط في داخل الفخذين.',
        'توقف لحظة في النهاية.',
        'افتح ساقيك ببطء.',
      ],
      formTips: ['تحرك ببطء وتحكم.', 'الصق ظهرك بالمسند.'],
      commonMistakes: [
        'استخدام وزن ثقيل واصطدام الوسادتين.',
        'إمالة الجذع للأمام.',
      ],
    ),
    'ex-076': ExerciseTextB(
      steps: [
        'اجلس على الجهاز، مقدمتا قدميك على المنصة وكعباك حران.',
        'ركبتاك تحت الوسادة.',
        'ارتفع على مقدمتي قدميك حتى تنقبض السمانة تمامًا.',
        'أنزل كعبيك ببطء حتى تشعر بالتمدد.',
      ],
      formTips: ['توقف لحظة في الأعلى وتمدد كامل في الأسفل.', 'تحرك ببطء.'],
      commonMistakes: [
        'استخدام الزخم دون توقف.',
        'الصعود والنزول السريع دون مدى كامل.',
      ],
    ),
    'ex-077': ExerciseTextB(
      steps: [
        'قف على ساق واحدة، مقدمة قدمك على حافة درجة.',
        'امسك الحائط للتوازن.',
        'ارتفع على مقدمة قدمك حتى تنقبض السمانة تمامًا.',
        'أنزل كعبك ببطء ثم بدّل الساق.',
      ],
      formTips: [
        'تمدد كامل في الأسفل؛ الكعب تحت الحافة.',
        'امسك دمبلًا لزيادة الصعوبة.',
      ],
      commonMistakes: ['استخدام الزخم دون توقف.', 'ثني الركبة للمساعدة.'],
    ),
    'ex-078': ExerciseTextB(
      steps: [
        'اجلس على مقعد، ساعدك على فخذك ورسغك حر وراحتك لأعلى.',
        'امسك الدمبل.',
        'اثنِ رسغك لأعلى.',
        'أنزل رسغك ببطء حتى تشعر بالتمدد.',
      ],
      formTips: [
        'الرسغ فقط يتحرك؛ الساعد ثابت على الفخذ.',
        'اختر وزنًا خفيفًا.',
      ],
      commonMistakes: [
        'تحريك الساعد والمرفق.',
        'استخدام وزن ثقيل وإيذاء الرسغ.',
      ],
    ),
    'ex-079': ExerciseTextB(
      steps: [
        'اجلس على مقعد، ساعدك على فخذك ورسغك حر وراحتك لأسفل.',
        'امسك الدمبل.',
        'اثنِ رسغك لأعلى.',
        'أنزل رسغك ببطء.',
      ],
      formTips: [
        'الرسغ فقط يتحرك؛ الساعد ثابت.',
        'اختر وزنًا أخف من ثني الرسغ.',
      ],
      commonMistakes: ['تحريك الساعد والمرفق.', 'الحركة السريعة دون تحكم.'],
    ),
    'ex-080': ExerciseTextB(
      steps: [
        'امسك دمبلين ثقيلين بجانب جسمك.',
        'قف مستقيمًا، كتفاك للخلف وبطنك مشدود.',
        'امشِ للأمام بخطوات قصيرة متوازنة.',
        'امسك بقوة وأبقِ جذعك مستقيمًا حتى النهاية.',
      ],
      formTips: [
        'لا تنحنِ لجانب؛ الدمبلان متساويان.',
        'الخطوات قصيرة ومتحكم بها.',
      ],
      commonMistakes: ['انحناء الجسم لجانب.', 'المشي السريع وفقدان التوازن.'],
    ),
    'ex-081': ExerciseTextB(
      steps: [
        'قف مستقيمًا ثم اجلس القرفصاء وضع يديك على الأرض.',
        'اقفز بقدميك للخلف إلى وضع البلانك.',
        'اعمل ضغطة واحدة (اختيارية للمبتدئ).',
        'أعد قدميك للأمام واقفز لأعلى.',
      ],
      formTips: [
        'إن كانت الضغطة صعبة، ابدأ دونها.',
        'اهبط بنعومة وركبتاك مثنيتان قليلًا.',
      ],
      commonMistakes: [
        'تقويس الظهر في البلانك.',
        'الهبوط المتصلب على الكعبين.',
      ],
    ),
    'ex-082': ExerciseTextB(
      steps: [
        'قف مستقيمًا، ذراعاك بجانبك وقدماك معًا.',
        'بقفزة صغيرة، افتح ساقيك وارفع ذراعيك فوق رأسك.',
        'بالقفزة التالية عد للبداية.',
        'حافظ على الإيقاع وتنفس بانتظام.',
      ],
      formTips: [
        'اهبط بنعومة على مقدمتي قدميك.',
        'إن آلمتك ركبتاك، اعملها بالخطو دون قفز.',
      ],
      commonMistakes: ['الهبوط المتصلب على الكعبين.', 'إمالة الجذع للأمام.'],
    ),
    'ex-083': ExerciseTextB(
      steps: [
        'قف مستقيمًا، قدماك أوسع قليلًا من عرض الكتفين.',
        'أبقِ ذراعيك أمامك.',
        'بإرجاع الوركين، انزل حتى يوازي فخذاك الأرض.',
        'ادفع بقدميك للصعود.',
      ],
      formTips: ['الركبتان في اتجاه أصابع القدمين.', 'الكعبان على الأرض.'],
      commonMistakes: ['انغلاق الركبتين للداخل.', 'رفع الكعبين عن الأرض.'],
    ),
    'ex-084': ExerciseTextB(
      steps: [
        'انزل إلى قرفصاء وذراعاك للأمام.',
        'ادفع بقدميك واقفز لأعلى.',
        'اهبط بنعومة على مقدمتي قدميك ومباشرة للقرفصاء التالية.',
        'أبقِ ركبتيك مثنيتين قليلًا عند الهبوط.',
      ],
      formTips: [
        'الهبوط الناعم أهم جزء.',
        'إن آلمتك ركبتاك، لا تعمل هذه الحركة.',
      ],
      commonMistakes: [
        'الهبوط المتصلب بركبتين مستقيمتين.',
        'تقويس الظهر في القفز.',
      ],
    ),
    'ex-085': ExerciseTextB(
      steps: [
        'قف مستقيمًا، يداك على وركيك أو بجانبك.',
        'خذ خطوة طويلة للأمام.',
        'اثنِ ركبتيك حتى تقترب الركبة الخلفية من الأرض.',
        'ادفع بالقدم الأمامية للعودة وبدّل الساق.',
      ],
      formTips: ['الركبة الأمامية لا تتجاوز أصابع القدم.', 'الجذع مستقيم.'],
      commonMistakes: [
        'خطوة قصيرة جدًا وضغط على الركبة الأمامية.',
        'ميل الجسم لجانب.',
      ],
    ),
    'ex-086': ExerciseTextB(
      steps: [
        'استند على ركبتيك وراحتيك، يداك تحت كتفيك.',
        'الجسم خط واحد من الركبتين للرأس.',
        'بثني المرفقين، أنزل صدرك قرب الأرض.',
        'ادفع براحتيك لرفع جسمك.',
      ],
      formTips: [
        'أبقِ وركيك للخلف؛ الجسم خط واحد.',
        'المرفقان نحو ٤٥ درجة من الجسم.',
      ],
      commonMistakes: ['هبوط الوركين أو رفعهما عاليًا.', 'النزول الناقص.'],
    ),
    'ex-087': ExerciseTextB(
      steps: [
        'اتخذ وضع البلانك، يداك تحت صدرك وقريبتان.',
        'الصق إبهاميك وسبابتيك لتشكيل ماسة.',
        'بثني المرفقين، أنزل صدرك قرب يديك.',
        'ادفع براحتيك لرفع جسمك.',
      ],
      formTips: ['المرفقان قرب الجسم.', 'إن كان صعبًا، ابدأ على ركبتيك.'],
      commonMistakes: ['فتح المرفقين للجانبين.', 'هبوط الوركين.'],
    ),
    'ex-088': ExerciseTextB(
      steps: [
        'اتخذ وضع البلانك على الساعدين أو الراحتين.',
        'بقفزة صغيرة، افتح قدميك.',
        'بالقفزة التالية أعد قدميك معًا.',
        'ثبّت وركيك وحافظ على الإيقاع.',
      ],
      formTips: ['الوركان لا يقفزان لأعلى وأسفل.', 'البطن مشدود طوال الحركة.'],
      commonMistakes: ['رفع الوركين في كل قفزة.', 'تقويس الظهر.'],
    ),
    'ex-089': ExerciseTextB(
      steps: [
        'استلقِ على ظهرك، ركبتاك مثنيتان وقدماك على الأرض.',
        'ضع يديك على صدرك.',
        'بضغط البطن، ارفع جذعك حتى الجلوس الكامل.',
        'عد ببطء إلى الأرض.',
      ],
      formTips: ['تحرك ببطنك لا بسحب رقبتك.', 'العودة ببطء.'],
      commonMistakes: ['استخدام الزخم وقذف الجذع لأعلى.', 'سحب الرأس باليدين.'],
    ),
    'ex-090': ExerciseTextB(
      steps: [
        'قف مستقيمًا، ذراعاك بجانبك.',
        'اجرِ في المكان وارفع ركبتيك بالتناوب حتى مستوى الوركين.',
        'اهبط على مقدمتي قدميك وحافظ على الإيقاع.',
        'حرّك ذراعيك متناسقتين مع ساقيك.',
      ],
      formTips: [
        'هبوط ناعم على مقدمتي القدمين.',
        'الجذع مستقيم؛ لا تنحنِ للخلف.',
      ],
      commonMistakes: [
        'رفع الركبتين قليلًا جدًا.',
        'الهبوط المتصلب على الكعبين.',
      ],
    ),
    'ex-091': ExerciseTextB(
      steps: [
        'قف وظهرك للحائط وقدماك أمام جسمك قليلًا.',
        'الصق ظهرك بالحائط وانزل حتى يوازي فخذاك الأرض.',
        'الركبتان فوق الكاحلين؛ اليدان على الفخذين أو بجانبك.',
        'ابقَ هكذا حتى نهاية الوقت.',
      ],
      formTips: ['أسفل الظهر ملتصق بالحائط.', 'لا تحبس نفسك؛ تنفس طبيعيًا.'],
      commonMistakes: ['النزول القليل وتقصير المدى.', 'رفع الكعبين عن الأرض.'],
    ),
    'ex-092': ExerciseTextB(
      steps: [
        'استلقِ على بطنك، ذراعاك للأمام وساقاك مستقيمتان.',
        'ارفع ذراعيك وساقيك عن الأرض معًا.',
        'توقف لحظة في الأعلى.',
        'عد ببطء إلى الأرض.',
      ],
      formTips: ['تحرك ببطء دون قذف.', 'انظر للأرض لتبقى الرقبة في خط الجسم.'],
      commonMistakes: [
        'رفع الذراعين والساقين عاليًا جدًا وإيذاء الظهر.',
        'استخدام الزخم.',
      ],
    ),
    'ex-093': ExerciseTextB(
      steps: [
        'امسك الحبل بكلتا يديك ومرفقاك قرب جسمك.',
        'أدر الحبل فوق رأسك.',
        'اقفز فوقه بقفزات صغيرة على مقدمتي قدميك.',
        'أبقِ ركبتيك مثنيتين قليلًا وحافظ على الإيقاع.',
      ],
      formTips: [
        'القفزات قصيرة؛ لا حاجة للقفز العالي.',
        'دوران الحبل من الرسغين لا الكتفين.',
      ],
      commonMistakes: [
        'القفزات العالية والهبوط المتصلب.',
        'تدوير الحبل بالذراعين كاملتين.',
      ],
    ),
    'ex-094': ExerciseTextB(
      steps: [
        'اضبط المقعد بحيث تبقى الركبة مثنية قليلًا في أدنى نقطة.',
        'اجلس على الدراجة وامسك المقود.',
        'دوّس بإيقاع منتظم.',
        'زد المقاومة تدريجيًا.',
      ],
      formTips: [
        'حافظ على استقامة ظهرك ولا تنحنِ على المقود.',
        'الركبتان في اتجاه مقدمتي القدمين.',
      ],
      commonMistakes: [
        'ضبط خاطئ لارتفاع المقعد وإيذاء الركبتين.',
        'التدويس بمقاومة عالية جدًا من البداية.',
      ],
    ),
    'ex-095': ExerciseTextB(
      steps: [
        'اجلس على الجهاز، ثبّت قدميك في الحزامين وامسك المقبض.',
        'بضغط الساقين، ادفع جسمك للخلف.',
        'ثم اسحب المقبض نحو صدرك.',
        'مدّ ذراعيك للأمام واثنِ ركبتيك للعودة للبداية.',
      ],
      formTips: [
        'الترتيب الصحيح: الساقان أولًا ثم الذراعان؛ والعودة عكس ذلك.',
        'حافظ على استقامة ظهرك ولا تقوّسه في السحب.',
      ],
      commonMistakes: [
        'بدء الحركة بالذراعين بدل الساقين.',
        'تقويس الظهر في أقصى نقطة أمامية.',
      ],
    ),
    'ex-096': ExerciseTextB(
      steps: [
        'قف مستقيمًا وافتح ذراعيك للجانبين.',
        'أدر ذراعيك للأمام في دوائر صغيرة.',
        'بعد ثوانٍ، اعكس اتجاه الدوران.',
        'كبّر الدوائر تدريجيًا.',
      ],
      formTips: [
        'الكتفان مرتخيان والحركة ناعمة.',
        'هذا إحماء؛ لا حاجة للسرعة.',
      ],
      commonMistakes: [
        'الدوران السريع والكبير من البداية.',
        'رفع الكتفين نحو الأذنين.',
      ],
    ),
    'ex-097': ExerciseTextB(
      steps: [
        'قف مستقيمًا، يداك أمام صدرك.',
        'اخطُ للأمام إلى اندفاع.',
        'في أسفل الاندفاع، أدر جذعك نحو الساق الأمامية.',
        'عد للوسط واخطُ بالساق الأخرى.',
      ],
      formTips: [
        'الدوران بطيء ومتحكم به.',
        'الركبة الأمامية لا تتجاوز أصابع القدم.',
      ],
      commonMistakes: [
        'الدوران السريع وفقدان التوازن.',
        'ثني الجذع للأمام بدل إدارته.',
      ],
    ),
    'ex-098': ExerciseTextB(
      steps: [
        'قف بجانب الحائط واسند يدًا إليه.',
        'أرجح ساقًا ببطء للأمام والخلف.',
        'زد مدى الأرجحة تدريجيًا.',
        'بدّل الساق؛ ويمكنك الأرجحة جانبًا أيضًا.',
      ],
      formTips: [
        'أرجحة ناعمة متحكم بها؛ لا تقذف ساقك.',
        'حافظ على استقامة ظهرك.',
      ],
      commonMistakes: [
        'الأرجحة السريعة دون تحكم.',
        'دوران الوركين مع كل أرجحة.',
      ],
    ),
    'ex-099': ExerciseTextB(
      steps: [
        'قف مستقيمًا، قدماك أوسع قليلًا من عرض الكتفين.',
        'بإرجاع الوركين، انزل ببطء حتى المنتصف.',
        'ادفع بقدميك للصعود.',
        'اعمل تكرارات بطيئة حتى يسخن الجسم.',
      ],
      formTips: ['هذا إحماء؛ المدى الكامل غير لازم.', 'حافظ على تنفس منتظم.'],
      commonMistakes: [
        'الحركة السريعة دون تحكم.',
        'النزول العميق بشكل سيئ قبل الإحماء.',
      ],
    ),
    'ex-100': ExerciseTextB(
      steps: [
        'استند على يديك وركبتيك، اليدان تحت الكتفين والركبتان تحت الوركين.',
        'مع الشهيق، قوّس ظهرك لأسفل وارفع رأسك (البقرة).',
        'مع الزفير، قوّس ظهرك لأعلى وأنزل رأسك (القطة).',
        'تنقّل ببطء بين الوضعين منسّقًا مع النفس.',
      ],
      formTips: ['تحرك ببطء ومع النفس.', 'لا تضغط؛ التمدد لطيف.'],
      commonMistakes: [
        'الحركة السريعة دون تنسيق مع النفس.',
        'تقويس الظهر بإفراط.',
      ],
    ),
  },
  AppLanguage.es: {
    'ex-051': ExerciseTextB(
      steps: [
        'Siéntate en el banco predicador con la parte posterior de los brazos sobre el apoyo inclinado.',
        'Agarra la barra o mancuerna y extiende los brazos.',
        'Sube el peso hasta la altura de los hombros.',
        'Baja despacio y con control hasta casi extender los brazos.',
      ],
      formTips: [
        'Mantén la parte posterior de los brazos en el apoyo todo el movimiento.',
        'No bloquees del todo los codos abajo.',
      ],
      commonMistakes: [
        'Levantar los brazos del apoyo arriba.',
        'Usar demasiado peso y dañar los codos.',
      ],
    ),
    'ex-052': ExerciseTextB(
      steps: [
        'Ponte frente a la polea baja y agarra la barra.',
        'Mantén los codos fijos junto al cuerpo.',
        'Sube la barra hasta los hombros.',
        'Baja la barra despacio hasta casi extender los brazos.',
      ],
      formTips: [
        'La tensión del cable es constante; baja despacio.',
        'Mantén el cuerpo quieto; no te inclines atrás.',
      ],
      commonMistakes: [
        'Balancear el cuerpo para subir la barra.',
        'Mover los codos hacia adelante.',
      ],
    ),
    'ex-053': ExerciseTextB(
      steps: [
        'Siéntate en un banco y apoya el codo en el interior del muslo.',
        'Sostén la mancuerna con el brazo colgando.',
        'Sube la mancuerna despacio hasta el hombro.',
        'Baja despacio y cambia de brazo.',
      ],
      formTips: [
        'El codo apoyado en el muslo todo el movimiento.',
        'Muévete despacio y pausa arriba.',
      ],
      commonMistakes: [
        'Ayudarte con el hombro y el torso.',
        'Moverte rápido sin pausa.',
      ],
    ),
    'ex-054': ExerciseTextB(
      steps: [
        'Siéntate en un banco inclinado 45 grados, mancuernas colgando a los lados.',
        'Sube las mancuernas a los hombros con los codos fijos.',
        'Pausa un momento arriba.',
        'Baja despacio hasta sentir un estiramiento completo.',
      ],
      formTips: [
        'Extiende del todo abajo para sentir el bíceps.',
        'Elige menos peso que en el curl de pie.',
      ],
      commonMistakes: [
        'Mover los codos adelante arriba.',
        'Balancear el cuerpo.',
      ],
    ),
    'ex-055': ExerciseTextB(
      steps: [
        'Ponte frente a la polea alta y agarra la barra.',
        'Mantén los codos fijos junto al cuerpo.',
        'Empuja la barra hacia abajo hasta extender los brazos.',
        'Deja que la barra suba despacio hasta el pecho.',
      ],
      formTips: [
        'Solo se mueven los antebrazos; brazos quietos.',
        'Aprieta el tríceps abajo.',
      ],
      commonMistakes: [
        'Mover los codos adelante y atrás.',
        'Inclinar el torso adelante para ayudar.',
      ],
    ),
    'ex-056': ExerciseTextB(
      steps: [
        'Sostén una mancuerna con ambas manos sobre la cabeza.',
        'Mantén los codos cerca de la cabeza.',
        'Flexiona los codos para bajar la mancuerna tras la cabeza.',
        'Empújala con el tríceps hasta extender los brazos.',
      ],
      formTips: [
        'Codos cerca de la cabeza; que no se abran.',
        'Espalda recta, sin arquear.',
      ],
      commonMistakes: [
        'Abrir los codos a los lados.',
        'Bajar demasiado y dañar los codos.',
      ],
    ),
    'ex-057': ExerciseTextB(
      steps: [
        'Túmbate en un banco y sostén la barra sobre el pecho.',
        'Flexionando solo los codos, baja la barra hacia la frente.',
        'Empújala con el tríceps hasta extender los brazos.',
        'Mantén los codos fijos todo el movimiento.',
      ],
      formTips: [
        'Empieza ligero; este ejercicio carga los codos.',
        'Baja la barra despacio, sin golpear.',
      ],
      commonMistakes: [
        'Mover los brazos adelante y atrás.',
        'Usar demasiado peso y dañar los codos.',
      ],
    ),
    'ex-058': ExerciseTextB(
      steps: [
        'Ponte de espaldas a un banco, manos en el borde.',
        'Adelanta los pies y separa la cadera del banco.',
        'Flexiona los codos para bajar la cadera despacio.',
        'Empuja con las palmas para subir el cuerpo.',
      ],
      formTips: [
        'Los codos van atrás, no a los lados.',
        'Mantén los hombros abajo.',
      ],
      commonMistakes: [
        'Bajar demasiado y dañar los hombros.',
        'Balancear el cuerpo.',
      ],
    ),
    'ex-059': ExerciseTextB(
      steps: [
        'Inclínate adelante; brazo junto al cuerpo, paralelo al suelo.',
        'Sostén la mancuerna con el codo flexionado.',
        'Extiende solo el codo para llevar la mancuerna atrás.',
        'Vuelve despacio al inicio.',
      ],
      formTips: [
        'Brazo fijo y paralelo al suelo todo el movimiento.',
        'Aprieta el tríceps al final.',
      ],
      commonMistakes: [
        'Mover el brazo arriba y abajo.',
        'Usar demasiado peso y acortar el recorrido.',
      ],
    ),
    'ex-060': ExerciseTextB(
      steps: [
        'Sube a las barras paralelas y sostente con brazos extendidos.',
        'Torso vertical y piernas atrás.',
        'Flexiona los codos para bajar el cuerpo despacio.',
        'Empuja con las palmas para subir el cuerpo.',
      ],
      formTips: [
        'El torso vertical pone la carga en el tríceps.',
        'Hombros abajo, lejos de las orejas.',
      ],
      commonMistakes: [
        'Bajar demasiado y dañar los hombros.',
        'Inclinarse mucho adelante, volviéndolo fondo de pecho.',
      ],
    ),
    'ex-061': ExerciseTextB(
      steps: [
        'Túmbate boca arriba, rodillas flexionadas, pies en el suelo.',
        'Manos tras la cabeza o sobre el pecho.',
        'Contrae el abdomen para levantar los hombros del suelo.',
        'Vuelve despacio; zona lumbar en el suelo.',
      ],
      formTips: [
        'Mira al techo; no pegues la barbilla al pecho.',
        'El movimiento sale del abdomen, no tirando del cuello.',
      ],
      commonMistakes: [
        'Tirar de la cabeza con las manos y dañar el cuello.',
        'Sentarte del todo en vez de un crunch corto.',
      ],
    ),
    'ex-062': ExerciseTextB(
      steps: [
        'Túmbate boca arriba, rodillas a 90 grados, tibias paralelas al suelo.',
        'Manos en el suelo a los lados.',
        'Con el abdomen, levanta la cadera y acerca las rodillas al pecho.',
        'Baja la cadera despacio.',
      ],
      formTips: [
        'Muévete con el abdomen, no balanceando las piernas.',
        'Zona lumbar en el suelo al volver.',
      ],
      commonMistakes: [
        'Balancear las piernas para levantar la cadera.',
        'Levantar la cadera demasiado y arquear la espalda.',
      ],
    ),
    'ex-063': ExerciseTextB(
      steps: [
        'Apóyate en antebrazos y puntas de los pies, codos bajo los hombros.',
        'Cuerpo en una línea recta, de la cabeza a los talones.',
        'Aprieta abdomen y glúteos.',
        'Respira normal y mantente quieto hasta terminar el tiempo.',
      ],
      formTips: [
        'Cadera ni alta ni baja; en la línea del cuerpo.',
        'Si duele la espalda, acorta el tiempo.',
      ],
      commonMistakes: [
        'Dejar caer la cadera y arquear la espalda.',
        'Mantener la cadera alta como una montaña.',
      ],
    ),
    'ex-064': ExerciseTextB(
      steps: [
        'Túmbate de lado sobre un antebrazo, codo bajo el hombro.',
        'Pies uno sobre otro; levanta el cuerpo en una línea.',
        'Aprieta el abdomen y mantén la cadera arriba.',
        'Mantente quieto hasta terminar y cambia de lado.',
      ],
      formTips: [
        'La cadera en la línea del cuerpo, sin ir adelante ni atrás.',
        'Mano libre en la cadera o hacia el techo.',
      ],
      commonMistakes: [
        'Dejar caer la cadera.',
        'Girar el torso adelante o atrás.',
      ],
    ),
    'ex-065': ExerciseTextB(
      steps: [
        'Túmbate boca arriba, manos a los lados, piernas rectas.',
        'Pega la zona lumbar al suelo.',
        'Sube las piernas rectas hasta unos 90 grados.',
        'Baja despacio; empieza la siguiente repetición antes de tocar el suelo.',
      ],
      formTips: [
        'Si la espalda se arquea, flexiona un poco las rodillas.',
        'Bajar despacio es la parte clave.',
      ],
      commonMistakes: [
        'Arquear la espalda abajo.',
        'Bajar las piernas rápido y con golpe.',
      ],
    ),
    'ex-066': ExerciseTextB(
      steps: [
        'Cuélgate de una barra, brazos extendidos, cuerpo quieto.',
        'Sube las piernas rectas hasta la altura de la cadera.',
        'Pausa un momento arriba.',
        'Baja despacio, sin balancearte.',
      ],
      formTips: [
        'Si es difícil, sube primero las rodillas flexionadas.',
        'Cuerpo quieto; balancearse arruina el movimiento.',
      ],
      commonMistakes: [
        'Balancear el cuerpo para subir las piernas.',
        'Subir las piernas empujando con la cadera en vez del abdomen.',
      ],
    ),
    'ex-067': ExerciseTextB(
      steps: [
        'Arrodíllate y agarra la rueda con ambas manos en el suelo frente a ti.',
        'Aprieta el abdomen y rueda despacio hacia adelante.',
        'Avanza solo hasta donde no se arquee la espalda.',
        'Con el abdomen, rueda de vuelta al inicio.',
      ],
      formTips: [
        'Practica primero un recorrido corto; ir lejos arquea la espalda.',
        'Cadera atrás, no la empujes adelante.',
      ],
      commonMistakes: [
        'Arquear la espalda en el punto más lejano.',
        'Volver con brazos y espalda en vez del abdomen.',
      ],
    ),
    'ex-068': ExerciseTextB(
      steps: [
        'Siéntate en el suelo, rodillas flexionadas, pies en el suelo o algo levantados.',
        'Inclina el torso un poco atrás y mantén la espalda recta.',
        'Manos frente al pecho y gira el torso a un lado.',
        'Gira despacio al otro lado y continúa.',
      ],
      formTips: [
        'El giro sale del torso, no solo de los brazos.',
        'Sostén una mancuerna ligera para dificultarlo.',
      ],
      commonMistakes: [
        'Encorvarse y girar solo con los brazos.',
        'Moverse muy rápido sin control.',
      ],
    ),
    'ex-069': ExerciseTextB(
      steps: [
        'Ponte en plancha sobre las palmas, cuerpo en una línea.',
        'Acerca una rodilla al pecho.',
        'Cambia de pierna rápido, como correr en el sitio en plancha.',
        'Cadera quieta y mantén el ritmo.',
      ],
      formTips: [
        'La cadera no salta arriba y abajo; cuerpo quieto.',
        'Respiración regular.',
      ],
      commonMistakes: [
        'Levantar la cadera en cada repetición.',
        'Moverse muy rápido y perder la forma.',
      ],
    ),
    'ex-070': ExerciseTextB(
      steps: [
        'Túmbate boca arriba, manos hacia el techo, rodillas a 90 grados.',
        'Pega la zona lumbar al suelo.',
        'Baja despacio el brazo derecho y la pierna izquierda hacia el suelo.',
        'Vuelve al inicio y repite con brazo y pierna contrarios.',
      ],
      formTips: [
        'Zona lumbar pegada al suelo todo el movimiento.',
        'Muévete despacio; la velocidad no importa.',
      ],
      commonMistakes: [
        'Arquear la espalda al bajar brazo y pierna.',
        'Moverse rápido sin control.',
      ],
    ),
    'ex-071': ExerciseTextB(
      steps: [
        'Arrodíllate frente a la polea baja y sostén la cuerda tras la cabeza.',
        'Cadera atrás y espalda recta.',
        'Con el abdomen, flexiona el torso hacia abajo.',
        'Vuelve despacio al inicio y siente el estiramiento.',
      ],
      formTips: [
        'El movimiento sale del abdomen; las manos solo sostienen la cuerda.',
        'Cadera quieta, sin ir atrás y adelante.',
      ],
      commonMistakes: [
        'Flexionar desde la cadera en vez de curvar la columna.',
        'Tirar de la cuerda con los brazos.',
      ],
    ),
    'ex-072': ExerciseTextB(
      steps: [
        'Ponte junto a la polea alta y agarra el asa con ambas manos.',
        'Mantén el asa sobre el hombro cercano a la polea.',
        'Girando el torso, llévala en diagonal a la rodilla contraria.',
        'Vuelve despacio y cambia de lado.',
      ],
      formTips: [
        'El giro sale del torso y la cadera, no solo de los brazos.',
        'Pies quietos; solo gira el torso.',
      ],
      commonMistakes: [
        'Flexionar el torso en vez de girarlo.',
        'Usar demasiado peso y perder el control.',
      ],
    ),
    'ex-073': ExerciseTextB(
      steps: [
        'Ponte frente a la polea baja con la correa en el tobillo.',
        'Apoya las manos en la máquina e inclínate un poco adelante.',
        'Lleva la pierna atrás con la rodilla casi recta.',
        'Vuelve despacio y cambia de pierna.',
      ],
      formTips: ['Aprieta el glúteo al final.', 'Espalda recta, sin arquear.'],
      commonMistakes: [
        'Arquear la espalda para levantar la pierna.',
        'Balancear la pierna en vez de moverla con control.',
      ],
    ),
    'ex-074': ExerciseTextB(
      steps: [
        'Siéntate en la máquina, piernas dentro de las almohadillas, espalda en el respaldo.',
        'Abre las piernas hasta sentir tensión en el exterior del muslo.',
        'Pausa un momento al final.',
        'Junta las piernas despacio.',
      ],
      formTips: [
        'Muévete despacio; no dejes caer el peso.',
        'Espalda pegada al respaldo.',
      ],
      commonMistakes: [
        'Usar demasiado peso y acortar el recorrido.',
        'Inclinar el torso adelante.',
      ],
    ),
    'ex-075': ExerciseTextB(
      steps: [
        'Siéntate en la máquina, piernas fuera de las almohadillas, espalda en el respaldo.',
        'Junta las piernas hasta sentir presión en el interior del muslo.',
        'Pausa un momento al final.',
        'Abre las piernas despacio.',
      ],
      formTips: [
        'Muévete despacio y con control.',
        'Espalda pegada al respaldo.',
      ],
      commonMistakes: [
        'Usar demasiado peso y golpear las almohadillas.',
        'Inclinar el torso adelante.',
      ],
    ),
    'ex-076': ExerciseTextB(
      steps: [
        'Siéntate en la máquina, puntas de los pies en la plataforma, talones libres.',
        'Rodillas bajo la almohadilla.',
        'Sube de puntillas hasta contraer del todo la pantorrilla.',
        'Baja los talones despacio hasta sentir el estiramiento.',
      ],
      formTips: [
        'Pausa arriba; estiramiento completo abajo.',
        'Muévete despacio.',
      ],
      commonMistakes: [
        'Usar impulso sin pausa.',
        'Subir y bajar rápido sin recorrido completo.',
      ],
    ),
    'ex-077': ExerciseTextB(
      steps: [
        'Ponte sobre una pierna, punta del pie en el borde de un escalón.',
        'Agárrate a la pared para equilibrarte.',
        'Sube de puntillas hasta contraer del todo la pantorrilla.',
        'Baja el talón despacio y cambia de pierna.',
      ],
      formTips: [
        'Estiramiento completo abajo; talón bajo el borde.',
        'Sostén una mancuerna para dificultarlo.',
      ],
      commonMistakes: [
        'Usar impulso sin pausa.',
        'Flexionar la rodilla para ayudar.',
      ],
    ),
    'ex-078': ExerciseTextB(
      steps: [
        'Siéntate en un banco, antebrazo sobre el muslo, muñeca libre, palma arriba.',
        'Sostén la mancuerna.',
        'Flexiona la muñeca hacia arriba.',
        'Baja la muñeca despacio hasta sentir el estiramiento.',
      ],
      formTips: [
        'Solo se mueve la muñeca; antebrazo fijo en el muslo.',
        'Elige un peso ligero.',
      ],
      commonMistakes: [
        'Mover el antebrazo y el codo.',
        'Usar demasiado peso y dañar la muñeca.',
      ],
    ),
    'ex-079': ExerciseTextB(
      steps: [
        'Siéntate en un banco, antebrazo sobre el muslo, muñeca libre, palma abajo.',
        'Sostén la mancuerna.',
        'Flexiona la muñeca hacia arriba.',
        'Baja la muñeca despacio.',
      ],
      formTips: [
        'Solo se mueve la muñeca; antebrazo fijo.',
        'Elige menos peso que en el curl de muñeca.',
      ],
      commonMistakes: [
        'Mover el antebrazo y el codo.',
        'Moverse rápido sin control.',
      ],
    ),
    'ex-080': ExerciseTextB(
      steps: [
        'Sostén dos mancuernas pesadas a los lados.',
        'Ponte recto, hombros atrás, abdomen apretado.',
        'Camina adelante con pasos cortos y equilibrados.',
        'Agarra firme y mantén el torso recto hasta el final.',
      ],
      formTips: [
        'No te inclines a un lado; mancuernas iguales.',
        'Pasos cortos y controlados.',
      ],
      commonMistakes: [
        'Inclinar el cuerpo a un lado.',
        'Caminar rápido y perder el equilibrio.',
      ],
    ),
    'ex-081': ExerciseTextB(
      steps: [
        'Ponte recto, luego agáchate y pon las manos en el suelo.',
        'Salta con los pies atrás a la plancha.',
        'Haz una flexión (opcional para principiantes).',
        'Salta con los pies adelante y salta hacia arriba.',
      ],
      formTips: [
        'Si la flexión es difícil, empieza sin ella.',
        'Aterriza suave con rodillas algo flexionadas.',
      ],
      commonMistakes: [
        'Arquear la espalda en la plancha.',
        'Aterrizar rígido sobre los talones.',
      ],
    ),
    'ex-082': ExerciseTextB(
      steps: [
        'Ponte recto, brazos a los lados, pies juntos.',
        'Con un salto pequeño, abre las piernas y sube los brazos sobre la cabeza.',
        'Con el siguiente salto vuelve al inicio.',
        'Mantén el ritmo y respira regular.',
      ],
      formTips: [
        'Aterriza suave sobre las puntas de los pies.',
        'Si duelen las rodillas, hazlo con pasos sin saltar.',
      ],
      commonMistakes: [
        'Aterrizar rígido sobre los talones.',
        'Inclinar el torso adelante.',
      ],
    ),
    'ex-083': ExerciseTextB(
      steps: [
        'Ponte recto, pies algo más anchos que los hombros.',
        'Mantén los brazos frente a ti.',
        'Llevando la cadera atrás, baja hasta que los muslos queden paralelos.',
        'Empuja con los pies para subir.',
      ],
      formTips: [
        'Las rodillas en línea con las puntas de los pies.',
        'Talones en el suelo.',
      ],
      commonMistakes: [
        'Juntar las rodillas hacia dentro.',
        'Levantar los talones del suelo.',
      ],
    ),
    'ex-084': ExerciseTextB(
      steps: [
        'Baja a sentadilla, brazos adelante.',
        'Empuja con los pies y salta hacia arriba.',
        'Aterriza suave de puntillas y directo a la siguiente sentadilla.',
        'Rodillas algo flexionadas al aterrizar.',
      ],
      formTips: [
        'El aterrizaje suave es lo más importante.',
        'Si duelen las rodillas, no hagas este ejercicio.',
      ],
      commonMistakes: [
        'Aterrizar rígido con rodillas rectas.',
        'Arquear la espalda en el salto.',
      ],
    ),
    'ex-085': ExerciseTextB(
      steps: [
        'Ponte recto, manos en la cadera o a los lados.',
        'Da un paso largo adelante.',
        'Flexiona ambas rodillas hasta que la trasera casi toque el suelo.',
        'Empuja con la pierna delantera para volver y cambia de pierna.',
      ],
      formTips: [
        'La rodilla delantera no pasa las puntas de los pies.',
        'Torso recto.',
      ],
      commonMistakes: [
        'Paso muy corto y presión en la rodilla delantera.',
        'Inclinar el cuerpo a un lado.',
      ],
    ),
    'ex-086': ExerciseTextB(
      steps: [
        'Apóyate en rodillas y palmas, manos bajo los hombros.',
        'Cuerpo en una línea de rodillas a cabeza.',
        'Flexiona los codos para bajar el pecho cerca del suelo.',
        'Empuja con las palmas para subir el cuerpo.',
      ],
      formTips: [
        'Cadera atrás; cuerpo en una línea.',
        'Codos a unos 45 grados del cuerpo.',
      ],
      commonMistakes: [
        'Dejar caer la cadera o mantenerla alta.',
        'Bajar solo a medias.',
      ],
    ),
    'ex-087': ExerciseTextB(
      steps: [
        'Ponte en plancha, manos bajo el pecho y cerca entre sí.',
        'Junta pulgares e índices formando un diamante.',
        'Flexiona los codos para bajar el pecho cerca de las manos.',
        'Empuja con las palmas para subir el cuerpo.',
      ],
      formTips: [
        'Codos cerca del cuerpo.',
        'Si es difícil, empieza de rodillas.',
      ],
      commonMistakes: ['Abrir los codos a los lados.', 'Dejar caer la cadera.'],
    ),
    'ex-088': ExerciseTextB(
      steps: [
        'Ponte en plancha sobre antebrazos o palmas.',
        'Con un salto pequeño, abre los pies.',
        'Con el siguiente salto junta los pies.',
        'Cadera quieta y mantén el ritmo.',
      ],
      formTips: [
        'La cadera no salta arriba y abajo.',
        'Abdomen apretado todo el movimiento.',
      ],
      commonMistakes: [
        'Levantar la cadera en cada salto.',
        'Arquear la espalda.',
      ],
    ),
    'ex-089': ExerciseTextB(
      steps: [
        'Túmbate boca arriba, rodillas flexionadas, pies en el suelo.',
        'Manos sobre el pecho.',
        'Con el abdomen, sube el torso hasta sentarte del todo.',
        'Vuelve despacio al suelo.',
      ],
      formTips: [
        'Muévete con el abdomen, no tirando del cuello.',
        'Baja despacio.',
      ],
      commonMistakes: [
        'Usar impulso y lanzar el torso arriba.',
        'Tirar de la cabeza con las manos.',
      ],
    ),
    'ex-090': ExerciseTextB(
      steps: [
        'Ponte recto, brazos a los lados.',
        'Corre en el sitio subiendo las rodillas alternas hasta la cadera.',
        'Aterriza de puntillas y mantén el ritmo.',
        'Mueve los brazos en coordinación con las piernas.',
      ],
      formTips: [
        'Aterrizaje suave de puntillas.',
        'Torso recto; no te inclines atrás.',
      ],
      commonMistakes: [
        'Subir muy poco las rodillas.',
        'Aterrizar rígido sobre los talones.',
      ],
    ),
    'ex-091': ExerciseTextB(
      steps: [
        'Ponte de espaldas a la pared, pies algo adelante.',
        'Pega la espalda a la pared y baja hasta que los muslos queden paralelos.',
        'Rodillas sobre los tobillos; manos en los muslos o a los lados.',
        'Quédate así hasta terminar el tiempo.',
      ],
      formTips: [
        'Zona lumbar pegada a la pared.',
        'No aguantes la respiración; respira normal.',
      ],
      commonMistakes: [
        'Bajar muy poco y acortar el recorrido.',
        'Levantar los talones del suelo.',
      ],
    ),
    'ex-092': ExerciseTextB(
      steps: [
        'Túmbate boca abajo, brazos adelante, piernas rectas.',
        'Levanta brazos y piernas del suelo a la vez.',
        'Pausa un momento arriba.',
        'Vuelve despacio al suelo.',
      ],
      formTips: [
        'Muévete despacio, sin lanzar.',
        'Mira al suelo para que el cuello quede en línea.',
      ],
      commonMistakes: [
        'Levantar brazos y piernas demasiado y dañar la espalda.',
        'Usar impulso.',
      ],
    ),
    'ex-093': ExerciseTextB(
      steps: [
        'Agarra la cuerda con ambas manos, codos cerca del cuerpo.',
        'Gira la cuerda sobre la cabeza.',
        'Salta sobre ella con saltos pequeños de puntillas.',
        'Rodillas algo flexionadas y mantén el ritmo.',
      ],
      formTips: [
        'Saltos cortos; no hace falta saltar alto.',
        'El giro sale de las muñecas, no de los hombros.',
      ],
      commonMistakes: [
        'Saltos altos y aterrizaje rígido.',
        'Girar la cuerda con todo el brazo.',
      ],
    ),
    'ex-094': ExerciseTextB(
      steps: [
        'Ajusta el sillín para que la rodilla quede algo flexionada en el punto más bajo.',
        'Siéntate en la bici y agarra el manillar.',
        'Pedalea a ritmo constante.',
        'Aumenta la resistencia poco a poco.',
      ],
      formTips: [
        'Espalda recta; no te inclines sobre el manillar.',
        'Las rodillas en línea con las puntas de los pies.',
      ],
      commonMistakes: [
        'Altura de sillín incorrecta y dolor de rodillas.',
        'Pedalear con mucha resistencia desde el inicio.',
      ],
    ),
    'ex-095': ExerciseTextB(
      steps: [
        'Siéntate en la máquina, pies sujetos en las correas, agarra el asa.',
        'Empujando con las piernas, lleva el cuerpo atrás.',
        'Luego tira del asa hacia el pecho.',
        'Extiende los brazos adelante y flexiona las rodillas para volver.',
      ],
      formTips: [
        'Orden correcto: primero piernas, luego brazos; vuelta al revés.',
        'Espalda recta; no la redondees al tirar.',
      ],
      commonMistakes: [
        'Empezar con los brazos en vez de las piernas.',
        'Redondear la espalda en el punto más adelantado.',
      ],
    ),
    'ex-096': ExerciseTextB(
      steps: [
        'Ponte recto y abre los brazos a los lados.',
        'Gira los brazos adelante en círculos pequeños.',
        'Tras unos segundos, cambia la dirección.',
        'Haz los círculos cada vez más grandes.',
      ],
      formTips: [
        'Hombros relajados; movimiento suave.',
        'Es calentamiento; no hace falta velocidad.',
      ],
      commonMistakes: [
        'Girar muy rápido y grande desde el inicio.',
        'Subir los hombros hacia las orejas.',
      ],
    ),
    'ex-097': ExerciseTextB(
      steps: [
        'Ponte recto, manos frente al pecho.',
        'Da un paso adelante a la zancada.',
        'Abajo en la zancada, gira el torso hacia la pierna delantera.',
        'Vuelve al centro y da el paso con la otra pierna.',
      ],
      formTips: [
        'Giro lento y controlado.',
        'La rodilla delantera no pasa las puntas de los pies.',
      ],
      commonMistakes: [
        'Girar rápido y perder el equilibrio.',
        'Flexionar el torso adelante en vez de girarlo.',
      ],
    ),
    'ex-098': ExerciseTextB(
      steps: [
        'Ponte junto a la pared y apóyate con una mano.',
        'Balancea una pierna despacio adelante y atrás.',
        'Aumenta poco a poco el recorrido.',
        'Cambia de pierna; también puedes balancear de lado.',
      ],
      formTips: [
        'Balanceo suave y controlado; no lances la pierna.',
        'Espalda recta.',
      ],
      commonMistakes: [
        'Balancear rápido sin control.',
        'Girar la cadera con cada balanceo.',
      ],
    ),
    'ex-099': ExerciseTextB(
      steps: [
        'Ponte recto, pies algo más anchos que los hombros.',
        'Llevando la cadera atrás, baja despacio hasta la mitad.',
        'Empuja con los pies para subir.',
        'Haz repeticiones lentas hasta calentar el cuerpo.',
      ],
      formTips: [
        'Es calentamiento; no hace falta recorrido completo.',
        'Respiración regular.',
      ],
      commonMistakes: [
        'Moverse rápido sin control.',
        'Bajar profundo con mala forma antes de calentar.',
      ],
    ),
    'ex-100': ExerciseTextB(
      steps: [
        'Ponte a cuatro patas, manos bajo los hombros, rodillas bajo la cadera.',
        'Al inhalar, arquea la espalda hacia abajo y levanta la cabeza (vaca).',
        'Al exhalar, redondea la espalda hacia arriba y baja la cabeza (gato).',
        'Alterna despacio entre posiciones, al ritmo de la respiración.',
      ],
      formTips: [
        'Muévete despacio y con la respiración.',
        'No fuerces; el estiramiento es suave.',
      ],
      commonMistakes: [
        'Moverse rápido sin coordinar la respiración.',
        'Arquear la espalda en exceso.',
      ],
    ),
  },
  AppLanguage.de: {
    'ex-051': ExerciseTextB(
      steps: [
        'Setz dich an die Preacher-Bank, Oberarmrückseiten auf dem schrägen Polster.',
        'Greif Stange oder Hantel und streck die Arme.',
        'Curl das Gewicht bis auf Schulterhöhe.',
        'Senke langsam und kontrolliert, bis die Arme fast gestreckt sind.',
      ],
      formTips: [
        'Oberarmrückseiten bleiben die ganze Zeit auf dem Polster.',
        'Ellbogen unten nicht ganz durchdrücken.',
      ],
      commonMistakes: [
        'Arme oben vom Polster abheben.',
        'Zu viel Gewicht und Ellbogenschmerzen.',
      ],
    ),
    'ex-052': ExerciseTextB(
      steps: [
        'Stell dich vor den tiefen Zug und greif die Stange.',
        'Ellbogen fest an den Körperseiten halten.',
        'Curl die Stange bis zu den Schultern.',
        'Senke die Stange langsam, bis die Arme fast gestreckt sind.',
      ],
      formTips: [
        'Kabelspannung bleibt konstant; langsam senken.',
        'Körper still halten; nicht zurücklehnen.',
      ],
      commonMistakes: [
        'Körper schwingen, um die Stange zu heben.',
        'Ellbogen nach vorn bewegen.',
      ],
    ),
    'ex-053': ExerciseTextB(
      steps: [
        'Setz dich auf eine Bank und stütz den Ellbogen an die Oberschenkelinnenseite.',
        'Halte die Hantel mit hängendem Arm.',
        'Curl die Hantel langsam bis zur Schulter.',
        'Langsam senken, dann Arm wechseln.',
      ],
      formTips: [
        'Ellbogen die ganze Zeit am Oberschenkel abgestützt.',
        'Langsam bewegen und oben pausieren.',
      ],
      commonMistakes: [
        'Mit Schulter und Rumpf nachhelfen.',
        'Schnell ohne Pause bewegen.',
      ],
    ),
    'ex-054': ExerciseTextB(
      steps: [
        'Setz dich auf eine 45-Grad-Schrägbank, Hanteln hängen an den Seiten.',
        'Curl die Hanteln zu den Schultern, Ellbogen fest.',
        'Oben kurz pausieren.',
        'Langsam senken, bis du eine volle Dehnung spürst.',
      ],
      formTips: [
        'Unten ganz strecken, um die Bizepsdehnung zu spüren.',
        'Weniger Gewicht als beim Curl im Stehen wählen.',
      ],
      commonMistakes: ['Ellbogen oben nach vorn bewegen.', 'Körper schwingen.'],
    ),
    'ex-055': ExerciseTextB(
      steps: [
        'Stell dich vor den hohen Zug und greif die Stange.',
        'Ellbogen fest an den Körperseiten halten.',
        'Drück die Stange nach unten, bis die Arme gestreckt sind.',
        'Lass die Stange langsam bis auf Brusthöhe steigen.',
      ],
      formTips: [
        'Nur die Unterarme bewegen sich; Oberarme still.',
        'Unten den Trizeps anspannen.',
      ],
      commonMistakes: [
        'Ellbogen vor und zurück bewegen.',
        'Rumpf zum Helfen nach vorn lehnen.',
      ],
    ),
    'ex-056': ExerciseTextB(
      steps: [
        'Halte eine Hantel mit beiden Händen über dem Kopf.',
        'Ellbogen nah am Kopf halten.',
        'Beug die Ellbogen und senke die Hantel hinter den Kopf.',
        'Drück sie mit dem Trizeps hoch, bis die Arme gestreckt sind.',
      ],
      formTips: [
        'Ellbogen nah am Kopf; nicht ausstellen.',
        'Rücken gerade halten, kein Hohlkreuz.',
      ],
      commonMistakes: [
        'Ellbogen zu den Seiten öffnen.',
        'Zu tief senken und Ellbogen schmerzen.',
      ],
    ),
    'ex-057': ExerciseTextB(
      steps: [
        'Leg dich auf eine Bank und halte die Stange über der Brust.',
        'Nur mit Ellbogenbeugung die Stange zur Stirn senken.',
        'Drück sie mit dem Trizeps hoch, bis die Arme gestreckt sind.',
        'Ellbogen die ganze Zeit fest halten.',
      ],
      formTips: [
        'Leicht anfangen; die Übung belastet die Ellbogen.',
        'Stange langsam senken, nicht aufschlagen.',
      ],
      commonMistakes: [
        'Oberarme vor und zurück bewegen.',
        'Zu viel Gewicht und Ellbogenschmerzen.',
      ],
    ),
    'ex-058': ExerciseTextB(
      steps: [
        'Stell dich mit dem Rücken zur Bank, Hände auf der Kante.',
        'Füße vor und Hüfte von der Bank lösen.',
        'Ellbogen beugen und Hüfte langsam senken.',
        'Mit den Handflächen drücken und Körper heben.',
      ],
      formTips: [
        'Ellbogen gehen nach hinten, nicht zu den Seiten.',
        'Schultern unten halten.',
      ],
      commonMistakes: [
        'Zu tief gehen und Schulterschmerzen.',
        'Körper schwingen.',
      ],
    ),
    'ex-059': ExerciseTextB(
      steps: [
        'Beug dich vor; Oberarm an der Seite, parallel zum Boden.',
        'Halte die Hantel mit gebeugtem Ellbogen.',
        'Nur den Ellbogen strecken und die Hantel nach hinten führen.',
        'Langsam zurück zum Start.',
      ],
      formTips: [
        'Oberarm fest und parallel zum Boden.',
        'Am Ende den Trizeps anspannen.',
      ],
      commonMistakes: [
        'Oberarm auf und ab bewegen.',
        'Zu viel Gewicht und verkürzte Bewegung.',
      ],
    ),
    'ex-060': ExerciseTextB(
      steps: [
        'Geh an den Parallelbarren und stütz dich mit gestreckten Armen.',
        'Rumpf aufrecht, Beine hinten.',
        'Ellbogen beugen und Körper langsam senken.',
        'Mit den Handflächen drücken und Körper heben.',
      ],
      formTips: [
        'Aufrechter Rumpf legt die Last auf den Trizeps.',
        'Schultern unten, weg von den Ohren.',
      ],
      commonMistakes: [
        'Zu tief gehen und Schulterschmerzen.',
        'Stark nach vorn lehnen, wird zum Brust-Dip.',
      ],
    ),
    'ex-061': ExerciseTextB(
      steps: [
        'Leg dich auf den Rücken, Knie gebeugt, Füße auf dem Boden.',
        'Hände hinter den Kopf oder auf die Brust.',
        'Mit den Bauchmuskeln die Schultern vom Boden heben.',
        'Langsam zurück; unterer Rücken bleibt am Boden.',
      ],
      formTips: [
        'Zur Decke schauen; Kinn nicht an die Brust pressen.',
        'Bewegung aus dem Bauch, nicht am Nacken ziehen.',
      ],
      commonMistakes: [
        'Kopf mit den Händen ziehen und Nackenschmerzen.',
        'Ganz aufsetzen statt kurzem Crunch.',
      ],
    ),
    'ex-062': ExerciseTextB(
      steps: [
        'Leg dich auf den Rücken, Knie 90 Grad gebeugt, Schienbeine parallel zum Boden.',
        'Hände neben dem Körper auf dem Boden.',
        'Mit dem Bauch die Hüfte heben und Knie zur Brust bringen.',
        'Hüfte langsam senken.',
      ],
      formTips: [
        'Mit dem Bauch bewegen, nicht Beine schwingen.',
        'Unterer Rücken beim Zurückgehen am Boden.',
      ],
      commonMistakes: [
        'Beine schwingen, um die Hüfte zu heben.',
        'Hüfte zu hoch heben und Rücken wölben.',
      ],
    ),
    'ex-063': ExerciseTextB(
      steps: [
        'Stütz dich auf Unterarme und Zehen, Ellbogen unter den Schultern.',
        'Körper in einer geraden Linie, Kopf bis Fersen.',
        'Bauch und Gesäß anspannen.',
        'Normal atmen und still halten, bis die Zeit endet.',
      ],
      formTips: [
        'Hüfte weder hoch noch tief; in Körperlinie.',
        'Wenn der Rücken schmerzt, Zeit verkürzen.',
      ],
      commonMistakes: [
        'Hüfte absinken lassen und Hohlkreuz.',
        'Hüfte hoch wie ein Berg halten.',
      ],
    ),
    'ex-064': ExerciseTextB(
      steps: [
        'Leg dich seitlich auf einen Unterarm, Ellbogen unter der Schulter.',
        'Füße übereinander; Körper in eine Linie heben.',
        'Bauch anspannen und Hüfte oben halten.',
        'Still halten bis zum Ende, dann Seite wechseln.',
      ],
      formTips: [
        'Hüfte in Körperlinie, nicht vor oder zurück.',
        'Freie Hand auf der Hüfte oder zur Decke.',
      ],
      commonMistakes: [
        'Hüfte absinken lassen.',
        'Rumpf vor oder zurück drehen.',
      ],
    ),
    'ex-065': ExerciseTextB(
      steps: [
        'Leg dich auf den Rücken, Hände an den Seiten, Beine gestreckt.',
        'Unteren Rücken an den Boden pressen.',
        'Gestreckte Beine bis etwa 90 Grad heben.',
        'Langsam senken; nächste Wiederholung vor Bodenkontakt starten.',
      ],
      formTips: [
        'Wölbt sich der Rücken, Knie leicht beugen.',
        'Langsam senken ist der wichtigste Teil.',
      ],
      commonMistakes: [
        'Rücken unten wölben.',
        'Beine schnell und mit Aufprall senken.',
      ],
    ),
    'ex-066': ExerciseTextB(
      steps: [
        'Häng an einer Stange, Arme gestreckt, Körper still.',
        'Gestreckte Beine bis auf Hüfthöhe heben.',
        'Oben kurz pausieren.',
        'Langsam senken, nicht schwingen.',
      ],
      formTips: [
        'Wenn schwer, erst gebeugte Knie heben.',
        'Körper still; Schwingen ruiniert die Bewegung.',
      ],
      commonMistakes: [
        'Körper schwingen, um Beine zu heben.',
        'Beine mit Hüftstoß statt Bauch heben.',
      ],
    ),
    'ex-067': ExerciseTextB(
      steps: [
        'Knie dich hin und greif das Rad mit beiden Händen vor dir am Boden.',
        'Bauch anspannen und Rad langsam vorwärts rollen.',
        'Nur so weit vor, wie der Rücken sich nicht wölbt.',
        'Mit dem Bauch zurück zum Start rollen.',
      ],
      formTips: [
        'Erst kurzen Weg üben; weit vor wölbt den Rücken.',
        'Hüfte hinten halten, nicht vorschieben.',
      ],
      commonMistakes: [
        'Rücken am weitesten Punkt wölben.',
        'Mit Armen und Rücken statt Bauch zurück.',
      ],
    ),
    'ex-068': ExerciseTextB(
      steps: [
        'Setz dich auf den Boden, Knie gebeugt, Füße am Boden oder leicht gehoben.',
        'Rumpf leicht zurücklehnen, Rücken gerade.',
        'Hände vor der Brust, Rumpf zu einer Seite drehen.',
        'Langsam zur anderen Seite drehen und weiter.',
      ],
      formTips: [
        'Drehung aus dem Rumpf, nicht nur den Armen.',
        'Leichte Hantel halten, um es schwerer zu machen.',
      ],
      commonMistakes: [
        'Rücken runden und nur mit Armen drehen.',
        'Zu schnell ohne Kontrolle bewegen.',
      ],
    ),
    'ex-069': ExerciseTextB(
      steps: [
        'Geh in die Planke auf den Handflächen, Körper in einer Linie.',
        'Ein Knie zur Brust bringen.',
        'Beine schnell wechseln, wie Laufen auf der Stelle in Planke.',
        'Hüfte still halten und Rhythmus wahren.',
      ],
      formTips: [
        'Hüfte springt nicht auf und ab; Körper still.',
        'Atmung gleichmäßig halten.',
      ],
      commonMistakes: [
        'Hüfte bei jeder Wiederholung heben.',
        'Zu schnell bewegen und Form verlieren.',
      ],
    ),
    'ex-070': ExerciseTextB(
      steps: [
        'Leg dich auf den Rücken, Hände zur Decke, Knie 90 Grad.',
        'Unteren Rücken an den Boden pressen.',
        'Rechten Arm und linkes Bein langsam zum Boden senken.',
        'Zurück zum Start, mit Gegenarm und -bein wiederholen.',
      ],
      formTips: [
        'Unterer Rücken die ganze Zeit am Boden.',
        'Langsam bewegen; Tempo ist egal.',
      ],
      commonMistakes: [
        'Rücken wölben, wenn Arm und Bein sinken.',
        'Schnell ohne Kontrolle bewegen.',
      ],
    ),
    'ex-071': ExerciseTextB(
      steps: [
        'Knie dich vor den tiefen Zug und halte das Seil hinter dem Kopf.',
        'Hüfte hinten, Rücken gerade.',
        'Mit dem Bauch den Rumpf nach unten beugen.',
        'Langsam zurück zum Start und Dehnung spüren.',
      ],
      formTips: [
        'Bewegung aus dem Bauch; Hände halten nur das Seil.',
        'Hüfte still, nicht vor und zurück.',
      ],
      commonMistakes: [
        'Aus der Hüfte beugen statt Wirbelsäule krümmen.',
        'Seil mit den Armen ziehen.',
      ],
    ),
    'ex-072': ExerciseTextB(
      steps: [
        'Stell dich neben den hohen Zug und greif den Griff mit beiden Händen.',
        'Griff über der Schulter nahe dem Zug halten.',
        'Mit Rumpfdrehung diagonal zum Gegenknie führen.',
        'Langsam zurück, dann Seite wechseln.',
      ],
      formTips: [
        'Drehung aus Rumpf und Hüfte, nicht nur Armen.',
        'Füße still; nur der Rumpf dreht.',
      ],
      commonMistakes: [
        'Rumpf beugen statt drehen.',
        'Zu viel Gewicht und Kontrolle verlieren.',
      ],
    ),
    'ex-073': ExerciseTextB(
      steps: [
        'Stell dich vor den tiefen Zug, Schlaufe am Knöchel.',
        'Hände am Gerät abstützen, leicht vorbeugen.',
        'Bein mit fast gestrecktem Knie nach hinten führen.',
        'Langsam zurück, dann Bein wechseln.',
      ],
      formTips: [
        'Am Ende das Gesäß anspannen.',
        'Rücken gerade, kein Hohlkreuz.',
      ],
      commonMistakes: [
        'Rücken wölben, um Bein zu heben.',
        'Bein schwingen statt kontrolliert bewegen.',
      ],
    ),
    'ex-074': ExerciseTextB(
      steps: [
        'Setz dich ins Gerät, Beine in den Polstern, Rücken an der Lehne.',
        'Beine öffnen, bis du Spannung an der Oberschenkelaußenseite spürst.',
        'Am Ende kurz pausieren.',
        'Beine langsam zusammenführen.',
      ],
      formTips: [
        'Langsam bewegen; Gewicht nicht fallen lassen.',
        'Rücken an der Lehne halten.',
      ],
      commonMistakes: [
        'Zu viel Gewicht und verkürzte Bewegung.',
        'Rumpf nach vorn lehnen.',
      ],
    ),
    'ex-075': ExerciseTextB(
      steps: [
        'Setz dich ins Gerät, Beine außerhalb der Polster, Rücken an der Lehne.',
        'Beine zusammenführen, bis du Druck an der Oberschenkelinnenseite spürst.',
        'Am Ende kurz pausieren.',
        'Beine langsam öffnen.',
      ],
      formTips: [
        'Langsam und kontrolliert bewegen.',
        'Rücken an der Lehne halten.',
      ],
      commonMistakes: [
        'Zu viel Gewicht und Polster zusammenschlagen.',
        'Rumpf nach vorn lehnen.',
      ],
    ),
    'ex-076': ExerciseTextB(
      steps: [
        'Setz dich ins Gerät, Fußballen auf der Plattform, Fersen frei.',
        'Knie unter dem Polster.',
        'Auf die Zehen steigen, bis die Wade ganz angespannt ist.',
        'Fersen langsam senken, bis du Dehnung spürst.',
      ],
      formTips: ['Oben pausieren; unten volle Dehnung.', 'Langsam bewegen.'],
      commonMistakes: [
        'Schwung ohne Pause nutzen.',
        'Schnell auf und ab ohne volle Bewegung.',
      ],
    ),
    'ex-077': ExerciseTextB(
      steps: [
        'Stell dich auf ein Bein, Fußballen auf einer Stufenkante.',
        'Zum Gleichgewicht an der Wand halten.',
        'Auf die Zehen steigen, bis die Wade ganz angespannt ist.',
        'Ferse langsam senken, dann Bein wechseln.',
      ],
      formTips: [
        'Unten volle Dehnung; Ferse unter die Kante.',
        'Hantel halten, um es schwerer zu machen.',
      ],
      commonMistakes: ['Schwung ohne Pause nutzen.', 'Knie zum Helfen beugen.'],
    ),
    'ex-078': ExerciseTextB(
      steps: [
        'Setz dich auf eine Bank, Unterarm auf dem Oberschenkel, Handgelenk frei, Handfläche oben.',
        'Halte die Hantel.',
        'Handgelenk nach oben beugen.',
        'Handgelenk langsam senken, bis du Dehnung spürst.',
      ],
      formTips: [
        'Nur das Handgelenk bewegt sich; Unterarm fest auf dem Oberschenkel.',
        'Leichtes Gewicht wählen.',
      ],
      commonMistakes: [
        'Unterarm und Ellbogen bewegen.',
        'Zu viel Gewicht und Handgelenkschmerzen.',
      ],
    ),
    'ex-079': ExerciseTextB(
      steps: [
        'Setz dich auf eine Bank, Unterarm auf dem Oberschenkel, Handgelenk frei, Handfläche unten.',
        'Halte die Hantel.',
        'Handgelenk nach oben beugen.',
        'Handgelenk langsam senken.',
      ],
      formTips: [
        'Nur das Handgelenk bewegt sich; Unterarm fest.',
        'Weniger Gewicht als beim Handgelenk-Curl wählen.',
      ],
      commonMistakes: [
        'Unterarm und Ellbogen bewegen.',
        'Schnell ohne Kontrolle bewegen.',
      ],
    ),
    'ex-080': ExerciseTextB(
      steps: [
        'Halte zwei schwere Hanteln an den Seiten.',
        'Steh aufrecht, Schultern zurück, Bauch angespannt.',
        'Mit kurzen, ausgeglichenen Schritten vorwärts gehen.',
        'Fest greifen und Rumpf bis zum Ende aufrecht halten.',
      ],
      formTips: [
        'Nicht zu einer Seite lehnen; gleiche Hanteln.',
        'Schritte kurz und kontrolliert.',
      ],
      commonMistakes: [
        'Körper zu einer Seite lehnen.',
        'Schnell gehen und Gleichgewicht verlieren.',
      ],
    ),
    'ex-081': ExerciseTextB(
      steps: [
        'Steh aufrecht, dann in die Hocke und Hände auf den Boden.',
        'Mit Sprung die Füße zurück in die Planke.',
        'Ein Liegestütz (für Anfänger optional).',
        'Füße vorspringen und nach oben springen.',
      ],
      formTips: [
        'Wenn Liegestütze schwer sind, erst ohne.',
        'Weich landen, Knie leicht gebeugt.',
      ],
      commonMistakes: [
        'Rücken in der Planke wölben.',
        'Steif auf den Fersen landen.',
      ],
    ),
    'ex-082': ExerciseTextB(
      steps: [
        'Steh aufrecht, Arme an den Seiten, Füße zusammen.',
        'Mit kleinem Sprung Beine öffnen und Arme über den Kopf.',
        'Mit dem nächsten Sprung zurück zum Start.',
        'Rhythmus halten und gleichmäßig atmen.',
      ],
      formTips: [
        'Weich auf den Fußballen landen.',
        'Bei Knieschmerzen ohne Sprung mit Schritten.',
      ],
      commonMistakes: [
        'Steif auf den Fersen landen.',
        'Rumpf nach vorn lehnen.',
      ],
    ),
    'ex-083': ExerciseTextB(
      steps: [
        'Steh aufrecht, Füße etwas breiter als schulterbreit.',
        'Arme vor dir halten.',
        'Hüfte zurückschieben und senken, bis die Oberschenkel parallel sind.',
        'Mit den Füßen drücken und aufstehen.',
      ],
      formTips: ['Knie in Linie mit den Zehen.', 'Fersen am Boden.'],
      commonMistakes: [
        'Knie nach innen fallen lassen.',
        'Fersen vom Boden heben.',
      ],
    ),
    'ex-084': ExerciseTextB(
      steps: [
        'In die Kniebeuge senken, Arme vorn.',
        'Mit den Füßen drücken und nach oben springen.',
        'Weich auf den Fußballen landen, direkt in die nächste Kniebeuge.',
        'Knie bei der Landung leicht gebeugt.',
      ],
      formTips: [
        'Weiche Landung ist das Wichtigste.',
        'Bei Knieschmerzen diese Übung nicht machen.',
      ],
      commonMistakes: [
        'Steif mit gestreckten Knien landen.',
        'Rücken beim Sprung wölben.',
      ],
    ),
    'ex-085': ExerciseTextB(
      steps: [
        'Steh aufrecht, Hände auf der Hüfte oder an den Seiten.',
        'Einen langen Schritt vorwärts machen.',
        'Beide Knie beugen, bis das hintere fast den Boden berührt.',
        'Mit dem vorderen Bein zurückdrücken und Bein wechseln.',
      ],
      formTips: ['Vorderes Knie nicht über die Zehen.', 'Rumpf aufrecht.'],
      commonMistakes: [
        'Zu kurzer Schritt, Druck aufs vordere Knie.',
        'Körper zu einer Seite neigen.',
      ],
    ),
    'ex-086': ExerciseTextB(
      steps: [
        'Stütz dich auf Knie und Handflächen, Hände unter den Schultern.',
        'Körper in einer Linie von Knien bis Kopf.',
        'Ellbogen beugen und Brust nahe zum Boden senken.',
        'Mit den Handflächen drücken und Körper heben.',
      ],
      formTips: [
        'Hüfte hinten; Körper in einer Linie.',
        'Ellbogen etwa 45 Grad vom Körper.',
      ],
      commonMistakes: [
        'Hüfte absinken lassen oder hoch halten.',
        'Nur halb heruntergehen.',
      ],
    ),
    'ex-087': ExerciseTextB(
      steps: [
        'Geh in die Planke, Hände unter der Brust und nah beieinander.',
        'Daumen und Zeigefinger zusammenlegen, Diamantform.',
        'Ellbogen beugen und Brust nahe zu den Händen senken.',
        'Mit den Handflächen drücken und Körper heben.',
      ],
      formTips: ['Ellbogen nah am Körper.', 'Wenn schwer, erst auf den Knien.'],
      commonMistakes: [
        'Ellbogen zu den Seiten öffnen.',
        'Hüfte absinken lassen.',
      ],
    ),
    'ex-088': ExerciseTextB(
      steps: [
        'Geh in die Planke auf Unterarmen oder Handflächen.',
        'Mit kleinem Sprung die Füße öffnen.',
        'Mit dem nächsten Sprung Füße wieder zusammen.',
        'Hüfte still halten und Rhythmus wahren.',
      ],
      formTips: [
        'Hüfte springt nicht auf und ab.',
        'Bauch die ganze Zeit angespannt.',
      ],
      commonMistakes: ['Hüfte bei jedem Sprung heben.', 'Rücken wölben.'],
    ),
    'ex-089': ExerciseTextB(
      steps: [
        'Leg dich auf den Rücken, Knie gebeugt, Füße auf dem Boden.',
        'Hände auf die Brust.',
        'Mit dem Bauch den Rumpf bis zum vollen Sitzen heben.',
        'Langsam zurück zum Boden.',
      ],
      formTips: [
        'Mit dem Bauch bewegen, nicht am Nacken ziehen.',
        'Langsam senken.',
      ],
      commonMistakes: [
        'Schwung nutzen und Rumpf hochwerfen.',
        'Kopf mit den Händen ziehen.',
      ],
    ),
    'ex-090': ExerciseTextB(
      steps: [
        'Steh aufrecht, Arme an den Seiten.',
        'Auf der Stelle laufen, Knie abwechselnd bis auf Hüfthöhe.',
        'Auf den Fußballen landen und Rhythmus halten.',
        'Arme im Takt mit den Beinen bewegen.',
      ],
      formTips: [
        'Weiche Landung auf den Fußballen.',
        'Rumpf aufrecht; nicht zurücklehnen.',
      ],
      commonMistakes: ['Knie zu wenig heben.', 'Steif auf den Fersen landen.'],
    ),
    'ex-091': ExerciseTextB(
      steps: [
        'Stell dich mit dem Rücken zur Wand, Füße etwas vorn.',
        'Rücken an die Wand pressen und senken, bis die Oberschenkel parallel sind.',
        'Knie über den Knöcheln; Hände auf den Oberschenkeln oder an den Seiten.',
        'So bleiben, bis die Zeit endet.',
      ],
      formTips: [
        'Unterer Rücken an der Wand.',
        'Atem nicht anhalten; normal atmen.',
      ],
      commonMistakes: [
        'Zu wenig senken und Bewegung verkürzen.',
        'Fersen vom Boden heben.',
      ],
    ),
    'ex-092': ExerciseTextB(
      steps: [
        'Leg dich auf den Bauch, Arme vorn, Beine gestreckt.',
        'Arme und Beine zugleich vom Boden heben.',
        'Oben kurz pausieren.',
        'Langsam zurück zum Boden.',
      ],
      formTips: [
        'Langsam bewegen, nicht werfen.',
        'Zum Boden schauen, damit der Nacken in Linie bleibt.',
      ],
      commonMistakes: [
        'Arme und Beine zu hoch heben und Rückenschmerzen.',
        'Schwung nutzen.',
      ],
    ),
    'ex-093': ExerciseTextB(
      steps: [
        'Greif das Seil mit beiden Händen, Ellbogen nah am Körper.',
        'Seil über den Kopf schwingen.',
        'Mit kleinen Sprüngen auf den Fußballen darüber springen.',
        'Knie leicht gebeugt, Rhythmus halten.',
      ],
      formTips: [
        'Sprünge kurz; hoch springen ist unnötig.',
        'Seildrehung aus den Handgelenken, nicht Schultern.',
      ],
      commonMistakes: [
        'Hohe Sprünge und steife Landung.',
        'Seil mit dem ganzen Arm drehen.',
      ],
    ),
    'ex-094': ExerciseTextB(
      steps: [
        'Sattel so einstellen, dass das Knie am tiefsten Punkt leicht gebeugt bleibt.',
        'Setz dich aufs Rad und greif den Lenker.',
        'In gleichmäßigem Rhythmus treten.',
        'Widerstand allmählich erhöhen.',
      ],
      formTips: [
        'Rücken gerade; nicht auf den Lenker lehnen.',
        'Knie in Linie mit den Zehen.',
      ],
      commonMistakes: [
        'Falsche Sattelhöhe und Knieschmerzen.',
        'Von Anfang an mit sehr hohem Widerstand treten.',
      ],
    ),
    'ex-095': ExerciseTextB(
      steps: [
        'Setz dich ans Gerät, Füße in den Schlaufen fixieren, Griff greifen.',
        'Mit den Beinen drücken und Körper zurückführen.',
        'Dann den Griff zur Brust ziehen.',
        'Arme vorstrecken und Knie beugen, zurück zum Start.',
      ],
      formTips: [
        'Richtige Reihenfolge: erst Beine, dann Arme; Rückweg umgekehrt.',
        'Rücken gerade; beim Ziehen nicht runden.',
      ],
      commonMistakes: [
        'Mit den Armen statt Beinen beginnen.',
        'Rücken am vordersten Punkt runden.',
      ],
    ),
    'ex-096': ExerciseTextB(
      steps: [
        'Steh aufrecht und öffne die Arme zu den Seiten.',
        'Arme in kleinen Kreisen vorwärts drehen.',
        'Nach wenigen Sekunden Richtung wechseln.',
        'Kreise allmählich größer machen.',
      ],
      formTips: [
        'Schultern locker; Bewegung sanft.',
        'Das ist Aufwärmen; Tempo unnötig.',
      ],
      commonMistakes: [
        'Von Anfang an sehr schnell und groß drehen.',
        'Schultern zu den Ohren heben.',
      ],
    ),
    'ex-097': ExerciseTextB(
      steps: [
        'Steh aufrecht, Hände vor der Brust.',
        'Einen Schritt vorwärts in den Ausfallschritt.',
        'Unten im Ausfallschritt den Rumpf zum vorderen Bein drehen.',
        'Zur Mitte zurück und Schritt mit dem anderen Bein.',
      ],
      formTips: [
        'Drehung langsam und kontrolliert.',
        'Vorderes Knie nicht über die Zehen.',
      ],
      commonMistakes: [
        'Schnell drehen und Gleichgewicht verlieren.',
        'Rumpf vorbeugen statt drehen.',
      ],
    ),
    'ex-098': ExerciseTextB(
      steps: [
        'Stell dich neben eine Wand und stütz dich mit einer Hand ab.',
        'Ein Bein langsam vor und zurück schwingen.',
        'Schwingweite allmählich erhöhen.',
        'Bein wechseln; auch seitlich schwingen geht.',
      ],
      formTips: [
        'Sanft und kontrolliert schwingen; Bein nicht werfen.',
        'Rücken gerade halten.',
      ],
      commonMistakes: [
        'Schnell ohne Kontrolle schwingen.',
        'Hüfte mit jedem Schwung drehen.',
      ],
    ),
    'ex-099': ExerciseTextB(
      steps: [
        'Steh aufrecht, Füße etwas breiter als schulterbreit.',
        'Hüfte zurückschieben und langsam bis zur Hälfte senken.',
        'Mit den Füßen drücken und aufstehen.',
        'Einige langsame Wiederholungen zum Aufwärmen.',
      ],
      formTips: [
        'Das ist Aufwärmen; volle Bewegung unnötig.',
        'Atmung gleichmäßig halten.',
      ],
      commonMistakes: [
        'Schnell ohne Kontrolle bewegen.',
        'Vor dem Aufwärmen tief mit schlechter Form.',
      ],
    ),
    'ex-100': ExerciseTextB(
      steps: [
        'Geh in den Vierfüßlerstand, Hände unter den Schultern, Knie unter der Hüfte.',
        'Beim Einatmen Rücken nach unten wölben und Kopf heben (Kuh).',
        'Beim Ausatmen Rücken nach oben runden und Kopf senken (Katze).',
        'Langsam zwischen den Positionen wechseln, im Atemrhythmus.',
      ],
      formTips: [
        'Langsam und mit dem Atem bewegen.',
        'Nicht drücken; Dehnung bleibt sanft.',
      ],
      commonMistakes: [
        'Schnell ohne Atemabstimmung bewegen.',
        'Rücken übermäßig wölben.',
      ],
    ),
  },
  AppLanguage.fr: {
    'ex-051': ExerciseTextB(
      steps: [
        "Assieds-toi au banc pupitre, arrière des bras sur le support incliné.",
        "Saisis la barre ou haltère et tends les bras.",
        "Monte la charge à hauteur des épaules.",
        "Descends lentement et avec contrôle jusqu'à presque tendre les bras.",
      ],
      formTips: [
        "Arrière des bras sur le support pendant tout le mouvement.",
        "Ne verrouille pas complètement les coudes en bas.",
      ],
      commonMistakes: [
        "Décoller les bras du support en haut.",
        "Trop de charge et douleur aux coudes.",
      ],
    ),
    'ex-052': ExerciseTextB(
      steps: [
        "Place-toi face à la poulie basse et saisis la barre.",
        "Garde les coudes fixes contre le corps.",
        "Monte la barre jusqu'aux épaules.",
        "Descends la barre lentement jusqu'à presque tendre les bras.",
      ],
      formTips: [
        "La tension du câble est constante ; descends lentement.",
        "Corps immobile ; ne te penche pas en arrière.",
      ],
      commonMistakes: [
        "Balancer le corps pour monter la barre.",
        "Avancer les coudes.",
      ],
    ),
    'ex-053': ExerciseTextB(
      steps: [
        "Assieds-toi sur un banc, coude appuyé à l'intérieur de la cuisse.",
        "Tiens l'haltère, bras pendant.",
        "Monte l'haltère lentement jusqu'à l'épaule.",
        "Descends lentement, puis change de bras.",
      ],
      formTips: [
        "Coude appuyé à la cuisse pendant tout le mouvement.",
        "Bouge lentement et marque une pause en haut.",
      ],
      commonMistakes: [
        "Aider avec l'épaule et le torse.",
        "Bouger vite sans pause.",
      ],
    ),
    'ex-054': ExerciseTextB(
      steps: [
        "Assieds-toi sur un banc incliné à 45 degrés, haltères pendants sur les côtés.",
        "Monte les haltères aux épaules, coudes fixes.",
        "Pause un instant en haut.",
        "Descends lentement jusqu'à sentir un étirement complet.",
      ],
      formTips: [
        "Tends complètement en bas pour sentir le biceps.",
        "Choisis plus léger que pour le curl debout.",
      ],
      commonMistakes: ["Avancer les coudes en haut.", "Balancer le corps."],
    ),
    'ex-055': ExerciseTextB(
      steps: [
        "Place-toi face à la poulie haute et saisis la barre.",
        "Garde les coudes fixes contre le corps.",
        "Pousse la barre vers le bas jusqu'à tendre les bras.",
        "Laisse la barre remonter lentement à hauteur de poitrine.",
      ],
      formTips: [
        "Seuls les avant-bras bougent ; bras immobiles.",
        "Contracte les triceps en bas.",
      ],
      commonMistakes: [
        "Bouger les coudes en avant et en arrière.",
        "Pencher le torse en avant pour aider.",
      ],
    ),
    'ex-056': ExerciseTextB(
      steps: [
        "Tiens un haltère à deux mains au-dessus de la tête.",
        "Garde les coudes près de la tête.",
        "Fléchis les coudes pour descendre l'haltère derrière la tête.",
        "Pousse avec les triceps jusqu'à tendre les bras.",
      ],
      formTips: [
        "Coudes près de la tête ; ne les écarte pas.",
        "Dos droit, sans cambrer.",
      ],
      commonMistakes: [
        "Écarter les coudes sur les côtés.",
        "Descendre trop bas et douleur aux coudes.",
      ],
    ),
    'ex-057': ExerciseTextB(
      steps: [
        "Allonge-toi sur un banc, barre au-dessus de la poitrine.",
        "En fléchissant seulement les coudes, descends la barre vers le front.",
        "Pousse avec les triceps jusqu'à tendre les bras.",
        "Garde les coudes fixes pendant tout le mouvement.",
      ],
      formTips: [
        "Commence léger ; cet exercice charge les coudes.",
        "Descends la barre lentement, sans choc.",
      ],
      commonMistakes: [
        "Bouger les bras en avant et en arrière.",
        "Trop de charge et douleur aux coudes.",
      ],
    ),
    'ex-058': ExerciseTextB(
      steps: [
        "Dos à un banc, mains sur le bord.",
        "Avance les pieds et décolle les hanches du banc.",
        "Fléchis les coudes pour descendre les hanches lentement.",
        "Pousse sur les paumes pour remonter le corps.",
      ],
      formTips: [
        "Les coudes partent en arrière, pas sur les côtés.",
        "Garde les épaules basses.",
      ],
      commonMistakes: [
        "Descendre trop bas et douleur aux épaules.",
        "Balancer le corps.",
      ],
    ),
    'ex-059': ExerciseTextB(
      steps: [
        "Penche-toi en avant ; bras contre le corps, parallèle au sol.",
        "Tiens l'haltère, coude fléchi.",
        "Tends seulement le coude pour emmener l'haltère en arrière.",
        "Reviens lentement au départ.",
      ],
      formTips: [
        "Bras fixe et parallèle au sol pendant tout le mouvement.",
        "Contracte le triceps à la fin.",
      ],
      commonMistakes: [
        "Bouger le bras de haut en bas.",
        "Trop de charge et amplitude raccourcie.",
      ],
    ),
    'ex-060': ExerciseTextB(
      steps: [
        "Monte aux barres parallèles et tiens-toi bras tendus.",
        "Torse vertical, jambes en arrière.",
        "Fléchis les coudes pour descendre le corps lentement.",
        "Pousse sur les paumes pour remonter le corps.",
      ],
      formTips: [
        "Le torse vertical met la charge sur les triceps.",
        "Épaules basses, loin des oreilles.",
      ],
      commonMistakes: [
        "Descendre trop bas et douleur aux épaules.",
        "Se pencher beaucoup en avant, devient un dip poitrine.",
      ],
    ),
    'ex-061': ExerciseTextB(
      steps: [
        "Allonge-toi sur le dos, genoux fléchis, pieds au sol.",
        "Mains derrière la tête ou sur la poitrine.",
        "Contracte les abdominaux pour décoller les épaules du sol.",
        "Reviens lentement ; bas du dos au sol.",
      ],
      formTips: [
        "Regard vers le plafond ; menton non collé à la poitrine.",
        "Le mouvement vient des abdominaux, pas en tirant le cou.",
      ],
      commonMistakes: [
        "Tirer la tête avec les mains et douleur au cou.",
        "S'asseoir complètement au lieu d'un crunch court.",
      ],
    ),
    'ex-062': ExerciseTextB(
      steps: [
        "Allonge-toi sur le dos, genoux à 90 degrés, tibias parallèles au sol.",
        "Mains au sol sur les côtés.",
        "Avec les abdominaux, soulève les hanches et rapproche les genoux de la poitrine.",
        "Descends les hanches lentement.",
      ],
      formTips: [
        "Bouge avec les abdominaux, pas en balançant les jambes.",
        "Bas du dos au sol au retour.",
      ],
      commonMistakes: [
        "Balancer les jambes pour soulever les hanches.",
        "Soulever trop les hanches et cambrer le dos.",
      ],
    ),
    'ex-063': ExerciseTextB(
      steps: [
        "Appuie-toi sur avant-bras et pointes de pieds, coudes sous les épaules.",
        "Corps en une ligne droite, de la tête aux talons.",
        "Contracte abdominaux et fessiers.",
        "Respire normalement et reste immobile jusqu'à la fin du temps.",
      ],
      formTips: [
        "Hanches ni hautes ni basses ; dans la ligne du corps.",
        "Si le dos fait mal, raccourcis le temps.",
      ],
      commonMistakes: [
        "Laisser tomber les hanches et cambrer le dos.",
        "Garder les hanches hautes comme une montagne.",
      ],
    ),
    'ex-064': ExerciseTextB(
      steps: [
        "Allonge-toi sur le côté sur un avant-bras, coude sous l'épaule.",
        "Pieds l'un sur l'autre ; soulève le corps en une ligne.",
        "Contracte les abdominaux et garde les hanches hautes.",
        "Reste immobile jusqu'à la fin, puis change de côté.",
      ],
      formTips: [
        "Hanches dans la ligne du corps, sans avancer ni reculer.",
        "Main libre sur la hanche ou vers le plafond.",
      ],
      commonMistakes: [
        "Laisser tomber les hanches.",
        "Tourner le torse en avant ou en arrière.",
      ],
    ),
    'ex-065': ExerciseTextB(
      steps: [
        "Allonge-toi sur le dos, mains sur les côtés, jambes tendues.",
        "Colle le bas du dos au sol.",
        "Monte les jambes tendues jusqu'à environ 90 degrés.",
        "Descends lentement ; commence la répétition suivante avant de toucher le sol.",
      ],
      formTips: [
        "Si le dos se cambre, fléchis légèrement les genoux.",
        "Descendre lentement est la partie clé.",
      ],
      commonMistakes: [
        "Cambrer le dos en bas.",
        "Descendre les jambes vite avec un choc.",
      ],
    ),
    'ex-066': ExerciseTextB(
      steps: [
        "Suspends-toi à une barre, bras tendus, corps immobile.",
        "Monte les jambes tendues à hauteur des hanches.",
        "Pause un instant en haut.",
        "Descends lentement, sans balancer.",
      ],
      formTips: [
        "Si c'est difficile, monte d'abord les genoux fléchis.",
        "Corps immobile ; balancer ruine le mouvement.",
      ],
      commonMistakes: [
        "Balancer le corps pour monter les jambes.",
        "Monter les jambes en poussant des hanches au lieu des abdominaux.",
      ],
    ),
    'ex-067': ExerciseTextB(
      steps: [
        "À genoux, saisis la roue à deux mains au sol devant toi.",
        "Contracte les abdominaux et roule lentement en avant.",
        "Avance seulement jusqu'où le dos ne se cambre pas.",
        "Avec les abdominaux, roule en arrière au départ.",
      ],
      formTips: [
        "Pratique d'abord une courte amplitude ; aller loin cambre le dos.",
        "Hanches en arrière, ne les pousse pas en avant.",
      ],
      commonMistakes: [
        "Cambrer le dos au point le plus loin.",
        "Revenir avec bras et dos au lieu des abdominaux.",
      ],
    ),
    'ex-068': ExerciseTextB(
      steps: [
        "Assieds-toi au sol, genoux fléchis, pieds au sol ou légèrement levés.",
        "Penche le torse légèrement en arrière, dos droit.",
        "Mains devant la poitrine, tourne le torse d'un côté.",
        "Tourne lentement de l'autre côté et continue.",
      ],
      formTips: [
        "La rotation vient du torse, pas seulement des bras.",
        "Tiens un haltère léger pour durcir.",
      ],
      commonMistakes: [
        "Arrondir le dos et tourner seulement avec les bras.",
        "Bouger très vite sans contrôle.",
      ],
    ),
    'ex-069': ExerciseTextB(
      steps: [
        "Place-toi en planche sur les paumes, corps en une ligne.",
        "Rapproche un genou de la poitrine.",
        "Change de jambe vite, comme courir sur place en planche.",
        "Hanches immobiles et garde le rythme.",
      ],
      formTips: [
        "Les hanches ne sautent pas de haut en bas ; corps immobile.",
        "Respiration régulière.",
      ],
      commonMistakes: [
        "Soulever les hanches à chaque répétition.",
        "Bouger très vite et perdre la forme.",
      ],
    ),
    'ex-070': ExerciseTextB(
      steps: [
        "Allonge-toi sur le dos, mains vers le plafond, genoux à 90 degrés.",
        "Colle le bas du dos au sol.",
        "Descends lentement le bras droit et la jambe gauche vers le sol.",
        "Reviens au départ et répète avec bras et jambe opposés.",
      ],
      formTips: [
        "Bas du dos collé au sol pendant tout le mouvement.",
        "Bouge lentement ; la vitesse ne compte pas.",
      ],
      commonMistakes: [
        "Cambrer le dos quand bras et jambe descendent.",
        "Bouger vite sans contrôle.",
      ],
    ),
    'ex-071': ExerciseTextB(
      steps: [
        "À genoux face à la poulie basse, corde derrière la tête.",
        "Hanches en arrière, dos droit.",
        "Avec les abdominaux, fléchis le torse vers le bas.",
        "Reviens lentement au départ et sens l'étirement.",
      ],
      formTips: [
        "Le mouvement vient des abdominaux ; les mains tiennent seulement la corde.",
        "Hanches immobiles, sans aller en arrière et en avant.",
      ],
      commonMistakes: [
        "Fléchir depuis les hanches au lieu de courber la colonne.",
        "Tirer la corde avec les bras.",
      ],
    ),
    'ex-072': ExerciseTextB(
      steps: [
        "Place-toi à côté de la poulie haute, poignée à deux mains.",
        "Garde la poignée au-dessus de l'épaule proche de la poulie.",
        "En tournant le torse, emmène-la en diagonale au genou opposé.",
        "Reviens lentement, puis change de côté.",
      ],
      formTips: [
        "La rotation vient du torse et des hanches, pas seulement des bras.",
        "Pieds immobiles ; seul le torse tourne.",
      ],
      commonMistakes: [
        "Fléchir le torse au lieu de le tourner.",
        "Trop de charge et perte de contrôle.",
      ],
    ),
    'ex-073': ExerciseTextB(
      steps: [
        "Place-toi face à la poulie basse, sangle à la cheville.",
        "Mains appuyées à la machine, penche-toi légèrement en avant.",
        "Emmène la jambe en arrière, genou presque tendu.",
        "Reviens lentement, puis change de jambe.",
      ],
      formTips: ["Contracte le fessier à la fin.", "Dos droit, sans cambrer."],
      commonMistakes: [
        "Cambrer le dos pour soulever la jambe.",
        "Balancer la jambe au lieu d'un mouvement contrôlé.",
      ],
    ),
    'ex-074': ExerciseTextB(
      steps: [
        "Assieds-toi dans la machine, jambes dans les coussins, dos au dossier.",
        "Écarte les jambes jusqu'à sentir la tension à l'extérieur des cuisses.",
        "Pause un instant à la fin.",
        "Rapproche les jambes lentement.",
      ],
      formTips: [
        "Bouge lentement ; ne laisse pas tomber la charge.",
        "Dos collé au dossier.",
      ],
      commonMistakes: [
        "Trop de charge et amplitude raccourcie.",
        "Pencher le torse en avant.",
      ],
    ),
    'ex-075': ExerciseTextB(
      steps: [
        "Assieds-toi dans la machine, jambes hors des coussins, dos au dossier.",
        "Rapproche les jambes jusqu'à sentir la pression à l'intérieur des cuisses.",
        "Pause un instant à la fin.",
        "Écarte les jambes lentement.",
      ],
      formTips: ["Bouge lentement et avec contrôle.", "Dos collé au dossier."],
      commonMistakes: [
        "Trop de charge et coussins qui se cognent.",
        "Pencher le torse en avant.",
      ],
    ),
    'ex-076': ExerciseTextB(
      steps: [
        "Assieds-toi dans la machine, avant-pieds sur la plateforme, talons libres.",
        "Genoux sous le coussin.",
        "Monte sur les pointes jusqu'à contracter complètement le mollet.",
        "Descends les talons lentement jusqu'à sentir l'étirement.",
      ],
      formTips: [
        "Pause en haut ; étirement complet en bas.",
        "Bouge lentement.",
      ],
      commonMistakes: [
        "Utiliser l'élan sans pause.",
        "Monter et descendre vite sans amplitude complète.",
      ],
    ),
    'ex-077': ExerciseTextB(
      steps: [
        "Tiens-toi sur une jambe, avant-pied sur le bord d'une marche.",
        "Tiens le mur pour l'équilibre.",
        "Monte sur les pointes jusqu'à contracter complètement le mollet.",
        "Descends le talon lentement, puis change de jambe.",
      ],
      formTips: [
        "Étirement complet en bas ; talon sous le bord.",
        "Tiens un haltère pour durcir.",
      ],
      commonMistakes: [
        "Utiliser l'élan sans pause.",
        "Fléchir le genou pour aider.",
      ],
    ),
    'ex-078': ExerciseTextB(
      steps: [
        "Assieds-toi sur un banc, avant-bras sur la cuisse, poignet libre, paume en haut.",
        "Tiens l'haltère.",
        "Fléchis le poignet vers le haut.",
        "Descends le poignet lentement jusqu'à sentir l'étirement.",
      ],
      formTips: [
        "Seul le poignet bouge ; avant-bras fixe sur la cuisse.",
        "Choisis une charge légère.",
      ],
      commonMistakes: [
        "Bouger l'avant-bras et le coude.",
        "Trop de charge et douleur au poignet.",
      ],
    ),
    'ex-079': ExerciseTextB(
      steps: [
        "Assieds-toi sur un banc, avant-bras sur la cuisse, poignet libre, paume en bas.",
        "Tiens l'haltère.",
        "Fléchis le poignet vers le haut.",
        "Descends le poignet lentement.",
      ],
      formTips: [
        "Seul le poignet bouge ; avant-bras fixe.",
        "Choisis plus léger que pour le curl de poignet.",
      ],
      commonMistakes: [
        "Bouger l'avant-bras et le coude.",
        "Bouger vite sans contrôle.",
      ],
    ),
    'ex-080': ExerciseTextB(
      steps: [
        "Tiens deux haltères lourds sur les côtés.",
        "Tiens-toi droit, épaules en arrière, abdominaux contractés.",
        "Avance à pas courts et équilibrés.",
        "Tiens fermement et torse droit jusqu'à la fin.",
      ],
      formTips: [
        "Ne te penche pas d'un côté ; haltères égaux.",
        "Pas courts et contrôlés.",
      ],
      commonMistakes: [
        "Pencher le corps d'un côté.",
        "Marcher vite et perdre l'équilibre.",
      ],
    ),
    'ex-081': ExerciseTextB(
      steps: [
        "Tiens-toi droit, puis accroupis-toi et mains au sol.",
        "Saute pieds en arrière en planche.",
        "Une pompe (optionnelle pour débutants).",
        "Saute pieds en avant et saute vers le haut.",
      ],
      formTips: [
        "Si la pompe est difficile, commence sans.",
        "Atterris en douceur, genoux légèrement fléchis.",
      ],
      commonMistakes: [
        "Cambrer le dos en planche.",
        "Atterrir raide sur les talons.",
      ],
    ),
    'ex-082': ExerciseTextB(
      steps: [
        "Tiens-toi droit, bras sur les côtés, pieds joints.",
        "Petit saut, écarte les jambes et monte les bras au-dessus de la tête.",
        "Saut suivant, reviens au départ.",
        "Garde le rythme et respire régulièrement.",
      ],
      formTips: [
        "Atterris en douceur sur les avant-pieds.",
        "Si les genoux font mal, fais-le en pas sans sauter.",
      ],
      commonMistakes: [
        "Atterrir raide sur les talons.",
        "Pencher le torse en avant.",
      ],
    ),
    'ex-083': ExerciseTextB(
      steps: [
        "Tiens-toi droit, pieds un peu plus larges que les épaules.",
        "Garde les bras devant toi.",
        "Hanches en arrière, descends jusqu'à cuisses parallèles.",
        "Pousse sur les pieds pour remonter.",
      ],
      formTips: ["Genoux dans l'axe des pointes de pieds.", "Talons au sol."],
      commonMistakes: [
        "Genoux qui rentrent vers l'intérieur.",
        "Décoller les talons du sol.",
      ],
    ),
    'ex-084': ExerciseTextB(
      steps: [
        "Descends en squat, bras devant.",
        "Pousse sur les pieds et saute vers le haut.",
        "Atterris en douceur sur les avant-pieds, directement dans le squat suivant.",
        "Genoux légèrement fléchis à l'atterrissage.",
      ],
      formTips: [
        "L'atterrissage doux est le plus important.",
        "Si les genoux font mal, ne fais pas cet exercice.",
      ],
      commonMistakes: [
        "Atterrir raide genoux tendus.",
        "Cambrer le dos dans le saut.",
      ],
    ),
    'ex-085': ExerciseTextB(
      steps: [
        "Tiens-toi droit, mains sur les hanches ou sur les côtés.",
        "Fais un grand pas en avant.",
        "Fléchis les deux genoux jusqu'à genou arrière près du sol.",
        "Pousse sur la jambe avant pour revenir et change de jambe.",
      ],
      formTips: [
        "Le genou avant ne dépasse pas les pointes de pieds.",
        "Torse droit.",
      ],
      commonMistakes: [
        "Pas trop court et pression sur le genou avant.",
        "Pencher le corps d'un côté.",
      ],
    ),
    'ex-086': ExerciseTextB(
      steps: [
        "Appuie-toi sur genoux et paumes, mains sous les épaules.",
        "Corps en une ligne des genoux à la tête.",
        "Fléchis les coudes pour descendre la poitrine près du sol.",
        "Pousse sur les paumes pour remonter le corps.",
      ],
      formTips: [
        "Hanches en arrière ; corps en une ligne.",
        "Coudes à environ 45 degrés du corps.",
      ],
      commonMistakes: [
        "Laisser tomber les hanches ou les garder hautes.",
        "Descendre seulement à moitié.",
      ],
    ),
    'ex-087': ExerciseTextB(
      steps: [
        "Place-toi en planche, mains sous la poitrine et proches.",
        "Colle pouces et index en forme de diamant.",
        "Fléchis les coudes pour descendre la poitrine près des mains.",
        "Pousse sur les paumes pour remonter le corps.",
      ],
      formTips: [
        "Coudes près du corps.",
        "Si c'est difficile, commence à genoux.",
      ],
      commonMistakes: [
        "Écarter les coudes sur les côtés.",
        "Laisser tomber les hanches.",
      ],
    ),
    'ex-088': ExerciseTextB(
      steps: [
        "Place-toi en planche sur avant-bras ou paumes.",
        "Petit saut, écarte les pieds.",
        "Saut suivant, rapproche les pieds.",
        "Hanches immobiles et garde le rythme.",
      ],
      formTips: [
        "Les hanches ne sautent pas de haut en bas.",
        "Abdominaux contractés pendant tout le mouvement.",
      ],
      commonMistakes: [
        "Soulever les hanches à chaque saut.",
        "Cambrer le dos.",
      ],
    ),
    'ex-089': ExerciseTextB(
      steps: [
        "Allonge-toi sur le dos, genoux fléchis, pieds au sol.",
        "Mains sur la poitrine.",
        "Avec les abdominaux, monte le torse jusqu'à t'asseoir complètement.",
        "Reviens lentement au sol.",
      ],
      formTips: [
        "Bouge avec les abdominaux, pas en tirant le cou.",
        "Descends lentement.",
      ],
      commonMistakes: [
        "Utiliser l'élan et lancer le torse en haut.",
        "Tirer la tête avec les mains.",
      ],
    ),
    'ex-090': ExerciseTextB(
      steps: [
        "Tiens-toi droit, bras sur les côtés.",
        "Cours sur place en montant les genoux en alternance à hauteur des hanches.",
        "Atterris sur les avant-pieds et garde le rythme.",
        "Bouge les bras en coordination avec les jambes.",
      ],
      formTips: [
        "Atterrissage doux sur les avant-pieds.",
        "Torse droit ; ne te penche pas en arrière.",
      ],
      commonMistakes: [
        "Monter très peu les genoux.",
        "Atterrir raide sur les talons.",
      ],
    ),
    'ex-091': ExerciseTextB(
      steps: [
        "Dos au mur, pieds un peu devant.",
        "Colle le dos au mur et descends jusqu'à cuisses parallèles.",
        "Genoux au-dessus des chevilles ; mains sur les cuisses ou sur les côtés.",
        "Reste ainsi jusqu'à la fin du temps.",
      ],
      formTips: [
        "Bas du dos collé au mur.",
        "Ne retiens pas ta respiration ; respire normalement.",
      ],
      commonMistakes: [
        "Descendre très peu et raccourcir l'amplitude.",
        "Décoller les talons du sol.",
      ],
    ),
    'ex-092': ExerciseTextB(
      steps: [
        "Allonge-toi sur le ventre, bras devant, jambes tendues.",
        "Soulève bras et jambes du sol en même temps.",
        "Pause un instant en haut.",
        "Reviens lentement au sol.",
      ],
      formTips: [
        "Bouge lentement, sans lancer.",
        "Regard vers le sol pour garder le cou en ligne.",
      ],
      commonMistakes: [
        "Soulever bras et jambes trop haut et douleur au dos.",
        "Utiliser l'élan.",
      ],
    ),
    'ex-093': ExerciseTextB(
      steps: [
        "Saisis la corde à deux mains, coudes près du corps.",
        "Fais tourner la corde au-dessus de la tête.",
        "Saute par-dessus à petits sauts sur les avant-pieds.",
        "Genoux légèrement fléchis et garde le rythme.",
      ],
      formTips: [
        "Sauts courts ; inutile de sauter haut.",
        "La rotation vient des poignets, pas des épaules.",
      ],
      commonMistakes: [
        "Sauts hauts et atterrissage raide.",
        "Faire tourner la corde avec tout le bras.",
      ],
    ),
    'ex-094': ExerciseTextB(
      steps: [
        "Règle la selle pour garder le genou légèrement fléchi au point le plus bas.",
        "Assieds-toi sur le vélo et saisis le guidon.",
        "Pédale à rythme régulier.",
        "Augmente la résistance progressivement.",
      ],
      formTips: [
        "Dos droit ; ne te penche pas sur le guidon.",
        "Genoux dans l'axe des pointes de pieds.",
      ],
      commonMistakes: [
        "Mauvaise hauteur de selle et douleur aux genoux.",
        "Pédaler avec une très forte résistance dès le début.",
      ],
    ),
    'ex-095': ExerciseTextB(
      steps: [
        "Assieds-toi dans la machine, pieds fixés dans les sangles, saisis la poignée.",
        "En poussant des jambes, emmène le corps en arrière.",
        "Puis tire la poignée vers la poitrine.",
        "Tends les bras devant et fléchis les genoux pour revenir.",
      ],
      formTips: [
        "Bon ordre : d'abord les jambes, puis les bras ; retour inverse.",
        "Dos droit ; ne l'arrondis pas en tirant.",
      ],
      commonMistakes: [
        "Commencer par les bras au lieu des jambes.",
        "Arrondir le dos au point le plus avancé.",
      ],
    ),
    'ex-096': ExerciseTextB(
      steps: [
        "Tiens-toi droit et ouvre les bras sur les côtés.",
        "Tourne les bras en avant en petits cercles.",
        "Après quelques secondes, change de direction.",
        "Agrandis les cercles progressivement.",
      ],
      formTips: [
        "Épaules détendues ; mouvement doux.",
        "C'est un échauffement ; vitesse inutile.",
      ],
      commonMistakes: [
        "Tourner très vite et grand dès le début.",
        "Monter les épaules vers les oreilles.",
      ],
    ),
    'ex-097': ExerciseTextB(
      steps: [
        "Tiens-toi droit, mains devant la poitrine.",
        "Fais un pas en avant en fente.",
        "En bas de la fente, tourne le torse vers la jambe avant.",
        "Reviens au centre et pas avec l'autre jambe.",
      ],
      formTips: [
        "Rotation lente et contrôlée.",
        "Le genou avant ne dépasse pas les pointes de pieds.",
      ],
      commonMistakes: [
        "Tourner vite et perdre l'équilibre.",
        "Fléchir le torse en avant au lieu de le tourner.",
      ],
    ),
    'ex-098': ExerciseTextB(
      steps: [
        "Place-toi à côté d'un mur, une main appuyée.",
        "Balance une jambe lentement en avant et en arrière.",
        "Augmente progressivement l'amplitude.",
        "Change de jambe ; tu peux aussi balancer sur le côté.",
      ],
      formTips: [
        "Balancement doux et contrôlé ; ne lance pas la jambe.",
        "Dos droit.",
      ],
      commonMistakes: [
        "Balancer vite sans contrôle.",
        "Tourner les hanches à chaque balancement.",
      ],
    ),
    'ex-099': ExerciseTextB(
      steps: [
        "Tiens-toi droit, pieds un peu plus larges que les épaules.",
        "Hanches en arrière, descends lentement jusqu'à mi-hauteur.",
        "Pousse sur les pieds pour remonter.",
        "Quelques répétitions lentes pour échauffer le corps.",
      ],
      formTips: [
        "C'est un échauffement ; amplitude complète inutile.",
        "Respiration régulière.",
      ],
      commonMistakes: [
        "Bouger vite sans contrôle.",
        "Descendre profond avec mauvaise forme avant l'échauffement.",
      ],
    ),
    'ex-100': ExerciseTextB(
      steps: [
        "À quatre pattes, mains sous les épaules, genoux sous les hanches.",
        "En inspirant, cambre le dos vers le bas et lève la tête (vache).",
        "En expirant, arrondis le dos vers le haut et baisse la tête (chat).",
        "Alterne lentement entre les positions, au rythme de la respiration.",
      ],
      formTips: [
        "Bouge lentement et avec la respiration.",
        "Ne force pas ; l'étirement reste doux.",
      ],
      commonMistakes: [
        "Bouger vite sans coordonner la respiration.",
        "Cambrer le dos excessivement.",
      ],
    ),
  },
};
