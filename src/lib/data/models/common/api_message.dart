/// Item in `data.messages` returned by word list endpoints.
class ApiMessage {
  const ApiMessage({this.id, required this.errorMessage, this.errorCategory});

  final int? id;
  final String errorMessage;
  final String? errorCategory;

  factory ApiMessage.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final errorMessage = json['errormessage'];
    final errorCategory = json['errorcategory'];
    return ApiMessage(
      id: id is int ? id : null,
      errorMessage: errorMessage is String ? errorMessage : '',
      errorCategory: errorCategory is String ? errorCategory : null,
    );
  }

  static List<ApiMessage> listFrom(Object? value) {
    if (value is! List) {
      return const <ApiMessage>[];
    }
    return value
        .whereType<Map>()
        .map((raw) => ApiMessage.fromJson(Map<String, dynamic>.from(raw)))
        .toList();
  }
}
