import 'package:material_ui/material_ui.dart';

import 'python_course.dart';

enum ProgrammingLanguage { python, java, javascript, cpp }

extension ProgrammingLanguageLabels on ProgrammingLanguage {
  String get label => switch (this) {
    ProgrammingLanguage.python => 'Python',
    ProgrammingLanguage.java => 'Java',
    ProgrammingLanguage.javascript => 'JavaScript',
    ProgrammingLanguage.cpp => 'C++',
  };
}

class ProgrammingCourse {
  const ProgrammingCourse({
    required this.language,
    required this.description,
    required this.lessons,
    required this.quizQuestions,
  });

  final ProgrammingLanguage language;
  final String description;
  final List<CourseLesson> lessons;
  final List<CourseQuizQuestion> quizQuestions;

  String get title => language.label;

  static const python = ProgrammingCourse(
    language: ProgrammingLanguage.python,
    description: 'Понятные уроки и задания помогут освоить основы программирования шаг за шагом.',
    lessons: PythonCourse.lessons,
    quizQuestions: PythonCourse.quizQuestions,
  );

  static const java = ProgrammingCourse(
    language: ProgrammingLanguage.java,
    description: 'Начни с простых команд и постепенно разберись в переменных, условиях, циклах и методах.',
    lessons: _javaLessons,
    quizQuestions: _javaQuestions,
  );

  static const javascript = ProgrammingCourse(
    language: ProgrammingLanguage.javascript,
    description: 'На простых примерах изучи JavaScript — язык, который оживляет сайты и приложения.',
    lessons: _javascriptLessons,
    quizQuestions: _javascriptQuestions,
  );

  static const cpp = ProgrammingCourse(
    language: ProgrammingLanguage.cpp,
    description:
        'Освой основы C++: вывод текста, переменные, условия, циклы и функции.',
    lessons: _cppLessons,
    quizQuestions: _cppQuestions,
  );

  static const all = [python, java, javascript, cpp];

  static ProgrammingCourse forLanguage(ProgrammingLanguage language) {
    return all.firstWhere((course) => course.language == language);
  }

  static List<CourseQuizQuestion> get allQuizQuestions => [
    for (final course in all) ...course.quizQuestions,
  ];

