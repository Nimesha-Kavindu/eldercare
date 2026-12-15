/// Complete trilingual localization dictionary for Sinhala (si), Tamil (ta),
/// and English (en) tailored for Sri Lankan senior citizens and caregivers.
class AppTranslations {
  AppTranslations._();

  static const Map<String, Map<String, String>> _strings = {
    'app_title': {
      'si': 'සුවමතක',
      'ta': 'சுவமதக',
      'en': 'SuwaMathaka',
    },
    'app_subtitle': {
      'si': 'ඔබේ බෙහෙත් වෙලාවට මතක් කරන්නා',
      'ta': 'உங்கள் மருந்து நேர நினைவூட்டி',
      'en': 'Your Daily Medicine Companion',
    },
    // Greetings & Time Periods
    'morning': {
      'si': 'උදෑසන',
      'ta': 'காலை',
      'en': 'Morning',
    },
    'afternoon': {
      'si': 'දහවල්',
      'ta': 'மதியம்',
      'en': 'Afternoon',
    },
    'night': {
      'si': 'රාත්‍රී',
      'ta': 'இரவு',
      'en': 'Night',
    },
    'good_morning': {
      'si': 'සුභ උදෑසනක්!',
      'ta': 'காலை வணக்கம்!',
      'en': 'Good Morning!',
    },
    'good_afternoon': {
      'si': 'සුභ දහවලක්!',
      'ta': 'மதிய வணக்கம்!',
      'en': 'Good Afternoon!',
    },
    'good_evening': {
      'si': 'සුභ සැන්දෑවක්!',
      'ta': 'மாலை வணக்கம்!',
      'en': 'Good Evening!',
    },
    // Meal Timings
    'before_meal': {
      'si': 'කෑමට පෙර',
      'ta': 'உணவுக்கு முன்',
      'en': 'Before Meal',
    },
    'after_meal': {
      'si': 'කෑමට පසු',
      'ta': 'உணவுக்குப் பின்',
      'en': 'After Meal',
    },
    'with_meal': {
      'si': 'කෑම සමඟ',
      'ta': 'உணவுடன்',
      'en': 'With Meal',
    },
    // Onboarding & Pairing
    'onboarding_welcome': {
      'si': 'ආයුබෝවන්! සුවමතක වෙත සාදරයෙන් පිළිගනිමු',
      'ta': 'வணக்கம்! சுவமதக உங்களை வரவேற்கிறது',
      'en': 'Ayubowan! Welcome to SuwaMathaka',
    },
    'pairing_instruction': {
      'si': 'ඔබේ දරුවාට හෝ රැකබලා ගන්නාට පහත අංක 6 ලබා දෙන්න:',
      'ta': 'உங்கள் பிள்ளை அல்லது பராமரிப்பாளரிடம் இந்த 6 இலக்க எண்ணைக் கொடுக்கவும்:',
      'en': 'Share this 6-digit code with your family caregiver:',
    },
    'pairing_code_label': {
      'si': 'සම්බන්ධ කිරීමේ අංකය',
      'ta': 'இணைப்பு எண்',
      'en': 'PAIRING CODE',
    },
    'setup_directly': {
      'si': 'බෙහෙත් දැන්ම ඇතුළත් කරන්න',
      'ta': 'மருந்துகளை நேரடியாக அமைக்கவும்',
      'en': 'Set Up Medicines Directly',
    },
    'continue_to_home': {
      'si': 'මුල් පිටුවට යන්න',
      'ta': 'முகப்புக்குச் செல்லவும்',
      'en': 'Continue to Home',
    },
    // Home Screen
    'todays_medicines': {
      'si': 'අද බෙහෙත් වේල්',
      'ta': 'இன்றைய மருந்துகள்',
      'en': "Today's Medicines",
    },
    'no_medicines_yet': {
      'si': 'තවම බෙහෙත් ඇතුළත් කර නැත.\nපහත බොත්තම ඔබා බෙහෙත් එක් කරන්න.',
      'ta': 'இன்னும் மருந்துகள் சேர்க்கப்படவில்லை.\nகீழே உள்ள பொத்தானை அழுத்தி சேர்க்கவும்.',
      'en': 'No medicines added yet.\nTap the button below to add medicines.',
    },
    'add_medicine': {
      'si': 'නව බෙහෙතක් එක් කරන්න',
      'ta': 'புதிய மருந்து சேர்க்கவும்',
      'en': 'Add Medicine',
    },
    'history_button': {
      'si': 'බෙහෙත් වාර්තාව',
      'ta': 'மருந்து வரலாறு',
      'en': 'History',
    },
    'test_alarm': {
      'si': 'එලාම් පරීක්ෂා කරන්න',
      'ta': 'அலாரத்தைச் சோதிக்கவும்',
      'en': 'Test Alarm',
    },
    // Status labels
    'taken': {
      'si': 'බිව්වා',
      'ta': 'எடுத்தாச்சு',
      'en': 'TAKEN',
    },
    'snoozed': {
      'si': 'පස්සේ',
      'ta': 'பிறகு',
      'en': 'SNOOZED',
    },
    'missed': {
      'si': 'මග හැරුණා',
      'ta': 'தவறியது',
      'en': 'MISSED',
    },
    'pending': {
      'si': 'නියමිතයි',
      'ta': 'நிலுவையில்',
      'en': 'DUE',
    },
    'mark_taken': {
      'si': 'බිව්වා',
      'ta': 'மருந்து எடுத்தேன்',
      'en': 'MARK TAKEN',
    },
    // Alarm Screen
    'alarm_title': {
      'si': 'බෙහෙත් බීමට වෙලාව හරි!',
      'ta': 'மருந்து எடுக்கும் நேரம்!',
      'en': 'Time for Your Medicine!',
    },
    'alarm_taken_btn': {
      'si': 'බිව්වා / TAKEN',
      'ta': 'எடுத்தாச்சு / TAKEN',
      'en': 'TAKEN',
    },
    'alarm_snooze_btn': {
      'si': 'පස්සේ / SNOOZE 15 MIN',
      'ta': '15 நிமிடம் கழித்து / SNOOZE',
      'en': 'SNOOZE 15 MIN',
    },
    'snooze_limit_reached': {
      'si': 'අවසන් මතක් කිරීම! කරුණාකර දැන් බෙහෙත් බොන්න.',
      'ta': 'இறுதி நினைவூட்டல்! தயவுசெய்து இப்போது மருந்து எடுக்கவும்.',
      'en': 'Final reminder! Please take your medicine now.',
    },
    'speak_again': {
      'si': 'හඬින් අසන්න',
      'ta': 'மீண்டும் கேட்கவும்',
      'en': 'Read Aloud Again',
    },
    // Voice Cues
    'voice_morning_cue': {
      'si': 'උදෑසන බෙහෙත් වෙලාව හරි.',
      'ta': 'காலை மருந்து எடுக்கும் நேரம் வந்துவிட்டது.',
      'en': 'It is time for your morning medicine.',
    },
    'voice_afternoon_cue': {
      'si': 'දහවල් බෙහෙත් වෙලාව හරි.',
      'ta': 'மதிய மருந்து எடுக்கும் நேரம் வந்துவிட்டது.',
      'en': 'It is time for your afternoon medicine.',
    },
    'voice_night_cue': {
      'si': 'රාත්‍රී බෙහෙත් වෙලාව හරි.',
      'ta': 'இரவு மருந்து எடுக்கும் நேரம் வந்துவிட்டது.',
      'en': 'It is time for your night medicine.',
    },
    'voice_taken_confirm': {
      'si': 'බොහොම හොඳයි. බෙහෙත් බිව්වා ලෙස සටහන් කළා.',
      'ta': 'நல்லது. மருந்து எடுத்ததாகப் பதிவு செய்யப்பட்டது.',
      'en': 'Well done. Marked as taken.',
    },
    // Refill & Clinic Alerts
    'low_stock_title': {
      'si': 'බෙහෙත් අවසන් වෙමින් පවතී!',
      'ta': 'மருந்து தீர்ந்து வருகிறது!',
      'en': 'Medicine Running Low!',
    },
    'notify_refill_btn': {
      'si': 'බෙහෙත් ඉවරයි - දන්වන්න',
      'ta': 'மருந்து தீர்ந்தது - தெரிவிக்கவும்',
      'en': 'Notify Caregiver for Refill',
    },
    'refill_notified_toast': {
      'si': 'රැකබලා ගන්නාට පණිවිඩයක් යවන ලදී!',
      'ta': 'பராமரிப்பாளருக்கு தகவல் அனுப்பப்பட்டது!',
      'en': 'Caregiver notified for refill!',
    },
    'next_clinic_label': {
      'si': 'ඊළඟ සායනය',
      'ta': 'அடுத்த கிளினிக்',
      'en': 'Next Clinic Visit',
    },
    'pills_left': {
      'si': 'පෙති ඉතිරිව ඇත',
      'ta': 'மாத்திரைகள் மீதம்',
      'en': 'pills left',
    },
    // Add / Edit Medication Screen
    'med_name_label': {
      'si': 'බෙහෙතේ නම (ඉංග්‍රීසි/සිංහල)',
      'ta': 'மருந்தின் பெயர்',
      'en': 'Medicine Name (e.g. Metformin)',
    },
    'visual_desc_si_label': {
      'si': 'සිංහල පැහැදිලි කිරීම (උදා: රතු පාට පොඩි පෙත්ත)',
      'ta': 'சிங்கள விளக்கம்',
      'en': 'Sinhala Visual Description',
    },
    'visual_desc_ta_label': {
      'si': 'දෙමළ පැහැදිලි කිරීම',
      'ta': 'தமிழ் விளக்கம் (எ.கா: சிறிய சிவப்பு மாத்திரை)',
      'en': 'Tamil Visual Description',
    },
    'visual_desc_en_label': {
      'si': 'ඉංග්‍රීසි පැහැදිලි කිරීම',
      'ta': 'ஆங்கில விளக்கம்',
      'en': 'English Visual Description (e.g. Small red pill)',
    },
    'dosage_label': {
      'si': 'මාත්‍රාව (උදා: පෙති 1යි)',
      'ta': 'அளவு (எ.கா: 1 மாத்திரை)',
      'en': 'Dosage (e.g. 1 tablet)',
    },
    'stock_label': {
      'si': 'ඇති පෙති ගණන',
      'ta': 'உள்ள மாத்திரை எண்ணிக்கை',
      'en': 'Current Pill Count',
    },
    'meal_timing_label': {
      'si': 'කෑම වේල සමඟ සම්බන්ධය',
      'ta': 'உணவு நேரம்',
      'en': 'Meal Timing',
    },
    'schedule_times_label': {
      'si': 'බෙහෙත් ගන්නා වේලාවන්',
      'ta': 'மருந்து எடுக்கும் நேரங்கள்',
      'en': 'Schedule Times',
    },
    'take_photo': {
      'si': 'කැමරාවෙන් ඡායාරූපයක් ගන්න',
      'ta': 'புகைப்படம் எடுக்கவும்',
      'en': 'Take Pill Photo',
    },
    'pick_gallery': {
      'si': 'ගැලරියෙන් තෝරන්න',
      'ta': 'கேலரியில் இருந்து தேர்வு செய்யவும்',
      'en': 'Choose from Gallery',
    },
    'save_medicine': {
      'si': 'සුරකින්න',
      'ta': 'சேமிக்கவும்',
      'en': 'Save Medicine',
    },
    'delete_medicine': {
      'si': 'මකන්න',
      'ta': 'நீக்கவும்',
      'en': 'Delete',
    },
    // Adherence History Screen
    'adherence_title': {
      'si': 'බෙහෙත් ගැනීමේ වාර්තාව',
      'ta': 'மருந்து எடுத்த விவரம்',
      'en': 'Adherence History',
    },
    'last_7_days': {
      'si': 'පසුගිය දින 7',
      'ta': 'கடந்த 7 நாட்கள்',
      'en': 'Last 7 Days',
    },
    'offline_badge': {
      'si': 'අන්තර්ජාලය නැත (දුරකථනයේ සුරැකේ)',
      'ta': 'இணையம் இல்லை (தொலைபேசியில் சேமிக்கப்பட்டது)',
      'en': 'Offline (Saved locally)',
    },
    'online_badge': {
      'si': 'සම්බන්ධයි',
      'ta': 'இணைக்கப்பட்டது',
      'en': 'Synced',
    },
  };

  static String get(String key, String langCode) {
    final entry = _strings[key];
    if (entry == null) return key;
    return entry[langCode] ?? entry['en'] ?? key;
  }
}
