import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class CacheFailure extends Failure {
  const CacheFailure([String message = 'Error al acceder a los datos locales'])
      : super(message);
}

class ValidationFailure extends Failure {
  const ValidationFailure([String message = 'Datos inválidos'])
      : super(message);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([String message = 'Error inesperado'])
      : super(message);
}
