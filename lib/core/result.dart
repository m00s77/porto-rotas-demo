import '../l10n/strings.dart';

/// Resultado de uma operação que pode falhar, sem exceções a atravessar camadas.
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  final T value;
  const Ok(this.value);
}

final class Err<T> extends Result<T> {
  final Failure failure;
  const Err(this.failure);
}

enum FailureKind { network, timeout, server, parse }

/// Falha com uma mensagem pronta a mostrar ao utilizador.
class Failure {
  final FailureKind kind;
  final int? status;
  final String detail;

  const Failure(this.kind, {this.status, this.detail = ''});

  String get message => switch (kind) {
        FailureKind.network => S.current.errNetwork,
        FailureKind.timeout => S.current.errTimeout,
        FailureKind.server => S.current.errServer(status),
        FailureKind.parse => S.current.errParse,
      };

  @override
  String toString() => 'Failure($kind, status: $status, $detail)';
}
