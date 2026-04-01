import 'package:hive/hive.dart';

class SettingsModel {
  const SettingsModel({required this.notificationsEnabled});

  final bool notificationsEnabled;
}

class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  @override
  int get typeId => 3;

  @override
  SettingsModel read(BinaryReader reader) {
    return SettingsModel(notificationsEnabled: reader.readBool());
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer.writeBool(obj.notificationsEnabled);
  }
}
