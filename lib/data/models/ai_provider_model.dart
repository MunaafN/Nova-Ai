import '../../domain/entities/ai_provider_entity.dart';

class AIProviderModel extends AIProviderEntity {
  const AIProviderModel({
    required super.id,
    required super.name,
    required super.baseUrl,
    required super.apiKey,
    required super.model,
    required super.isActive,
  });

  factory AIProviderModel.fromEntity(AIProviderEntity entity) {
    return AIProviderModel(
      id: entity.id,
      name: entity.name,
      baseUrl: entity.baseUrl,
      apiKey: entity.apiKey,
      model: entity.model,
      isActive: entity.isActive,
    );
  }

  factory AIProviderModel.fromMap(Map<String, dynamic> map) {
    return AIProviderModel(
      id: map['id'] as String,
      name: map['name'] as String,
      baseUrl: map['baseUrl'] as String,
      apiKey: map['apiKey'] as String,
      model: map['model'] as String,
      isActive: (map['isActive'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'baseUrl': baseUrl,
      'apiKey': apiKey,
      'model': model,
      'isActive': isActive ? 1 : 0,
    };
  }

  AIProviderEntity toEntity() {
    return AIProviderEntity(
      id: id,
      name: name,
      baseUrl: baseUrl,
      apiKey: apiKey,
      model: model,
      isActive: isActive,
    );
  }
}
