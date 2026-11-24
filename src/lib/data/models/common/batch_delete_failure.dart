/// One failed item in a batch delete response (`data.responseDataList`).
///
/// `errorcategory` is an internal log category, not an API code.
class BatchDeleteFailure {
  const BatchDeleteFailure({
    this.id,
    required this.errorMessage,
    this.errorCategory,
  });

  final int? id;
  final String errorMessage;
  final String? errorCategory;

  factory BatchDeleteFailure.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final errorMessage = json['errormessage'];
    final errorCategory = json['errorcategory'];
    return BatchDeleteFailure(
      id: id is int ? id : null,
      errorMessage: errorMessage is String ? errorMessage : '',
      errorCategory: errorCategory is String ? errorCategory : null,
    );
  }

  static List<BatchDeleteFailure> listFromResponseData(Object? data) {
    if (data is! Map) {
      return const <BatchDeleteFailure>[];
    }
    return listFrom(data['responseDataList']);
  }

  static List<BatchDeleteFailure> listFrom(Object? value) {
    if (value is! List) {
      return const <BatchDeleteFailure>[];
    }
    return value
        .whereType<Map>()
        .map(
          (raw) => BatchDeleteFailure.fromJson(Map<String, dynamic>.from(raw)),
        )
        .toList();
  }
}
