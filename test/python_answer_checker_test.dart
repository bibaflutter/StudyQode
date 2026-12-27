import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/python_answer_checker.dart';

void main() {
  test('accepts equivalent spacing and string quote styles', () {
    expect(
      PythonAnswerChecker.matches(
        "  print ( 'Привет, мир!' )  ",
        'print("Привет, мир!")',
      ),
      isTrue,
    );
    expect(
      PythonAnswerChecker.matches(
        'for index in range(1,4):',
        'for number in range(1, 4):',
      ),
      isTrue,
    );
    expect(
      PythonAnswerChecker.matches(
        'for index in range(1,3):',
        'for number in range(1, 4):',
      ),
      isFalse,
    );
    expect(
      PythonAnswerChecker.matches(
        'for number in range(1,4):',
        'for number in range(1, 4):',
      ),
      isTrue,
    );
  });

  test('does not count a correct command hidden in a comment', () {
    expect(
      PythonAnswerChecker.matches(
        '# print("Привет, мир!")',
        'print("Привет, мир!")',
      ),
      isFalse,
    );
    expect(
      PythonAnswerChecker.matches(
        'print ( "ПРИВЕТ, МИР!" )',
        'print("Привет, мир!")',
      ),
      isTrue,
    );
  });

  test('accepts any non-empty comment for the comment task', () {
    expect(
      PythonAnswerChecker.matches(
        '# заметка ученика\nprint("Привет")',
        '# Моя заметка',
      ),
      isTrue,
    );
  });

  test('matches JavaScript and C++ snippets without counting comments', () {
    expect(
      CourseAnswerChecker.matches(
        'console.log(\'Привет, мир!\'); // готово',
        'console.log("Привет, мир!");',
      ),
      isTrue,
    );
    expect(
      CourseAnswerChecker.matches(
        '// std::cout << "Привет, мир!";',
        'std::cout << "Привет, мир!";',
      ),
      isFalse,
    );
  });
}
