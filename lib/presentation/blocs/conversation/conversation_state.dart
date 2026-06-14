import 'package:equatable/equatable.dart';
import '../../../domain/entities/conversation_entity.dart';

class ConversationState extends Equatable {
  final List<ConversationEntity> conversations;
  final List<ConversationEntity> filteredConversations;
  final ConversationEntity? activeConversation;
  final bool isLoading;
  final String? errorMessage;
  final String searchQuery;

  const ConversationState({
    this.conversations = const [],
    this.filteredConversations = const [],
    this.activeConversation,
    this.isLoading = false,
    this.errorMessage,
    this.searchQuery = '',
  });

  ConversationState copyWith({
    List<ConversationEntity>? conversations,
    List<ConversationEntity>? filteredConversations,
    ConversationEntity? activeConversation,
    bool? isLoading,
    String? errorMessage,
    String? searchQuery,
  }) {
    return ConversationState(
      conversations: conversations ?? this.conversations,
      filteredConversations:
          filteredConversations ?? this.filteredConversations,
      activeConversation: activeConversation ?? this.activeConversation,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
    conversations,
    filteredConversations,
    activeConversation,
    isLoading,
    errorMessage,
    searchQuery,
  ];
}

class ConversationInitial extends ConversationState {
  const ConversationInitial() : super();
}

class ConversationLoading extends ConversationState {
  const ConversationLoading({
    super.conversations = const [],
    super.filteredConversations = const [],
    super.activeConversation,
    super.searchQuery = '',
    super.errorMessage,
  }) : super(isLoading: true);
}

class ConversationLoaded extends ConversationState {
  const ConversationLoaded({
    required super.conversations,
    required super.filteredConversations,
    super.activeConversation,
    super.searchQuery = '',
    super.isLoading = false,
    super.errorMessage,
  });
}

class ConversationEmpty extends ConversationState {
  const ConversationEmpty({super.searchQuery = '', super.errorMessage})
    : super(
        conversations: const [],
        filteredConversations: const [],
        activeConversation: null,
        isLoading: false,
      );
}

class ConversationError extends ConversationState {
  const ConversationError(
    String message, {
    super.conversations = const [],
    super.filteredConversations = const [],
    super.activeConversation,
    super.searchQuery = '',
    super.isLoading = false,
  }) : super(errorMessage: message);
}
