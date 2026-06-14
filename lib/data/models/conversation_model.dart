import '../../domain/entities/conversation_entity.dart';

class ConversationModel extends ConversationEntity {
  const ConversationModel({
    required super.id,
    required super.title,
    required super.createdAt,
    required super.updatedAt,
    required super.activeProviderId,
  });

  factory ConversationModel.fromEntity(ConversationEntity entity) {
    return ConversationModel(
      id: entity.id,
      title: entity.title,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      activeProviderId: entity.activeProviderId,
    );
  }

  factory ConversationModel.fromMap(Map<String, dynamic> map) {
    return ConversationModel(
      id: map['id'] as String,
      title: map['title'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(
        map['updatedAt'] != null && (map['updatedAt'] as String).isNotEmpty
            ? map['updatedAt'] as String
            : map['createdAt'] as String,
      ),
      activeProviderId: map['activeProviderId'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'activeProviderId': activeProviderId,
    };
  }

  ConversationEntity toEntity() {
    return ConversationEntity(
      id: id,
      title: title,
      createdAt: createdAt,
      updatedAt: updatedAt,
      activeProviderId: activeProviderId,
    );
  }
}