  static const _javaLessons = <CourseLesson>[
    CourseLesson(
      id: 'java-output',
      title: 'Показываем сообщение',
      summary: 'Первая программа и команда println',
      explanation: 'Java выполняет команды внутри метода main. Чтобы показать текст, используй System.out.println, а в конце команды поставь точку с запятой.',
      analogy: 'Метод main — входная дверь программы: компьютер начинает работу именно оттуда.',
      exampleCode: 'public class Main {\n  public static void main(String[] args) {\n    System.out.println("Привет!");\n  }\n}',
      practiceTitle: 'Поздоровайся с экраном',
      practiceInstructions: 'Добавь команду, которая покажет текст Привет, мир! Используй System.out.println и точку с запятой.',
      practiceStarterCode: '// Напиши команду вывода',
      expectedCode: 'System.out.println("Привет, мир!");',
      hint: 'Напиши System.out.println("Привет, мир!");',
      icon: Icons.waving_hand_rounded,
      color: Color(0xFFFFF0C2),
    ),
    CourseLesson(
      id: 'java-variables',
      title: 'Переменные и типы',
      summary: 'Сохраняем число или текст',
      explanation: 'Переменная хранит данные. В Java перед именем переменной указывают тип: int для целого числа, а String для текста.',
      analogy: 'Тип — это наклейка на коробке: по ней понятно, что именно можно в неё положить.',
      exampleCode: 'int age = 12;\nString name = "Аня";',
      practiceTitle: 'Сохрани возраст',
      practiceInstructions:
          'Создай переменную age типа int и сохрани в ней число 12.',
      practiceStarterCode: '// Объяви переменную age',
      expectedCode: 'int age = 12;',
      hint: 'Сначала напиши тип int, затем имя age, знак = и число 12.',
      icon: Icons.inventory_2_outlined,
      color: Color(0xFFE7E3FF),
    ),
    CourseLesson(
      id: 'java-math',
      title: 'Числа и вычисления',
      summary: 'Считаем с помощью +, - и *',
      explanation: 'Java умеет считать прямо в программе. Для сложения используй +, для вычитания -, для умножения *.',
      analogy: 'Программа может работать как калькулятор, который сам считает по команде.',
      exampleCode: 'int total = 4 + 3;\nSystem.out.println(total);',
      practiceTitle: 'Сложи два числа',
      practiceInstructions:
          'Покажи результат сложения 4 и 3 командой System.out.println.',
      practiceStarterCode: '// Выведи сумму 4 и 3',
      expectedCode: 'System.out.println(4 + 3);',
      hint: 'Помести выражение 4 + 3 в скобки println и не забудь ;',
      icon: Icons.calculate_outlined,
      color: Color(0xFFDDF4FF),
    ),
    CourseLesson(
      id: 'java-if',
      title: 'Проверяем условие',
      summary: 'Выбираем действие с помощью if',
      explanation: 'Условие if запускает код, только когда проверка верна. Условие записывают в круглых скобках, а команды — между фигурными.',
      analogy: 'Если температура ниже нуля — надень шапку. Программа тоже выбирает действие по правилу.',
      exampleCode: 'if (age >= 12) {\n  System.out.println("Можно играть");\n}',
      practiceTitle: 'Проверь число',
      practiceInstructions:
          'Напиши условие: если score больше 0, покажи сообщение "Есть очки".',
      practiceStarterCode: 'int score = 1;\n// Добавь условие if',
      expectedCode: 'if (score > 0) {',
      hint: 'Напиши if, условие в ( ), а блок начни с {.',
      icon: Icons.alt_route_rounded,
      color: Color(0xFFFFE1DA),
    ),
    CourseLesson(
      id: 'java-loops',
      title: 'Повторяем команды',
      summary: 'Цикл for считает за нас',
      explanation: 'Цикл for повторяет команды. В примере счётчик начинается с 1 и увеличивается, пока меньше или равен 3.',
      analogy: 'Вместо того чтобы трижды писать одно и то же, попроси компьютер повторить команду.',
      exampleCode:
          'for (int i = 1; i <= 3; i++) {\n  System.out.println(i);\n}',
      practiceTitle: 'Начни цикл',
      practiceInstructions:
          'Начни цикл for со счётчиком i от 1 до 3 включительно.',
      practiceStarterCode: '// Начни цикл for',
      expectedCode: 'for (int i = 1; i <= 3; i++) {',
      hint: 'Используй условие i <= 3 и шаг i++.',
      icon: Icons.repeat_rounded,
      color: Color(0xFFFFF0C2),
    ),
    CourseLesson(
      id: 'java-methods',
      title: 'Своя команда — метод',
      summary: 'Объединяем команды под именем',
      explanation: 'Метод — это именованный набор команд. Метод void sayHello() можно вызвать, когда понадобится выполнить его команды.',
      analogy: 'Это как сохранить рецепт под коротким названием и потом попросить выполнить его снова.',
      exampleCode: 'public class Main {\n  static void sayHello() {\n    System.out.println("Привет!");\n  }\n\n  public static void main(String[] args) {\n    sayHello();\n  }\n}',
      practiceTitle: 'Создай метод',
      practiceInstructions: 'Начни объявление метода sayHello, который пока ничего не возвращает.',
      practiceStarterCode: '// Объяви метод sayHello',
      expectedCode: 'static void sayHello() {',
      hint: 'Перед именем метода напиши static void, затем sayHello() и {.',
      icon: Icons.widgets_outlined,
      color: Color(0xFFE5F7E8),
    ),
  ];

