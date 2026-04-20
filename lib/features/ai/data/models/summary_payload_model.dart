class SummaryPayloadModel {
  const SummaryPayloadModel({
    required this.title,
    required this.summary,
    this.simplifiedText,
  });

  final String title;
  final String summary;
  final String? simplifiedText;

  factory SummaryPayloadModel.fromJson(Map<String, dynamic> json) {
    return SummaryPayloadModel(
      title: json['title']?.toString().trim() ?? '',
      summary: json['summary']?.toString().trim() ?? '',
      simplifiedText: json['simplifiedText']?.toString().trim(),
    );
  }
}
