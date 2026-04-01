import 'package:equatable/equatable.dart';

class ParentProfile extends Equatable {
  const ParentProfile({required this.name, required this.email});

  final String name;
  final String email;

  @override
  List<Object?> get props => [name, email];
}
