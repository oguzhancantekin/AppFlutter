import 'package:equatable/equatable.dart';

// Tüm Failure (Başarısızlık) durumlarının temel alacağı soyut sınıf.
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

// API sunucusundan gelen hatalar için (örn: 404, 500, 409)
class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

// Cihazın internet bağlantısı olmadığında veya ağ ile ilgili sorunlarda
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

// Veritabanı, SharedPreferences gibi yerel önbellek hataları için
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

// Beklenmedik, öngörülemeyen diğer tüm hatalar için
class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class EmailAlreadyInUseFailure extends Failure {
  const EmailAlreadyInUseFailure(super.message);
}
