// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hive_adapters.dart';

// **************************************************************************
// AdaptersGenerator
// **************************************************************************

class HiveArticleAdapter extends TypeAdapter<HiveArticle> {
  @override
  final typeId = 20;

  @override
  HiveArticle read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HiveArticle(
      article: fields[0] as Article,
      time: fields[1] as DateTime,
      tags: (fields[2] as Set).cast<String>(),
      internalTags: (fields[3] as Set).cast<String>(),
      isFull: fields[4] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, HiveArticle obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.article)
      ..writeByte(1)
      ..write(obj.time)
      ..writeByte(2)
      ..write(obj.tags)
      ..writeByte(3)
      ..write(obj.internalTags)
      ..writeByte(4)
      ..write(obj.isFull);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HiveArticleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class UserSubscriptionAdapter extends TypeAdapter<UserSubscription> {
  @override
  final typeId = 21;

  @override
  UserSubscription read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserSubscription(
      publisherId: fields[0] as String,
      category: (fields[1] as Map).cast<String, String>(),
    );
  }

  @override
  void write(BinaryWriter writer, UserSubscription obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.publisherId)
      ..writeByte(1)
      ..write(obj.category);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserSubscriptionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class UserWatchAdapter extends TypeAdapter<UserWatch> {
  @override
  final typeId = 22;

  @override
  UserWatch read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    dynamic field0, field1, field2, field3;
    for (var i = 0; i < numOfFields; i++) {
      switch (reader.readByte()) {
        case 0:
          field0 = reader.read();
        case 1:
          field1 = reader.read();
        case 2:
          field2 = reader.read();
        case 3:
          field3 = reader.read();
        default:
          reader.read();
      }
    }
    return UserWatch(
      watch: field0 as Watch,
      url: field1 as String,
      lastChecked: field2 as DateTime,
      sourceWatchKey: field3 == null ? '' : field3 as String,
    );
  }

  @override
  void write(BinaryWriter writer, UserWatch obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.watch)
      ..writeByte(1)
      ..write(obj.url)
      ..writeByte(2)
      ..write(obj.lastChecked)
      ..writeByte(3)
      ..write(obj.sourceWatchKey);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserWatchAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class GroupAdapter extends TypeAdapter<Group> {
  @override
  final typeId = 23;

  @override
  Group read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Group(
      id: fields[6] as String?,
      iconId: fields[0] as String,
      name: fields[1] as String,
      subscriptions: (fields[2] as Set).cast<UserSubscription>(),
      watches: (fields[3] as Set).cast<UserWatch>(),
      trends: (fields[5] as Set).cast<Trends>(),
      themeName: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Group obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.iconId)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.subscriptions)
      ..writeByte(3)
      ..write(obj.watches)
      ..writeByte(4)
      ..write(obj.themeName)
      ..writeByte(5)
      ..write(obj.trends)
      ..writeByte(6)
      ..write(obj.id);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GroupAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