  static const _javaQuestions = <CourseQuizQuestion>[
    CourseQuizQuestion(
      lessonId: 'java-output',
      question: 'Какая команда показывает строку в Java?',
      options: [
        'print("Привет")',
        'System.out.println("Привет");',
        'echo("Привет");',
      ],
      answerIndex: 1,
      explanation: 'System.out.println выводит текст и переносит курсор на новую строку.',
    ),
    CourseQuizQuestion(
      lessonId: 'java-variables',
      question: 'Как правильно создать целочисленную переменную age?',
      options: ['int age = 12;', 'age int = 12;', 'number age := 12;'],
      answerIndex: 0,
      explanation: 'В Java тип int указывают перед именем переменной.',
    ),
    CourseQuizQuestion(
      lessonId: 'java-math',
      question: 'Что получится при вычислении 4 + 3?',
      options: ['43', '7', '4 + 3'],
      answerIndex: 1,
      explanation: 'Оператор + складывает два числа, поэтому результат — 7.',
    ),
    CourseQuizQuestion(
      lessonId: 'java-if',
      question: 'Для чего нужна команда if?',
      options: [
        'Чтобы проверить условие',
        'Чтобы назвать класс',
        'Чтобы завершить программу',
      ],
      answerIndex: 0,
      explanation: 'if позволяет выполнить блок команд, когда условие истинно.',
    ),
    CourseQuizQuestion(
      lessonId: 'java-loops',
      question: 'Что делает цикл for?',
      options: [
        'Повторяет команды',
        'Создаёт текстовую переменную',
        'Показывает ошибку',
      ],
      answerIndex: 0,
      explanation:
          'Цикл for повторяет команды, пока выполняется заданное условие.',
    ),
  ];

