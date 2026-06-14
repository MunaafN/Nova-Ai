import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_ai/core/utils/result.dart';
import 'package:nova_ai/core/errors/failures.dart';
import 'package:nova_ai/domain/entities/message_entity.dart';
import 'package:nova_ai/domain/entities/ai_provider_entity.dart';
import 'package:nova_ai/domain/usecases/get_messages.dart';
import 'package:nova_ai/domain/usecases/send_message.dart';
import 'package:nova_ai/domain/usecases/clear_messages.dart';
import 'package:nova_ai/presentation/blocs/chat/chat_bloc.dart';
import 'package:nova_ai/presentation/blocs/chat/chat_event.dart';
import 'package:nova_ai/presentation/blocs/chat/chat_state.dart';

class MockGetMessages extends Mock implements GetMessages {}

class MockSendMessage extends Mock implements SendMessage {}

class MockClearMessages extends Mock implements ClearMessages {}

void main() {
  late MockGetMessages mockGetMessages;
  late MockSendMessage mockSendMessage;
  late MockClearMessages mockClearMessages;
  late ChatBloc chatBloc;

  final testMessages = [
    MessageEntity(
      id: '1',
      conversationId: 'conv1',
      role: 'user',
      content: 'hello',
      createdAt: DateTime(2026, 6, 14),
    ),
    MessageEntity(
      id: '2',
      conversationId: 'conv1',
      role: 'assistant',
      content: 'hi there',
      createdAt: DateTime(2026, 6, 14),
    ),
  ];

  const testProvider = AIProviderEntity(
    id: 'openai',
    name: 'OpenAI',
    baseUrl: 'https://api.openai.com/v1',
    apiKey: 'sk-proj-test',
    model: 'gpt-4o',
    isActive: true,
  );

  setUpAll(() {
    registerFallbackValue(
      MessageEntity(
        id: '',
        conversationId: '',
        role: '',
        content: '',
        createdAt: DateTime.now(),
      ),
    );
    registerFallbackValue(
      const AIProviderEntity(
        id: '',
        name: '',
        baseUrl: '',
        apiKey: '',
        model: '',
        isActive: false,
      ),
    );
  });

  setUp(() {
    mockGetMessages = MockGetMessages();
    mockSendMessage = MockSendMessage();
    mockClearMessages = MockClearMessages();
    chatBloc = ChatBloc(
      getMessages: mockGetMessages,
      sendMessage: mockSendMessage,
      clearMessages: mockClearMessages,
    );
  });

  tearDown(() {
    chatBloc.close();
  });

  group('ChatBloc Tests', () {
    test('initial state should be ChatInitial', () {
      expect(chatBloc.state, equals(const ChatInitial()));
    });

    blocTest<ChatBloc, ChatState>(
      'LoadMessagesEvent emits [ChatLoading, ChatSuccess] on successful fetch',
      build: () {
        when(
          () => mockGetMessages.call(any()),
        ).thenAnswer((_) async => Success(testMessages));
        return chatBloc;
      },
      act: (bloc) => bloc.add(const LoadMessagesEvent('conv1')),
      expect: () => [const ChatLoading(), ChatSuccess(messages: testMessages)],
      verify: (_) {
        verify(() => mockGetMessages.call('conv1')).called(1);
      },
    );

    blocTest<ChatBloc, ChatState>(
      'LoadMessagesEvent emits [ChatLoading, ChatError] on failed fetch',
      build: () {
        when(() => mockGetMessages.call(any())).thenAnswer(
          (_) async => const FailureResult(ServerFailure('DB error')),
        );
        return chatBloc;
      },
      act: (bloc) => bloc.add(const LoadMessagesEvent('conv1')),
      expect: () => [const ChatLoading(), const ChatError('DB error')],
    );

    blocTest<ChatBloc, ChatState>(
      'SendPromptEvent emits [ChatSuccess(isSending: true), ChatSuccess(isSending: false)] on successful response',
      build: () {
        when(
          () => mockSendMessage.saveMessageLocally(any()),
        ).thenAnswer((_) async => const Success(null));
        when(
          () => mockSendMessage.call(
            provider: any(named: 'provider'),
            history: any(named: 'history'),
            conversationId: any(named: 'conversationId'),
          ),
        ).thenAnswer(
          (_) async => Success(
            MessageEntity(
              id: '3',
              conversationId: 'conv1',
              role: 'assistant',
              content: 'how can I help?',
              createdAt: DateTime(2026, 6, 14),
            ),
          ),
        );
        return chatBloc;
      },
      act: (bloc) => bloc.add(
        const SendPromptEvent(
          conversationId: 'conv1',
          content: 'hello',
          provider: testProvider,
        ),
      ),
      verify: (_) {
        verify(() => mockSendMessage.saveMessageLocally(any())).called(1);
        verify(
          () => mockSendMessage.call(
            provider: testProvider,
            history: any(named: 'history'),
            conversationId: 'conv1',
          ),
        ).called(1);
      },
    );

    blocTest<ChatBloc, ChatState>(
      'ClearChatEvent emits [ChatLoading, ChatSuccess] on successful clear',
      build: () {
        when(
          () => mockClearMessages.call(any()),
        ).thenAnswer((_) async => const Success(null));
        return chatBloc;
      },
      act: (bloc) => bloc.add(const ClearChatEvent('conv1')),
      expect: () => [const ChatLoading(), const ChatSuccess(messages: [])],
    );
  });
}
