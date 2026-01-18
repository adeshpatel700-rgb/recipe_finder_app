// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RecipeModelAdapter extends TypeAdapter<RecipeModel> {
  @override
  final int typeId = 0;

  @override
  RecipeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RecipeModel(
      idField: fields[0] as String,
      nameField: fields[1] as String,
      categoryField: fields[2] as String?,
      areaField: fields[3] as String?,
      instructionsField: fields[4] as String?,
      thumbnailField: fields[5] as String,
      youtubeUrlField: fields[6] as String?,
      ingredientsField: (fields[7] as List).cast<String>(),
      measuresField: (fields[8] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, RecipeModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.idField)
      ..writeByte(1)
      ..write(obj.nameField)
      ..writeByte(2)
      ..write(obj.categoryField)
      ..writeByte(3)
      ..write(obj.areaField)
      ..writeByte(4)
      ..write(obj.instructionsField)
      ..writeByte(5)
      ..write(obj.thumbnailField)
      ..writeByte(6)
      ..write(obj.youtubeUrlField)
      ..writeByte(7)
      ..write(obj.ingredientsField)
      ..writeByte(8)
      ..write(obj.measuresField);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