  static const _javascriptLessons = <CourseLesson>[
    CourseLesson(
      id: 'javascript-output',
      title: 'Показываем сообщение',
      summary: 'Первая команда console.log',
      explanation: 'JavaScript может выполнять команды в браузере. Команда console.log показывает значение в консоли — специальном окне для сообщений программы.',
      analogy: 'Представь консоль как записную доску, куда программа выводит свои ответы.',
      exampleCode: 'console.log("Привет!");',
      practiceTitle: 'Поздоровайся с экраном',
      practiceInstructions:
          'Покажи в консоли фразу Привет, мир! Используй console.log.',
      practiceStarterCode: '// Напиши команду вывода',
      expectedCode: 'console.log("Привет, мир!");',
      hint: 'Напиши console.log("Привет, мир!");',
      icon: Icons.waving_hand_rounded,
      color: Color(0xFFFFF0C2),
    ),
    CourseLesson(
      id: 'javascript-variables',
      title: 'Переменные',
      summary: 'Сохраняем имя и другие значения',
      explanation: 'Переменная хранит значение под именем. Для значения, которое может меняться, удобно использовать let, например let score = 0.',
      analogy: 'Переменная — подписанная коробка, содержимое которой можно обновлять.',
      exampleCode: 'let name = "Аня";\nconsole.log(name);',
      practiceTitle: 'Сохрани своё имя',
      practiceInstructions:
          'Создай переменную name с помощью let и сохрани в ней текст Аня.',
      practiceStarterCode: '// Создай переменную name',
      expectedCode: 'let name = "Аня";',
      hint: 'Начни с let name =, затем напиши "Аня" и поставь ;',
      icon: Icons.inventory_2_outlined,
      color: Color(0xFFE7E3FF),
    ),
    CourseLesson(
      id: 'javascript-math',
      title: 'Числа и вычисления',
      summary: 'Считаем прямо в программе',
      explanation: 'JavaScript выполняет математические действия: + складывает, - вычитает, * умножает. Результат можно вывести в консоль.',
      analogy: 'Компьютер быстро посчитает выражение, как калькулятор.',
      exampleCode: 'console.log(4 + 3);',
      practiceTitle: 'Сложи два числа',
      practiceInstructions: 'Выведи в консоль результат сложения 4 и 3.',
      practiceStarterCode: '// Выведи сумму 4 и 3',
      expectedCode: 'console.log(4 + 3);',
      hint: 'Помести выражение 4 + 3 в скобки console.log(...).',
      icon: Icons.calculate_outlined,
      color: Color(0xFFDDF4FF),
    ),
    CourseLesson(
      id: 'javascript-if',
      title: 'Проверяем условие',
      summary: 'Выбираем действие с помощью if',
      explanation: 'if проверяет условие в круглых скобках. Если оно верно, выполняется код внутри фигурных скобок.',
      analogy:
          'Если идёт дождь — возьми зонт. if помогает программе выбрать путь.',
      exampleCode: 'if (score > 0) {\n  console.log("Есть очки");\n}',
      practiceTitle: 'Проверь число',
      practiceInstructions: 'Напиши условие: если age не меньше 12, покажи сообщение "Можно играть".',
      practiceStarterCode: 'let age = 12;\n// Добавь условие if',
      expectedCode: 'if (age >= 12) {',
      hint: 'Напиши if (age >= 12) и открой блок фигурной скобкой {.',
      icon: Icons.alt_route_rounded,
      color: Color(0xFFFFE1DA),
    ),
    CourseLesson(
      id: 'javascript-loops',
      title: 'Повторяем команды',
      summary: 'Цикл for экономит время',
      explanation: 'Цикл for повторяет блок команд. Внутри круглых скобок задают начало, условие продолжения и изменение счётчика.',
      analogy:
          'Одна команда в цикле может повториться столько раз, сколько нужно.',
      exampleCode: 'for (let i = 1; i <= 3; i++) {\n  console.log(i);\n}',
      practiceTitle: 'Начни цикл',
      practiceInstructions: 'Начни цикл for со счётчиком i от 1 до 3.',
      practiceStarterCode: '// Начни цикл for',
      expectedCode: 'for (let i = 1; i <= 3; i++) {',
      hint: 'Используй let i = 1, условие i <= 3 и шаг i++.',
      icon: Icons.repeat_rounded,
      color: Color(0xFFFFF0C2),
    ),
    CourseLesson(
      id: 'javascript-functions',
      title: 'Своя команда — функция',
      summary: 'Даём набору команд имя',
      explanation: 'Функция объединяет команды под именем. Её можно объявить один раз, а затем вызывать в разных местах программы.',
      analogy:
          'Функция — это сохранённый рецепт, который можно приготовить снова.',
      exampleCode:
          'function sayHello() {\n  console.log("Привет!");\n}\n\nsayHello();',
      practiceTitle: 'Создай функцию',
      practiceInstructions: 'Начни объявление функции с именем sayHello.',
      practiceStarterCode: '// Объяви функцию sayHello',
      expectedCode: 'function sayHello() {',
      hint: 'Напиши function, имя sayHello, круглые скобки и {.',
      icon: Icons.widgets_outlined,
      color: Color(0xFFE5F7E8),
    ),
  ];

  static const _javascriptQuestions = <CourseQuizQuestion>[
    CourseQuizQuestion(
      lessonId: 'javascript-output',
      question: 'Какая команда выводит сообщение в консоль JavaScript?',
      options: [
        'console.log("Привет");',
        'System.out.println("Привет");',
        'print("Привет")',
      ],
      answerIndex: 0,
      explanation: 'В JavaScript для вывода в консоль используют console.log.',
    ),
    CourseQuizQuestion(
      lessonId: 'javascript-variables',
      question: 'Как объявить переменную name, значение которой можно менять?',
      options: ['let name = "Аня";', 'text name := "Аня";', 'name let "Аня";'],
      answerIndex: 0,
      explanation: 'Ключевое слово let объявляет переменную, значение которой можно изменить.',
    ),
    CourseQuizQuestion(
      lessonId: 'javascript-math',
      question: 'Что выведет console.log(4 + 3)?',
      options: ['43', '7', '4 + 3'],
      answerIndex: 1,
      explanation: 'Выражение складывает два числа и возвращает 7.',
    ),
    CourseQuizQuestion(
      lessonId: 'javascript-if',
      question: 'Что произойдёт, если условие if верно?',
      options: [
        'Выполнится код внутри блока',
        'Удалится переменная',
        'Цикл начнётся автоматически',
      ],
      answerIndex: 0,
      explanation: 'Когда условие истинно, JavaScript выполняет команды в фигурных скобках.',
    ),
    CourseQuizQuestion(
      lessonId: 'javascript-loops',
      question: 'Для чего нужен цикл for?',
      options: [
        'Чтобы повторить команды',
        'Чтобы вывести только текст',
        'Чтобы объявить класс',
      ],
      answerIndex: 0,
      explanation: 'for повторяет блок команд, пока выполняется его условие.',
    ),
  ];

