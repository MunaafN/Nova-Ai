import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'conversation_event.dart';
import 'conversation_state.dart';
import '../../../domain/entities/conversation_entity.dart';
import '../../../domain/usecases/get_conversations.dart';
import '../../../domain/usecases/create_conversation.dart';
import '../../../domain/usecases/delete_conversation.dart';

class ConversationBloc extends Bloc<ConversationEvent, ConversationState> {
  final GetConversations getConversations;
  final CreateConversation createConversation;
  final DeleteConversation deleteConversation;
  final Uuid _uuid = const Uuid();

  ConversationBloc({
    required this.getConversations,
    required this.createConversation,
    required this.deleteConversation,
  }) : super(const ConversationInitial()) {
    on<LoadConversations>(_onLoadConversations);
    on<CreateNewConversation>(_onCreateNewConversation);
    on<DeleteConversationEvent>(_onDeleteConversation);
    on<SelectConversation>(_onSelectConversation);
    on<SearchConversations>(_onSearchConversations);
    on<ClearAllConversations>(_onClearAllConversations);
  }

  Future<void> _onLoadConversations(
    LoadConversations event,
    Emitter<ConversationState> emit,
  ) async {
    emit(
      ConversationLoading(
        conversations: state.conversations,
        filteredConversations: state.filteredConversations,
        activeConversation: state.activeConversation,
        searchQuery: state.searchQuery,
      ),
    );
    final result = await getConversations();

    result.fold(
      onSuccess: (conversations) {
        if (conversations.isEmpty) {
          emit(ConversationEmpty(searchQuery: state.searchQuery));
        } else {
          final filtered = _filterList(conversations, state.searchQuery);
          final active = state.activeConversation ?? conversations.first;
          emit(
            ConversationLoaded(
              conversations: conversations,
              filteredConversations: filtered,
              activeConversation: active,
              searchQuery: state.searchQuery,
            ),
          );
        }
      },
      onFailure: (f) {
        emit(
          ConversationError(
            f.message,
            conversations: state.conversations,
            filteredConversations: state.filteredConversations,
            activeConversation: state.activeConversation,
            searchQuery: state.searchQuery,
          ),
        );
      },
    );
  }

  Future<void> _onCreateNewConversation(
    CreateNewConversation event,
    Emitter<ConversationState> emit,
  ) async {
    emit(
      ConversationLoading(
        conversations: state.conversations,
        filteredConversations: state.filteredConversations,
        activeConversation: state.activeConversation,
        searchQuery: state.searchQuery,
      ),
    );

    final now = DateTime.now();
    final newConversation = ConversationEntity(
      id: _uuid.v4(),
      title: 'New Conversation',
      createdAt: now,
      updatedAt: now,
      activeProviderId: event.providerId,
    );

    final result = await createConversation(newConversation);

    result.fold(
      onSuccess: (_) {
        final List<ConversationEntity> updatedList = [
          newConversation,
          ...state.conversations,
        ];
        emit(
          ConversationLoaded(
            conversations: updatedList,
            filteredConversations: _filterList(updatedList, state.searchQuery),
            activeConversation: newConversation,
            searchQuery: state.searchQuery,
          ),
        );
      },
      onFailure: (f) {
        emit(
          ConversationError(
            f.message,
            conversations: state.conversations,
            filteredConversations: state.filteredConversations,
            activeConversation: state.activeConversation,
            searchQuery: state.searchQuery,
          ),
        );
      },
    );
  }

  Future<void> _onDeleteConversation(
    DeleteConversationEvent event,
    Emitter<ConversationState> emit,
  ) async {
    emit(
      ConversationLoading(
        conversations: state.conversations,
        filteredConversations: state.filteredConversations,
        activeConversation: state.activeConversation,
        searchQuery: state.searchQuery,
      ),
    );
    final result = await deleteConversation(event.id);

    result.fold(
      onSuccess: (_) {
        final List<ConversationEntity> updatedList = state.conversations
            .where((c) => c.id != event.id)
            .toList();

        ConversationEntity? nextActive = state.activeConversation;
        if (state.activeConversation?.id == event.id) {
          nextActive = updatedList.isNotEmpty ? updatedList.first : null;
        }

        if (updatedList.isEmpty) {
          emit(ConversationEmpty(searchQuery: state.searchQuery));
        } else {
          emit(
            ConversationLoaded(
              conversations: updatedList,
              filteredConversations: _filterList(
                updatedList,
                state.searchQuery,
              ),
              activeConversation: nextActive,
              searchQuery: state.searchQuery,
            ),
          );
        }
      },
      onFailure: (f) {
        emit(
          ConversationError(
            f.message,
            conversations: state.conversations,
            filteredConversations: state.filteredConversations,
            activeConversation: state.activeConversation,
            searchQuery: state.searchQuery,
          ),
        );
      },
    );
  }

  void _onSelectConversation(
    SelectConversation event,
    Emitter<ConversationState> emit,
  ) {
    emit(
      ConversationLoaded(
        conversations: state.conversations,
        filteredConversations: state.filteredConversations,
        activeConversation: event.conversation,
        searchQuery: state.searchQuery,
      ),
    );
  }

  void _onSearchConversations(
    SearchConversations event,
    Emitter<ConversationState> emit,
  ) {
    final query = event.query.trim();
    final filtered = _filterList(state.conversations, query);
    emit(
      ConversationLoaded(
        conversations: state.conversations,
        filteredConversations: filtered,
        activeConversation: state.activeConversation,
        searchQuery: query,
      ),
    );
  }

  List<ConversationEntity> _filterList(
    List<ConversationEntity> list,
    String query,
  ) {
    if (query.isEmpty) return list;
    return list
        .where((c) => c.title.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  Future<void> _onClearAllConversations(
    ClearAllConversations event,
    Emitter<ConversationState> emit,
  ) async {
    emit(
      ConversationLoading(
        conversations: state.conversations,
        filteredConversations: state.filteredConversations,
        activeConversation: state.activeConversation,
        searchQuery: state.searchQuery,
      ),
    );
    for (final conversation in state.conversations) {
      await deleteConversation(conversation.id);
    }
    emit(ConversationEmpty(searchQuery: state.searchQuery));
  }
}
