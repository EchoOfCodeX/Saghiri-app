class CryTipsHelper {
  static String getEmoji(String label) {
    const map = {
      'hunger':     '🍼',
      'pain':       '😣',
      'discomfort': '😟',
      'tiredness':  '😴',
      'burping':    '🫧',
    };
    return map[label.toLowerCase()] ?? '👶';
  }

  static String getDisplayName(String label) {
    const map = {
      'hunger':     'Hunger',
      'pain':       'Pain',
      'discomfort': 'Discomfort',
      'tiredness':  'Tiredness',
      'burping':    'Needs Burping',
    };
    return map[label.toLowerCase()] ?? label;
  }

  static String getChatbotPrompt(String label) {
    const map = {
      'hunger':
      'My baby seems to be crying from hunger. What and how often should I feed them?',
      'pain':
      'My baby seems to be crying from pain. What could cause this and when should I see a doctor?',
      'discomfort':
      'My baby seems uncomfortable. What are common causes and how can I help?',
      'tiredness':
      'My baby seems tired and crying. What are the best ways to help them fall asleep?',
      'burping':
      'My baby needs burping. What are the best burping techniques for infants?',
    };
    return map[label.toLowerCase()] ??
        'My baby was crying and I need some advice on how to comfort them.';
  }
}// TODO Implement this library.