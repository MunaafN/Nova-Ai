import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'chat_event.dart';
import 'chat_state.dart';
import '../../../domain/entities/message_entity.dart';
import '../../../domain/usecases/get_messages.dart';
import '../../../domain/usecases/send_message.dart';
import '../../../domain/usecases/clear_messages.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GetMessages getMessages;
  final SendMessage sendMessage;
  final ClearMessages clearMessages;
  final Uuid _uuid = const Uuid();

  ChatBloc({
    required this.getMessages,
    required this.sendMessage,
    required this.clearMessages,
  }) : super(const ChatInitial()) {
    on<LoadMessagesEvent>(_onLoadMessages);
    on<SendPromptEvent>(_onSendPrompt);
    on<ClearChatEvent>(_onClearChat);
  }

  Future<void> _onLoadMessages(
    LoadMessagesEvent event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading(messages: state.messages, isSending: state.isSending));
    final result = await getMessages(event.conversationId);

    result.fold(
      onSuccess: (messages) {
        emit(ChatSuccess(messages: messages));
      },
      onFailure: (f) {
        emit(ChatError(f.message, messages: state.messages));
      },
    );
  }

  Future<void> _onSendPrompt(
    SendPromptEvent event,
    Emitter<ChatState> emit,
  ) async {
    // 1. Create user message
    final userMessage = MessageEntity(
      id: _uuid.v4(),
      conversationId: event.conversationId,
      role: 'user',
      content: event.content.trim(),
      createdAt: DateTime.now(),
    );

    // 2. Save user message locally
    final saveResult = await sendMessage.saveMessageLocally(userMessage);

    if (saveResult.isFailure) {
      emit(
        ChatError(
          saveResult.failureValue?.message ?? 'Failed to save message',
          messages: state.messages,
        ),
      );
      return;
    }

    // 3. Emit state with user message appended and set as sending
    final List<MessageEntity> updatedMessages = [
      ...state.messages,
      userMessage,
    ];
    emit(ChatSuccess(messages: updatedMessages, isSending: true));

    // 4. Send query to AI Remote Endpoint
    final responseResult = await sendMessage(
      provider: event.provider,
      history: updatedMessages,
      conversationId: event.conversationId,
    );

    responseResult.fold(
      onSuccess: (assistantMessage) {
        emit(
          ChatSuccess(
            messages: [...updatedMessages, assistantMessage],
            isSending: false,
          ),
        );
      },
      onFailure: (f) {
        emit(ChatError(f.message, messages: updatedMessages, isSending: false));
      },
    );
  }

  Future<void> _onClearChat(
    ClearChatEvent event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading(messages: state.messages));
    final result = await clearMessages(event.conversationId);

    result.fold(
      onSuccess: (_) {
        emit(const ChatSuccess(messages: []));
      },
      onFailure: (f) {
        emit(ChatError(f.message, messages: state.messages));
      },
    );
  }
}