  static const _cppLessons = <CourseLesson>[
    CourseLesson(
      id: 'cpp-output',
      title: 'Показываем сообщение',
      summary: 'Первая команда std::cout',
      explanation: 'В C++ для вывода текста используют std::cout и оператор <<. Для новой строки можно добавить std::endl. Команды обычно заканчиваются точкой с запятой.',
      analogy: 'std::cout — это голос программы, который передаёт сообщение на экран.',
      exampleCode:
          '#include <iostream>\n\nint main() {\n  std::cout << "Привет!";\n}',
      practiceTitle: 'Поздоровайся с экраном',
      practiceInstructions:
          'Покажи на экране текст Привет, мир! Используй std::cout и <<.',
      practiceStarterCode: '// Напиши команду вывода',
      expectedCode: 'std::cout << "Привет, мир!";',
      hint: 'Напиши std::cout << "Привет, мир!";',
      icon: Icons.waving_hand_rounded,
      color: Color(0xFFFFF0C2),
    ),
    CourseLesson(
      id: 'cpp-variables',
      title: 'Переменные и типы',
      summary: 'Храним числа и текст',
      explanation: 'Переменная хранит значение. В C++ перед именем указывают тип: int для целых чисел, double для дробных чисел и std::string для текста.',
      analogy: 'Тип — этикетка, которая подсказывает, что лежит в коробке-переменной.',
      exampleCode:
          '#include <string>\n\nint age = 12;\nstd::string name = "Аня";',
      practiceTitle: 'Сохрани возраст',
      practiceInstructions:
          'Создай переменную age типа int и сохрани в ней число 12.',
      practiceStarterCode: '// Объяви переменную age',
      expectedCode: 'int age = 12;',
      hint: 'Напиши int age = 12; и поставь точку с запятой.',
      icon: Icons.inventory_2_outlined,
      color: Color(0xFFE7E3FF),
    ),
    CourseLesson(
      id: 'cpp-math',
      title: 'Числа и вычисления',
      summary: 'Складываем и умножаем',
      explanation: 'В C++ числа можно складывать знаком +, вычитать знаком - и умножать знаком *. Результат можно передать в std::cout.',
      analogy: 'C++ может считать выражения так же, как калькулятор.',
      exampleCode: 'std::cout << 4 + 3;',
      practiceTitle: 'Сложи два числа',
      practiceInstructions: 'Выведи на экран результат сложения чисел 4 и 3.',
      practiceStarterCode: '// Выведи сумму 4 и 3',
      expectedCode: 'std::cout << 4 + 3;',
      hint: 'Напиши std::cout << 4 + 3; и закончи команду точкой с запятой.',
      icon: Icons.calculate_outlined,
      color: Color(0xFFDDF4FF),
    ),
    CourseLesson(
      id: 'cpp-if',
      title: 'Проверяем условие',
      summary: 'Выбираем действие с помощью if',
      explanation: 'if проверяет выражение в круглых скобках. Если условие истинно, выполняются команды внутри фигурных скобок.',
      analogy: 'Если число больше нуля — покажи сообщение. Программа проверит правило за тебя.',
      exampleCode: 'if (score > 0) {\n  std::cout << "Есть очки";\n}',
      practiceTitle: 'Проверь число',
      practiceInstructions: 'Начни условие: если score больше нуля, открой блок фигурной скобкой.',
      practiceStarterCode: 'int score = 1;\n// Добавь условие if',
      expectedCode: 'if (score > 0) {',
      hint: 'Напиши if (score > 0) {',
      icon: Icons.alt_route_rounded,
      color: Color(0xFFFFE1DA),
    ),
    CourseLesson(
      id: 'cpp-loops',
      title: 'Повторяем команды',
      summary: 'Цикл for выполняет шаги',
      explanation: 'Цикл for задаёт старт счётчика, условие продолжения и изменение после каждого повтора.',
      analogy: 'Поручи компьютеру повторять действие, чтобы не копировать команду вручную.',
      exampleCode: 'for (int i = 1; i <= 3; i++) {\n  std::cout << i;\n}',
      practiceTitle: 'Начни цикл',
      practiceInstructions: 'Начни цикл for со счётчиком i от 1 до 3.',
      practiceStarterCode: '// Начни цикл for',
      expectedCode: 'for (int i = 1; i <= 3; i++) {',
      hint: 'Укажи int i = 1, условие i <= 3 и шаг i++.',
      icon: Icons.repeat_rounded,
      color: Color(0xFFFFF0C2),
    ),
    CourseLesson(
      id: 'cpp-functions',
      title: 'Своя команда — функция',
      summary: 'Даём командам понятное имя',
      explanation: 'Функция объединяет команды и выполняет определённую задачу. void означает, что функция не возвращает значение.',
      analogy: 'Функция похожа на рецепт: назвал его — и можно выполнить нужные шаги.',
      exampleCode: 'void sayHello() {\n  std::cout << "Привет!";\n}\n\nint main() {\n  sayHello();\n}',
      practiceTitle: 'Создай функцию',
      practiceInstructions: 'Начни объявление функции void с именем sayHello.',
      practiceStarterCode: '// Объяви функцию sayHello',
      expectedCode: 'void sayHello() {',
      hint: 'Напиши void sayHello() и открой блок символом {.',
      icon: Icons.widgets_outlined,
      color: Color(0xFFE5F7E8),
    ),
  ];

