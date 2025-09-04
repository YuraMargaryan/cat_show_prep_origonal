import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';
import 'package:sqlite3/sqlite3.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Cats, Shows, Notes, PreparationItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // Cats methods
  Future<List<Cat>> getAllCats() => select(cats).get();
  Stream<List<Cat>> watchAllCats() => select(cats).watch();
  
  Future<Cat?> getCatById(int id) => (select(cats)..where((t) => t.id.equals(id))).getSingleOrNull();
  
  Future<int> insertCat(CatsCompanion cat) => into(cats).insert(cat);
  
  Future<bool> updateCat(Cat cat) => update(cats).replace(cat);
  
  Future<int> deleteCat(int id) => (delete(cats)..where((t) => t.id.equals(id))).go();

  // Shows methods
  Future<List<Show>> getAllShows() => select(shows).get();
  Stream<List<Show>> watchAllShows() => select(shows).watch();
  
  Future<Show?> getShowById(int id) => (select(shows)..where((t) => t.id.equals(id))).getSingleOrNull();
  
  Future<int> insertShow(ShowsCompanion show) => into(shows).insert(show);
  
  Future<bool> updateShow(Show show) => update(shows).replace(show);
  
  Future<int> deleteShow(int id) => (delete(shows)..where((t) => t.id.equals(id))).go();

  // Notes methods
  Future<List<Note>> getAllNotes() => select(notes).get();
  Stream<List<Note>> watchAllNotes() => select(notes).watch();
  
  Future<Note?> getNoteById(int id) => (select(notes)..where((t) => t.id.equals(id))).getSingleOrNull();
  
  Future<int> insertNote(NotesCompanion note) => into(notes).insert(note);
  
  Future<bool> updateNote(Note note) => update(notes).replace(note);
  
  Future<int> deleteNote(int id) => (delete(notes)..where((t) => t.id.equals(id))).go();

  // Preparation items methods
  Future<List<PreparationItem>> getAllPreparationItems() => select(preparationItems).get();
  Stream<List<PreparationItem>> watchAllPreparationItems() => select(preparationItems).watch();
  
  Future<PreparationItem?> getPreparationItemById(int id) => (select(preparationItems)..where((t) => t.id.equals(id))).getSingleOrNull();
  
  Future<int> insertPreparationItem(PreparationItemsCompanion item) => into(preparationItems).insert(item);
  
  Future<bool> updatePreparationItem(PreparationItem item) => update(preparationItems).replace(item);
  
  Future<int> deletePreparationItem(int id) => (delete(preparationItems)..where((t) => t.id.equals(id))).go();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'cat_show_prep.db'));
    
    // Keep existing database to persist data across launches
    
    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
    }
    
    final cachebase = (await getTemporaryDirectory()).path;
    sqlite3.tempDirectory = cachebase;
    
    return NativeDatabase.createInBackground(file);
  });
}
