import 'package:equatable/equatable.dart';

final class MessageStatusModel extends Equatable {
  final String uuid;
  final String status;

  const MessageStatusModel({required this.uuid, required this.status});

  factory MessageStatusModel.fromJson(Map<String, Object?> json) =>
      MessageStatusModel(
        uuid: json['uuid'] as String,
        status: json['status'] as String,
      );

  @override
  List<Object?> get props => [uuid, status];
}
