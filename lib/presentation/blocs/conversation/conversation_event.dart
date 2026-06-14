import 'package:equatable/equatable.dart';
import '../../../domain/entities/conversation_entity.dart';

abstract class ConversationEvent extends Equatable {
  const ConversationEvent();

  @override
  List<Object?> get props => [];
}

class LoadConversations extends ConversationEvent {}

class CreateNewConversation extends ConversationEvent {
  final String providerId;

  const CreateNewConversation({required this.providerId});

  @override
  List<Object?> get props => [providerId];
}

class DeleteConversationEvent extends ConversationEvent {
  final String id;

  const DeleteConversationEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class SelectConversation extends ConversationEvent {
  final ConversationEntity conversation;

  const SelectConversation(this.conversation);

  @override
  List<Object?> get props => [conversation];
}

class SearchConversations extends ConversationEvent {
  final String query;

  const SearchConversations(this.query);

  @override
  List<Object?> get props => [query];
}

class ClearAllConversations extends ConversationEvent {}
