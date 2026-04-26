class CryTipsHelper {
  static String getEmoji(String label) {
    const map = {
      'hungry':          '🍼',
      'pain_discomfort': '😣',
      'tired_burping':   '😴',
    };
    return map[label.toLowerCase()] ?? '👶';
  }


  static String getDisplayName(String label) {
    const map = {
      'hungry':          'Hungry',
      'pain_discomfort': 'Pain or Discomfort',
      'tired_burping':   'Tired or Needs Burping',
    };
    return map[label.toLowerCase()] ?? label;
  }

  static String getChatbotPrompt(String label) {
    const map = {
      'hungry':
      'My baby seems hungry. What should I feed them and how often?',
      'pain_discomfort':
      'My baby seems to be in pain or discomfort. What could cause this and how can I help?',
      'tired_burping':
      'My baby seems tired or needs burping. What are the best ways to help them?',
    };
    return map[label.toLowerCase()] ??
        'My baby was crying and I need advice on how to comfort them.';
  }
}// TODO Implement this library.