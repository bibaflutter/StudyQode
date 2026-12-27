import 'package:material_ui/material_ui.dart';

class CourseLesson {
  const CourseLesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.explanation,
    required this.analogy,
    required this.exampleCode,
    required this.practiceTitle,
    required this.practiceInstructions,
    required this.practiceStarterCode,
    required this.expectedCode,
    required this.hint,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String summary;
  final String explanation;
  final String analogy;
  final String exampleCode;
  final String practiceTitle;
  final String practiceInstructions;
  final String practiceStarterCode;
  final String expectedCode;
  final String hint;
  final IconData icon;
  final Color color;
}

typedef PythonLesson = CourseLesson;

class CourseQuizQuestion {
  const CourseQuizQuestion({
    required this.lessonId,
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });

  final String lessonId;
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;
}

abstract final class PythonCourse {
  static const lessons = <CourseLesson>[
    CourseLesson(
      id: 'print',
      title: 'Показываем слова',
      summary: 'Первая команда: print',
      explanation: 'Программа — это список команд для компьютера. Команда print показывает на экране то, что мы ей передали.',
      analogy: 'Представь, что компьютер — помощник. Ты говоришь ему «покажи приветствие», а print выполняет эту просьбу.',
      exampleCode: 'print("Привет!")',
      practiceTitle: 'Поздоровайся с экраном',
      practiceInstructions:
          'Напиши команду, которая показывает слова Привет, мир!',
      practiceStarterCode: '# Напиши команду ниже',
      expectedCode: 'print("Привет, мир!")',
      hint: 'Начни со слова print, поставь скобки и возьми фразу в кавычки.',
      icon: Icons.waving_hand_rounded,
      color: Color(0xFFFFF0C2),
    ),
    CourseLesson(
      id: 'comments',
      title: 'Заметки в коде',
      summary: 'Комментарии помогают людям',
      explanation: 'Комментарий — это заметка для человека. Python пропускает текст после знака # и не выполняет его как команду.',
      analogy: 'Как подпись в тетради: она объясняет, что происходит, но сама по себе ничего не меняет.',
      exampleCode: '# Показываем приветствие\nprint("Привет!")',
      practiceTitle: 'Добавь заметку',
      practiceInstructions: 'Добавь строку-комментарий перед командой print. Комментарий должен начинаться с #.',
      practiceStarterCode: 'print("Я учусь Python")',
      expectedCode: '# Моя заметка',
      hint: 'Поставь # в начале строки, например: # Моя заметка.',
      icon: Icons.sticky_note_2_outlined,
      color: Color(0xFFFFE1DA),
    ),
    CourseLesson(
      id: 'variables',
      title: 'Коробочки-переменные',
      summary: 'Сохраняем имя и другие значения',
      explanation: 'Переменная хранит значение под понятным именем. Знак = кладёт значение в такую «коробочку».',
      analogy: 'Наклей на коробку имя name и положи внутрь строку "Аня". Потом можно попросить Python показать содержимое.',
      exampleCode: 'name = "Аня"\nprint(name)',
      practiceTitle: 'Сохрани своё имя',
      practiceInstructions:
          'Создай переменную name и сохрани в ней слово Аня в кавычках.',
      practiceStarterCode: '# Создай переменную name',
      expectedCode: 'name = "Аня"',
      hint: 'Напиши name, затем =, затем текст в кавычках.',
      icon: Icons.inventory_2_outlined,
      color: Color(0xFFE7E3FF),
    ),
    CourseLesson(
      id: 'numbers',
      title: 'Числа и простая математика',
      summary: 'Считаем прямо в программе',
      explanation: 'Python умеет считать. Используй + для сложения, - для вычитания, * для умножения и / для деления.',
      analogy: 'Это как калькулятор: напиши выражение, а Python быстро посчитает ответ.',
      exampleCode: 'print(2 + 3)\nprint(10 - 4)',
      practiceTitle: 'Сложи два числа',
      practiceInstructions: 'Попроси Python показать сумму чисел 4 и 3.',
      practiceStarterCode: '# Сложи числа внутри print(...)',
      expectedCode: 'print(4 + 3)',
      hint: 'Запиши пример как print(4 + 3).',
      icon: Icons.calculate_outlined,
      color: Color(0xFFDDF4FF),
    ),
    CourseLesson(
      id: 'text',
      title: 'Текст и кавычки',
      summary: 'Работаем со словами',
      explanation: 'Текст в Python называется строкой. Его записывают внутри одинарных или двойных кавычек.',
      analogy: 'Кавычки — как рамка: они показывают Python, где начинаются и заканчиваются слова.',
      exampleCode: 'pet = "кот"\nprint("Мой питомец — " + pet)',
      practiceTitle: 'Покажи любимый цвет',
      practiceInstructions:
          'Выведи на экран фразу Я люблю синий цвет. Не забудь кавычки.',
      practiceStarterCode: '# Напиши print с текстом',
      expectedCode: 'print("Я люблю синий цвет")',
      hint: 'Всю фразу помести между кавычками внутри print(...).',
      icon: Icons.text_fields_rounded,
      color: Color(0xFFFFE7EC),
    ),
    CourseLesson(
      id: 'input',
      title: 'Спрашиваем пользователя',
      summary: 'Команда input получает ответ',
      explanation: 'Команда input показывает вопрос и ждёт, пока человек напечатает ответ. Ответ сохраняют в переменную.',
      analogy: 'Это как задать вопрос другу и записать его ответ в блокнот.',
      exampleCode: 'name = input("Как тебя зовут? ")\nprint(name)',
      practiceTitle: 'Спроси имя',
      practiceInstructions:
          'Спроси имя человека и сохрани его ответ в переменную name.',
      practiceStarterCode: '# Используй input("Как тебя зовут? ")',
      expectedCode: 'name = input(',
      hint: 'Слева напиши name =, а справа — input("твой вопрос").',
      icon: Icons.question_answer_outlined,
      color: Color(0xFFFFF0C2),
    ),
    CourseLesson(
      id: 'comparisons',
      title: 'Сравниваем значения',
      summary: 'Правда или ложь: True и False',
      explanation: 'Знаки > и < сравнивают числа. Результат сравнения — True (правда) или False (ложь). Для проверки равенства используют ==.',
      analogy:
          'Как спросить: «Пять больше трёх?» Python ответит True или False.',
      exampleCode: 'print(5 > 3)\nprint(2 == 7)',
      practiceTitle: 'Проверь сравнение',
      practiceInstructions:
          'Попроси Python проверить, правда ли, что 8 больше 4.',
      practiceStarterCode: '# Сравни числа знаком >',
      expectedCode: 'print(8 > 4)',
      hint: 'Запиши сравнение внутри скобок print(...).',
      icon: Icons.compare_arrows_rounded,
      color: Color(0xFFDDF4FF),
    ),
    CourseLesson(
      id: 'if',
      title: 'Если — делай',
      summary: 'Первое условие if',
      explanation: 'Команда if выполняет действие, только если условие верное. Строка с действием начинается с отступа — обычно четырёх пробелов.',
      analogy: 'Если на улице дождь — возьми зонт. Программа тоже может проверить условие и выбрать действие.',
      exampleCode: 'if raining:\n    print("Возьми зонт")',
      practiceTitle: 'Проверь возраст',
      practiceInstructions:
          'Начни условие: если age больше или равен 12, выведи "Можно играть".',
      practiceStarterCode: 'age = 12\n# Добавь условие и print',
      expectedCode: 'if age >= 12:',
      hint: 'Строка начинается с if, в конце поставь :, а действие напиши с отступом.',
      icon: Icons.alt_route_rounded,
      color: Color(0xFFFFE1DA),
    ),
    CourseLesson(
      id: 'else',
      title: 'Иначе — другой путь',
      summary: 'Добавляем ветку else',
      explanation: 'После if можно написать else. Этот блок выполняется, когда условие оказалось ложным. У if и else должны быть двоеточия.',
      analogy: 'Если идёт дождь — берём зонт, иначе — идём без него.',
      exampleCode: 'if raining:\n    print("Возьми зонт")\nelse:\n    print("Зонт не нужен")',
      practiceTitle: 'Добавь запасной вариант',
      practiceInstructions: 'После блока if добавь строку else: для случая, когда условие не выполнено.',
      practiceStarterCode: 'if sunny:\n    print("Идём гулять")\n# Добавь else',
      expectedCode: 'else:',
      hint: 'Напиши else: на том же уровне, что и if.',
      icon: Icons.fork_right_rounded,
      color: Color(0xFFE7E3FF),
    ),
    CourseLesson(
      id: 'for',
      title: 'Повторяем действие: for',
      summary: 'Цикл повторяет команды',
      explanation: 'Цикл for повторяет действие несколько раз. range(1, 4) даёт числа 1, 2 и 3: число справа не включается.',
      analogy: 'Как хлопнуть в ладоши три раза, не записывая одну и ту же команду трижды.',
      exampleCode: 'for number in range(1, 4):\n    print(number)',
      practiceTitle: 'Посчитай до трёх',
      practiceInstructions: 'Начни цикл, который перебирает числа от 1 до 3.',
      practiceStarterCode: '# Используй range(1, 4)',
      expectedCode: 'for number in range(1, 4):',
      hint:
          'Напиши for number in range(1, 4): — правая граница 4 не печатается.',
      icon: Icons.repeat_rounded,
      color: Color(0xFFFFF0C2),
    ),
    CourseLesson(
      id: 'while',
      title: 'Повторяем, пока условие верно',
      summary: 'Цикл while',
      explanation: 'Цикл while повторяется, пока его условие верно. Важно менять значение внутри цикла, иначе он может повторяться бесконечно.',
      analogy: 'Пока в стакане есть вода — продолжай пить. Когда вода закончится, остановись.',
      exampleCode: 'count = 0\nwhile count < 3:\n    print(count)\n    count = count + 1',
      practiceTitle: 'Повтори три раза',
      practiceInstructions:
          'Начни цикл, который работает, пока count меньше 3.',
      practiceStarterCode: 'count = 0\n# Добавь условие while',
      expectedCode: 'while count < 3:',
      hint: 'Напиши while count < 3: и не забудь двоеточие.',
      icon: Icons.loop_rounded,
      color: Color(0xFFDDF4FF),
    ),
    CourseLesson(
      id: 'lists',
      title: 'Список вещей',
      summary: 'Храним несколько значений вместе',
      explanation: 'Список хранит несколько значений в квадратных скобках. Элементы разделяют запятыми. Нумерация начинается с нуля.',
      analogy: 'Это как список покупок: в одной переменной лежит сразу несколько продуктов.',
      exampleCode: 'fruits = ["яблоко", "груша"]\nprint(fruits[0])',
      practiceTitle: 'Собери список фруктов',
      practiceInstructions:
          'Создай список fruits с двумя фруктами: яблоком и грушей.',
      practiceStarterCode: '# Используй квадратные скобки',
      expectedCode: 'fruits = ["яблоко", "груша"]',
      hint: 'Напиши два слова в кавычках и раздели запятой внутри [ ].',
      icon: Icons.list_alt_rounded,
      color: Color(0xFFE5F7E8),
    ),
    CourseLesson(
      id: 'functions',
      title: 'Своя команда: функция',
      summary: 'Объединяем команды под именем',
      explanation: 'Функция — это набор команд с именем. Её объявляют словом def, а вызывают по имени со скобками.',
      analogy: 'Как сохранить рецепт под названием «сделать бутерброд», чтобы потом попросить выполнить его снова.',
      exampleCode: 'def say_hello():\n    print("Привет!")\n\nsay_hello()',
      practiceTitle: 'Создай команду приветствия',
      practiceInstructions:
          'Объяви функцию say_hello. Не забудь скобки и двоеточие.',
      practiceStarterCode: '# Начни объявление функции',
      expectedCode: 'def say_hello():',
      hint: 'Напиши def, имя функции, круглые скобки и двоеточие.',
      icon: Icons.widgets_outlined,
      color: Color(0xFFE7E3FF),
    ),
    CourseLesson(
      id: 'dictionaries',
      title: 'Карточка с данными',
      summary: 'Словарь: имя и значение',
      explanation: 'Словарь хранит пары «ключ: значение» внутри фигурных скобок. Например, по ключу "name" можно найти имя питомца.',
      analogy:
          'Как карточка в библиотеке: у каждой подписи есть своё значение.',
      exampleCode: 'pet = {"name": "Барсик", "age": 3}\nprint(pet["name"])',
      practiceTitle: 'Запиши имя питомца',
      practiceInstructions:
          'Создай словарь pet, где по ключу name хранится Барсик.',
      practiceStarterCode: '# Используй фигурные скобки',
      expectedCode: 'pet = {"name": "Барсик"}',
      hint: 'Запиши ключ "name", двоеточие и значение "Барсик" в { }.',
      icon: Icons.badge_outlined,
      color: Color(0xFFFFE1DA),
    ),
    CourseLesson(
      id: 'errors',
      title: 'Ошибки — часть обучения',
      summary: 'Читаем сообщение и исправляем код',
      explanation: 'Ошибка не означает, что ты не умеешь программировать. Python показывает подсказку: проверь скобки, кавычки, двоеточия и отступы.',
      analogy:
          'Это как заметить опечатку в предложении и спокойно её исправить.',
      exampleCode: 'print("Всё получилось!")',
      practiceTitle: 'Закрой скобку',
      practiceInstructions: 'Исправь строку: добавь закрывающую скобку, чтобы команда стала правильной.',
      practiceStarterCode: 'print("Привет!"',
      expectedCode: 'print("Привет!")',
      hint: 'После закрывающей кавычки добавь ещё одну скобку ).',
      icon: Icons.build_circle_outlined,
      color: Color(0xFFDDF4FF),
    ),
  ];

