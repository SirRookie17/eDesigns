// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LibraryEntriesTable extends LibraryEntries
    with TableInfo<$LibraryEntriesTable, LibraryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibraryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rootPathMeta = const VerificationMeta(
    'rootPath',
  );
  @override
  late final GeneratedColumn<String> rootPath = GeneratedColumn<String>(
    'root_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _driveLabelMeta = const VerificationMeta(
    'driveLabel',
  );
  @override
  late final GeneratedColumn<String> driveLabel = GeneratedColumn<String>(
    'drive_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isMasterMeta = const VerificationMeta(
    'isMaster',
  );
  @override
  late final GeneratedColumn<bool> isMaster = GeneratedColumn<bool>(
    'is_master',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_master" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastScannedAtMeta = const VerificationMeta(
    'lastScannedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastScannedAt =
      GeneratedColumn<DateTime>(
        'last_scanned_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    rootPath,
    driveLabel,
    isMaster,
    lastScannedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'library_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibraryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('root_path')) {
      context.handle(
        _rootPathMeta,
        rootPath.isAcceptableOrUnknown(data['root_path']!, _rootPathMeta),
      );
    } else if (isInserting) {
      context.missing(_rootPathMeta);
    }
    if (data.containsKey('drive_label')) {
      context.handle(
        _driveLabelMeta,
        driveLabel.isAcceptableOrUnknown(data['drive_label']!, _driveLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_driveLabelMeta);
    }
    if (data.containsKey('is_master')) {
      context.handle(
        _isMasterMeta,
        isMaster.isAcceptableOrUnknown(data['is_master']!, _isMasterMeta),
      );
    }
    if (data.containsKey('last_scanned_at')) {
      context.handle(
        _lastScannedAtMeta,
        lastScannedAt.isAcceptableOrUnknown(
          data['last_scanned_at']!,
          _lastScannedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LibraryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibraryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      rootPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}root_path'],
      )!,
      driveLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drive_label'],
      )!,
      isMaster: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_master'],
      )!,
      lastScannedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_scanned_at'],
      ),
    );
  }

  @override
  $LibraryEntriesTable createAlias(String alias) {
    return $LibraryEntriesTable(attachedDatabase, alias);
  }
}

class LibraryEntry extends DataClass implements Insertable<LibraryEntry> {
  final int id;

  /// Display name — defaults to the folder name, editable by the user.
  final String name;

  /// Absolute path to the library's root folder. Unique: loading the
  /// same folder twice should update the existing library, not create
  /// a second one.
  final String rootPath;

  /// Which drive/volume this library's root sits on (e.g. "Macintosh
  /// HD", "EDESIGNS", or a Windows drive letter/UNC share). Used to
  /// group libraries by drive in the by-library tree view.
  final String driveLabel;

  /// Requirement 3: exactly one library can be the Master Library.
  /// Enforced in application code (see LibraryRepository.setMaster),
  /// not at the schema level, since drift doesn't have a clean way to
  /// express "at most one row where this is true."
  final bool isMaster;
  final DateTime? lastScannedAt;
  const LibraryEntry({
    required this.id,
    required this.name,
    required this.rootPath,
    required this.driveLabel,
    required this.isMaster,
    this.lastScannedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['root_path'] = Variable<String>(rootPath);
    map['drive_label'] = Variable<String>(driveLabel);
    map['is_master'] = Variable<bool>(isMaster);
    if (!nullToAbsent || lastScannedAt != null) {
      map['last_scanned_at'] = Variable<DateTime>(lastScannedAt);
    }
    return map;
  }

  LibraryEntriesCompanion toCompanion(bool nullToAbsent) {
    return LibraryEntriesCompanion(
      id: Value(id),
      name: Value(name),
      rootPath: Value(rootPath),
      driveLabel: Value(driveLabel),
      isMaster: Value(isMaster),
      lastScannedAt: lastScannedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastScannedAt),
    );
  }

  factory LibraryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibraryEntry(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      rootPath: serializer.fromJson<String>(json['rootPath']),
      driveLabel: serializer.fromJson<String>(json['driveLabel']),
      isMaster: serializer.fromJson<bool>(json['isMaster']),
      lastScannedAt: serializer.fromJson<DateTime?>(json['lastScannedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'rootPath': serializer.toJson<String>(rootPath),
      'driveLabel': serializer.toJson<String>(driveLabel),
      'isMaster': serializer.toJson<bool>(isMaster),
      'lastScannedAt': serializer.toJson<DateTime?>(lastScannedAt),
    };
  }

  LibraryEntry copyWith({
    int? id,
    String? name,
    String? rootPath,
    String? driveLabel,
    bool? isMaster,
    Value<DateTime?> lastScannedAt = const Value.absent(),
  }) => LibraryEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    rootPath: rootPath ?? this.rootPath,
    driveLabel: driveLabel ?? this.driveLabel,
    isMaster: isMaster ?? this.isMaster,
    lastScannedAt: lastScannedAt.present
        ? lastScannedAt.value
        : this.lastScannedAt,
  );
  LibraryEntry copyWithCompanion(LibraryEntriesCompanion data) {
    return LibraryEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      rootPath: data.rootPath.present ? data.rootPath.value : this.rootPath,
      driveLabel: data.driveLabel.present
          ? data.driveLabel.value
          : this.driveLabel,
      isMaster: data.isMaster.present ? data.isMaster.value : this.isMaster,
      lastScannedAt: data.lastScannedAt.present
          ? data.lastScannedAt.value
          : this.lastScannedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibraryEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rootPath: $rootPath, ')
          ..write('driveLabel: $driveLabel, ')
          ..write('isMaster: $isMaster, ')
          ..write('lastScannedAt: $lastScannedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, rootPath, driveLabel, isMaster, lastScannedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibraryEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.rootPath == this.rootPath &&
          other.driveLabel == this.driveLabel &&
          other.isMaster == this.isMaster &&
          other.lastScannedAt == this.lastScannedAt);
}

class LibraryEntriesCompanion extends UpdateCompanion<LibraryEntry> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> rootPath;
  final Value<String> driveLabel;
  final Value<bool> isMaster;
  final Value<DateTime?> lastScannedAt;
  const LibraryEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.rootPath = const Value.absent(),
    this.driveLabel = const Value.absent(),
    this.isMaster = const Value.absent(),
    this.lastScannedAt = const Value.absent(),
  });
  LibraryEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String rootPath,
    required String driveLabel,
    this.isMaster = const Value.absent(),
    this.lastScannedAt = const Value.absent(),
  }) : name = Value(name),
       rootPath = Value(rootPath),
       driveLabel = Value(driveLabel);
  static Insertable<LibraryEntry> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? rootPath,
    Expression<String>? driveLabel,
    Expression<bool>? isMaster,
    Expression<DateTime>? lastScannedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (rootPath != null) 'root_path': rootPath,
      if (driveLabel != null) 'drive_label': driveLabel,
      if (isMaster != null) 'is_master': isMaster,
      if (lastScannedAt != null) 'last_scanned_at': lastScannedAt,
    });
  }

  LibraryEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? rootPath,
    Value<String>? driveLabel,
    Value<bool>? isMaster,
    Value<DateTime?>? lastScannedAt,
  }) {
    return LibraryEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      rootPath: rootPath ?? this.rootPath,
      driveLabel: driveLabel ?? this.driveLabel,
      isMaster: isMaster ?? this.isMaster,
      lastScannedAt: lastScannedAt ?? this.lastScannedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rootPath.present) {
      map['root_path'] = Variable<String>(rootPath.value);
    }
    if (driveLabel.present) {
      map['drive_label'] = Variable<String>(driveLabel.value);
    }
    if (isMaster.present) {
      map['is_master'] = Variable<bool>(isMaster.value);
    }
    if (lastScannedAt.present) {
      map['last_scanned_at'] = Variable<DateTime>(lastScannedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibraryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rootPath: $rootPath, ')
          ..write('driveLabel: $driveLabel, ')
          ..write('isMaster: $isMaster, ')
          ..write('lastScannedAt: $lastScannedAt')
          ..write(')'))
        .toString();
  }
}

class $FolderEntriesTable extends FolderEntries
    with TableInfo<$FolderEntriesTable, FolderEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FolderEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _libraryIdMeta = const VerificationMeta(
    'libraryId',
  );
  @override
  late final GeneratedColumn<int> libraryId = GeneratedColumn<int>(
    'library_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES library_entries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _parentFolderIdMeta = const VerificationMeta(
    'parentFolderId',
  );
  @override
  late final GeneratedColumn<int> parentFolderId = GeneratedColumn<int>(
    'parent_folder_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES folder_entries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    libraryId,
    parentFolderId,
    name,
    relativePath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'folder_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FolderEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('library_id')) {
      context.handle(
        _libraryIdMeta,
        libraryId.isAcceptableOrUnknown(data['library_id']!, _libraryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_libraryIdMeta);
    }
    if (data.containsKey('parent_folder_id')) {
      context.handle(
        _parentFolderIdMeta,
        parentFolderId.isAcceptableOrUnknown(
          data['parent_folder_id']!,
          _parentFolderIdMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {libraryId, relativePath},
  ];
  @override
  FolderEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FolderEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      libraryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}library_id'],
      )!,
      parentFolderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_folder_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
    );
  }

  @override
  $FolderEntriesTable createAlias(String alias) {
    return $FolderEntriesTable(attachedDatabase, alias);
  }
}

class FolderEntry extends DataClass implements Insertable<FolderEntry> {
  final int id;
  final int libraryId;
  final int? parentFolderId;

  /// Just this folder's own name (e.g. "Birds"), not the full path —
  /// the full path is reconstructed by walking parentFolderId when
  /// needed, so a folder rename only touches one row.
  final String name;

