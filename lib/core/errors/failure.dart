import 'app_exception.dart';

class Failure {
  final String message;

  Failure(this.message);

  factory Failure.fromException(dynamic exception) {
    if (exception is AppException) {
      return Failure(exception.message);
    }
    return Failure(exception.toString());
  }

  @override
  String toString() => message;
}
