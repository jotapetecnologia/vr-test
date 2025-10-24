import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

final class MessageModel extends Equatable {
  final String uuid;
  final String status;
  final String message;

  MessageModel({
    required this.message,
    this.status = 'AGUARDANDO PROCESSAMENTO',
    String? uuid,
  }) : uuid = uuid ?? Uuid().v7();

  MessageModel setStatus({required String status}) => status == this.status
      ? this
      : MessageModel(status: status, message: message, uuid: uuid);

  Map<String, dynamic> toJson() => {'uuid': uuid, 'message': message};

  @override
  List<Object?> get props => [uuid, status, message];
}