  /// Folder path relative to the library root (e.g. "Animals/Birds").
  /// Stored denormalized alongside the parent-pointer chain purely as
  /// a fast lookup key during scanning (checking "does this folder
  /// already exist" by path beats walking parent pointers for every
  /// file), not as the source of truth for the tree structure.
  final String relativePath;
  const FolderEntry({
    required this.id,
    required this.libraryId,
    this.parentFolderId,
    required this.name,
    required this.relativePath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['library_id'] = Variable<int>(libraryId);
    if (!nullToAbsent || parentFolderId != null) {
      map['parent_folder_id'] = Variable<int>(parentFolderId);
    }
    map['name'] = Variable<String>(name);
    map['relative_path'] = Variable<String>(relativePath);
    return map;
  }

  FolderEntriesCompanion toCompanion(bool nullToAbsent) {
    return FolderEntriesCompanion(
      id: Value(id),
      libraryId: Value(libraryId),
      parentFolderId: parentFolderId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentFolderId),
      name: Value(name),
      relativePath: Value(relativePath),
    );
  }

  factory FolderEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FolderEntry(
      id: serializer.fromJson<int>(json['id']),
      libraryId: serializer.fromJson<int>(json['libraryId']),
      parentFolderId: serializer.fromJson<int?>(json['parentFolderId']),
      name: serializer.fromJson<String>(json['name']),
      relativePath: serializer.fromJson<String>(json['relativePath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'libraryId': serializer.toJson<int>(libraryId),
      'parentFolderId': serializer.toJson<int?>(parentFolderId),
      'name': serializer.toJson<String>(name),
      'relativePath': serializer.toJson<String>(relativePath),
    };
  }

  FolderEntry copyWith({
    int? id,
    int? libraryId,
    Value<int?> parentFolderId = const Value.absent(),
    String? name,
    String? relativePath,
  }) => FolderEntry(
    id: id ?? this.id,
    libraryId: libraryId ?? this.libraryId,
    parentFolderId: parentFolderId.present
        ? parentFolderId.value
        : this.parentFolderId,
    name: name ?? this.name,
    relativePath: relativePath ?? this.relativePath,
  );
  FolderEntry copyWithCompanion(FolderEntriesCompanion data) {
    return FolderEntry(
      id: data.id.present ? data.id.value : this.id,
      libraryId: data.libraryId.present ? data.libraryId.value : this.libraryId,
      parentFolderId: data.parentFolderId.present
          ? data.parentFolderId.value
          : this.parentFolderId,
      name: data.name.present ? data.name.value : this.name,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FolderEntry(')
          ..write('id: $id, ')
          ..write('libraryId: $libraryId, ')
          ..write('parentFolderId: $parentFolderId, ')
          ..write('name: $name, ')
          ..write('relativePath: $relativePath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, libraryId, parentFolderId, name, relativePath);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FolderEntry &&
          other.id == this.id &&
          other.libraryId == this.libraryId &&
          other.parentFolderId == this.parentFolderId &&
          other.name == this.name &&
          other.relativePath == this.relativePath);
}

class FolderEntriesCompanion extends UpdateCompanion<FolderEntry> {
  final Value<int> id;
  final Value<int> libraryId;
  final Value<int?> parentFolderId;
  final Value<String> name;
  final Value<String> relativePath;
  const FolderEntriesCompanion({
    this.id = const Value.absent(),
    this.libraryId = const Value.absent(),
    this.parentFolderId = const Value.absent(),
    this.name = const Value.absent(),
    this.relativePath = const Value.absent(),
  });
  FolderEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int libraryId,
    this.parentFolderId = const Value.absent(),
    required String name,
    required String relativePath,
  }) : libraryId = Value(libraryId),
       name = Value(name),
       relativePath = Value(relativePath);
  static Insertable<FolderEntry> custom({
    Expression<int>? id,
    Expression<int>? libraryId,
    Expression<int>? parentFolderId,
    Expression<String>? name,
    Expression<String>? relativePath,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (libraryId != null) 'library_id': libraryId,
      if (parentFolderId != null) 'parent_folder_id': parentFolderId,
      if (name != null) 'name': name,
      if (relativePath != null) 'relative_path': relativePath,
    });
  }

  FolderEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? libraryId,
    Value<int?>? parentFolderId,
    Value<String>? name,
    Value<String>? relativePath,
  }) {
    return FolderEntriesCompanion(
      id: id ?? this.id,
      libraryId: libraryId ?? this.libraryId,
      parentFolderId: parentFolderId ?? this.parentFolderId,
      name: name ?? this.name,
      relativePath: relativePath ?? this.relativePath,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (libraryId.present) {
      map['library_id'] = Variable<int>(libraryId.value);
    }
    if (parentFolderId.present) {
      map['parent_folder_id'] = Variable<int>(parentFolderId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FolderEntriesCompanion(')
          ..write('id: $id, ')
          ..write('libraryId: $libraryId, ')
          ..write('parentFolderId: $parentFolderId, ')
          ..write('name: $name, ')
          ..write('relativePath: $relativePath')
          ..write(')'))
        .toString();
  }
}

class $FileEntriesTable extends FileEntries
    with TableInfo<$FileEntriesTable, FileEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FileEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _libraryIdMeta = const VerificationMeta(
    'libraryId',
  );
  @override
  late final GeneratedColumn<int> libraryId = GeneratedColumn<int>(
    'library_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES library_entries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<int> folderId = GeneratedColumn<int>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES folder_entries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _absolutePathMeta = const VerificationMeta(
    'absolutePath',
  );
  @override
  late final GeneratedColumn<String> absolutePath = GeneratedColumn<String>(
    'absolute_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentFingerprintMeta =
      const VerificationMeta('contentFingerprint');
  @override
  late final GeneratedColumn<String> contentFingerprint =
      GeneratedColumn<String>(
        'content_fingerprint',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _widthTenthsMmMeta = const VerificationMeta(
    'widthTenthsMm',
  );
  @override
  late final GeneratedColumn<int> widthTenthsMm = GeneratedColumn<int>(
    'width_tenths_mm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightTenthsMmMeta = const VerificationMeta(
    'heightTenthsMm',
  );
  @override
  late final GeneratedColumn<int> heightTenthsMm = GeneratedColumn<int>(
    'height_tenths_mm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stitchCountMeta = const VerificationMeta(
    'stitchCount',
  );
  @override
  late final GeneratedColumn<int> stitchCount = GeneratedColumn<int>(
    'stitch_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _threadCountMeta = const VerificationMeta(
    'threadCount',
  );
  @override
  late final GeneratedColumn<int> threadCount = GeneratedColumn<int>(
    'thread_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileModifiedAtMeta = const VerificationMeta(
    'fileModifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fileModifiedAt =
      GeneratedColumn<DateTime>(
        'file_modified_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _scannedAtMeta = const VerificationMeta(
    'scannedAt',
  );
  @override
  late final GeneratedColumn<DateTime> scannedAt = GeneratedColumn<DateTime>(
    'scanned_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    libraryId,
    folderId,
    fileName,
    absolutePath,
    format,
    sizeBytes,
    sha256,
    contentFingerprint,
    widthTenthsMm,
    heightTenthsMm,
    stitchCount,
    threadCount,
    fileModifiedAt,
    scannedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'file_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FileEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('library_id')) {
      context.handle(
        _libraryIdMeta,
        libraryId.isAcceptableOrUnknown(data['library_id']!, _libraryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_libraryIdMeta);
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('absolute_path')) {
      context.handle(
        _absolutePathMeta,
        absolutePath.isAcceptableOrUnknown(
          data['absolute_path']!,
          _absolutePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_absolutePathMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('content_fingerprint')) {
      context.handle(
        _contentFingerprintMeta,
        contentFingerprint.isAcceptableOrUnknown(
          data['content_fingerprint']!,
          _contentFingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentFingerprintMeta);
    }
    if (data.containsKey('width_tenths_mm')) {
      context.handle(
        _widthTenthsMmMeta,
        widthTenthsMm.isAcceptableOrUnknown(
          data['width_tenths_mm']!,
          _widthTenthsMmMeta,
        ),
      );
    }
    if (data.containsKey('height_tenths_mm')) {
      context.handle(
        _heightTenthsMmMeta,
        heightTenthsMm.isAcceptableOrUnknown(
          data['height_tenths_mm']!,
          _heightTenthsMmMeta,
        ),
      );
    }
    if (data.containsKey('stitch_count')) {
      context.handle(
        _stitchCountMeta,
        stitchCount.isAcceptableOrUnknown(
          data['stitch_count']!,
          _stitchCountMeta,
        ),
      );
    }
    if (data.containsKey('thread_count')) {
      context.handle(
        _threadCountMeta,
        threadCount.isAcceptableOrUnknown(
          data['thread_count']!,
          _threadCountMeta,
        ),
      );
    }
    if (data.containsKey('file_modified_at')) {
      context.handle(
        _fileModifiedAtMeta,
        fileModifiedAt.isAcceptableOrUnknown(
          data['file_modified_at']!,
          _fileModifiedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fileModifiedAtMeta);
    }
    if (data.containsKey('scanned_at')) {
      context.handle(
        _scannedAtMeta,
        scannedAt.isAcceptableOrUnknown(data['scanned_at']!, _scannedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_scannedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FileEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FileEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      libraryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}library_id'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}folder_id'],
      ),
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      absolutePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}absolute_path'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      contentFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_fingerprint'],
      )!,
      widthTenthsMm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width_tenths_mm'],
      ),
      heightTenthsMm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height_tenths_mm'],
      ),
      stitchCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stitch_count'],
      ),
      threadCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}thread_count'],
      ),
      fileModifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}file_modified_at'],
      )!,
      scannedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scanned_at'],
      )!,
    );
  }

  @override
  $FileEntriesTable createAlias(String alias) {
    return $FileEntriesTable(attachedDatabase, alias);
  }
}

class FileEntry extends DataClass implements Insertable<FileEntry> {
  final int id;
  final int libraryId;

  /// Null when the file sits directly in the library root, with no
  /// subfolder.
  final int? folderId;
  final String fileName;

  /// Full absolute path. Unique, and the natural key for "is this file
  /// already in the database" during a rescan.
  final String absolutePath;

  /// 'pec' or 'pes' — from content sniffing at scan time, not the file
  /// extension (a library can have a misnamed file).
  final String format;
  final int sizeBytes;

  /// SHA-256 of the raw file bytes. Two files with the same hash are
  /// byte-identical — the simplest, strongest duplicate signal.
  final String sha256;

