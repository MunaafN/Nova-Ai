import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_ai/core/utils/result.dart';
import 'package:nova_ai/core/errors/failures.dart';
import 'package:nova_ai/domain/entities/conversation_entity.dart';
import 'package:nova_ai/domain/usecases/get_conversations.dart';
import 'package:nova_ai/domain/usecases/create_conversation.dart';
import 'package:nova_ai/domain/usecases/delete_conversation.dart';
import 'package:nova_ai/presentation/blocs/conversation/conversation_bloc.dart';
import 'package:nova_ai/presentation/blocs/conversation/conversation_event.dart';
import 'package:nova_ai/presentation/blocs/conversation/conversation_state.dart';

class MockGetConversations extends Mock implements GetConversations {}

class MockCreateConversation extends Mock implements CreateConversation {}

class MockDeleteConversation extends Mock implements DeleteConversation {}

void main() {
  late MockGetConversations mockGetConversations;
  late MockCreateConversation mockCreateConversation;
  late MockDeleteConversation mockDeleteConversation;
  late ConversationBloc conversationBloc;

  final now = DateTime(2026, 6, 14);
  final testConversations = [
    ConversationEntity(
      id: '1',
      title: 'Chat 1',
      createdAt: now,
      updatedAt: now,
      activeProviderId: 'openai',
    ),
    ConversationEntity(
      id: '2',
      title: 'Chat 2',
      createdAt: now,
      updatedAt: now,
      activeProviderId: 'anthropic',
    ),
  ];

  setUpAll(() {
    registerFallbackValue(
      ConversationEntity(
        id: '',
        title: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        activeProviderId: '',
      ),
    );
  });

  setUp(() {
    mockGetConversations = MockGetConversations();
    mockCreateConversation = MockCreateConversation();
    mockDeleteConversation = MockDeleteConversation();
    conversationBloc = ConversationBloc(
      getConversations: mockGetConversations,
      createConversation: mockCreateConversation,
      deleteConversation: mockDeleteConversation,
    );
  });

  tearDown(() {
    conversationBloc.close();
  });

  group('ConversationBloc Tests', () {
    test('initial state should be ConversationInitial', () {
      expect(conversationBloc.state, equals(const ConversationInitial()));
    });

    blocTest<ConversationBloc, ConversationState>(
      'LoadConversations emits [ConversationLoading, ConversationEmpty] when no conversations exist',
      build: () {
        when(
          () => mockGetConversations.call(),
        ).thenAnswer((_) async => const Success([]));
        return conversationBloc;
      },
      act: (bloc) => bloc.add(LoadConversations()),
      expect: () => [const ConversationLoading(), const ConversationEmpty()],
    );

    blocTest<ConversationBloc, ConversationState>(
      'LoadConversations emits [ConversationLoading, ConversationLoaded] when conversations exist',
      build: () {
        when(
          () => mockGetConversations.call(),
        ).thenAnswer((_) async => Success(testConversations));
        return conversationBloc;
      },
      act: (bloc) => bloc.add(LoadConversations()),
      expect: () => [
        const ConversationLoading(),
        ConversationLoaded(
          conversations: testConversations,
          filteredConversations: testConversations,
          activeConversation: testConversations.first,
        ),
      ],
    );

    blocTest<ConversationBloc, ConversationState>(
      'LoadConversations emits [ConversationLoading, ConversationError] on load failure',
      build: () {
        when(() => mockGetConversations.call()).thenAnswer(
          (_) async => const FailureResult(CacheFailure('Failed DB')),
        );
        return conversationBloc;
      },
      act: (bloc) => bloc.add(LoadConversations()),
      expect: () => [
        const ConversationLoading(),
        const ConversationError('Failed DB'),
      ],
    );

    blocTest<ConversationBloc, ConversationState>(
      'CreateNewConversation emits [ConversationLoading, ConversationLoaded] on success',
      build: () {
        when(
          () => mockCreateConversation.call(any()),
        ).thenAnswer((_) async => const Success(null));
        return conversationBloc;
      },
      act: (bloc) =>
          bloc.add(const CreateNewConversation(providerId: 'openai')),
      expect: () => [const ConversationLoading(), isA<ConversationLoaded>()],
    );

    blocTest<ConversationBloc, ConversationState>(
      'SelectConversation emits [ConversationLoaded] with the selected conversation',
      build: () => conversationBloc,
      seed: () => ConversationLoaded(
        conversations: testConversations,
        filteredConversations: testConversations,
        activeConversation: testConversations.first,
      ),
      act: (bloc) => bloc.add(SelectConversation(testConversations.last)),
      expect: () => [
        ConversationLoaded(
          conversations: testConversations,
          filteredConversations: testConversations,
          activeConversation: testConversations.last,
        ),
      ],
    );

    blocTest<ConversationBloc, ConversationState>(
      'SearchConversations filters list and emits [ConversationLoaded]',
      build: () => conversationBloc,
      seed: () => ConversationLoaded(
        conversations: testConversations,
        filteredConversations: testConversations,
        activeConversation: testConversations.first,
      ),
      act: (bloc) => bloc.add(const SearchConversations('Chat 2')),
      expect: () => [
        ConversationLoaded(
          conversations: testConversations,
          filteredConversations: [testConversations.last],
          activeConversation: testConversations.first,
          searchQuery: 'Chat 2',
        ),
      ],
    );

    blocTest<ConversationBloc, ConversationState>(
      'ClearAllConversations deletes all active conversations and emits ConversationEmpty',
      build: () {
        when(
          () => mockDeleteConversation.call(any()),
        ).thenAnswer((_) async => const Success(null));
        return conversationBloc;
      },
      seed: () => ConversationLoaded(
        conversations: testConversations,
        filteredConversations: testConversations,
        activeConversation: testConversations.first,
      ),
      act: (bloc) => bloc.add(ClearAllConversations()),
      expect: () => [
        ConversationLoading(
          conversations: testConversations,
          filteredConversations: testConversations,
          activeConversation: testConversations.first,
        ),
        const ConversationEmpty(),
      ],
      verify: (_) {
        verify(() => mockDeleteConversation.call('1')).called(1);
        verify(() => mockDeleteConversation.call('2')).called(1);
      },
    );
  });
}
