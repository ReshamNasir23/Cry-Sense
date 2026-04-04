import 'package:hive/hive.dart';

class ProfileDataModel {
  const ProfileDataModel({
    required this.parentName,
    required this.parentEmail,
    required this.babyName,
    required this.babyAgeMonths,
    this.babyWeightKg,
    this.babyImagePath,
    this.onboardingCompleted = false,
  });

  final String parentName;
  final String parentEmail;
  final String babyName;
  final int babyAgeMonths;
  final double? babyWeightKg;
  final String? babyImagePath;
  final bool onboardingCompleted;
}

class ProfileDataModelAdapter extends TypeAdapter<ProfileDataModel> {
  @override
  int get typeId => 2;

  @override
  ProfileDataModel read(BinaryReader reader) {
    return ProfileDataModel(
      parentName: reader.readString(),
      parentEmail: reader.readString(),
      babyName: reader.readString(),
      babyAgeMonths: reader.readInt(),
      babyWeightKg: reader.readBool() ? reader.readDouble() : null,
      babyImagePath: reader.readBool() ? reader.readString() : null,
      onboardingCompleted: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, ProfileDataModel obj) {
    writer
      ..writeString(obj.parentName)
      ..writeString(obj.parentEmail)
      ..writeString(obj.babyName)
      ..writeInt(obj.babyAgeMonths)
      ..writeBool(obj.babyWeightKg != null);
    if (obj.babyWeightKg != null) {
      writer.writeDouble(obj.babyWeightKg!);
    }
    writer.writeBool(obj.babyImagePath != null);
    if (obj.babyImagePath != null) {
      writer.writeString(obj.babyImagePath!);
    }
    writer.writeBool(obj.onboardingCompleted);
  }
}