  /// EmbroideryDesign.contentFingerprint — catches "the same design,
  /// re-saved or converted" even when the bytes differ (e.g. a PEC and
  /// a PES version of the same embroidery). Complements sha256 rather
  /// than replacing it.
  final String contentFingerprint;
  final int? widthTenthsMm;
  final int? heightTenthsMm;
  final int? stitchCount;
  final int? threadCount;

  /// The file's own last-modified time on disk (for "which copy is
  /// newer" during duplicate resolution later).
  final DateTime fileModifiedAt;
  final DateTime scannedAt;
  const FileEntry({
    required this.id,
    required this.libraryId,
    this.folderId,
    required this.fileName,
    required this.absolutePath,
    required this.format,
    required this.sizeBytes,
    required this.sha256,
    required this.contentFingerprint,
    this.widthTenthsMm,
    this.heightTenthsMm,
    this.stitchCount,
    this.threadCount,
    required this.fileModifiedAt,
    required this.scannedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['library_id'] = Variable<int>(libraryId);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<int>(folderId);
    }
    map['file_name'] = Variable<String>(fileName);
    map['absolute_path'] = Variable<String>(absolutePath);
    map['format'] = Variable<String>(format);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['sha256'] = Variable<String>(sha256);
    map['content_fingerprint'] = Variable<String>(contentFingerprint);
    if (!nullToAbsent || widthTenthsMm != null) {
      map['width_tenths_mm'] = Variable<int>(widthTenthsMm);
    }
    if (!nullToAbsent || heightTenthsMm != null) {
      map['height_tenths_mm'] = Variable<int>(heightTenthsMm);
    }
    if (!nullToAbsent || stitchCount != null) {
      map['stitch_count'] = Variable<int>(stitchCount);
    }
    if (!nullToAbsent || threadCount != null) {
      map['thread_count'] = Variable<int>(threadCount);
    }
    map['file_modified_at'] = Variable<DateTime>(fileModifiedAt);
    map['scanned_at'] = Variable<DateTime>(scannedAt);
    return map;
  }

  FileEntriesCompanion toCompanion(bool nullToAbsent) {
    return FileEntriesCompanion(
      id: Value(id),
      libraryId: Value(libraryId),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      fileName: Value(fileName),
      absolutePath: Value(absolutePath),
      format: Value(format),
      sizeBytes: Value(sizeBytes),
      sha256: Value(sha256),
      contentFingerprint: Value(contentFingerprint),
      widthTenthsMm: widthTenthsMm == null && nullToAbsent
          ? const Value.absent()
          : Value(widthTenthsMm),
      heightTenthsMm: heightTenthsMm == null && nullToAbsent
          ? const Value.absent()
          : Value(heightTenthsMm),
      stitchCount: stitchCount == null && nullToAbsent
          ? const Value.absent()
          : Value(stitchCount),
      threadCount: threadCount == null && nullToAbsent
          ? const Value.absent()
          : Value(threadCount),
      fileModifiedAt: Value(fileModifiedAt),
      scannedAt: Value(scannedAt),
    );
  }

