import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/conversation/conversation_bloc.dart';
import '../blocs/conversation/conversation_event.dart';
import '../blocs/conversation/conversation_state.dart';
import '../blocs/settings/settings_bloc.dart';
import '../blocs/settings/settings_event.dart';
import 'chat_screen.dart';
import 'settings_screen.dart';
import '../../core/theme/app_theme.dart';

class SuggestionCard {
  final IconData icon;
  final String title;
  final String description;
  final String prompt;
  final Color color;

  const SuggestionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.prompt,
    required this.color,
  });
}

const List<SuggestionCard> _suggestions = [
  SuggestionCard(
    icon: Icons.lightbulb_outline_rounded,
    title: 'Brainstorm Ideas',
    description: 'Find creative names for a new project',
    prompt:
        'Brainstorm 5 creative and unique names for a mobile AI assistant project with high-tech themes.',
    color: Colors.grey,
  ),
  SuggestionCard(
    icon: Icons.code_rounded,
    title: 'Explain Code',
    description: 'Understand the BLoC state pattern',
    prompt:
        'Explain how the BLoC state management pattern works in Flutter. Use simple terms and show a quick counter example.',
    color: Colors.grey,
  ),
  SuggestionCard(
    icon: Icons.edit_note_rounded,
    title: 'Summarize Text',
    description: 'Extract key points from paragraphs',
    prompt:
        'Summarize the core values and architectural layers of Clean Architecture into 3 key bullet points.',
    color: Colors.grey,
  ),
  SuggestionCard(
    icon: Icons.mail_outline_rounded,
    title: 'Draft Email',
    description: 'Compose a quick project update',
    prompt:
        'Draft a polite and professional email updating stakeholders on the completion of the premium UI revamp milestone.',
    color: Colors.grey,
  ),
];

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _pendingInitialPrompt;

  @override
  void initState() {
    super.initState();
    // Load conversations list
    context.read<ConversationBloc>().add(LoadConversations());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _createNewThread(BuildContext context) {
    final activeProvider = context.read<SettingsBloc>().state.activeProvider;
    if (activeProvider != null) {
      context.read<ConversationBloc>().add(
        CreateNewConversation(providerId: activeProvider.id),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please configure and select an AI provider in Settings first.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _confirmDeleteConversation(BuildContext context, String conversationId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Chat?'),
        content: const Text(
          'Are you sure you want to delete this chat thread? This will permanently remove its message logs.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<ConversationBloc>().add(
                DeleteConversationEvent(conversationId),
              );
              Navigator.of(ctx).pop();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _confirmClearAllConversations(BuildContext context) {
    final conversations = context.read<ConversationBloc>().state.conversations;
    if (conversations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No chats to clear.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Chats?'),
        content: const Text(
          'Are you sure you want to permanently delete all chat history threads? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<ConversationBloc>().add(ClearAllConversations());
              Navigator.of(ctx).pop();
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.bgDark : AppTheme.bgLight,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLargeScreen = constraints.maxWidth >= 768;

          if (isLargeScreen) {
            // Tablet/Desktop Side-by-Side Split Screen View
            return Row(
              children: [
                // 1. Sidebar (Width: 320)
                SizedBox(
                  width: 320,
                  child: _buildSidebar(context, isLargeScreen: true),
                ),
                // Vertical divider line
                Container(
                  width: 1,
                  color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
                ),
                // 2. Chat Area
                Expanded(
                  child: BlocBuilder<ConversationBloc, ConversationState>(
                    builder: (context, state) {
                      if (state.activeConversation != null) {
                        final initialPrompt = _pendingInitialPrompt;
                        // Avoid holding the state indefinitely
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _pendingInitialPrompt = null;
                        });
                        return ChatScreen(
                          key: ValueKey(state.activeConversation!.id),
                          conversation: state.activeConversation!,
                          initialPrompt: initialPrompt,
                        );
                      }
                      return _buildWelcomePane(context);
                    },
                  ),
                ),
              ],
            );
          } else {
            // Mobile standard single pane view
            return BlocConsumer<ConversationBloc, ConversationState>(
              listenWhen: (previous, current) =>
                  previous.activeConversation != current.activeConversation,
              listener: (context, state) {
                if (state.activeConversation != null) {
                  final initialPrompt = _pendingInitialPrompt;
                  _pendingInitialPrompt = null;

                  // On mobile, push ChatScreen onto stack
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        conversation: state.activeConversation!,
                        initialPrompt: initialPrompt,
                      ),
                    ),
                  );
                }
              },
              builder: (context, state) {
                return _buildSidebar(context, isLargeScreen: false);
              },
            );
          }
        },
      ),
    );
  }

  Widget _buildSidebar(BuildContext context, {required bool isLargeScreen}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F0F11) : const Color(0xFFF9F9FB),
        border: Border(
          right: BorderSide(
            color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
            width: isLargeScreen ? 1.0 : 0,
          ),
        ),
      ),
      child: Column(
        children: [
          // Sidebar Header
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Row(
                children: [
                  Text(
                    'Nova AI',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: isDark ? Colors.white : AppTheme.textPrimaryLight,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.add_comment_outlined, size: 18),
                    onPressed: () => _createNewThread(context),
                    tooltip: 'New Thread',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                    onPressed: () => _confirmClearAllConversations(context),
                    tooltip: 'Clear All Chats',
                  ),
                ],
              ),
            ),
          ),

          // Search Box
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 4.0,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                context.read<ConversationBloc>().add(SearchConversations(val));
              },
              decoration: InputDecoration(
                hintText: 'Search chats...',
                prefixIcon: const Icon(Icons.search, size: 16),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                filled: true,
                fillColor: isDark ? const Color(0xFF1E1E1F) : Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: isDark ? Colors.white54 : Colors.black54,
                    width: 1.0,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Conversation List
          Expanded(
            child: BlocBuilder<ConversationBloc, ConversationState>(
              builder: (context, state) {
                if (state.isLoading && state.conversations.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.filteredConversations.isEmpty) {
                  return _buildEmptyListState(context);
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: state.filteredConversations.length,
                  itemBuilder: (context, index) {
                    final conversation = state.filteredConversations[index];
                    final isSelected =
                        state.activeConversation?.id == conversation.id;

                    return Dismissible(
                      key: Key(conversation.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20.0),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.delete,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      onDismissed: (_) {
                        context.read<ConversationBloc>().add(
                          DeleteConversationEvent(conversation.id),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 2.0,
                          horizontal: 8.0,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (isDark
                                      ? const Color(0xFF27272A)
                                      : const Color(
                                          0xFFE4E4E7,
                                        ).withValues(alpha: 0.5))
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? (isDark
                                        ? const Color(0xFF3F3F46)
                                        : const Color(0xFFD4D4D8))
                                  : Colors.transparent,
                              width: 1.0,
                            ),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                context.read<ConversationBloc>().add(
                                  SelectConversation(conversation),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12.0,
                                  vertical: 10.0,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.chat_bubble_outline_rounded,
                                      size: 16,
                                      color: isSelected
                                          ? (isDark
                                                ? Colors.white
                                                : Colors.black87)
                                          : (isDark
                                                ? AppTheme.textSecondaryDark
                                                : AppTheme.textSecondaryLight),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            conversation.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                              color: isSelected
                                                  ? (isDark
                                                        ? Colors.white
                                                        : Colors.black)
                                                  : (isDark
                                                        ? AppTheme
                                                              .textSecondaryDark
                                                        : AppTheme
                                                              .textSecondaryLight),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 16,
                                      ),
                                      color: isDark
                                          ? AppTheme.textSecondaryDark
                                                .withValues(alpha: 0.4)
                                          : AppTheme.textSecondaryLight
                                                .withValues(alpha: 0.4),
                                      onPressed: () {
                                        _confirmDeleteConversation(
                                          context,
                                          conversation.id,
                                        );
                                      },
                                      tooltip: 'Delete Chat',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Sidebar Footer
          _buildSidebarFooter(context),
        ],
      ),
    );
  }

  Widget _buildEmptyListState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.forum_outlined,
              size: 32,
              color: isDark ? AppTheme.borderDark : Colors.grey.shade300,
            ),
            const SizedBox(height: 12),
            Text(
              'No threads found',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarFooter(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = context.watch<SettingsBloc>().state;
    final activeProvider = state.activeProvider;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Theme Toggle
          IconButton(
            icon: Icon(
              state.themeMode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () {
              final newMode = state.themeMode == ThemeMode.dark
                  ? ThemeMode.light
                  : ThemeMode.dark;
              context.read<SettingsBloc>().add(UpdateThemeMode(newMode));
            },
            tooltip: 'Toggle Theme',
          ),

          // Active provider details
          if (activeProvider != null)
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      activeProvider.name,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      activeProvider.model,
                      style: TextStyle(
                        fontSize: 9,
                        color: isDark
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),

          // Settings Button
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            tooltip: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomePane(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E1E20)
                    : const Color(0xFFF4F4F5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
                  width: 1.0,
                ),
              ),
              child: Icon(
                Icons.auto_awesome_outlined,
                size: 28,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Welcome to Nova AI',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: isDark ? Colors.white : AppTheme.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Select an existing chat thread, draft a custom message, or try a quick suggestion below:',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            // Suggestions Grid
            Container(
              constraints: const BoxConstraints(maxWidth: 600),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.2,
                ),
                itemCount: _suggestions.length,
                itemBuilder: (context, index) {
                  final card = _suggestions[index];
                  return Card(
                    margin: EdgeInsets.zero,
                    elevation: 0,
                    color: isDark ? const Color(0xFF121214) : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isDark
                            ? AppTheme.borderDark
                            : AppTheme.borderLight,
                        width: 1.0,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        final activeProvider = context
                            .read<SettingsBloc>()
                            .state
                            .activeProvider;
                        if (activeProvider == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please configure and select an AI provider in Settings first.',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }
                        setState(() {
                          _pendingInitialPrompt = card.prompt;
                        });
                        _createNewThread(context);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF1E1E20)
                                    : const Color(0xFFF4F4F5),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                card.icon,
                                color: isDark ? Colors.white70 : Colors.black54,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    card.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    card.description,
                                    style: TextStyle(
                                      color: isDark
                                          ? AppTheme.textSecondaryDark
                                          : AppTheme.textSecondaryLight,
                                      fontSize: 10,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),

            FilledButton.icon(
              onPressed: () => _createNewThread(context),
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
              label: const Text(
                'Start Custom Conversation',
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: isDark ? Colors.white : Colors.black,
                foregroundColor: isDark ? Colors.black : Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
