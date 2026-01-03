class Failure {
  final String message;
  final String? code;

  Failure(this.message, [this.code]);

  @override
  String toString() => message;
}

class ServerFailure extends Failure {
  ServerFailure(String message) : super(message, 'server-error');
}

class NetworkFailure extends Failure {
  NetworkFailure(String message) : super(message, 'network-error');
}

class AuthFailure extends Failure {
  AuthFailure(String message, [String? code]) : super(message, code);
}

class StorageFailure extends Failure {
  StorageFailure(String message) : super(message, 'storage-error');
}

class PermissionFailure extends Failure {
  PermissionFailure(String message) : super(message, 'permission-error');
}

class ValidationFailure extends Failure {
  ValidationFailure(String message) : super(message, 'validation-error');
}
