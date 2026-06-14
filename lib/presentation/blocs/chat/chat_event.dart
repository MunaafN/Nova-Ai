import 'package:equatable/equatable.dart';
import '../../../domain/entities/ai_provider_entity.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class LoadMessagesEvent extends ChatEvent {
  final String conversationId;

  const LoadMessagesEvent(this.conversationId);

  @override
  List<Object?> get props => [conversationId];
}

class SendPromptEvent extends ChatEvent {
  final String conversationId;
  final String content;
  final AIProviderEntity provider;

  const SendPromptEvent({
    required this.conversationId,
    required this.content,
    required this.provider,
  });

  @override
  List<Object?> get props => [conversationId, content, provider];
}

class ClearChatEvent extends ChatEvent {
  final String conversationId;

  const ClearChatEvent(this.conversationId);

  @override
  List<Object?> get props => [conversationId];
}
