import 'package:drift/drift.dart';

// Cats table
class Cats extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get breed => text().withLength(min: 1, max: 100)();
  BlobColumn get photo => blob().nullable()();
  TextColumn? get achievements => text().nullable()();
  TextColumn? get vaccinations => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// Shows table
class Shows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get location => text().withLength(min: 1, max: 200)();
  DateTimeColumn get date => dateTime()();
  BoolColumn get hasReminder => boolean().withDefault(const Constant(false))();
  DateTimeColumn? get reminderDate => dateTime().nullable()();
  TextColumn? get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// Notes table
class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// Preparation items table
class PreparationItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get category => text().withLength(min: 1, max: 50)(); // documents, grooming, food, etc.
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn? get completedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
