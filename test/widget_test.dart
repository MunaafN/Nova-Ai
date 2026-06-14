import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/domain/entities/ai_provider_entity.dart';

void main() {
  group('AIProviderEntity Tests', () {
    test('should correctly initialize AIProviderEntity fields', () {
      const provider = AIProviderEntity(
        id: 'test_id',
        name: 'Test Provider',
        baseUrl: 'https://test.api.com',
        apiKey: 'test_key',
        model: 'test-model',
        isActive: true,
      );

      expect(provider.id, 'test_id');
      expect(provider.name, 'Test Provider');
      expect(provider.baseUrl, 'https://test.api.com');
      expect(provider.apiKey, 'test_key');
      expect(provider.model, 'test-model');
      expect(provider.isActive, true);
    });

    test('should copyWith correctly update fields', () {
      const provider = AIProviderEntity(
        id: 'test_id',
        name: 'Test Provider',
        baseUrl: 'https://test.api.com',
        apiKey: 'test_key',
        model: 'test-model',
        isActive: true,
      );

      final updated = provider.copyWith(
        name: 'Updated Provider',
        isActive: false,
      );

      expect(updated.id, 'test_id');
      expect(updated.name, 'Updated Provider');
      expect(updated.baseUrl, 'https://test.api.com');
      expect(updated.apiKey, 'test_key');
      expect(updated.model, 'test-model');
      expect(updated.isActive, false);
    });
  });
}
