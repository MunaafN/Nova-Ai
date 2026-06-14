import 'package:equatable/equatable.dart';

class AIProviderEntity extends Equatable {
  final String id;
  final String name;
  final String baseUrl;
  final String apiKey;
  final String model;
  final bool isActive;

  const AIProviderEntity({
    required this.id,
    required this.name,
    required this.baseUrl,
    required this.apiKey,
    required this.model,
    required this.isActive,
  });

  AIProviderEntity copyWith({
    String? id,
    String? name,
    String? baseUrl,
    String? apiKey,
    String? model,
    bool? isActive,
  }) {
    return AIProviderEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [id, name, baseUrl, apiKey, model, isActive];
}