  factory FileEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FileEntry(
      id: serializer.fromJson<int>(json['id']),
      libraryId: serializer.fromJson<int>(json['libraryId']),
      folderId: serializer.fromJson<int?>(json['folderId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      absolutePath: serializer.fromJson<String>(json['absolutePath']),
      format: serializer.fromJson<String>(json['format']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      sha256: serializer.fromJson<String>(json['sha256']),
      contentFingerprint: serializer.fromJson<String>(
        json['contentFingerprint'],
      ),
      widthTenthsMm: serializer.fromJson<int?>(json['widthTenthsMm']),
      heightTenthsMm: serializer.fromJson<int?>(json['heightTenthsMm']),
      stitchCount: serializer.fromJson<int?>(json['stitchCount']),
      threadCount: serializer.fromJson<int?>(json['threadCount']),
      fileModifiedAt: serializer.fromJson<DateTime>(json['fileModifiedAt']),
      scannedAt: serializer.fromJson<DateTime>(json['scannedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'libraryId': serializer.toJson<int>(libraryId),
      'folderId': serializer.toJson<int?>(folderId),
      'fileName': serializer.toJson<String>(fileName),
      'absolutePath': serializer.toJson<String>(absolutePath),
      'format': serializer.toJson<String>(format),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'sha256': serializer.toJson<String>(sha256),
      'contentFingerprint': serializer.toJson<String>(contentFingerprint),
      'widthTenthsMm': serializer.toJson<int?>(widthTenthsMm),
      'heightTenthsMm': serializer.toJson<int?>(heightTenthsMm),
      'stitchCount': serializer.toJson<int?>(stitchCount),
      'threadCount': serializer.toJson<int?>(threadCount),
      'fileModifiedAt': serializer.toJson<DateTime>(fileModifiedAt),
      'scannedAt': serializer.toJson<DateTime>(scannedAt),
    };
  }

  FileEntry copyWith({
    int? id,
    int? libraryId,
    Value<int?> folderId = const Value.absent(),
    String? fileName,
    String? absolutePath,
    String? format,
    int? sizeBytes,
    String? sha256,
    String? contentFingerprint,
    Value<int?> widthTenthsMm = const Value.absent(),
    Value<int?> heightTenthsMm = const Value.absent(),
    Value<int?> stitchCount = const Value.absent(),
    Value<int?> threadCount = const Value.absent(),
    DateTime? fileModifiedAt,
    DateTime? scannedAt,
  }) => FileEntry(
    id: id ?? this.id,
    libraryId: libraryId ?? this.libraryId,
    folderId: folderId.present ? folderId.value : this.folderId,
    fileName: fileName ?? this.fileName,
    absolutePath: absolutePath ?? this.absolutePath,
    format: format ?? this.format,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    sha256: sha256 ?? this.sha256,
    contentFingerprint: contentFingerprint ?? this.contentFingerprint,
    widthTenthsMm: widthTenthsMm.present
        ? widthTenthsMm.value
        : this.widthTenthsMm,
    heightTenthsMm: heightTenthsMm.present
        ? heightTenthsMm.value
        : this.heightTenthsMm,
    stitchCount: stitchCount.present ? stitchCount.value : this.stitchCount,
    threadCount: threadCount.present ? threadCount.value : this.threadCount,
    fileModifiedAt: fileModifiedAt ?? this.fileModifiedAt,
    scannedAt: scannedAt ?? this.scannedAt,
  );
  FileEntry copyWithCompanion(FileEntriesCompanion data) {
    return FileEntry(
      id: data.id.present ? data.id.value : this.id,
      libraryId: data.libraryId.present ? data.libraryId.value : this.libraryId,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      absolutePath: data.absolutePath.present
          ? data.absolutePath.value
          : this.absolutePath,
      format: data.format.present ? data.format.value : this.format,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      contentFingerprint: data.contentFingerprint.present
          ? data.contentFingerprint.value
          : this.contentFingerprint,
      widthTenthsMm: data.widthTenthsMm.present
          ? data.widthTenthsMm.value
          : this.widthTenthsMm,
      heightTenthsMm: data.heightTenthsMm.present
          ? data.heightTenthsMm.value
          : this.heightTenthsMm,
      stitchCount: data.stitchCount.present
          ? data.stitchCount.value
          : this.stitchCount,
      threadCount: data.threadCount.present
          ? data.threadCount.value
          : this.threadCount,
      fileModifiedAt: data.fileModifiedAt.present
          ? data.fileModifiedAt.value
          : this.fileModifiedAt,
      scannedAt: data.scannedAt.present ? data.scannedAt.value : this.scannedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FileEntry(')
          ..write('id: $id, ')
          ..write('libraryId: $libraryId, ')
          ..write('folderId: $folderId, ')
          ..write('fileName: $fileName, ')
          ..write('absolutePath: $absolutePath, ')
          ..write('format: $format, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('contentFingerprint: $contentFingerprint, ')
          ..write('widthTenthsMm: $widthTenthsMm, ')
          ..write('heightTenthsMm: $heightTenthsMm, ')
          ..write('stitchCount: $stitchCount, ')
          ..write('threadCount: $threadCount, ')
          ..write('fileModifiedAt: $fileModifiedAt, ')
          ..write('scannedAt: $scannedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    libraryId,
    folderId,
    fileName,
    absolutePath,
    format,
    sizeBytes,
    sha256,
    contentFingerprint,
    widthTenthsMm,
    heightTenthsMm,
    stitchCount,
    threadCount,
    fileModifiedAt,
    scannedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FileEntry &&
          other.id == this.id &&
          other.libraryId == this.libraryId &&
          other.folderId == this.folderId &&
          other.fileName == this.fileName &&
          other.absolutePath == this.absolutePath &&
          other.format == this.format &&
          other.sizeBytes == this.sizeBytes &&
          other.sha256 == this.sha256 &&
          other.contentFingerprint == this.contentFingerprint &&
          other.widthTenthsMm == this.widthTenthsMm &&
          other.heightTenthsMm == this.heightTenthsMm &&
          other.stitchCount == this.stitchCount &&
          other.threadCount == this.threadCount &&
          other.fileModifiedAt == this.fileModifiedAt &&
          other.scannedAt == this.scannedAt);
}

class FileEntriesCompanion extends UpdateCompanion<FileEntry> {
  final Value<int> id;
  final Value<int> libraryId;
  final Value<int?> folderId;
  final Value<String> fileName;
  final Value<String> absolutePath;
  final Value<String> format;
  final Value<int> sizeBytes;
  final Value<String> sha256;
  final Value<String> contentFingerprint;
  final Value<int?> widthTenthsMm;
  final Value<int?> heightTenthsMm;
  final Value<int?> stitchCount;
  final Value<int?> threadCount;
  final Value<DateTime> fileModifiedAt;
  final Value<DateTime> scannedAt;
  const FileEntriesCompanion({
    this.id = const Value.absent(),
    this.libraryId = const Value.absent(),
    this.folderId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.absolutePath = const Value.absent(),
    this.format = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.contentFingerprint = const Value.absent(),
    this.widthTenthsMm = const Value.absent(),
    this.heightTenthsMm = const Value.absent(),
    this.stitchCount = const Value.absent(),
    this.threadCount = const Value.absent(),
    this.fileModifiedAt = const Value.absent(),
    this.scannedAt = const Value.absent(),
  });
  FileEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int libraryId,
    this.folderId = const Value.absent(),
    required String fileName,
    required String absolutePath,
    required String format,
    required int sizeBytes,
    required String sha256,
    required String contentFingerprint,
    this.widthTenthsMm = const Value.absent(),
    this.heightTenthsMm = const Value.absent(),
    this.stitchCount = const Value.absent(),
    this.threadCount = const Value.absent(),
    required DateTime fileModifiedAt,
    required DateTime scannedAt,
  }) : libraryId = Value(libraryId),
       fileName = Value(fileName),
       absolutePath = Value(absolutePath),
       format = Value(format),
       sizeBytes = Value(sizeBytes),
       sha256 = Value(sha256),
       contentFingerprint = Value(contentFingerprint),
       fileModifiedAt = Value(fileModifiedAt),
       scannedAt = Value(scannedAt);
  static Insertable<FileEntry> custom({
    Expression<int>? id,
    Expression<int>? libraryId,
    Expression<int>? folderId,
    Expression<String>? fileName,
    Expression<String>? absolutePath,
    Expression<String>? format,
    Expression<int>? sizeBytes,
    Expression<String>? sha256,
    Expression<String>? contentFingerprint,
    Expression<int>? widthTenthsMm,
    Expression<int>? heightTenthsMm,
    Expression<int>? stitchCount,
    Expression<int>? threadCount,
    Expression<DateTime>? fileModifiedAt,
    Expression<DateTime>? scannedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (libraryId != null) 'library_id': libraryId,
      if (folderId != null) 'folder_id': folderId,
      if (fileName != null) 'file_name': fileName,
      if (absolutePath != null) 'absolute_path': absolutePath,
      if (format != null) 'format': format,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (sha256 != null) 'sha256': sha256,
      if (contentFingerprint != null) 'content_fingerprint': contentFingerprint,
      if (widthTenthsMm != null) 'width_tenths_mm': widthTenthsMm,
      if (heightTenthsMm != null) 'height_tenths_mm': heightTenthsMm,
      if (stitchCount != null) 'stitch_count': stitchCount,
      if (threadCount != null) 'thread_count': threadCount,
      if (fileModifiedAt != null) 'file_modified_at': fileModifiedAt,
      if (scannedAt != null) 'scanned_at': scannedAt,
    });
  }

  FileEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? libraryId,
    Value<int?>? folderId,
    Value<String>? fileName,
    Value<String>? absolutePath,
    Value<String>? format,
    Value<int>? sizeBytes,
    Value<String>? sha256,
    Value<String>? contentFingerprint,
    Value<int?>? widthTenthsMm,
    Value<int?>? heightTenthsMm,
    Value<int?>? stitchCount,
    Value<int?>? threadCount,
    Value<DateTime>? fileModifiedAt,
    Value<DateTime>? scannedAt,
  }) {
    return FileEntriesCompanion(
      id: id ?? this.id,
      libraryId: libraryId ?? this.libraryId,
      folderId: folderId ?? this.folderId,
      fileName: fileName ?? this.fileName,
      absolutePath: absolutePath ?? this.absolutePath,
      format: format ?? this.format,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      sha256: sha256 ?? this.sha256,
      contentFingerprint: contentFingerprint ?? this.contentFingerprint,
      widthTenthsMm: widthTenthsMm ?? this.widthTenthsMm,
      heightTenthsMm: heightTenthsMm ?? this.heightTenthsMm,
      stitchCount: stitchCount ?? this.stitchCount,
      threadCount: threadCount ?? this.threadCount,
      fileModifiedAt: fileModifiedAt ?? this.fileModifiedAt,
      scannedAt: scannedAt ?? this.scannedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (libraryId.present) {
      map['library_id'] = Variable<int>(libraryId.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<int>(folderId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (absolutePath.present) {
      map['absolute_path'] = Variable<String>(absolutePath.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (contentFingerprint.present) {
      map['content_fingerprint'] = Variable<String>(contentFingerprint.value);
    }
    if (widthTenthsMm.present) {
      map['width_tenths_mm'] = Variable<int>(widthTenthsMm.value);
    }
    if (heightTenthsMm.present) {
      map['height_tenths_mm'] = Variable<int>(heightTenthsMm.value);
    }
    if (stitchCount.present) {
      map['stitch_count'] = Variable<int>(stitchCount.value);
    }
    if (threadCount.present) {
      map['thread_count'] = Variable<int>(threadCount.value);
    }
    if (fileModifiedAt.present) {
      map['file_modified_at'] = Variable<DateTime>(fileModifiedAt.value);
    }
    if (scannedAt.present) {
      map['scanned_at'] = Variable<DateTime>(scannedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FileEntriesCompanion(')
          ..write('id: $id, ')
          ..write('libraryId: $libraryId, ')
          ..write('folderId: $folderId, ')
          ..write('fileName: $fileName, ')
          ..write('absolutePath: $absolutePath, ')
          ..write('format: $format, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('contentFingerprint: $contentFingerprint, ')
          ..write('widthTenthsMm: $widthTenthsMm, ')
          ..write('heightTenthsMm: $heightTenthsMm, ')
          ..write('stitchCount: $stitchCount, ')
          ..write('threadCount: $threadCount, ')
          ..write('fileModifiedAt: $fileModifiedAt, ')
          ..write('scannedAt: $scannedAt')
          ..write(')'))
        .toString();
  }
}

class $ProjectsTable extends Projects with TableInfo<$ProjectsTable, Project> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, notes, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<Project> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Project map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Project(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }
}

class Project extends DataClass implements Insertable<Project> {
  final int id;
  final String name;
  final String? notes;
  final DateTime createdAt;
  const Project({
    required this.id,
    required this.name,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      id: Value(id),
      name: Value(name),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory Project.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Project(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Project copyWith({
    int? id,
    String? name,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => Project(
    id: id ?? this.id,
    name: name ?? this.name,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  Project copyWithCompanion(ProjectsCompanion data) {
    return Project(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Project(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Project &&
          other.id == this.id &&
          other.name == this.name &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class ProjectsCompanion extends UpdateCompanion<Project> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const ProjectsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ProjectsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Project> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ProjectsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
  }) {
    return ProjectsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ProjectDesignsTable extends ProjectDesigns
    with TableInfo<$ProjectDesignsTable, ProjectDesign> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectDesignsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fileEntryIdMeta = const VerificationMeta(
    'fileEntryId',
  );
  @override
  late final GeneratedColumn<int> fileEntryId = GeneratedColumn<int>(
    'file_entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES file_entries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, projectId, fileEntryId, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'project_designs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectDesign> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('file_entry_id')) {
      context.handle(
        _fileEntryIdMeta,
        fileEntryId.isAcceptableOrUnknown(
          data['file_entry_id']!,
          _fileEntryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fileEntryIdMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {projectId, fileEntryId},
  ];
  @override
  ProjectDesign map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectDesign(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}project_id'],
      )!,
      fileEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_entry_id'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $ProjectDesignsTable createAlias(String alias) {
    return $ProjectDesignsTable(attachedDatabase, alias);
  }
}

class ProjectDesign extends DataClass implements Insertable<ProjectDesign> {
  final int id;
  final int projectId;
  final int fileEntryId;
  final DateTime addedAt;
  const ProjectDesign({
    required this.id,
    required this.projectId,
    required this.fileEntryId,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['file_entry_id'] = Variable<int>(fileEntryId);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  ProjectDesignsCompanion toCompanion(bool nullToAbsent) {
    return ProjectDesignsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      fileEntryId: Value(fileEntryId),
      addedAt: Value(addedAt),
    );
  }

  factory ProjectDesign.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectDesign(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      fileEntryId: serializer.fromJson<int>(json['fileEntryId']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'fileEntryId': serializer.toJson<int>(fileEntryId),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  ProjectDesign copyWith({
    int? id,
    int? projectId,
    int? fileEntryId,
    DateTime? addedAt,
  }) => ProjectDesign(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    fileEntryId: fileEntryId ?? this.fileEntryId,
    addedAt: addedAt ?? this.addedAt,
  );
  ProjectDesign copyWithCompanion(ProjectDesignsCompanion data) {
    return ProjectDesign(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      fileEntryId: data.fileEntryId.present
          ? data.fileEntryId.value
          : this.fileEntryId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectDesign(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('fileEntryId: $fileEntryId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, fileEntryId, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectDesign &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.fileEntryId == this.fileEntryId &&
          other.addedAt == this.addedAt);
}

class ProjectDesignsCompanion extends UpdateCompanion<ProjectDesign> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<int> fileEntryId;
  final Value<DateTime> addedAt;
  const ProjectDesignsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.fileEntryId = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  ProjectDesignsCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required int fileEntryId,
    this.addedAt = const Value.absent(),
  }) : projectId = Value(projectId),
       fileEntryId = Value(fileEntryId);
  static Insertable<ProjectDesign> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<int>? fileEntryId,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (fileEntryId != null) 'file_entry_id': fileEntryId,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  ProjectDesignsCompanion copyWith({
    Value<int>? id,
    Value<int>? projectId,
    Value<int>? fileEntryId,
    Value<DateTime>? addedAt,
  }) {
    return ProjectDesignsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      fileEntryId: fileEntryId ?? this.fileEntryId,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (fileEntryId.present) {
      map['file_entry_id'] = Variable<int>(fileEntryId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectDesignsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('fileEntryId: $fileEntryId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $QueueEntriesTable extends QueueEntries
    with TableInfo<$QueueEntriesTable, QueueEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QueueEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _fileEntryIdMeta = const VerificationMeta(
    'fileEntryId',
  );
  @override
  late final GeneratedColumn<int> fileEntryId = GeneratedColumn<int>(
    'file_entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES file_entries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _queuedAtMeta = const VerificationMeta(
    'queuedAt',
  );
  @override
  late final GeneratedColumn<DateTime> queuedAt = GeneratedColumn<DateTime>(
    'queued_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fileEntryId,
    sortOrder,
    status,
    queuedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'queue_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<QueueEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('file_entry_id')) {
      context.handle(
        _fileEntryIdMeta,
        fileEntryId.isAcceptableOrUnknown(
          data['file_entry_id']!,
          _fileEntryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fileEntryIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('queued_at')) {
      context.handle(
        _queuedAtMeta,
        queuedAt.isAcceptableOrUnknown(data['queued_at']!, _queuedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QueueEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueueEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fileEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_entry_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      queuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}queued_at'],
      )!,
    );
  }

  @override
  $QueueEntriesTable createAlias(String alias) {
    return $QueueEntriesTable(attachedDatabase, alias);
  }
}

class QueueEntry extends DataClass implements Insertable<QueueEntry> {
  final int id;
  final int fileEntryId;
  final int sortOrder;
  final String status;
  final DateTime queuedAt;
  const QueueEntry({
    required this.id,
    required this.fileEntryId,
    required this.sortOrder,
    required this.status,
    required this.queuedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['file_entry_id'] = Variable<int>(fileEntryId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['status'] = Variable<String>(status);
    map['queued_at'] = Variable<DateTime>(queuedAt);
    return map;
  }

  QueueEntriesCompanion toCompanion(bool nullToAbsent) {
    return QueueEntriesCompanion(
      id: Value(id),
      fileEntryId: Value(fileEntryId),
      sortOrder: Value(sortOrder),
      status: Value(status),
      queuedAt: Value(queuedAt),
    );
  }

  factory QueueEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueueEntry(
      id: serializer.fromJson<int>(json['id']),
      fileEntryId: serializer.fromJson<int>(json['fileEntryId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      status: serializer.fromJson<String>(json['status']),
      queuedAt: serializer.fromJson<DateTime>(json['queuedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fileEntryId': serializer.toJson<int>(fileEntryId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'status': serializer.toJson<String>(status),
      'queuedAt': serializer.toJson<DateTime>(queuedAt),
    };
  }

  QueueEntry copyWith({
    int? id,
    int? fileEntryId,
    int? sortOrder,
    String? status,
    DateTime? queuedAt,
  }) => QueueEntry(
    id: id ?? this.id,
    fileEntryId: fileEntryId ?? this.fileEntryId,
    sortOrder: sortOrder ?? this.sortOrder,
    status: status ?? this.status,
    queuedAt: queuedAt ?? this.queuedAt,
  );
  QueueEntry copyWithCompanion(QueueEntriesCompanion data) {
    return QueueEntry(
      id: data.id.present ? data.id.value : this.id,
      fileEntryId: data.fileEntryId.present
          ? data.fileEntryId.value
          : this.fileEntryId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      status: data.status.present ? data.status.value : this.status,
      queuedAt: data.queuedAt.present ? data.queuedAt.value : this.queuedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueueEntry(')
          ..write('id: $id, ')
          ..write('fileEntryId: $fileEntryId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('status: $status, ')
          ..write('queuedAt: $queuedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fileEntryId, sortOrder, status, queuedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueueEntry &&
          other.id == this.id &&
          other.fileEntryId == this.fileEntryId &&
          other.sortOrder == this.sortOrder &&
          other.status == this.status &&
          other.queuedAt == this.queuedAt);
}

class QueueEntriesCompanion extends UpdateCompanion<QueueEntry> {
  final Value<int> id;
  final Value<int> fileEntryId;
  final Value<int> sortOrder;
  final Value<String> status;
  final Value<DateTime> queuedAt;
  const QueueEntriesCompanion({
    this.id = const Value.absent(),
    this.fileEntryId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.status = const Value.absent(),
    this.queuedAt = const Value.absent(),
  });
  QueueEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int fileEntryId,
    this.sortOrder = const Value.absent(),
    this.status = const Value.absent(),
    this.queuedAt = const Value.absent(),
  }) : fileEntryId = Value(fileEntryId);
  static Insertable<QueueEntry> custom({
    Expression<int>? id,
    Expression<int>? fileEntryId,
    Expression<int>? sortOrder,
    Expression<String>? status,
    Expression<DateTime>? queuedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fileEntryId != null) 'file_entry_id': fileEntryId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (status != null) 'status': status,
      if (queuedAt != null) 'queued_at': queuedAt,
    });
  }

  QueueEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? fileEntryId,
    Value<int>? sortOrder,
    Value<String>? status,
    Value<DateTime>? queuedAt,
  }) {
    return QueueEntriesCompanion(
      id: id ?? this.id,
      fileEntryId: fileEntryId ?? this.fileEntryId,
      sortOrder: sortOrder ?? this.sortOrder,
      status: status ?? this.status,
      queuedAt: queuedAt ?? this.queuedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fileEntryId.present) {
      map['file_entry_id'] = Variable<int>(fileEntryId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (queuedAt.present) {
      map['queued_at'] = Variable<DateTime>(queuedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QueueEntriesCompanion(')
          ..write('id: $id, ')
          ..write('fileEntryId: $fileEntryId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('status: $status, ')
          ..write('queuedAt: $queuedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LibraryEntriesTable libraryEntries = $LibraryEntriesTable(this);
  late final $FolderEntriesTable folderEntries = $FolderEntriesTable(this);
  late final $FileEntriesTable fileEntries = $FileEntriesTable(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  late final $ProjectDesignsTable projectDesigns = $ProjectDesignsTable(this);
  late final $QueueEntriesTable queueEntries = $QueueEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    libraryEntries,
    folderEntries,
    fileEntries,
    projects,
    projectDesigns,
    queueEntries,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'library_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('folder_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'folder_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('folder_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'library_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('file_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'folder_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('file_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('project_designs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'file_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('project_designs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'file_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('queue_entries', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$LibraryEntriesTableCreateCompanionBuilder =
    LibraryEntriesCompanion Function({
      Value<int> id,
      required String name,
      required String rootPath,
      required String driveLabel,
      Value<bool> isMaster,
      Value<DateTime?> lastScannedAt,
    });
typedef $$LibraryEntriesTableUpdateCompanionBuilder =
    LibraryEntriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> rootPath,
      Value<String> driveLabel,
      Value<bool> isMaster,
      Value<DateTime?> lastScannedAt,
    });

final class $$LibraryEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $LibraryEntriesTable, LibraryEntry> {
  $$LibraryEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$FolderEntriesTable, List<FolderEntry>>
  _folderEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.folderEntries,
    aliasName: 'library_entries__id__folder_entries__library_id',
  );

  $$FolderEntriesTableProcessedTableManager get folderEntriesRefs {
    final manager = $$FolderEntriesTableTableManager(
      $_db,
      $_db.folderEntries,
    ).filter((f) => f.libraryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_folderEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FileEntriesTable, List<FileEntry>>
  _fileEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fileEntries,
    aliasName: 'library_entries__id__file_entries__library_id',
  );

  $$FileEntriesTableProcessedTableManager get fileEntriesRefs {
    final manager = $$FileEntriesTableTableManager(
      $_db,
      $_db.fileEntries,
    ).filter((f) => f.libraryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_fileEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LibraryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $LibraryEntriesTable> {
  $$LibraryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rootPath => $composableBuilder(
    column: $table.rootPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get driveLabel => $composableBuilder(
    column: $table.driveLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMaster => $composableBuilder(
    column: $table.isMaster,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> folderEntriesRefs(
    Expression<bool> Function($$FolderEntriesTableFilterComposer f) f,
  ) {
    final $$FolderEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.folderEntries,
      getReferencedColumn: (t) => t.libraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FolderEntriesTableFilterComposer(
            $db: $db,
            $table: $db.folderEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fileEntriesRefs(
    Expression<bool> Function($$FileEntriesTableFilterComposer f) f,
  ) {
    final $$FileEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fileEntries,
      getReferencedColumn: (t) => t.libraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FileEntriesTableFilterComposer(
            $db: $db,
            $table: $db.fileEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibraryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LibraryEntriesTable> {
  $$LibraryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rootPath => $composableBuilder(
    column: $table.rootPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get driveLabel => $composableBuilder(
    column: $table.driveLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMaster => $composableBuilder(
    column: $table.isMaster,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LibraryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibraryEntriesTable> {
  $$LibraryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get rootPath =>
      $composableBuilder(column: $table.rootPath, builder: (column) => column);

  GeneratedColumn<String> get driveLabel => $composableBuilder(
    column: $table.driveLabel,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMaster =>
      $composableBuilder(column: $table.isMaster, builder: (column) => column);

  GeneratedColumn<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => column,
  );

  Expression<T> folderEntriesRefs<T extends Object>(
    Expression<T> Function($$FolderEntriesTableAnnotationComposer a) f,
  ) {
    final $$FolderEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.folderEntries,
      getReferencedColumn: (t) => t.libraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FolderEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.folderEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fileEntriesRefs<T extends Object>(
    Expression<T> Function($$FileEntriesTableAnnotationComposer a) f,
  ) {
    final $$FileEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fileEntries,
      getReferencedColumn: (t) => t.libraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FileEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.fileEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibraryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibraryEntriesTable,
          LibraryEntry,
          $$LibraryEntriesTableFilterComposer,
          $$LibraryEntriesTableOrderingComposer,
          $$LibraryEntriesTableAnnotationComposer,
          $$LibraryEntriesTableCreateCompanionBuilder,
          $$LibraryEntriesTableUpdateCompanionBuilder,
          (LibraryEntry, $$LibraryEntriesTableReferences),
          LibraryEntry,
          PrefetchHooks Function({bool folderEntriesRefs, bool fileEntriesRefs})
        > {
  $$LibraryEntriesTableTableManager(
    _$AppDatabase db,
    $LibraryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibraryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibraryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibraryEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> rootPath = const Value.absent(),
                Value<String> driveLabel = const Value.absent(),
                Value<bool> isMaster = const Value.absent(),
                Value<DateTime?> lastScannedAt = const Value.absent(),
              }) => LibraryEntriesCompanion(
                id: id,
                name: name,
                rootPath: rootPath,
                driveLabel: driveLabel,
                isMaster: isMaster,
                lastScannedAt: lastScannedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String rootPath,
                required String driveLabel,
                Value<bool> isMaster = const Value.absent(),
                Value<DateTime?> lastScannedAt = const Value.absent(),
              }) => LibraryEntriesCompanion.insert(
                id: id,
                name: name,
                rootPath: rootPath,
                driveLabel: driveLabel,
                isMaster: isMaster,
                lastScannedAt: lastScannedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LibraryEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({folderEntriesRefs = false, fileEntriesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (folderEntriesRefs) db.folderEntries,
                    if (fileEntriesRefs) db.fileEntries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (folderEntriesRefs)
                        await $_getPrefetchedData<
                          LibraryEntry,
                          $LibraryEntriesTable,
                          FolderEntry
                        >(
                          currentTable: table,
                          referencedTable: $$LibraryEntriesTableReferences
                              ._folderEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibraryEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).folderEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.libraryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (fileEntriesRefs)
                        await $_getPrefetchedData<
                          LibraryEntry,
                          $LibraryEntriesTable,
                          FileEntry
                        >(
                          currentTable: table,
                          referencedTable: $$LibraryEntriesTableReferences
                              ._fileEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibraryEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).fileEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.libraryId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LibraryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibraryEntriesTable,
      LibraryEntry,
      $$LibraryEntriesTableFilterComposer,
      $$LibraryEntriesTableOrderingComposer,
      $$LibraryEntriesTableAnnotationComposer,
      $$LibraryEntriesTableCreateCompanionBuilder,
      $$LibraryEntriesTableUpdateCompanionBuilder,
      (LibraryEntry, $$LibraryEntriesTableReferences),
      LibraryEntry,
      PrefetchHooks Function({bool folderEntriesRefs, bool fileEntriesRefs})
    >;
typedef $$FolderEntriesTableCreateCompanionBuilder =
    FolderEntriesCompanion Function({
      Value<int> id,
      required int libraryId,
      Value<int?> parentFolderId,
      required String name,
      required String relativePath,
    });
typedef $$FolderEntriesTableUpdateCompanionBuilder =
    FolderEntriesCompanion Function({
      Value<int> id,
      Value<int> libraryId,
      Value<int?> parentFolderId,
      Value<String> name,
      Value<String> relativePath,
    });

final class $$FolderEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $FolderEntriesTable, FolderEntry> {
  $$FolderEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LibraryEntriesTable _libraryIdTable(_$AppDatabase db) => db
      .libraryEntries
      .createAlias('folder_entries__library_id__library_entries__id');

  $$LibraryEntriesTableProcessedTableManager get libraryId {
    final $_column = $_itemColumn<int>('library_id')!;

    final manager = $$LibraryEntriesTableTableManager(
      $_db,
      $_db.libraryEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libraryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FolderEntriesTable _parentFolderIdTable(_$AppDatabase db) => db
      .folderEntries
      .createAlias('folder_entries__parent_folder_id__folder_entries__id');

  $$FolderEntriesTableProcessedTableManager? get parentFolderId {
    final $_column = $_itemColumn<int>('parent_folder_id');
    if ($_column == null) return null;
    final manager = $$FolderEntriesTableTableManager(
      $_db,
      $_db.folderEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentFolderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$FileEntriesTable, List<FileEntry>>
  _fileEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fileEntries,
    aliasName: 'folder_entries__id__file_entries__folder_id',
  );

  $$FileEntriesTableProcessedTableManager get fileEntriesRefs {
    final manager = $$FileEntriesTableTableManager(
      $_db,
      $_db.fileEntries,
    ).filter((f) => f.folderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_fileEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FolderEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FolderEntriesTable> {
  $$FolderEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  $$LibraryEntriesTableFilterComposer get libraryId {
    final $$LibraryEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraryEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEntriesTableFilterComposer(
            $db: $db,
            $table: $db.libraryEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FolderEntriesTableFilterComposer get parentFolderId {
    final $$FolderEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentFolderId,
      referencedTable: $db.folderEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FolderEntriesTableFilterComposer(
            $db: $db,
            $table: $db.folderEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> fileEntriesRefs(
    Expression<bool> Function($$FileEntriesTableFilterComposer f) f,
  ) {
    final $$FileEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fileEntries,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FileEntriesTableFilterComposer(
            $db: $db,
            $table: $db.fileEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FolderEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FolderEntriesTable> {
  $$FolderEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibraryEntriesTableOrderingComposer get libraryId {
    final $$LibraryEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraryEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.libraryEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FolderEntriesTableOrderingComposer get parentFolderId {
    final $$FolderEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentFolderId,
      referencedTable: $db.folderEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FolderEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.folderEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FolderEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FolderEntriesTable> {
  $$FolderEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  $$LibraryEntriesTableAnnotationComposer get libraryId {
    final $$LibraryEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraryEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FolderEntriesTableAnnotationComposer get parentFolderId {
    final $$FolderEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentFolderId,
      referencedTable: $db.folderEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FolderEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.folderEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> fileEntriesRefs<T extends Object>(
    Expression<T> Function($$FileEntriesTableAnnotationComposer a) f,
  ) {
    final $$FileEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fileEntries,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FileEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.fileEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FolderEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FolderEntriesTable,
          FolderEntry,
          $$FolderEntriesTableFilterComposer,
          $$FolderEntriesTableOrderingComposer,
          $$FolderEntriesTableAnnotationComposer,
          $$FolderEntriesTableCreateCompanionBuilder,
          $$FolderEntriesTableUpdateCompanionBuilder,
          (FolderEntry, $$FolderEntriesTableReferences),
          FolderEntry,
          PrefetchHooks Function({
            bool libraryId,
            bool parentFolderId,
            bool fileEntriesRefs,
          })
        > {
  $$FolderEntriesTableTableManager(_$AppDatabase db, $FolderEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FolderEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FolderEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FolderEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> libraryId = const Value.absent(),
                Value<int?> parentFolderId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
              }) => FolderEntriesCompanion(
                id: id,
                libraryId: libraryId,
                parentFolderId: parentFolderId,
                name: name,
                relativePath: relativePath,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int libraryId,
                Value<int?> parentFolderId = const Value.absent(),
                required String name,
                required String relativePath,
              }) => FolderEntriesCompanion.insert(
                id: id,
                libraryId: libraryId,
                parentFolderId: parentFolderId,
                name: name,
                relativePath: relativePath,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FolderEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                libraryId = false,
                parentFolderId = false,
                fileEntriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (fileEntriesRefs) db.fileEntries,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (libraryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.libraryId,
                                    referencedTable:
                                        $$FolderEntriesTableReferences
                                            ._libraryIdTable(db),
                                    referencedColumn:
                                        $$FolderEntriesTableReferences
                                            ._libraryIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (parentFolderId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.parentFolderId,
                                    referencedTable:
                                        $$FolderEntriesTableReferences
                                            ._parentFolderIdTable(db),
                                    referencedColumn:
                                        $$FolderEntriesTableReferences
                                            ._parentFolderIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (fileEntriesRefs)
                        await $_getPrefetchedData<
                          FolderEntry,
                          $FolderEntriesTable,
                          FileEntry
                        >(
                          currentTable: table,
                          referencedTable: $$FolderEntriesTableReferences
                              ._fileEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FolderEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).fileEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.folderId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FolderEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FolderEntriesTable,
      FolderEntry,
      $$FolderEntriesTableFilterComposer,
      $$FolderEntriesTableOrderingComposer,
      $$FolderEntriesTableAnnotationComposer,
      $$FolderEntriesTableCreateCompanionBuilder,
      $$FolderEntriesTableUpdateCompanionBuilder,
      (FolderEntry, $$FolderEntriesTableReferences),
      FolderEntry,
      PrefetchHooks Function({
        bool libraryId,
        bool parentFolderId,
        bool fileEntriesRefs,
      })
    >;
typedef $$FileEntriesTableCreateCompanionBuilder =
    FileEntriesCompanion Function({
      Value<int> id,
      required int libraryId,
      Value<int?> folderId,
      required String fileName,
      required String absolutePath,
      required String format,
      required int sizeBytes,
      required String sha256,
      required String contentFingerprint,
      Value<int?> widthTenthsMm,
      Value<int?> heightTenthsMm,
      Value<int?> stitchCount,
      Value<int?> threadCount,
      required DateTime fileModifiedAt,
      required DateTime scannedAt,
    });
typedef $$FileEntriesTableUpdateCompanionBuilder =
    FileEntriesCompanion Function({
      Value<int> id,
      Value<int> libraryId,
      Value<int?> folderId,
      Value<String> fileName,
      Value<String> absolutePath,
      Value<String> format,
      Value<int> sizeBytes,
      Value<String> sha256,
      Value<String> contentFingerprint,
      Value<int?> widthTenthsMm,
      Value<int?> heightTenthsMm,
      Value<int?> stitchCount,
      Value<int?> threadCount,
      Value<DateTime> fileModifiedAt,
      Value<DateTime> scannedAt,
    });

final class $$FileEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $FileEntriesTable, FileEntry> {
  $$FileEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LibraryEntriesTable _libraryIdTable(_$AppDatabase db) => db
      .libraryEntries
      .createAlias('file_entries__library_id__library_entries__id');

  $$LibraryEntriesTableProcessedTableManager get libraryId {
    final $_column = $_itemColumn<int>('library_id')!;

    final manager = $$LibraryEntriesTableTableManager(
      $_db,
      $_db.libraryEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libraryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FolderEntriesTable _folderIdTable(_$AppDatabase db) => db
      .folderEntries
      .createAlias('file_entries__folder_id__folder_entries__id');

  $$FolderEntriesTableProcessedTableManager? get folderId {
    final $_column = $_itemColumn<int>('folder_id');
    if ($_column == null) return null;
    final manager = $$FolderEntriesTableTableManager(
      $_db,
      $_db.folderEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_folderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ProjectDesignsTable, List<ProjectDesign>>
  _projectDesignsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.projectDesigns,
    aliasName: 'file_entries__id__project_designs__file_entry_id',
  );

  $$ProjectDesignsTableProcessedTableManager get projectDesignsRefs {
    final manager = $$ProjectDesignsTableTableManager(
      $_db,
      $_db.projectDesigns,
    ).filter((f) => f.fileEntryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_projectDesignsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$QueueEntriesTable, List<QueueEntry>>
  _queueEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.queueEntries,
    aliasName: 'file_entries__id__queue_entries__file_entry_id',
  );

  $$QueueEntriesTableProcessedTableManager get queueEntriesRefs {
    final manager = $$QueueEntriesTableTableManager(
      $_db,
      $_db.queueEntries,
    ).filter((f) => f.fileEntryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_queueEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FileEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FileEntriesTable> {
  $$FileEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get absolutePath => $composableBuilder(
    column: $table.absolutePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentFingerprint => $composableBuilder(
    column: $table.contentFingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get widthTenthsMm => $composableBuilder(
    column: $table.widthTenthsMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heightTenthsMm => $composableBuilder(
    column: $table.heightTenthsMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stitchCount => $composableBuilder(
    column: $table.stitchCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get threadCount => $composableBuilder(
    column: $table.threadCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fileModifiedAt => $composableBuilder(
    column: $table.fileModifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scannedAt => $composableBuilder(
    column: $table.scannedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LibraryEntriesTableFilterComposer get libraryId {
    final $$LibraryEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraryEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEntriesTableFilterComposer(
            $db: $db,
            $table: $db.libraryEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FolderEntriesTableFilterComposer get folderId {
    final $$FolderEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.folderEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FolderEntriesTableFilterComposer(
            $db: $db,
            $table: $db.folderEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> projectDesignsRefs(
    Expression<bool> Function($$ProjectDesignsTableFilterComposer f) f,
  ) {
    final $$ProjectDesignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.projectDesigns,
      getReferencedColumn: (t) => t.fileEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectDesignsTableFilterComposer(
            $db: $db,
            $table: $db.projectDesigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> queueEntriesRefs(
    Expression<bool> Function($$QueueEntriesTableFilterComposer f) f,
  ) {
    final $$QueueEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.queueEntries,
      getReferencedColumn: (t) => t.fileEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QueueEntriesTableFilterComposer(
            $db: $db,
            $table: $db.queueEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FileEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FileEntriesTable> {
  $$FileEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get absolutePath => $composableBuilder(
    column: $table.absolutePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentFingerprint => $composableBuilder(
    column: $table.contentFingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get widthTenthsMm => $composableBuilder(
    column: $table.widthTenthsMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heightTenthsMm => $composableBuilder(
    column: $table.heightTenthsMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stitchCount => $composableBuilder(
    column: $table.stitchCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get threadCount => $composableBuilder(
    column: $table.threadCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fileModifiedAt => $composableBuilder(
    column: $table.fileModifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scannedAt => $composableBuilder(
    column: $table.scannedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibraryEntriesTableOrderingComposer get libraryId {
    final $$LibraryEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraryEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.libraryEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FolderEntriesTableOrderingComposer get folderId {
    final $$FolderEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.folderEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FolderEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.folderEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FileEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FileEntriesTable> {
  $$FileEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get absolutePath => $composableBuilder(
    column: $table.absolutePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get contentFingerprint => $composableBuilder(
    column: $table.contentFingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<int> get widthTenthsMm => $composableBuilder(
    column: $table.widthTenthsMm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get heightTenthsMm => $composableBuilder(
    column: $table.heightTenthsMm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stitchCount => $composableBuilder(
    column: $table.stitchCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get threadCount => $composableBuilder(
    column: $table.threadCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fileModifiedAt => $composableBuilder(
    column: $table.fileModifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get scannedAt =>
      $composableBuilder(column: $table.scannedAt, builder: (column) => column);

  $$LibraryEntriesTableAnnotationComposer get libraryId {
    final $$LibraryEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraryEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FolderEntriesTableAnnotationComposer get folderId {
    final $$FolderEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.folderEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FolderEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.folderEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> projectDesignsRefs<T extends Object>(
    Expression<T> Function($$ProjectDesignsTableAnnotationComposer a) f,
  ) {
    final $$ProjectDesignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.projectDesigns,
      getReferencedColumn: (t) => t.fileEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectDesignsTableAnnotationComposer(
            $db: $db,
            $table: $db.projectDesigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> queueEntriesRefs<T extends Object>(
    Expression<T> Function($$QueueEntriesTableAnnotationComposer a) f,
  ) {
    final $$QueueEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.queueEntries,
      getReferencedColumn: (t) => t.fileEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QueueEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.queueEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FileEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FileEntriesTable,
          FileEntry,
          $$FileEntriesTableFilterComposer,
          $$FileEntriesTableOrderingComposer,
          $$FileEntriesTableAnnotationComposer,
          $$FileEntriesTableCreateCompanionBuilder,
          $$FileEntriesTableUpdateCompanionBuilder,
          (FileEntry, $$FileEntriesTableReferences),
          FileEntry,
          PrefetchHooks Function({
            bool libraryId,
            bool folderId,
            bool projectDesignsRefs,
            bool queueEntriesRefs,
          })
        > {
  $$FileEntriesTableTableManager(_$AppDatabase db, $FileEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FileEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FileEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FileEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> libraryId = const Value.absent(),
                Value<int?> folderId = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> absolutePath = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> contentFingerprint = const Value.absent(),
                Value<int?> widthTenthsMm = const Value.absent(),
                Value<int?> heightTenthsMm = const Value.absent(),
                Value<int?> stitchCount = const Value.absent(),
                Value<int?> threadCount = const Value.absent(),
                Value<DateTime> fileModifiedAt = const Value.absent(),
                Value<DateTime> scannedAt = const Value.absent(),
              }) => FileEntriesCompanion(
                id: id,
                libraryId: libraryId,
                folderId: folderId,
                fileName: fileName,
                absolutePath: absolutePath,
                format: format,
                sizeBytes: sizeBytes,
                sha256: sha256,
                contentFingerprint: contentFingerprint,
                widthTenthsMm: widthTenthsMm,
                heightTenthsMm: heightTenthsMm,
                stitchCount: stitchCount,
                threadCount: threadCount,
                fileModifiedAt: fileModifiedAt,
                scannedAt: scannedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int libraryId,
                Value<int?> folderId = const Value.absent(),
                required String fileName,
                required String absolutePath,
                required String format,
                required int sizeBytes,
                required String sha256,
                required String contentFingerprint,
                Value<int?> widthTenthsMm = const Value.absent(),
                Value<int?> heightTenthsMm = const Value.absent(),
                Value<int?> stitchCount = const Value.absent(),
                Value<int?> threadCount = const Value.absent(),
                required DateTime fileModifiedAt,
                required DateTime scannedAt,
              }) => FileEntriesCompanion.insert(
                id: id,
                libraryId: libraryId,
                folderId: folderId,
                fileName: fileName,
                absolutePath: absolutePath,
                format: format,
                sizeBytes: sizeBytes,
                sha256: sha256,
                contentFingerprint: contentFingerprint,
                widthTenthsMm: widthTenthsMm,
                heightTenthsMm: heightTenthsMm,
                stitchCount: stitchCount,
                threadCount: threadCount,
                fileModifiedAt: fileModifiedAt,
                scannedAt: scannedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FileEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                libraryId = false,
                folderId = false,
                projectDesignsRefs = false,
                queueEntriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (projectDesignsRefs) db.projectDesigns,
                    if (queueEntriesRefs) db.queueEntries,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (libraryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.libraryId,
                                    referencedTable:
                                        $$FileEntriesTableReferences
                                            ._libraryIdTable(db),
                                    referencedColumn:
                                        $$FileEntriesTableReferences
                                            ._libraryIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (folderId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.folderId,
                                    referencedTable:
                                        $$FileEntriesTableReferences
                                            ._folderIdTable(db),
                                    referencedColumn:
                                        $$FileEntriesTableReferences
                                            ._folderIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (projectDesignsRefs)
                        await $_getPrefetchedData<
                          FileEntry,
                          $FileEntriesTable,
                          ProjectDesign
                        >(
                          currentTable: table,
                          referencedTable: $$FileEntriesTableReferences
                              ._projectDesignsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FileEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).projectDesignsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.fileEntryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (queueEntriesRefs)
                        await $_getPrefetchedData<
                          FileEntry,
                          $FileEntriesTable,
                          QueueEntry
                        >(
                          currentTable: table,
                          referencedTable: $$FileEntriesTableReferences
                              ._queueEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FileEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).queueEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.fileEntryId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FileEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FileEntriesTable,
      FileEntry,
      $$FileEntriesTableFilterComposer,
      $$FileEntriesTableOrderingComposer,
      $$FileEntriesTableAnnotationComposer,
      $$FileEntriesTableCreateCompanionBuilder,
      $$FileEntriesTableUpdateCompanionBuilder,
      (FileEntry, $$FileEntriesTableReferences),
      FileEntry,
      PrefetchHooks Function({
        bool libraryId,
        bool folderId,
        bool projectDesignsRefs,
        bool queueEntriesRefs,
      })
    >;
typedef $$ProjectsTableCreateCompanionBuilder =
    ProjectsCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });
typedef $$ProjectsTableUpdateCompanionBuilder =
    ProjectsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });

final class $$ProjectsTableReferences
    extends BaseReferences<_$AppDatabase, $ProjectsTable, Project> {
  $$ProjectsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProjectDesignsTable, List<ProjectDesign>>
  _projectDesignsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.projectDesigns,
    aliasName: 'projects__id__project_designs__project_id',
  );

  $$ProjectDesignsTableProcessedTableManager get projectDesignsRefs {
    final manager = $$ProjectDesignsTableTableManager(
      $_db,
      $_db.projectDesigns,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_projectDesignsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProjectsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> projectDesignsRefs(
    Expression<bool> Function($$ProjectDesignsTableFilterComposer f) f,
  ) {
    final $$ProjectDesignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.projectDesigns,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectDesignsTableFilterComposer(
            $db: $db,
            $table: $db.projectDesigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> projectDesignsRefs<T extends Object>(
    Expression<T> Function($$ProjectDesignsTableAnnotationComposer a) f,
  ) {
    final $$ProjectDesignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.projectDesigns,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectDesignsTableAnnotationComposer(
            $db: $db,
            $table: $db.projectDesigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectsTable,
          Project,
          $$ProjectsTableFilterComposer,
          $$ProjectsTableOrderingComposer,
          $$ProjectsTableAnnotationComposer,
          $$ProjectsTableCreateCompanionBuilder,
          $$ProjectsTableUpdateCompanionBuilder,
          (Project, $$ProjectsTableReferences),
          Project,
          PrefetchHooks Function({bool projectDesignsRefs})
        > {
  $$ProjectsTableTableManager(_$AppDatabase db, $ProjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ProjectsCompanion(
                id: id,
                name: name,
                notes: notes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ProjectsCompanion.insert(
                id: id,
                name: name,
                notes: notes,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ProjectsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectDesignsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (projectDesignsRefs) db.projectDesigns,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (projectDesignsRefs)
                    await $_getPrefetchedData<
                      Project,
                      $ProjectsTable,
                      ProjectDesign
                    >(
                      currentTable: table,
                      referencedTable: $$ProjectsTableReferences
                          ._projectDesignsRefsTable(db),
                      managerFromTypedResult: (p0) => $$ProjectsTableReferences(
                        db,
                        table,
                        p0,
                      ).projectDesignsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.projectId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectsTable,
      Project,
      $$ProjectsTableFilterComposer,
      $$ProjectsTableOrderingComposer,
      $$ProjectsTableAnnotationComposer,
      $$ProjectsTableCreateCompanionBuilder,
      $$ProjectsTableUpdateCompanionBuilder,
      (Project, $$ProjectsTableReferences),
      Project,
      PrefetchHooks Function({bool projectDesignsRefs})
    >;
typedef $$ProjectDesignsTableCreateCompanionBuilder =
    ProjectDesignsCompanion Function({
      Value<int> id,
      required int projectId,
      required int fileEntryId,
      Value<DateTime> addedAt,
    });
typedef $$ProjectDesignsTableUpdateCompanionBuilder =
    ProjectDesignsCompanion Function({
      Value<int> id,
      Value<int> projectId,
      Value<int> fileEntryId,
      Value<DateTime> addedAt,
    });

final class $$ProjectDesignsTableReferences
    extends BaseReferences<_$AppDatabase, $ProjectDesignsTable, ProjectDesign> {
  $$ProjectDesignsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectsTable _projectIdTable(_$AppDatabase db) =>
      db.projects.createAlias('project_designs__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<int>('project_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FileEntriesTable _fileEntryIdTable(_$AppDatabase db) => db.fileEntries
      .createAlias('project_designs__file_entry_id__file_entries__id');

  $$FileEntriesTableProcessedTableManager get fileEntryId {
    final $_column = $_itemColumn<int>('file_entry_id')!;

    final manager = $$FileEntriesTableTableManager(
      $_db,
      $_db.fileEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fileEntryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProjectDesignsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectDesignsTable> {
  $$ProjectDesignsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FileEntriesTableFilterComposer get fileEntryId {
    final $$FileEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fileEntryId,
      referencedTable: $db.fileEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FileEntriesTableFilterComposer(
            $db: $db,
            $table: $db.fileEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProjectDesignsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectDesignsTable> {
  $$ProjectDesignsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FileEntriesTableOrderingComposer get fileEntryId {
    final $$FileEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fileEntryId,
      referencedTable: $db.fileEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FileEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.fileEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProjectDesignsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectDesignsTable> {
  $$ProjectDesignsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FileEntriesTableAnnotationComposer get fileEntryId {
    final $$FileEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fileEntryId,
      referencedTable: $db.fileEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FileEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.fileEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProjectDesignsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectDesignsTable,
          ProjectDesign,
          $$ProjectDesignsTableFilterComposer,
          $$ProjectDesignsTableOrderingComposer,
          $$ProjectDesignsTableAnnotationComposer,
          $$ProjectDesignsTableCreateCompanionBuilder,
          $$ProjectDesignsTableUpdateCompanionBuilder,
          (ProjectDesign, $$ProjectDesignsTableReferences),
          ProjectDesign,
          PrefetchHooks Function({bool projectId, bool fileEntryId})
        > {
  $$ProjectDesignsTableTableManager(
    _$AppDatabase db,
    $ProjectDesignsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectDesignsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectDesignsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectDesignsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> projectId = const Value.absent(),
                Value<int> fileEntryId = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => ProjectDesignsCompanion(
                id: id,
                projectId: projectId,
                fileEntryId: fileEntryId,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int projectId,
                required int fileEntryId,
                Value<DateTime> addedAt = const Value.absent(),
              }) => ProjectDesignsCompanion.insert(
                id: id,
                projectId: projectId,
                fileEntryId: fileEntryId,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ProjectDesignsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectId = false, fileEntryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (projectId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.projectId,
                                referencedTable: $$ProjectDesignsTableReferences
                                    ._projectIdTable(db),
                                referencedColumn:
                                    $$ProjectDesignsTableReferences
                                        ._projectIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (fileEntryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.fileEntryId,
                                referencedTable: $$ProjectDesignsTableReferences
                                    ._fileEntryIdTable(db),
                                referencedColumn:
                                    $$ProjectDesignsTableReferences
                                        ._fileEntryIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProjectDesignsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectDesignsTable,
      ProjectDesign,
      $$ProjectDesignsTableFilterComposer,
      $$ProjectDesignsTableOrderingComposer,
      $$ProjectDesignsTableAnnotationComposer,
      $$ProjectDesignsTableCreateCompanionBuilder,
      $$ProjectDesignsTableUpdateCompanionBuilder,
      (ProjectDesign, $$ProjectDesignsTableReferences),
      ProjectDesign,
      PrefetchHooks Function({bool projectId, bool fileEntryId})
    >;
typedef $$QueueEntriesTableCreateCompanionBuilder =
    QueueEntriesCompanion Function({
      Value<int> id,
      required int fileEntryId,
      Value<int> sortOrder,
      Value<String> status,
      Value<DateTime> queuedAt,
    });
typedef $$QueueEntriesTableUpdateCompanionBuilder =
    QueueEntriesCompanion Function({
      Value<int> id,
      Value<int> fileEntryId,
      Value<int> sortOrder,
      Value<String> status,
      Value<DateTime> queuedAt,
    });

final class $$QueueEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $QueueEntriesTable, QueueEntry> {
  $$QueueEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FileEntriesTable _fileEntryIdTable(_$AppDatabase db) => db.fileEntries
      .createAlias('queue_entries__file_entry_id__file_entries__id');

  $$FileEntriesTableProcessedTableManager get fileEntryId {
    final $_column = $_itemColumn<int>('file_entry_id')!;

    final manager = $$FileEntriesTableTableManager(
      $_db,
      $_db.fileEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fileEntryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$QueueEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $QueueEntriesTable> {
  $$QueueEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$FileEntriesTableFilterComposer get fileEntryId {
    final $$FileEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fileEntryId,
      referencedTable: $db.fileEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FileEntriesTableFilterComposer(
            $db: $db,
            $table: $db.fileEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QueueEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $QueueEntriesTable> {
  $$QueueEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FileEntriesTableOrderingComposer get fileEntryId {
    final $$FileEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fileEntryId,
      referencedTable: $db.fileEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FileEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.fileEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QueueEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $QueueEntriesTable> {
  $$QueueEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get queuedAt =>
      $composableBuilder(column: $table.queuedAt, builder: (column) => column);

  $$FileEntriesTableAnnotationComposer get fileEntryId {
    final $$FileEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fileEntryId,
      referencedTable: $db.fileEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FileEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.fileEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QueueEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QueueEntriesTable,
          QueueEntry,
          $$QueueEntriesTableFilterComposer,
          $$QueueEntriesTableOrderingComposer,
          $$QueueEntriesTableAnnotationComposer,
          $$QueueEntriesTableCreateCompanionBuilder,
          $$QueueEntriesTableUpdateCompanionBuilder,
          (QueueEntry, $$QueueEntriesTableReferences),
          QueueEntry,
          PrefetchHooks Function({bool fileEntryId})
        > {
  $$QueueEntriesTableTableManager(_$AppDatabase db, $QueueEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QueueEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QueueEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QueueEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> fileEntryId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> queuedAt = const Value.absent(),
              }) => QueueEntriesCompanion(
                id: id,
                fileEntryId: fileEntryId,
                sortOrder: sortOrder,
                status: status,
                queuedAt: queuedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int fileEntryId,
                Value<int> sortOrder = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> queuedAt = const Value.absent(),
              }) => QueueEntriesCompanion.insert(
                id: id,
                fileEntryId: fileEntryId,
                sortOrder: sortOrder,
                status: status,
                queuedAt: queuedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$QueueEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({fileEntryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (fileEntryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.fileEntryId,
                                referencedTable: $$QueueEntriesTableReferences
                                    ._fileEntryIdTable(db),
                                referencedColumn: $$QueueEntriesTableReferences
                                    ._fileEntryIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$QueueEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QueueEntriesTable,
      QueueEntry,
      $$QueueEntriesTableFilterComposer,
      $$QueueEntriesTableOrderingComposer,
      $$QueueEntriesTableAnnotationComposer,
      $$QueueEntriesTableCreateCompanionBuilder,
      $$QueueEntriesTableUpdateCompanionBuilder,
      (QueueEntry, $$QueueEntriesTableReferences),
      QueueEntry,
      PrefetchHooks Function({bool fileEntryId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LibraryEntriesTableTableManager get libraryEntries =>
      $$LibraryEntriesTableTableManager(_db, _db.libraryEntries);
  $$FolderEntriesTableTableManager get folderEntries =>
      $$FolderEntriesTableTableManager(_db, _db.folderEntries);
  $$FileEntriesTableTableManager get fileEntries =>
      $$FileEntriesTableTableManager(_db, _db.fileEntries);
  $$ProjectsTableTableManager get projects =>
      $$ProjectsTableTableManager(_db, _db.projects);
  $$ProjectDesignsTableTableManager get projectDesigns =>
      $$ProjectDesignsTableTableManager(_db, _db.projectDesigns);
  $$QueueEntriesTableTableManager get queueEntries =>
      $$QueueEntriesTableTableManager(_db, _db.queueEntries);
}
