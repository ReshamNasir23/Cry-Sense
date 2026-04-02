import 'package:hive/hive.dart';

class SettingsModel {
  const SettingsModel({
    required this.notificationsEnabled,
    required this.darkModeEnabled,
  });

  final bool notificationsEnabled;
  final bool darkModeEnabled;
}

class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  @override
  int get typeId => 3;

  @override
  SettingsModel read(BinaryReader reader) {
    final notificationsEnabled = reader.readBool();
    var darkModeEnabled = false;

    try {
      darkModeEnabled = reader.readBool();
    } on RangeError {
      darkModeEnabled = false;
    }

    return SettingsModel(
      notificationsEnabled: notificationsEnabled,
      darkModeEnabled: darkModeEnabled,
    );
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer.writeBool(obj.notificationsEnabled);
    writer.writeBool(obj.darkModeEnabled);
  }
}