  static const _cppQuestions = <CourseQuizQuestion>[
    CourseQuizQuestion(
      lessonId: 'cpp-output',
      question: 'Чем в C++ обычно выводят текст на экран?',
      options: [
        'std::cout << "Привет";',
        'console.log("Привет");',
        'System.out.println("Привет");',
      ],
      answerIndex: 0,
      explanation:
          'std::cout и оператор << отправляют значение в поток вывода.',
    ),
    CourseQuizQuestion(
      lessonId: 'cpp-variables',
      question: 'Как создать переменную age для целого числа?',
      options: ['int age = 12;', 'age int := 12;', 'number age = "12";'],
      answerIndex: 0,
      explanation:
          'Тип int подходит для целых чисел и указывается перед именем.',
    ),
    CourseQuizQuestion(
      lessonId: 'cpp-math',
      question: 'Какой знак складывает числа в C++?',
      options: ['+', '&', '%'],
      answerIndex: 0,
      explanation: 'Знак + выполняет сложение чисел.',
    ),
    CourseQuizQuestion(
      lessonId: 'cpp-if',
      question: 'Когда выполняется блок if?',
      options: [
        'Когда условие истинно',
        'Всегда ровно три раза',
        'Только при запуске компилятора',
      ],
      answerIndex: 0,
      explanation:
          'Команды внутри if выполняются, когда условие проверки истинно.',
    ),
    CourseQuizQuestion(
      lessonId: 'cpp-loops',
      question: 'Зачем используют цикл for?',
      options: [
        'Для повторения команд',
        'Чтобы объявить строку',
        'Чтобы завершить условие',
      ],
      answerIndex: 0,
      explanation: 'Цикл for повторяет блок кода по заданным правилам.',
    ),
  ];
}
