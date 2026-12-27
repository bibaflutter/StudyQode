import 'package:material_ui/material_ui.dart';

import '../../core/ai_chat.dart';
import '../../core/app_colors.dart';
import '../../core/programming_courses.dart';
import '../../data/local_ai_chat_store.dart';
import '../../shared/ui_components.dart';
import 'ai_tutor_service.dart';

class AiTutorScreen extends StatefulWidget {
  const AiTutorScreen({
    required this.userId,
    required this.language,
    this.service,
    this.chatStore,
    super.key,
  });

  final String userId;
  final ProgrammingLanguage language;
  final AiTutorService? service;
  final LocalAiChatStore? chatStore;

  @override
  State<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends State<AiTutorScreen> {
  static const _suggestedQuestions = [
    'Объясни переменные простыми словами',
    'Помоги разобраться с циклом',
    'Как лучше учиться программированию?',
  ];
  static const _welcomeMessage =
      'Привет! Я твой ИИ-наставник. Помогу разобраться в теме и подскажу '
      'следующий шаг — без спешки и готовых ответов за тебя.';

  late final AiTutorService _service;
  late final bool _ownsService;
  late final LocalAiChatStore _chatStore;
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  List<AiChatConversation> _conversations = [];
  String? _activeConversationId;
  String? _sendingConversationId;
  String? _errorMessage;
  String? _historyError;
  String? _connectionError;
  bool _isLoadingHistory = true;
  bool _isCheckingConnection = true;
  bool _isConnected = false;

  AiChatConversation? get _activeConversation {
    final id = _activeConversationId;
    if (id == null) return null;
    for (final conversation in _conversations) {
      if (conversation.id == id) return conversation;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AiTutorService();
    _ownsService = widget.service == null;
    _chatStore = widget.chatStore ?? const LocalAiChatStore();
    _loadHistory();
    _checkConnection();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    if (_ownsService) _service.close();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    try {
      final conversations = await _chatStore.load(widget.userId);
      if (!mounted) return;
      setState(() {
        _conversations = conversations;
        _historyError = null;
      });
    } on AiChatStoreException catch (error) {
      if (!mounted) return;
      setState(() => _historyError = error.message);
    } finally {
      if (mounted) setState(() => _isLoadingHistory = false);
    }
  }

  Future<void> _checkConnection() async {
    if (mounted) {
      setState(() {
        _isCheckingConnection = true;
        _connectionError = null;
      });
    }
    try {
      await _service.checkConnection();
      if (!mounted) return;
      setState(() {
        _isConnected = true;
        _connectionError = null;
      });
    } on AiTutorException catch (error) {
      if (!mounted) return;
      setState(() {
        _isConnected = false;
        _connectionError = error.message;
      });
    } finally {
      if (mounted) setState(() => _isCheckingConnection = false);
    }
  }

  Future<void> _startNewConversation() async {
    final now = DateTime.now();
    var id = now.microsecondsSinceEpoch.toString();
    var suffix = 0;
    while (_conversations.any((conversation) => conversation.id == id)) {
      id = '${now.microsecondsSinceEpoch}_${suffix++}';
    }
    final conversation = AiChatConversation(
      id: id,
      title: 'Новый диалог',
      language: widget.language,
      createdAt: now,
      updatedAt: now,
      messages: const [
        TutorMessage(role: 'assistant', content: _welcomeMessage),
      ],
    );
    await _persistConversation(conversation);
    if (!mounted) return;
    setState(() {
      _activeConversationId = conversation.id;
      _errorMessage = null;
      _historyError = null;
    });
  }

  Future<void> _persistConversation(AiChatConversation conversation) async {
    if (!mounted) return;
    final updated = [
      ..._conversations.where((chat) => chat.id != conversation.id),
      conversation,
    ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    setState(() => _conversations = updated);
    try {
      await _chatStore.save(widget.userId, conversation);
      if (!mounted) return;
      setState(() => _historyError = null);
    } on AiChatStoreException catch (error) {
      if (!mounted) return;
      setState(() => _historyError = error.message);
    }
  }

  Future<void> _deleteConversation(AiChatConversation conversation) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить переписку?'),
        content: Text(
          '«${conversation.title}» будет удалена с этого устройства.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (shouldDelete != true) return;
    try {
      await _chatStore.delete(widget.userId, conversation.id);
      if (!mounted) return;
      setState(() {
        _conversations.removeWhere((chat) => chat.id == conversation.id);
        if (_activeConversationId == conversation.id) {
          _activeConversationId = null;
          _errorMessage = null;
        }
        _historyError = null;
      });
    } on AiChatStoreException catch (error) {
      if (!mounted) return;
      setState(() => _historyError = error.message);
    }
  }

  Future<void> _sendMessage([String? suggestion]) async {
    final text = (suggestion ?? _controller.text).trim();
    final conversation = _activeConversation;
    if (text.isEmpty ||
        conversation == null ||
        _sendingConversationId != null ||
        !_service.isConfigured) {
      return;
    }

    final messages = [
      ...conversation.messages,
      TutorMessage(role: 'user', content: text),
    ];
    final nextConversation = conversation.copyWith(
      title: conversation.title == 'Новый диалог'
          ? _conversationTitle(text)
          : null,
      updatedAt: DateTime.now(),
      messages: messages,
    );
    setState(() {
      _sendingConversationId = conversation.id;
      _controller.clear();
      _errorMessage = null;
    });
    _scrollToBottom();

    await _persistConversation(nextConversation);
    await _requestReply(conversation.id);
  }

  Future<void> _requestReply(String conversationId) async {
    if (_sendingConversationId != null &&
        _sendingConversationId != conversationId) {
      return;
    }
    final conversation = _conversationById(conversationId);
    if (conversation == null) return;
    setState(() {
      _sendingConversationId = conversationId;
      _errorMessage = null;
    });

    try {
      final answer = await _service.reply(
        course: ProgrammingCourse.forLanguage(conversation.language),
        conversation: List.unmodifiable(conversation.messages),
      );
      final latestConversation = _conversationById(conversationId);
      if (!mounted || latestConversation == null) return;
      final updated = latestConversation.copyWith(
        updatedAt: DateTime.now(),
        messages: [
          ...latestConversation.messages,
          TutorMessage(role: 'assistant', content: answer),
        ],
      );
      await _persistConversation(updated);
      if (!mounted) return;
      setState(() {
        _isConnected = true;
        _connectionError = null;
      });
    } on AiTutorException catch (error) {
      if (!mounted) return;
      setState(() {
        _connectionError = error.message;
        _isConnected = false;
        if (_activeConversationId == conversationId) {
          _errorMessage = error.message;
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          if (_sendingConversationId == conversationId) {
            _sendingConversationId = null;
          }
        });
      }
      _scrollToBottom();
    }
  }

  AiChatConversation? _conversationById(String id) {
    for (final conversation in _conversations) {
      if (conversation.id == id) return conversation;
    }
    return null;
  }

  Future<void> _retryReply() async {
    final conversation = _activeConversation;
    if (_sendingConversationId != null ||
        conversation == null ||
        conversation.messages.isEmpty ||
        conversation.messages.last.role != 'user') {
      return;
    }
    await _requestReply(conversation.id);
  }

  void _openConversation(AiChatConversation conversation) {
    setState(() {
      _activeConversationId = conversation.id;
      _errorMessage = null;
      _historyError = null;
    });
  }

  void _showHistory() {
    setState(() {
      _activeConversationId = null;
      _errorMessage = null;
    });
  }

  String _conversationTitle(String message) {
    final normalized = message.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalized.length <= 38) return normalized;
    return '${normalized.substring(0, 38).trimRight()}…';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final conversation = _activeConversation;
    final configured = _service.isConfigured;
    return Scaffold(
      appBar: AppBar(
        leading: conversation == null
            ? null
            : IconButton(
                tooltip: 'История переписок',
                onPressed: _showHistory,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
        titleSpacing: conversation == null ? 20 : 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              conversation?.title ?? 'ИИ-наставник',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            Text(
              conversation == null
                  ? widget.language.label
                  : 'ИИ-наставник · ${conversation.language.label}',
              style: TextStyle(color: colors.muted, fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('ai-assistant-new-chat'),
            tooltip: 'Новый диалог',
            onPressed: _isLoadingHistory ? null : _startNewConversation,
            icon: const Icon(Icons.add_comment_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!configured)
            Container(
              key: const Key('ai-assistant-not-configured'),
              width: double.infinity,
              color: colors.warningSurface,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Text(
                'ИИ пока не подключён. Проверь настройки endpoint в README.',
                style: TextStyle(color: colors.warning, fontSize: 13),
              ),
            ),
          _ConnectionStatus(
            isConfigured: configured,
            isChecking: _isCheckingConnection,
            isConnected: _isConnected,
            modelName: _service.modelName,
            error: _connectionError,
            onRetry: _checkConnection,
          ),
          if (_historyError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: FeedbackCard(
                icon: Icons.save_outlined,
                text: _historyError!,
                color: colors.errorSurface,
                foregroundColor: colors.error,
              ),
            ),
          Expanded(
            child: _isLoadingHistory
                ? Center(
                    child: CircularProgressIndicator(color: colors.deepGreen),
                  )
                : conversation == null
                ? _ConversationHistory(
                    conversations: _conversations,
                    onCreate: _startNewConversation,
                    onOpen: _openConversation,
                    onDelete: _deleteConversation,
                  )
                : _ConversationView(
                    conversation: conversation,
                    controller: _controller,
                    scrollController: _scrollController,
                    isSending: _sendingConversationId == conversation.id,
                    isConfigured: configured,
                    errorMessage: _errorMessage,
                    suggestedQuestions: _suggestedQuestions,
                    onSend: _sendMessage,
                    onRetry: _retryReply,
                  ),
          ),
        ],
      ),
    );
  }
}

class _ConversationHistory extends StatelessWidget {
  const _ConversationHistory({
    required this.conversations,
    required this.onCreate,
    required this.onOpen,
    required this.onDelete,
  });

  final List<AiChatConversation> conversations;
  final VoidCallback onCreate;
  final ValueChanged<AiChatConversation> onOpen;
  final ValueChanged<AiChatConversation> onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    if (conversations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.forum_outlined, size: 52, color: colors.deepGreen),
              const SizedBox(height: 16),
              Text(
                'Здесь будут твои переписки',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Начни диалог с ИИ-наставником — он сохранится в истории.',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.muted, height: 1.4),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                key: const Key('ai-assistant-start-first-chat'),
                onPressed: onCreate,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Новый диалог'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      children: [
        const PageTitle('История переписок'),
        const SizedBox(height: 6),
        Text(
          '${conversations.length} диалог${_countSuffix(conversations.length)}',
          style: TextStyle(color: colors.muted, fontSize: 14),
        ),
        const SizedBox(height: 16),
        for (final conversation in conversations)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: colors.card,
            child: ListTile(
              key: Key('ai-chat-${conversation.id}'),
              onTap: () => onOpen(conversation),
              leading: CircleAvatar(
                backgroundColor: colors.softGreen,
                child: Icon(Icons.chat_bubble_outline, color: colors.deepGreen),
              ),
              title: Text(
                conversation.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                '${conversation.language.label} · '
                '${_formattedDate(conversation.updatedAt)}\n'
                '${_conversationPreview(conversation)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colors.muted),
              ),
              trailing: IconButton(
                tooltip: 'Удалить переписку',
                onPressed: () => onDelete(conversation),
                icon: Icon(Icons.delete_outline_rounded, color: colors.muted),
              ),
            ),
          ),
      ],
    );
  }

  String _conversationPreview(AiChatConversation conversation) {
    if (conversation.messages.isEmpty) return 'Пока нет сообщений';
    return conversation.messages.last.content;
  }

  String _formattedDate(DateTime dateTime) {
    final date = dateTime.toLocal();
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  String _countSuffix(int count) {
    final lastTwo = count % 100;
    final last = count % 10;
    if (lastTwo >= 11 && lastTwo <= 14) return 'ов';
    if (last == 1) return '';
    if (last >= 2 && last <= 4) return 'а';
    return 'ов';
  }
}

class _ConversationView extends StatelessWidget {
  const _ConversationView({
    required this.conversation,
    required this.controller,
    required this.scrollController,
    required this.isSending,
    required this.isConfigured,
    required this.errorMessage,
    required this.suggestedQuestions,
    required this.onSend,
    required this.onRetry,
  });

  final AiChatConversation conversation;
  final TextEditingController controller;
  final ScrollController scrollController;
  final bool isSending;
  final bool isConfigured;
  final String? errorMessage;
  final List<String> suggestedQuestions;
  final Future<void> Function([String? suggestion]) onSend;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(17, 18, 17, 18),
            children: [
              for (final message in conversation.messages)
                _MessageBubble(message: message),
              if (isSending) const _TypingIndicator(),
              if (errorMessage != null)
                _ErrorMessage(message: errorMessage!, onRetry: onRetry),
              if (conversation.messages.length == 1 && isConfigured) ...[
                const SizedBox(height: 8),
                for (final question in suggestedQuestions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton(
                        onPressed: isSending ? null : () => onSend(question),
                        child: Text(question),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('ai-assistant-input'),
                    controller: controller,
                    enabled: isConfigured && !isSending,
                    minLines: 1,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: 'Спроси о программировании...',
                      filled: true,
                      fillColor: colors.card,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(color: colors.outline),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(color: colors.outline),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 17,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => onSend(),
                  ),
                ),
                const SizedBox(width: 9),
                IconButton.filled(
                  key: const Key('ai-assistant-send'),
                  tooltip: 'Отправить',
                  onPressed: isConfigured && !isSending ? onSend : null,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ConnectionStatus extends StatelessWidget {
  const _ConnectionStatus({
    required this.isConfigured,
    required this.isChecking,
    required this.isConnected,
    required this.modelName,
    required this.error,
    required this.onRetry,
  });

  final bool isConfigured;
  final bool isChecking;
  final bool isConnected;
  final String modelName;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final statusColor = !isConfigured || (error != null && !isChecking)
        ? colors.error
        : isConnected
        ? colors.teal
        : colors.warning;
    final label = !isConfigured
        ? 'Адрес Ollama не задан'
        : isChecking
        ? 'Проверяем Ollama · $modelName'
        : isConnected
        ? 'Ollama подключена · $modelName'
        : 'Нет связи с Ollama · $modelName';

    return Container(
      key: const Key('ai-assistant-connection-status'),
      width: double.infinity,
      color: colors.card,
      padding: const EdgeInsets.fromLTRB(17, 8, 12, 8),
      child: Row(
        children: [
          Icon(
            isConnected
                ? Icons.cloud_done_rounded
                : isChecking
                ? Icons.sync_rounded
                : Icons.cloud_off_rounded,
            size: 18,
            color: statusColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (!isChecking && error != null)
                  Text(
                    error!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: colors.muted, fontSize: 11),
                  ),
              ],
            ),
          ),
          if (!isChecking && !isConnected)
            IconButton(
              tooltip: 'Проверить подключение',
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, color: statusColor),
            ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final TutorMessage message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isUser = message.role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: isUser ? colors.deepGreen : colors.card,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          message.content,
          style: TextStyle(
            color: isUser ? Colors.white : colors.ink,
            fontSize: 15,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 9),
            Text(
              'Наставник думает...',
              style: TextStyle(color: context.appColors.muted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FeedbackCard(
          icon: Icons.cloud_off_outlined,
          text: message,
          color: colors.errorSurface,
          foregroundColor: colors.error,
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Попробовать ещё раз'),
          ),
        ),
      ],
    );
  }
}