  static const quizQuestions = <CourseQuizQuestion>[
    CourseQuizQuestion(
      lessonId: 'print',
      question: 'Какая команда показывает текст на экране?',
      options: ['show("Привет")', 'print("Привет")', 'text("Привет")'],
      answerIndex: 1,
      explanation: 'Команда print показывает переданный текст на экране.',
    ),
    CourseQuizQuestion(
      lessonId: 'variables',
      question: 'Как сохранить слово Аня в переменную name?',
      options: ['name = "Аня"', '"Аня" = name', 'name == "Аня"'],
      answerIndex: 0,
      explanation: 'Знак = сохраняет значение в переменную.',
    ),
    CourseQuizQuestion(
      lessonId: 'numbers',
      question: 'Что покажет print(2 + 3)?',
      options: ['23', '5', '2 + 3'],
      answerIndex: 1,
      explanation: 'Python сложит числа и покажет ответ 5.',
    ),
    CourseQuizQuestion(
      lessonId: 'input',
      question: 'Какая команда ждёт ответ пользователя?',
      options: ['input()', 'answer()', 'wait()'],
      answerIndex: 0,
      explanation: 'Команда input задаёт вопрос и ждёт введённый ответ.',
    ),
    CourseQuizQuestion(
      lessonId: 'if',
      question: 'Как начинается проверка условия в Python?',
      options: ['when условие:', 'if условие:', 'check условие:'],
      answerIndex: 1,
      explanation: 'Условие начинается со слова if и заканчивается двоеточием.',
    ),
    CourseQuizQuestion(
      lessonId: 'for',
      question: 'Что делает цикл for?',
      options: [
        'Повторяет команды',
        'Удаляет переменные',
        'Останавливает программу',
      ],
      answerIndex: 0,
      explanation: 'Цикл for помогает повторять команды несколько раз.',
    ),
    CourseQuizQuestion(
      lessonId: 'lists',
      question: 'В каких скобках записывают список?',
      options: ['( )', '[ ]', '{ }'],
      answerIndex: 1,
      explanation: 'Элементы списка записываются в квадратных скобках.',
    ),
    CourseQuizQuestion(
      lessonId: 'functions',
      question: 'Как объявить функцию в Python?',
      options: ['function hello():', 'def hello():', 'make hello():'],
      answerIndex: 1,
      explanation:
          'Функцию объявляют словом def, именем, скобками и двоеточием.',
    ),
  ];
}
