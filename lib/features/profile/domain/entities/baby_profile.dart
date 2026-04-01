import 'package:equatable/equatable.dart';

class BabyProfile extends Equatable {
  const BabyProfile({required this.name, required this.ageMonths, this.weightKg});

  final String name;
  final int ageMonths;
  final double? weightKg;

  @override
  List<Object?> get props => [name, ageMonths, weightKg];
}
