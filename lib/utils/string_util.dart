class StringUtils {
  static String toCapitalCase(String input) {
    List<String> words = input.split(' ');

    for (int i = 0; i < words.length; i++) {
      words[i] =
          words[i][0].toUpperCase() + words[i].substring(1).toLowerCase();
    }

    return words.join(' ');
  }
}
