abstract final class PythonAnswerChecker {
  static bool matches(String source, String expected) {
    if (expected.trimLeft().startsWith('#')) {
      return source.split('\n').any((line) {
        final comment = line.trimLeft();
        return comment.startsWith('#') &&
            comment.substring(1).trim().isNotEmpty;
      });
    }

    final normalizedSource = _normalize(source);
    final normalizedExpected = _normalize(expected);
    if (normalizedSource.contains(normalizedExpected)) return true;

    final expectedLoop = RegExp(
      r'for[a-zA-Z_][a-zA-Z0-9_]*inrange\((\d+),(\d+)\):',
    ).firstMatch(normalizedExpected);
    if (expectedLoop == null) return false;

    final submittedLoop = RegExp(
      r'for[a-zA-Z_][a-zA-Z0-9_]*inrange\((\d+),(\d+)\):',
    ).firstMatch(normalizedSource);
    return submittedLoop != null &&
        submittedLoop.group(1) == expectedLoop.group(1) &&
        submittedLoop.group(2) == expectedLoop.group(2);
  }

  static String _normalize(String source) {
    final result = StringBuffer();
    String? quote;
    var escaped = false;
    var inComment = false;

    for (final rune in source.runes) {
      final character = String.fromCharCode(rune);

      if (inComment) {
        if (character == '\n') inComment = false;
        continue;
      }

      if (quote != null) {
        if (escaped) {
          result.write(character);
          escaped = false;
        } else if (character == r'\') {
          result.write(character);
          escaped = true;
        } else if (character == quote) {
          result.write('"');
          quote = null;
        } else {
          result.write(character.toLowerCase());
        }
        continue;
      }

      if (character == '#') {
        inComment = true;
      } else if (character == '"' || character == "'") {
        quote = character;
        result.write('"');
      } else if (!RegExp(r'\s').hasMatch(character)) {
        result.write(character);
      }
    }

    return result.toString();
  }
}

abstract final class CourseAnswerChecker {
  static bool matches(String source, String expected) {
    final normalizedSource = _normalize(source);
    final normalizedExpected = _normalize(expected);
    return normalizedExpected.isNotEmpty &&
        normalizedSource.contains(normalizedExpected);
  }

  static String _normalize(String source) {
    final withoutComments = source
        .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
        .replaceAll(RegExp(r'//.*$', multiLine: true), '')
        .replaceAll(RegExp(r'#.*$', multiLine: true), '');
    return withoutComments
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll("'", '"')
        .toLowerCase();
  }
}
