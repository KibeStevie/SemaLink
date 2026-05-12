enum MessageStatus {
  unknown(0),
  pending(1),
  sent(2),
  delivered(3),
  failed(4);

  final int value;
  const MessageStatus(this.value);
  static MessageStatus fromInt(int value) {
    return MessageStatus.values.firstWhere((element) => element.value == value, orElse: () => MessageStatus.pending);
  }
}

class AppMessage {
  final int? id;
  final String address;
  final String body;
  final int date;
  final int type;
  final String threadId;
  final MessageStatus status;
  final bool read;
  final int simId;

  AppMessage({ this.id, required this.address, required this.body, required this.date, required this.type, required this.threadId, required this.status, this.read = false, required this.simId});

  factory AppMessage.fromMap(Map<String, dynamic> map) {
    return AppMessage(
      id: map["id"],
      address: map["address"],
      body: map["body"],
      date: map["date"],
      type: map["type"],
      threadId: map["thread_id"],
      status: MessageStatus.fromInt(map["status"]),
      read: map["read"],
      simId: map["sim_id"],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "address": address,
      "body": body,
      "date": date,
      "type": type,
      "thread_id": threadId,
      "status": status.value,
      "read": read,
      "sim_id": simId,
    };
  }

  AppMessage copyWith({
    int? id,
    String? address,
    String? body,
    int? date,
    int? type,
    String? threadId,
    MessageStatus? status,
    bool? read,
    int? simId,
  }) {
    return AppMessage(
      id: id ?? this.id,
      address: address ?? this.address,
      body: body ?? this.body,
      date: date ?? this.date,
      type: type ?? this.type,
      threadId: threadId ?? this.threadId,
      status: status ?? this.status,
      read: read ?? this.read,
      simId: simId ?? this.simId,
    );
  }

  bool get isOutgoing => type == 2;
  bool get isIncoming => type == 1;
  String get simCardId => simId.toString();
}

