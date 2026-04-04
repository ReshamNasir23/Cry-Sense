import 'package:equatable/equatable.dart';

class BabyProfile extends Equatable {
  const BabyProfile({required this.name, required this.ageMonths, this.weightKg, this.imagePath});

  final String name;
  final int ageMonths;
  final double? weightKg;
  final String? imagePath;

  @override
  List<Object?> get props => [name, ageMonths, weightKg, imagePath];
}
