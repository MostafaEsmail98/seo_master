import 'seo_validation_severity.dart';

class SeoValidationIssue {
  const SeoValidationIssue({
    required this.severity,
    required this.code,
    required this.message,
  });

  final SeoValidationSeverity severity;
  final String code;
  final String message;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SeoValidationIssue &&
            other.severity == severity &&
            other.code == code &&
            other.message == message;
  }

  @override
  int get hashCode => Object.hash(severity, code, message);
}
