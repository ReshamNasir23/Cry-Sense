class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class StorageException extends AppException {
  const StorageException(super.message);
}

class AudioException extends AppException {
  const AudioException(super.message);
}

class PermissionException extends AppException {
  const PermissionException(super.message);
}
