// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $FeedListsTable extends FeedLists
    with TableInfo<$FeedListsTable, FeedList> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedListsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publisherMeta = const VerificationMeta(
    'publisher',
  );
  @override
  late final GeneratedColumn<String> publisher = GeneratedColumn<String>(
    'publisher',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unlistedMeta = const VerificationMeta(
    'unlisted',
  );
  @override
  late final GeneratedColumn<bool> unlisted = GeneratedColumn<bool>(
    'unlisted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("unlisted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sourcesJsonMeta = const VerificationMeta(
    'sourcesJson',
  );
  @override
  late final GeneratedColumn<String> sourcesJson = GeneratedColumn<String>(
    'sources_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _problemsJsonMeta = const VerificationMeta(
    'problemsJson',
  );
  @override
  late final GeneratedColumn<String> problemsJson = GeneratedColumn<String>(
    'problems_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastFetchAtMeta = const VerificationMeta(
    'lastFetchAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastFetchAt = GeneratedColumn<DateTime>(
    'last_fetch_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    url,
    title,
    description,
    publisher,
    fingerprint,
    unlisted,
    sourcesJson,
    problemsJson,
    addedAt,
    lastFetchAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feed_lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeedList> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('publisher')) {
      context.handle(
        _publisherMeta,
        publisher.isAcceptableOrUnknown(data['publisher']!, _publisherMeta),
      );
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    }
    if (data.containsKey('unlisted')) {
      context.handle(
        _unlistedMeta,
        unlisted.isAcceptableOrUnknown(data['unlisted']!, _unlistedMeta),
      );
    }
    if (data.containsKey('sources_json')) {
      context.handle(
        _sourcesJsonMeta,
        sourcesJson.isAcceptableOrUnknown(
          data['sources_json']!,
          _sourcesJsonMeta,
        ),
      );
    }
    if (data.containsKey('problems_json')) {
      context.handle(
        _problemsJsonMeta,
        problemsJson.isAcceptableOrUnknown(
          data['problems_json']!,
          _problemsJsonMeta,
        ),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('last_fetch_at')) {
      context.handle(
        _lastFetchAtMeta,
        lastFetchAt.isAcceptableOrUnknown(
          data['last_fetch_at']!,
          _lastFetchAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FeedList map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedList(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      publisher: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publisher'],
      ),
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      ),
      unlisted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}unlisted'],
      )!,
      sourcesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sources_json'],
      )!,
      problemsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}problems_json'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      lastFetchAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_fetch_at'],
      ),
    );
  }

  @override
  $FeedListsTable createAlias(String alias) {
    return $FeedListsTable(attachedDatabase, alias);
  }
}

class FeedList extends DataClass implements Insertable<FeedList> {
  final int id;

  /// Where the list is. For an unlisted list this address is the secret:
  /// FTL never shows it to others, nor calls the list private
  /// (ANSYBL-LIST §3.2).
  final String url;
  final String title;
  final String? description;

  /// The publisher's feed root and fingerprint, as the list gives them.
  final String? publisher;
  final String? fingerprint;
  final bool unlisted;

  /// The sources as last read: `[{"fingerprint":…,"feed_root":…,
  /// "title":…}]`.
  final String sourcesJson;

  /// What went wrong last time, with the list or a source (a source
  /// serving someone else's feed is skipped and said so): like
  /// `sync_states.problems_json`.
  final String problemsJson;
  final DateTime addedAt;
  final DateTime? lastFetchAt;
  const FeedList({
    required this.id,
    required this.url,
    required this.title,
    this.description,
    this.publisher,
    this.fingerprint,
    required this.unlisted,
    required this.sourcesJson,
    required this.problemsJson,
    required this.addedAt,
    this.lastFetchAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['url'] = Variable<String>(url);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || publisher != null) {
      map['publisher'] = Variable<String>(publisher);
    }
    if (!nullToAbsent || fingerprint != null) {
      map['fingerprint'] = Variable<String>(fingerprint);
    }
    map['unlisted'] = Variable<bool>(unlisted);
    map['sources_json'] = Variable<String>(sourcesJson);
    map['problems_json'] = Variable<String>(problemsJson);
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || lastFetchAt != null) {
      map['last_fetch_at'] = Variable<DateTime>(lastFetchAt);
    }
    return map;
  }

  FeedListsCompanion toCompanion(bool nullToAbsent) {
    return FeedListsCompanion(
      id: Value(id),
      url: Value(url),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      publisher: publisher == null && nullToAbsent
          ? const Value.absent()
          : Value(publisher),
      fingerprint: fingerprint == null && nullToAbsent
          ? const Value.absent()
          : Value(fingerprint),
      unlisted: Value(unlisted),
      sourcesJson: Value(sourcesJson),
      problemsJson: Value(problemsJson),
      addedAt: Value(addedAt),
      lastFetchAt: lastFetchAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFetchAt),
    );
  }

  factory FeedList.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedList(
      id: serializer.fromJson<int>(json['id']),
      url: serializer.fromJson<String>(json['url']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      publisher: serializer.fromJson<String?>(json['publisher']),
      fingerprint: serializer.fromJson<String?>(json['fingerprint']),
      unlisted: serializer.fromJson<bool>(json['unlisted']),
      sourcesJson: serializer.fromJson<String>(json['sourcesJson']),
      problemsJson: serializer.fromJson<String>(json['problemsJson']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      lastFetchAt: serializer.fromJson<DateTime?>(json['lastFetchAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'url': serializer.toJson<String>(url),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'publisher': serializer.toJson<String?>(publisher),
      'fingerprint': serializer.toJson<String?>(fingerprint),
      'unlisted': serializer.toJson<bool>(unlisted),
      'sourcesJson': serializer.toJson<String>(sourcesJson),
      'problemsJson': serializer.toJson<String>(problemsJson),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'lastFetchAt': serializer.toJson<DateTime?>(lastFetchAt),
    };
  }

  FeedList copyWith({
    int? id,
    String? url,
    String? title,
    Value<String?> description = const Value.absent(),
    Value<String?> publisher = const Value.absent(),
    Value<String?> fingerprint = const Value.absent(),
    bool? unlisted,
    String? sourcesJson,
    String? problemsJson,
    DateTime? addedAt,
    Value<DateTime?> lastFetchAt = const Value.absent(),
  }) => FeedList(
    id: id ?? this.id,
    url: url ?? this.url,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    publisher: publisher.present ? publisher.value : this.publisher,
    fingerprint: fingerprint.present ? fingerprint.value : this.fingerprint,
    unlisted: unlisted ?? this.unlisted,
    sourcesJson: sourcesJson ?? this.sourcesJson,
    problemsJson: problemsJson ?? this.problemsJson,
    addedAt: addedAt ?? this.addedAt,
    lastFetchAt: lastFetchAt.present ? lastFetchAt.value : this.lastFetchAt,
  );
  FeedList copyWithCompanion(FeedListsCompanion data) {
    return FeedList(
      id: data.id.present ? data.id.value : this.id,
      url: data.url.present ? data.url.value : this.url,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      publisher: data.publisher.present ? data.publisher.value : this.publisher,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      unlisted: data.unlisted.present ? data.unlisted.value : this.unlisted,
      sourcesJson: data.sourcesJson.present
          ? data.sourcesJson.value
          : this.sourcesJson,
      problemsJson: data.problemsJson.present
          ? data.problemsJson.value
          : this.problemsJson,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      lastFetchAt: data.lastFetchAt.present
          ? data.lastFetchAt.value
          : this.lastFetchAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedList(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('publisher: $publisher, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('unlisted: $unlisted, ')
          ..write('sourcesJson: $sourcesJson, ')
          ..write('problemsJson: $problemsJson, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastFetchAt: $lastFetchAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    url,
    title,
    description,
    publisher,
    fingerprint,
    unlisted,
    sourcesJson,
    problemsJson,
    addedAt,
    lastFetchAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedList &&
          other.id == this.id &&
          other.url == this.url &&
          other.title == this.title &&
          other.description == this.description &&
          other.publisher == this.publisher &&
          other.fingerprint == this.fingerprint &&
          other.unlisted == this.unlisted &&
          other.sourcesJson == this.sourcesJson &&
          other.problemsJson == this.problemsJson &&
          other.addedAt == this.addedAt &&
          other.lastFetchAt == this.lastFetchAt);
}

class FeedListsCompanion extends UpdateCompanion<FeedList> {
  final Value<int> id;
  final Value<String> url;
  final Value<String> title;
  final Value<String?> description;
  final Value<String?> publisher;
  final Value<String?> fingerprint;
  final Value<bool> unlisted;
  final Value<String> sourcesJson;
  final Value<String> problemsJson;
  final Value<DateTime> addedAt;
  final Value<DateTime?> lastFetchAt;
  const FeedListsCompanion({
    this.id = const Value.absent(),
    this.url = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.publisher = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.unlisted = const Value.absent(),
    this.sourcesJson = const Value.absent(),
    this.problemsJson = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.lastFetchAt = const Value.absent(),
  });
  FeedListsCompanion.insert({
    this.id = const Value.absent(),
    required String url,
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.publisher = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.unlisted = const Value.absent(),
    this.sourcesJson = const Value.absent(),
    this.problemsJson = const Value.absent(),
    required DateTime addedAt,
    this.lastFetchAt = const Value.absent(),
  }) : url = Value(url),
       addedAt = Value(addedAt);
  static Insertable<FeedList> custom({
    Expression<int>? id,
    Expression<String>? url,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? publisher,
    Expression<String>? fingerprint,
    Expression<bool>? unlisted,
    Expression<String>? sourcesJson,
    Expression<String>? problemsJson,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? lastFetchAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (url != null) 'url': url,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (publisher != null) 'publisher': publisher,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (unlisted != null) 'unlisted': unlisted,
      if (sourcesJson != null) 'sources_json': sourcesJson,
      if (problemsJson != null) 'problems_json': problemsJson,
      if (addedAt != null) 'added_at': addedAt,
      if (lastFetchAt != null) 'last_fetch_at': lastFetchAt,
    });
  }

  FeedListsCompanion copyWith({
    Value<int>? id,
    Value<String>? url,
    Value<String>? title,
    Value<String?>? description,
    Value<String?>? publisher,
    Value<String?>? fingerprint,
    Value<bool>? unlisted,
    Value<String>? sourcesJson,
    Value<String>? problemsJson,
    Value<DateTime>? addedAt,
    Value<DateTime?>? lastFetchAt,
  }) {
    return FeedListsCompanion(
      id: id ?? this.id,
      url: url ?? this.url,
      title: title ?? this.title,
      description: description ?? this.description,
      publisher: publisher ?? this.publisher,
      fingerprint: fingerprint ?? this.fingerprint,
      unlisted: unlisted ?? this.unlisted,
      sourcesJson: sourcesJson ?? this.sourcesJson,
      problemsJson: problemsJson ?? this.problemsJson,
      addedAt: addedAt ?? this.addedAt,
      lastFetchAt: lastFetchAt ?? this.lastFetchAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (publisher.present) {
      map['publisher'] = Variable<String>(publisher.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (unlisted.present) {
      map['unlisted'] = Variable<bool>(unlisted.value);
    }
    if (sourcesJson.present) {
      map['sources_json'] = Variable<String>(sourcesJson.value);
    }
    if (problemsJson.present) {
      map['problems_json'] = Variable<String>(problemsJson.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (lastFetchAt.present) {
      map['last_fetch_at'] = Variable<DateTime>(lastFetchAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedListsCompanion(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('publisher: $publisher, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('unlisted: $unlisted, ')
          ..write('sourcesJson: $sourcesJson, ')
          ..write('problemsJson: $problemsJson, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastFetchAt: $lastFetchAt')
          ..write(')'))
        .toString();
  }
}

class $FeedsTable extends Feeds with TableInfo<$FeedsTable, Feed> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _followedMeta = const VerificationMeta(
    'followed',
  );
  @override
  late final GeneratedColumn<bool> followed = GeneratedColumn<bool>(
    'followed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("followed" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionTextMeta = const VerificationMeta(
    'versionText',
  );
  @override
  late final GeneratedColumn<String> versionText = GeneratedColumn<String>(
    'version_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supportMeta = const VerificationMeta(
    'support',
  );
  @override
  late final GeneratedColumn<String> support = GeneratedColumn<String>(
    'support',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconUrlMeta = const VerificationMeta(
    'iconUrl',
  );
  @override
  late final GeneratedColumn<String> iconUrl = GeneratedColumn<String>(
    'icon_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _homePageUrlMeta = const VerificationMeta(
    'homePageUrl',
  );
  @override
  late final GeneratedColumn<String> homePageUrl = GeneratedColumn<String>(
    'home_page_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorUrlMeta = const VerificationMeta(
    'authorUrl',
  );
  @override
  late final GeneratedColumn<String> authorUrl = GeneratedColumn<String>(
    'author_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorAvatarMeta = const VerificationMeta(
    'authorAvatar',
  );
  @override
  late final GeneratedColumn<String> authorAvatar = GeneratedColumn<String>(
    'author_avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesJsonMeta = const VerificationMeta(
    'notesJson',
  );
  @override
  late final GeneratedColumn<String> notesJson = GeneratedColumn<String>(
    'notes_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastModifiedMeta = const VerificationMeta(
    'lastModified',
  );
  @override
  late final GeneratedColumn<String> lastModified = GeneratedColumn<String>(
    'last_modified',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastFetchAtMeta = const VerificationMeta(
    'lastFetchAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastFetchAt = GeneratedColumn<DateTime>(
    'last_fetch_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSuccessAtMeta = const VerificationMeta(
    'lastSuccessAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSuccessAt =
      GeneratedColumn<DateTime>(
        'last_success_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastChangeAtMeta = const VerificationMeta(
    'lastChangeAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastChangeAt = GeneratedColumn<DateTime>(
    'last_change_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMessageMeta = const VerificationMeta(
    'lastErrorMessage',
  );
  @override
  late final GeneratedColumn<String> lastErrorMessage = GeneratedColumn<String>(
    'last_error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _failureCountMeta = const VerificationMeta(
    'failureCount',
  );
  @override
  late final GeneratedColumn<int> failureCount = GeneratedColumn<int>(
    'failure_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _unsupportedByAppVersionMeta =
      const VerificationMeta('unsupportedByAppVersion');
  @override
  late final GeneratedColumn<String> unsupportedByAppVersion =
      GeneratedColumn<String>(
        'unsupported_by_app_version',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<int> listId = GeneratedColumn<int>(
    'list_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES feed_lists (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    url,
    followed,
    versionText,
    support,
    title,
    description,
    iconUrl,
    homePageUrl,
    language,
    authorName,
    authorUrl,
    authorAvatar,
    notesJson,
    etag,
    lastModified,
    addedAt,
    lastFetchAt,
    lastSuccessAt,
    lastChangeAt,
    lastError,
    lastErrorMessage,
    failureCount,
    nextAttemptAt,
    unsupportedByAppVersion,
    listId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feeds';
  @override
  VerificationContext validateIntegrity(
    Insertable<Feed> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('followed')) {
      context.handle(
        _followedMeta,
        followed.isAcceptableOrUnknown(data['followed']!, _followedMeta),
      );
    }
    if (data.containsKey('version_text')) {
      context.handle(
        _versionTextMeta,
        versionText.isAcceptableOrUnknown(
          data['version_text']!,
          _versionTextMeta,
        ),
      );
    }
    if (data.containsKey('support')) {
      context.handle(
        _supportMeta,
        support.isAcceptableOrUnknown(data['support']!, _supportMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('icon_url')) {
      context.handle(
        _iconUrlMeta,
        iconUrl.isAcceptableOrUnknown(data['icon_url']!, _iconUrlMeta),
      );
    }
    if (data.containsKey('home_page_url')) {
      context.handle(
        _homePageUrlMeta,
        homePageUrl.isAcceptableOrUnknown(
          data['home_page_url']!,
          _homePageUrlMeta,
        ),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    }
    if (data.containsKey('author_url')) {
      context.handle(
        _authorUrlMeta,
        authorUrl.isAcceptableOrUnknown(data['author_url']!, _authorUrlMeta),
      );
    }
    if (data.containsKey('author_avatar')) {
      context.handle(
        _authorAvatarMeta,
        authorAvatar.isAcceptableOrUnknown(
          data['author_avatar']!,
          _authorAvatarMeta,
        ),
      );
    }
    if (data.containsKey('notes_json')) {
      context.handle(
        _notesJsonMeta,
        notesJson.isAcceptableOrUnknown(data['notes_json']!, _notesJsonMeta),
      );
    }
    if (data.containsKey('etag')) {
      context.handle(
        _etagMeta,
        etag.isAcceptableOrUnknown(data['etag']!, _etagMeta),
      );
    }
    if (data.containsKey('last_modified')) {
      context.handle(
        _lastModifiedMeta,
        lastModified.isAcceptableOrUnknown(
          data['last_modified']!,
          _lastModifiedMeta,
        ),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('last_fetch_at')) {
      context.handle(
        _lastFetchAtMeta,
        lastFetchAt.isAcceptableOrUnknown(
          data['last_fetch_at']!,
          _lastFetchAtMeta,
        ),
      );
    }
    if (data.containsKey('last_success_at')) {
      context.handle(
        _lastSuccessAtMeta,
        lastSuccessAt.isAcceptableOrUnknown(
          data['last_success_at']!,
          _lastSuccessAtMeta,
        ),
      );
    }
    if (data.containsKey('last_change_at')) {
      context.handle(
        _lastChangeAtMeta,
        lastChangeAt.isAcceptableOrUnknown(
          data['last_change_at']!,
          _lastChangeAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('last_error_message')) {
      context.handle(
        _lastErrorMessageMeta,
        lastErrorMessage.isAcceptableOrUnknown(
          data['last_error_message']!,
          _lastErrorMessageMeta,
        ),
      );
    }
    if (data.containsKey('failure_count')) {
      context.handle(
        _failureCountMeta,
        failureCount.isAcceptableOrUnknown(
          data['failure_count']!,
          _failureCountMeta,
        ),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('unsupported_by_app_version')) {
      context.handle(
        _unsupportedByAppVersionMeta,
        unsupportedByAppVersion.isAcceptableOrUnknown(
          data['unsupported_by_app_version']!,
          _unsupportedByAppVersionMeta,
        ),
      );
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Feed map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Feed(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      followed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}followed'],
      )!,
      versionText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_text'],
      ),
      support: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}support'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      iconUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_url'],
      ),
      homePageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}home_page_url'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      ),
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      ),
      authorUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_url'],
      ),
      authorAvatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_avatar'],
      ),
      notesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes_json'],
      )!,
      etag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etag'],
      ),
      lastModified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_modified'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      lastFetchAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_fetch_at'],
      ),
      lastSuccessAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_success_at'],
      ),
      lastChangeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_change_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      lastErrorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_message'],
      ),
      failureCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}failure_count'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
      unsupportedByAppVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unsupported_by_app_version'],
      ),
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}list_id'],
      ),
    );
  }

  @override
  $FeedsTable createAlias(String alias) {
    return $FeedsTable(attachedDatabase, alias);
  }
}

class Feed extends DataClass implements Insertable<Feed> {
  final int id;

  /// The feed's address; updated when a permanent redirect moves it (F3).
  final String url;

  /// False keeps the row (and its starred items) after unfollowing (D14).
  final bool followed;

  /// `version` as written, and how far FTL reads it (`Support` name).
  final String? versionText;
  final String? support;
  final String title;
  final String? description;
  final String? iconUrl;
  final String? homePageUrl;
  final String? language;
  final String? authorName;
  final String? authorUrl;
  final String? authorAvatar;

  /// Schema notes from the last read, as JSON: `[{"path":...,"message":...}]`.
  final String notesJson;

  /// Validators for conditional requests.
  final String? etag;
  final String? lastModified;
  final DateTime addedAt;

  /// The last attempt to fetch, successful or not.
  final DateTime? lastFetchAt;
  final DateTime? lastSuccessAt;

  /// When the feed last had something new: for the feed list (F2).
  final DateTime? lastChangeAt;

  /// The last failure (`FetchError` or `UnreadableKind` name), cleared on
  /// success, and its message.
  final String? lastError;
  final String? lastErrorMessage;

  /// Backoff after failures (F3).
  final int failureCount;
  final DateTime? nextAttemptAt;

  /// The FTL version that found this feed's version unreadable: it's tried
  /// again only after FTL updates (F6).
  final String? unsupportedByAppVersion;

  /// The feed list this feed is followed through (D42): it's unfollowed
  /// when it leaves the list or the list is unsubscribed. `null` for a
  /// feed the person followed themselves, which a list never unfollows.
  final int? listId;
  const Feed({
    required this.id,
    required this.url,
    required this.followed,
    this.versionText,
    this.support,
    required this.title,
    this.description,
    this.iconUrl,
    this.homePageUrl,
    this.language,
    this.authorName,
    this.authorUrl,
    this.authorAvatar,
    required this.notesJson,
    this.etag,
    this.lastModified,
    required this.addedAt,
    this.lastFetchAt,
    this.lastSuccessAt,
    this.lastChangeAt,
    this.lastError,
    this.lastErrorMessage,
    required this.failureCount,
    this.nextAttemptAt,
    this.unsupportedByAppVersion,
    this.listId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['url'] = Variable<String>(url);
    map['followed'] = Variable<bool>(followed);
    if (!nullToAbsent || versionText != null) {
      map['version_text'] = Variable<String>(versionText);
    }
    if (!nullToAbsent || support != null) {
      map['support'] = Variable<String>(support);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || iconUrl != null) {
      map['icon_url'] = Variable<String>(iconUrl);
    }
    if (!nullToAbsent || homePageUrl != null) {
      map['home_page_url'] = Variable<String>(homePageUrl);
    }
    if (!nullToAbsent || language != null) {
      map['language'] = Variable<String>(language);
    }
    if (!nullToAbsent || authorName != null) {
      map['author_name'] = Variable<String>(authorName);
    }
    if (!nullToAbsent || authorUrl != null) {
      map['author_url'] = Variable<String>(authorUrl);
    }
    if (!nullToAbsent || authorAvatar != null) {
      map['author_avatar'] = Variable<String>(authorAvatar);
    }
    map['notes_json'] = Variable<String>(notesJson);
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    if (!nullToAbsent || lastModified != null) {
      map['last_modified'] = Variable<String>(lastModified);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || lastFetchAt != null) {
      map['last_fetch_at'] = Variable<DateTime>(lastFetchAt);
    }
    if (!nullToAbsent || lastSuccessAt != null) {
      map['last_success_at'] = Variable<DateTime>(lastSuccessAt);
    }
    if (!nullToAbsent || lastChangeAt != null) {
      map['last_change_at'] = Variable<DateTime>(lastChangeAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || lastErrorMessage != null) {
      map['last_error_message'] = Variable<String>(lastErrorMessage);
    }
    map['failure_count'] = Variable<int>(failureCount);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || unsupportedByAppVersion != null) {
      map['unsupported_by_app_version'] = Variable<String>(
        unsupportedByAppVersion,
      );
    }
    if (!nullToAbsent || listId != null) {
      map['list_id'] = Variable<int>(listId);
    }
    return map;
  }

  FeedsCompanion toCompanion(bool nullToAbsent) {
    return FeedsCompanion(
      id: Value(id),
      url: Value(url),
      followed: Value(followed),
      versionText: versionText == null && nullToAbsent
          ? const Value.absent()
          : Value(versionText),
      support: support == null && nullToAbsent
          ? const Value.absent()
          : Value(support),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      iconUrl: iconUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(iconUrl),
      homePageUrl: homePageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(homePageUrl),
      language: language == null && nullToAbsent
          ? const Value.absent()
          : Value(language),
      authorName: authorName == null && nullToAbsent
          ? const Value.absent()
          : Value(authorName),
      authorUrl: authorUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(authorUrl),
      authorAvatar: authorAvatar == null && nullToAbsent
          ? const Value.absent()
          : Value(authorAvatar),
      notesJson: Value(notesJson),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      lastModified: lastModified == null && nullToAbsent
          ? const Value.absent()
          : Value(lastModified),
      addedAt: Value(addedAt),
      lastFetchAt: lastFetchAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFetchAt),
      lastSuccessAt: lastSuccessAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessAt),
      lastChangeAt: lastChangeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastChangeAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      lastErrorMessage: lastErrorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorMessage),
      failureCount: Value(failureCount),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      unsupportedByAppVersion: unsupportedByAppVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(unsupportedByAppVersion),
      listId: listId == null && nullToAbsent
          ? const Value.absent()
          : Value(listId),
    );
  }

  factory Feed.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Feed(
      id: serializer.fromJson<int>(json['id']),
      url: serializer.fromJson<String>(json['url']),
      followed: serializer.fromJson<bool>(json['followed']),
      versionText: serializer.fromJson<String?>(json['versionText']),
      support: serializer.fromJson<String?>(json['support']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      iconUrl: serializer.fromJson<String?>(json['iconUrl']),
      homePageUrl: serializer.fromJson<String?>(json['homePageUrl']),
      language: serializer.fromJson<String?>(json['language']),
      authorName: serializer.fromJson<String?>(json['authorName']),
      authorUrl: serializer.fromJson<String?>(json['authorUrl']),
      authorAvatar: serializer.fromJson<String?>(json['authorAvatar']),
      notesJson: serializer.fromJson<String>(json['notesJson']),
      etag: serializer.fromJson<String?>(json['etag']),
      lastModified: serializer.fromJson<String?>(json['lastModified']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      lastFetchAt: serializer.fromJson<DateTime?>(json['lastFetchAt']),
      lastSuccessAt: serializer.fromJson<DateTime?>(json['lastSuccessAt']),
      lastChangeAt: serializer.fromJson<DateTime?>(json['lastChangeAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      lastErrorMessage: serializer.fromJson<String?>(json['lastErrorMessage']),
      failureCount: serializer.fromJson<int>(json['failureCount']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      unsupportedByAppVersion: serializer.fromJson<String?>(
        json['unsupportedByAppVersion'],
      ),
      listId: serializer.fromJson<int?>(json['listId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'url': serializer.toJson<String>(url),
      'followed': serializer.toJson<bool>(followed),
      'versionText': serializer.toJson<String?>(versionText),
      'support': serializer.toJson<String?>(support),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'iconUrl': serializer.toJson<String?>(iconUrl),
      'homePageUrl': serializer.toJson<String?>(homePageUrl),
      'language': serializer.toJson<String?>(language),
      'authorName': serializer.toJson<String?>(authorName),
      'authorUrl': serializer.toJson<String?>(authorUrl),
      'authorAvatar': serializer.toJson<String?>(authorAvatar),
      'notesJson': serializer.toJson<String>(notesJson),
      'etag': serializer.toJson<String?>(etag),
      'lastModified': serializer.toJson<String?>(lastModified),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'lastFetchAt': serializer.toJson<DateTime?>(lastFetchAt),
      'lastSuccessAt': serializer.toJson<DateTime?>(lastSuccessAt),
      'lastChangeAt': serializer.toJson<DateTime?>(lastChangeAt),
      'lastError': serializer.toJson<String?>(lastError),
      'lastErrorMessage': serializer.toJson<String?>(lastErrorMessage),
      'failureCount': serializer.toJson<int>(failureCount),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'unsupportedByAppVersion': serializer.toJson<String?>(
        unsupportedByAppVersion,
      ),
      'listId': serializer.toJson<int?>(listId),
    };
  }

  Feed copyWith({
    int? id,
    String? url,
    bool? followed,
    Value<String?> versionText = const Value.absent(),
    Value<String?> support = const Value.absent(),
    String? title,
    Value<String?> description = const Value.absent(),
    Value<String?> iconUrl = const Value.absent(),
    Value<String?> homePageUrl = const Value.absent(),
    Value<String?> language = const Value.absent(),
    Value<String?> authorName = const Value.absent(),
    Value<String?> authorUrl = const Value.absent(),
    Value<String?> authorAvatar = const Value.absent(),
    String? notesJson,
    Value<String?> etag = const Value.absent(),
    Value<String?> lastModified = const Value.absent(),
    DateTime? addedAt,
    Value<DateTime?> lastFetchAt = const Value.absent(),
    Value<DateTime?> lastSuccessAt = const Value.absent(),
    Value<DateTime?> lastChangeAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    Value<String?> lastErrorMessage = const Value.absent(),
    int? failureCount,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> unsupportedByAppVersion = const Value.absent(),
    Value<int?> listId = const Value.absent(),
  }) => Feed(
    id: id ?? this.id,
    url: url ?? this.url,
    followed: followed ?? this.followed,
    versionText: versionText.present ? versionText.value : this.versionText,
    support: support.present ? support.value : this.support,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    iconUrl: iconUrl.present ? iconUrl.value : this.iconUrl,
    homePageUrl: homePageUrl.present ? homePageUrl.value : this.homePageUrl,
    language: language.present ? language.value : this.language,
    authorName: authorName.present ? authorName.value : this.authorName,
    authorUrl: authorUrl.present ? authorUrl.value : this.authorUrl,
    authorAvatar: authorAvatar.present ? authorAvatar.value : this.authorAvatar,
    notesJson: notesJson ?? this.notesJson,
    etag: etag.present ? etag.value : this.etag,
    lastModified: lastModified.present ? lastModified.value : this.lastModified,
    addedAt: addedAt ?? this.addedAt,
    lastFetchAt: lastFetchAt.present ? lastFetchAt.value : this.lastFetchAt,
    lastSuccessAt: lastSuccessAt.present
        ? lastSuccessAt.value
        : this.lastSuccessAt,
    lastChangeAt: lastChangeAt.present ? lastChangeAt.value : this.lastChangeAt,
    lastError: lastError.present ? lastError.value : this.lastError,
    lastErrorMessage: lastErrorMessage.present
        ? lastErrorMessage.value
        : this.lastErrorMessage,
    failureCount: failureCount ?? this.failureCount,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    unsupportedByAppVersion: unsupportedByAppVersion.present
        ? unsupportedByAppVersion.value
        : this.unsupportedByAppVersion,
    listId: listId.present ? listId.value : this.listId,
  );
  Feed copyWithCompanion(FeedsCompanion data) {
    return Feed(
      id: data.id.present ? data.id.value : this.id,
      url: data.url.present ? data.url.value : this.url,
      followed: data.followed.present ? data.followed.value : this.followed,
      versionText: data.versionText.present
          ? data.versionText.value
          : this.versionText,
      support: data.support.present ? data.support.value : this.support,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      iconUrl: data.iconUrl.present ? data.iconUrl.value : this.iconUrl,
      homePageUrl: data.homePageUrl.present
          ? data.homePageUrl.value
          : this.homePageUrl,
      language: data.language.present ? data.language.value : this.language,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      authorUrl: data.authorUrl.present ? data.authorUrl.value : this.authorUrl,
      authorAvatar: data.authorAvatar.present
          ? data.authorAvatar.value
          : this.authorAvatar,
      notesJson: data.notesJson.present ? data.notesJson.value : this.notesJson,
      etag: data.etag.present ? data.etag.value : this.etag,
      lastModified: data.lastModified.present
          ? data.lastModified.value
          : this.lastModified,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      lastFetchAt: data.lastFetchAt.present
          ? data.lastFetchAt.value
          : this.lastFetchAt,
      lastSuccessAt: data.lastSuccessAt.present
          ? data.lastSuccessAt.value
          : this.lastSuccessAt,
      lastChangeAt: data.lastChangeAt.present
          ? data.lastChangeAt.value
          : this.lastChangeAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      lastErrorMessage: data.lastErrorMessage.present
          ? data.lastErrorMessage.value
          : this.lastErrorMessage,
      failureCount: data.failureCount.present
          ? data.failureCount.value
          : this.failureCount,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      unsupportedByAppVersion: data.unsupportedByAppVersion.present
          ? data.unsupportedByAppVersion.value
          : this.unsupportedByAppVersion,
      listId: data.listId.present ? data.listId.value : this.listId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Feed(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('followed: $followed, ')
          ..write('versionText: $versionText, ')
          ..write('support: $support, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('iconUrl: $iconUrl, ')
          ..write('homePageUrl: $homePageUrl, ')
          ..write('language: $language, ')
          ..write('authorName: $authorName, ')
          ..write('authorUrl: $authorUrl, ')
          ..write('authorAvatar: $authorAvatar, ')
          ..write('notesJson: $notesJson, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastFetchAt: $lastFetchAt, ')
          ..write('lastSuccessAt: $lastSuccessAt, ')
          ..write('lastChangeAt: $lastChangeAt, ')
          ..write('lastError: $lastError, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('failureCount: $failureCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('unsupportedByAppVersion: $unsupportedByAppVersion, ')
          ..write('listId: $listId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    url,
    followed,
    versionText,
    support,
    title,
    description,
    iconUrl,
    homePageUrl,
    language,
    authorName,
    authorUrl,
    authorAvatar,
    notesJson,
    etag,
    lastModified,
    addedAt,
    lastFetchAt,
    lastSuccessAt,
    lastChangeAt,
    lastError,
    lastErrorMessage,
    failureCount,
    nextAttemptAt,
    unsupportedByAppVersion,
    listId,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Feed &&
          other.id == this.id &&
          other.url == this.url &&
          other.followed == this.followed &&
          other.versionText == this.versionText &&
          other.support == this.support &&
          other.title == this.title &&
          other.description == this.description &&
          other.iconUrl == this.iconUrl &&
          other.homePageUrl == this.homePageUrl &&
          other.language == this.language &&
          other.authorName == this.authorName &&
          other.authorUrl == this.authorUrl &&
          other.authorAvatar == this.authorAvatar &&
          other.notesJson == this.notesJson &&
          other.etag == this.etag &&
          other.lastModified == this.lastModified &&
          other.addedAt == this.addedAt &&
          other.lastFetchAt == this.lastFetchAt &&
          other.lastSuccessAt == this.lastSuccessAt &&
          other.lastChangeAt == this.lastChangeAt &&
          other.lastError == this.lastError &&
          other.lastErrorMessage == this.lastErrorMessage &&
          other.failureCount == this.failureCount &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.unsupportedByAppVersion == this.unsupportedByAppVersion &&
          other.listId == this.listId);
}

class FeedsCompanion extends UpdateCompanion<Feed> {
  final Value<int> id;
  final Value<String> url;
  final Value<bool> followed;
  final Value<String?> versionText;
  final Value<String?> support;
  final Value<String> title;
  final Value<String?> description;
  final Value<String?> iconUrl;
  final Value<String?> homePageUrl;
  final Value<String?> language;
  final Value<String?> authorName;
  final Value<String?> authorUrl;
  final Value<String?> authorAvatar;
  final Value<String> notesJson;
  final Value<String?> etag;
  final Value<String?> lastModified;
  final Value<DateTime> addedAt;
  final Value<DateTime?> lastFetchAt;
  final Value<DateTime?> lastSuccessAt;
  final Value<DateTime?> lastChangeAt;
  final Value<String?> lastError;
  final Value<String?> lastErrorMessage;
  final Value<int> failureCount;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> unsupportedByAppVersion;
  final Value<int?> listId;
  const FeedsCompanion({
    this.id = const Value.absent(),
    this.url = const Value.absent(),
    this.followed = const Value.absent(),
    this.versionText = const Value.absent(),
    this.support = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.iconUrl = const Value.absent(),
    this.homePageUrl = const Value.absent(),
    this.language = const Value.absent(),
    this.authorName = const Value.absent(),
    this.authorUrl = const Value.absent(),
    this.authorAvatar = const Value.absent(),
    this.notesJson = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.lastFetchAt = const Value.absent(),
    this.lastSuccessAt = const Value.absent(),
    this.lastChangeAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.failureCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.unsupportedByAppVersion = const Value.absent(),
    this.listId = const Value.absent(),
  });
  FeedsCompanion.insert({
    this.id = const Value.absent(),
    required String url,
    this.followed = const Value.absent(),
    this.versionText = const Value.absent(),
    this.support = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.iconUrl = const Value.absent(),
    this.homePageUrl = const Value.absent(),
    this.language = const Value.absent(),
    this.authorName = const Value.absent(),
    this.authorUrl = const Value.absent(),
    this.authorAvatar = const Value.absent(),
    this.notesJson = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    required DateTime addedAt,
    this.lastFetchAt = const Value.absent(),
    this.lastSuccessAt = const Value.absent(),
    this.lastChangeAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.failureCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.unsupportedByAppVersion = const Value.absent(),
    this.listId = const Value.absent(),
  }) : url = Value(url),
       addedAt = Value(addedAt);
  static Insertable<Feed> custom({
    Expression<int>? id,
    Expression<String>? url,
    Expression<bool>? followed,
    Expression<String>? versionText,
    Expression<String>? support,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? iconUrl,
    Expression<String>? homePageUrl,
    Expression<String>? language,
    Expression<String>? authorName,
    Expression<String>? authorUrl,
    Expression<String>? authorAvatar,
    Expression<String>? notesJson,
    Expression<String>? etag,
    Expression<String>? lastModified,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? lastFetchAt,
    Expression<DateTime>? lastSuccessAt,
    Expression<DateTime>? lastChangeAt,
    Expression<String>? lastError,
    Expression<String>? lastErrorMessage,
    Expression<int>? failureCount,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? unsupportedByAppVersion,
    Expression<int>? listId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (url != null) 'url': url,
      if (followed != null) 'followed': followed,
      if (versionText != null) 'version_text': versionText,
      if (support != null) 'support': support,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (iconUrl != null) 'icon_url': iconUrl,
      if (homePageUrl != null) 'home_page_url': homePageUrl,
      if (language != null) 'language': language,
      if (authorName != null) 'author_name': authorName,
      if (authorUrl != null) 'author_url': authorUrl,
      if (authorAvatar != null) 'author_avatar': authorAvatar,
      if (notesJson != null) 'notes_json': notesJson,
      if (etag != null) 'etag': etag,
      if (lastModified != null) 'last_modified': lastModified,
      if (addedAt != null) 'added_at': addedAt,
      if (lastFetchAt != null) 'last_fetch_at': lastFetchAt,
      if (lastSuccessAt != null) 'last_success_at': lastSuccessAt,
      if (lastChangeAt != null) 'last_change_at': lastChangeAt,
      if (lastError != null) 'last_error': lastError,
      if (lastErrorMessage != null) 'last_error_message': lastErrorMessage,
      if (failureCount != null) 'failure_count': failureCount,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (unsupportedByAppVersion != null)
        'unsupported_by_app_version': unsupportedByAppVersion,
      if (listId != null) 'list_id': listId,
    });
  }

  FeedsCompanion copyWith({
    Value<int>? id,
    Value<String>? url,
    Value<bool>? followed,
    Value<String?>? versionText,
    Value<String?>? support,
    Value<String>? title,
    Value<String?>? description,
    Value<String?>? iconUrl,
    Value<String?>? homePageUrl,
    Value<String?>? language,
    Value<String?>? authorName,
    Value<String?>? authorUrl,
    Value<String?>? authorAvatar,
    Value<String>? notesJson,
    Value<String?>? etag,
    Value<String?>? lastModified,
    Value<DateTime>? addedAt,
    Value<DateTime?>? lastFetchAt,
    Value<DateTime?>? lastSuccessAt,
    Value<DateTime?>? lastChangeAt,
    Value<String?>? lastError,
    Value<String?>? lastErrorMessage,
    Value<int>? failureCount,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? unsupportedByAppVersion,
    Value<int?>? listId,
  }) {
    return FeedsCompanion(
      id: id ?? this.id,
      url: url ?? this.url,
      followed: followed ?? this.followed,
      versionText: versionText ?? this.versionText,
      support: support ?? this.support,
      title: title ?? this.title,
      description: description ?? this.description,
      iconUrl: iconUrl ?? this.iconUrl,
      homePageUrl: homePageUrl ?? this.homePageUrl,
      language: language ?? this.language,
      authorName: authorName ?? this.authorName,
      authorUrl: authorUrl ?? this.authorUrl,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      notesJson: notesJson ?? this.notesJson,
      etag: etag ?? this.etag,
      lastModified: lastModified ?? this.lastModified,
      addedAt: addedAt ?? this.addedAt,
      lastFetchAt: lastFetchAt ?? this.lastFetchAt,
      lastSuccessAt: lastSuccessAt ?? this.lastSuccessAt,
      lastChangeAt: lastChangeAt ?? this.lastChangeAt,
      lastError: lastError ?? this.lastError,
      lastErrorMessage: lastErrorMessage ?? this.lastErrorMessage,
      failureCount: failureCount ?? this.failureCount,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      unsupportedByAppVersion:
          unsupportedByAppVersion ?? this.unsupportedByAppVersion,
      listId: listId ?? this.listId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (followed.present) {
      map['followed'] = Variable<bool>(followed.value);
    }
    if (versionText.present) {
      map['version_text'] = Variable<String>(versionText.value);
    }
    if (support.present) {
      map['support'] = Variable<String>(support.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (iconUrl.present) {
      map['icon_url'] = Variable<String>(iconUrl.value);
    }
    if (homePageUrl.present) {
      map['home_page_url'] = Variable<String>(homePageUrl.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (authorUrl.present) {
      map['author_url'] = Variable<String>(authorUrl.value);
    }
    if (authorAvatar.present) {
      map['author_avatar'] = Variable<String>(authorAvatar.value);
    }
    if (notesJson.present) {
      map['notes_json'] = Variable<String>(notesJson.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (lastModified.present) {
      map['last_modified'] = Variable<String>(lastModified.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (lastFetchAt.present) {
      map['last_fetch_at'] = Variable<DateTime>(lastFetchAt.value);
    }
    if (lastSuccessAt.present) {
      map['last_success_at'] = Variable<DateTime>(lastSuccessAt.value);
    }
    if (lastChangeAt.present) {
      map['last_change_at'] = Variable<DateTime>(lastChangeAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (lastErrorMessage.present) {
      map['last_error_message'] = Variable<String>(lastErrorMessage.value);
    }
    if (failureCount.present) {
      map['failure_count'] = Variable<int>(failureCount.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (unsupportedByAppVersion.present) {
      map['unsupported_by_app_version'] = Variable<String>(
        unsupportedByAppVersion.value,
      );
    }
    if (listId.present) {
      map['list_id'] = Variable<int>(listId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedsCompanion(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('followed: $followed, ')
          ..write('versionText: $versionText, ')
          ..write('support: $support, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('iconUrl: $iconUrl, ')
          ..write('homePageUrl: $homePageUrl, ')
          ..write('language: $language, ')
          ..write('authorName: $authorName, ')
          ..write('authorUrl: $authorUrl, ')
          ..write('authorAvatar: $authorAvatar, ')
          ..write('notesJson: $notesJson, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastFetchAt: $lastFetchAt, ')
          ..write('lastSuccessAt: $lastSuccessAt, ')
          ..write('lastChangeAt: $lastChangeAt, ')
          ..write('lastError: $lastError, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('failureCount: $failureCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('unsupportedByAppVersion: $unsupportedByAppVersion, ')
          ..write('listId: $listId')
          ..write(')'))
        .toString();
  }
}

class $FeedKeysTable extends FeedKeys with TableInfo<$FeedKeysTable, FeedKey> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedKeysTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _feedIdMeta = const VerificationMeta('feedId');
  @override
  late final GeneratedColumn<int> feedId = GeneratedColumn<int>(
    'feed_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES feeds (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<KeyStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<KeyStatus>($FeedKeysTable.$converterstatus);
  static const VerificationMeta _firstSeenAtMeta = const VerificationMeta(
    'firstSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> firstSeenAt = GeneratedColumn<DateTime>(
    'first_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeenAt = GeneratedColumn<DateTime>(
    'last_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    feedId,
    key,
    status,
    firstSeenAt,
    lastSeenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feed_keys';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeedKey> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('feed_id')) {
      context.handle(
        _feedIdMeta,
        feedId.isAcceptableOrUnknown(data['feed_id']!, _feedIdMeta),
      );
    } else if (isInserting) {
      context.missing(_feedIdMeta);
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('first_seen_at')) {
      context.handle(
        _firstSeenAtMeta,
        firstSeenAt.isAcceptableOrUnknown(
          data['first_seen_at']!,
          _firstSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstSeenAtMeta);
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSeenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {feedId, key},
  ];
  @override
  FeedKey map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedKey(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      feedId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}feed_id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      status: $FeedKeysTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      firstSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_seen_at'],
      )!,
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen_at'],
      )!,
    );
  }

  @override
  $FeedKeysTable createAlias(String alias) {
    return $FeedKeysTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<KeyStatus, String, String> $converterstatus =
      const EnumNameConverter<KeyStatus>(KeyStatus.values);
}

class FeedKey extends DataClass implements Insertable<FeedKey> {
  final int id;
  final int feedId;

  /// `ed25519:<base64>`, as `Ed25519PublicKey.encoded` writes it.
  final String key;
  final KeyStatus status;
  final DateTime firstSeenAt;
  final DateTime lastSeenAt;
  const FeedKey({
    required this.id,
    required this.feedId,
    required this.key,
    required this.status,
    required this.firstSeenAt,
    required this.lastSeenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['feed_id'] = Variable<int>(feedId);
    map['key'] = Variable<String>(key);
    {
      map['status'] = Variable<String>(
        $FeedKeysTable.$converterstatus.toSql(status),
      );
    }
    map['first_seen_at'] = Variable<DateTime>(firstSeenAt);
    map['last_seen_at'] = Variable<DateTime>(lastSeenAt);
    return map;
  }

  FeedKeysCompanion toCompanion(bool nullToAbsent) {
    return FeedKeysCompanion(
      id: Value(id),
      feedId: Value(feedId),
      key: Value(key),
      status: Value(status),
      firstSeenAt: Value(firstSeenAt),
      lastSeenAt: Value(lastSeenAt),
    );
  }

  factory FeedKey.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedKey(
      id: serializer.fromJson<int>(json['id']),
      feedId: serializer.fromJson<int>(json['feedId']),
      key: serializer.fromJson<String>(json['key']),
      status: $FeedKeysTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      firstSeenAt: serializer.fromJson<DateTime>(json['firstSeenAt']),
      lastSeenAt: serializer.fromJson<DateTime>(json['lastSeenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'feedId': serializer.toJson<int>(feedId),
      'key': serializer.toJson<String>(key),
      'status': serializer.toJson<String>(
        $FeedKeysTable.$converterstatus.toJson(status),
      ),
      'firstSeenAt': serializer.toJson<DateTime>(firstSeenAt),
      'lastSeenAt': serializer.toJson<DateTime>(lastSeenAt),
    };
  }

  FeedKey copyWith({
    int? id,
    int? feedId,
    String? key,
    KeyStatus? status,
    DateTime? firstSeenAt,
    DateTime? lastSeenAt,
  }) => FeedKey(
    id: id ?? this.id,
    feedId: feedId ?? this.feedId,
    key: key ?? this.key,
    status: status ?? this.status,
    firstSeenAt: firstSeenAt ?? this.firstSeenAt,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
  );
  FeedKey copyWithCompanion(FeedKeysCompanion data) {
    return FeedKey(
      id: data.id.present ? data.id.value : this.id,
      feedId: data.feedId.present ? data.feedId.value : this.feedId,
      key: data.key.present ? data.key.value : this.key,
      status: data.status.present ? data.status.value : this.status,
      firstSeenAt: data.firstSeenAt.present
          ? data.firstSeenAt.value
          : this.firstSeenAt,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedKey(')
          ..write('id: $id, ')
          ..write('feedId: $feedId, ')
          ..write('key: $key, ')
          ..write('status: $status, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastSeenAt: $lastSeenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, feedId, key, status, firstSeenAt, lastSeenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedKey &&
          other.id == this.id &&
          other.feedId == this.feedId &&
          other.key == this.key &&
          other.status == this.status &&
          other.firstSeenAt == this.firstSeenAt &&
          other.lastSeenAt == this.lastSeenAt);
}

class FeedKeysCompanion extends UpdateCompanion<FeedKey> {
  final Value<int> id;
  final Value<int> feedId;
  final Value<String> key;
  final Value<KeyStatus> status;
  final Value<DateTime> firstSeenAt;
  final Value<DateTime> lastSeenAt;
  const FeedKeysCompanion({
    this.id = const Value.absent(),
    this.feedId = const Value.absent(),
    this.key = const Value.absent(),
    this.status = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
  });
  FeedKeysCompanion.insert({
    this.id = const Value.absent(),
    required int feedId,
    required String key,
    required KeyStatus status,
    required DateTime firstSeenAt,
    required DateTime lastSeenAt,
  }) : feedId = Value(feedId),
       key = Value(key),
       status = Value(status),
       firstSeenAt = Value(firstSeenAt),
       lastSeenAt = Value(lastSeenAt);
  static Insertable<FeedKey> custom({
    Expression<int>? id,
    Expression<int>? feedId,
    Expression<String>? key,
    Expression<String>? status,
    Expression<DateTime>? firstSeenAt,
    Expression<DateTime>? lastSeenAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (feedId != null) 'feed_id': feedId,
      if (key != null) 'key': key,
      if (status != null) 'status': status,
      if (firstSeenAt != null) 'first_seen_at': firstSeenAt,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
    });
  }

  FeedKeysCompanion copyWith({
    Value<int>? id,
    Value<int>? feedId,
    Value<String>? key,
    Value<KeyStatus>? status,
    Value<DateTime>? firstSeenAt,
    Value<DateTime>? lastSeenAt,
  }) {
    return FeedKeysCompanion(
      id: id ?? this.id,
      feedId: feedId ?? this.feedId,
      key: key ?? this.key,
      status: status ?? this.status,
      firstSeenAt: firstSeenAt ?? this.firstSeenAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (feedId.present) {
      map['feed_id'] = Variable<int>(feedId.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $FeedKeysTable.$converterstatus.toSql(status.value),
      );
    }
    if (firstSeenAt.present) {
      map['first_seen_at'] = Variable<DateTime>(firstSeenAt.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<DateTime>(lastSeenAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedKeysCompanion(')
          ..write('id: $id, ')
          ..write('feedId: $feedId, ')
          ..write('key: $key, ')
          ..write('status: $status, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastSeenAt: $lastSeenAt')
          ..write(')'))
        .toString();
  }
}

class $ItemsTable extends Items with TableInfo<$ItemsTable, Item> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _feedIdMeta = const VerificationMeta('feedId');
  @override
  late final GeneratedColumn<int> feedId = GeneratedColumn<int>(
    'feed_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES feeds (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentTextMeta = const VerificationMeta(
    'contentText',
  );
  @override
  late final GeneratedColumn<String> contentText = GeneratedColumn<String>(
    'content_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentHtmlMeta = const VerificationMeta(
    'contentHtml',
  );
  @override
  late final GeneratedColumn<String> contentHtml = GeneratedColumn<String>(
    'content_html',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentMarkdownMeta = const VerificationMeta(
    'contentMarkdown',
  );
  @override
  late final GeneratedColumn<String> contentMarkdown = GeneratedColumn<String>(
    'content_markdown',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _datePublishedMeta = const VerificationMeta(
    'datePublished',
  );
  @override
  late final GeneratedColumn<String> datePublished = GeneratedColumn<String>(
    'date_published',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publishedMeta = const VerificationMeta(
    'published',
  );
  @override
  late final GeneratedColumn<DateTime> published = GeneratedColumn<DateTime>(
    'published',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modifiedMeta = const VerificationMeta(
    'modified',
  );
  @override
  late final GeneratedColumn<DateTime> modified = GeneratedColumn<DateTime>(
    'modified',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorKeyMeta = const VerificationMeta(
    'authorKey',
  );
  @override
  late final GeneratedColumn<String> authorKey = GeneratedColumn<String>(
    'author_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorUrlMeta = const VerificationMeta(
    'authorUrl',
  );
  @override
  late final GeneratedColumn<String> authorUrl = GeneratedColumn<String>(
    'author_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorAvatarMeta = const VerificationMeta(
    'authorAvatar',
  );
  @override
  late final GeneratedColumn<String> authorAvatar = GeneratedColumn<String>(
    'author_avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _inReplyToMeta = const VerificationMeta(
    'inReplyTo',
  );
  @override
  late final GeneratedColumn<String> inReplyTo = GeneratedColumn<String>(
    'in_reply_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _attachmentsJsonMeta = const VerificationMeta(
    'attachmentsJson',
  );
  @override
  late final GeneratedColumn<String> attachmentsJson = GeneratedColumn<String>(
    'attachments_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _interactionsJsonMeta = const VerificationMeta(
    'interactionsJson',
  );
  @override
  late final GeneratedColumn<String> interactionsJson = GeneratedColumn<String>(
    'interactions_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawMeta = const VerificationMeta('raw');
  @override
  late final GeneratedColumn<String> raw = GeneratedColumn<String>(
    'raw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _signatureMeta = const VerificationMeta(
    'signature',
  );
  @override
  late final GeneratedColumn<String> signature = GeneratedColumn<String>(
    'signature',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SignatureStatus, String>
  signatureStatus = GeneratedColumn<String>(
    'signature_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<SignatureStatus>($ItemsTable.$convertersignatureStatus);
  static const VerificationMeta _signedByMeta = const VerificationMeta(
    'signedBy',
  );
  @override
  late final GeneratedColumn<String> signedBy = GeneratedColumn<String>(
    'signed_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keyFromItemMeta = const VerificationMeta(
    'keyFromItem',
  );
  @override
  late final GeneratedColumn<bool> keyFromItem = GeneratedColumn<bool>(
    'key_from_item',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("key_from_item" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _checkProblemMeta = const VerificationMeta(
    'checkProblem',
  );
  @override
  late final GeneratedColumn<String> checkProblem = GeneratedColumn<String>(
    'check_problem',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readMeta = const VerificationMeta('read');
  @override
  late final GeneratedColumn<bool> read = GeneratedColumn<bool>(
    'read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _starredMeta = const VerificationMeta(
    'starred',
  );
  @override
  late final GeneratedColumn<bool> starred = GeneratedColumn<bool>(
    'starred',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("starred" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _removedByPublisherMeta =
      const VerificationMeta('removedByPublisher');
  @override
  late final GeneratedColumn<bool> removedByPublisher = GeneratedColumn<bool>(
    'removed_by_publisher',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("removed_by_publisher" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _firstSeenAtMeta = const VerificationMeta(
    'firstSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> firstSeenAt = GeneratedColumn<DateTime>(
    'first_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    feedId,
    itemId,
    guid,
    url,
    title,
    summary,
    contentText,
    contentHtml,
    contentMarkdown,
    datePublished,
    published,
    modified,
    authorName,
    authorKey,
    authorUrl,
    authorAvatar,
    inReplyTo,
    tagsJson,
    attachmentsJson,
    interactionsJson,
    raw,
    signature,
    signatureStatus,
    signedBy,
    keyFromItem,
    checkProblem,
    read,
    starred,
    removedByPublisher,
    firstSeenAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(
    Insertable<Item> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('feed_id')) {
      context.handle(
        _feedIdMeta,
        feedId.isAcceptableOrUnknown(data['feed_id']!, _feedIdMeta),
      );
    } else if (isInserting) {
      context.missing(_feedIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('content_text')) {
      context.handle(
        _contentTextMeta,
        contentText.isAcceptableOrUnknown(
          data['content_text']!,
          _contentTextMeta,
        ),
      );
    }
    if (data.containsKey('content_html')) {
      context.handle(
        _contentHtmlMeta,
        contentHtml.isAcceptableOrUnknown(
          data['content_html']!,
          _contentHtmlMeta,
        ),
      );
    }
    if (data.containsKey('content_markdown')) {
      context.handle(
        _contentMarkdownMeta,
        contentMarkdown.isAcceptableOrUnknown(
          data['content_markdown']!,
          _contentMarkdownMeta,
        ),
      );
    }
    if (data.containsKey('date_published')) {
      context.handle(
        _datePublishedMeta,
        datePublished.isAcceptableOrUnknown(
          data['date_published']!,
          _datePublishedMeta,
        ),
      );
    }
    if (data.containsKey('published')) {
      context.handle(
        _publishedMeta,
        published.isAcceptableOrUnknown(data['published']!, _publishedMeta),
      );
    }
    if (data.containsKey('modified')) {
      context.handle(
        _modifiedMeta,
        modified.isAcceptableOrUnknown(data['modified']!, _modifiedMeta),
      );
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    }
    if (data.containsKey('author_key')) {
      context.handle(
        _authorKeyMeta,
        authorKey.isAcceptableOrUnknown(data['author_key']!, _authorKeyMeta),
      );
    }
    if (data.containsKey('author_url')) {
      context.handle(
        _authorUrlMeta,
        authorUrl.isAcceptableOrUnknown(data['author_url']!, _authorUrlMeta),
      );
    }
    if (data.containsKey('author_avatar')) {
      context.handle(
        _authorAvatarMeta,
        authorAvatar.isAcceptableOrUnknown(
          data['author_avatar']!,
          _authorAvatarMeta,
        ),
      );
    }
    if (data.containsKey('in_reply_to')) {
      context.handle(
        _inReplyToMeta,
        inReplyTo.isAcceptableOrUnknown(data['in_reply_to']!, _inReplyToMeta),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('attachments_json')) {
      context.handle(
        _attachmentsJsonMeta,
        attachmentsJson.isAcceptableOrUnknown(
          data['attachments_json']!,
          _attachmentsJsonMeta,
        ),
      );
    }
    if (data.containsKey('interactions_json')) {
      context.handle(
        _interactionsJsonMeta,
        interactionsJson.isAcceptableOrUnknown(
          data['interactions_json']!,
          _interactionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('raw')) {
      context.handle(
        _rawMeta,
        raw.isAcceptableOrUnknown(data['raw']!, _rawMeta),
      );
    } else if (isInserting) {
      context.missing(_rawMeta);
    }
    if (data.containsKey('signature')) {
      context.handle(
        _signatureMeta,
        signature.isAcceptableOrUnknown(data['signature']!, _signatureMeta),
      );
    }
    if (data.containsKey('signed_by')) {
      context.handle(
        _signedByMeta,
        signedBy.isAcceptableOrUnknown(data['signed_by']!, _signedByMeta),
      );
    }
    if (data.containsKey('key_from_item')) {
      context.handle(
        _keyFromItemMeta,
        keyFromItem.isAcceptableOrUnknown(
          data['key_from_item']!,
          _keyFromItemMeta,
        ),
      );
    }
    if (data.containsKey('check_problem')) {
      context.handle(
        _checkProblemMeta,
        checkProblem.isAcceptableOrUnknown(
          data['check_problem']!,
          _checkProblemMeta,
        ),
      );
    }
    if (data.containsKey('read')) {
      context.handle(
        _readMeta,
        read.isAcceptableOrUnknown(data['read']!, _readMeta),
      );
    }
    if (data.containsKey('starred')) {
      context.handle(
        _starredMeta,
        starred.isAcceptableOrUnknown(data['starred']!, _starredMeta),
      );
    }
    if (data.containsKey('removed_by_publisher')) {
      context.handle(
        _removedByPublisherMeta,
        removedByPublisher.isAcceptableOrUnknown(
          data['removed_by_publisher']!,
          _removedByPublisherMeta,
        ),
      );
    }
    if (data.containsKey('first_seen_at')) {
      context.handle(
        _firstSeenAtMeta,
        firstSeenAt.isAcceptableOrUnknown(
          data['first_seen_at']!,
          _firstSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstSeenAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {feedId, itemId},
  ];
  @override
  Item map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Item(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      feedId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}feed_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      ),
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      ),
      contentText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_text'],
      ),
      contentHtml: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_html'],
      ),
      contentMarkdown: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_markdown'],
      ),
      datePublished: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_published'],
      ),
      published: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}published'],
      ),
      modified: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified'],
      ),
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      ),
      authorKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_key'],
      ),
      authorUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_url'],
      ),
      authorAvatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_avatar'],
      ),
      inReplyTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}in_reply_to'],
      ),
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      attachmentsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachments_json'],
      )!,
      interactionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interactions_json'],
      ),
      raw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw'],
      )!,
      signature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signature'],
      ),
      signatureStatus: $ItemsTable.$convertersignatureStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}signature_status'],
        )!,
      ),
      signedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signed_by'],
      ),
      keyFromItem: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}key_from_item'],
      )!,
      checkProblem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_problem'],
      ),
      read: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}read'],
      )!,
      starred: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}starred'],
      )!,
      removedByPublisher: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}removed_by_publisher'],
      )!,
      firstSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_seen_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SignatureStatus, String, String>
  $convertersignatureStatus = const EnumNameConverter<SignatureStatus>(
    SignatureStatus.values,
  );
}

class Item extends DataClass implements Insertable<Item> {
  final int id;
  final int feedId;

  /// The item's Ansybl `id`: items are matched by it across refreshes (F4).
  final String itemId;

  /// In a 1.1 feed, the item's place in the chain: what redactions name
  /// (ANSYBL-CORE §3.4). `null` for a 1.0 item. A 1.1 item is signed whole,
  /// so none of its fields is "not covered by the signature" (D41).
  final String? guid;
  final String? url;
  final String? title;
  final String? summary;
  final String? contentText;
  final String? contentHtml;
  final String? contentMarkdown;
  final String? datePublished;
  final DateTime? published;
  final DateTime? modified;

  /// The item's own author, if it carries one (D12).
  final String? authorName;
  final String? authorKey;
  final String? authorUrl;
  final String? authorAvatar;
  final String? inReplyTo;
  final String tagsJson;
  final String attachmentsJson;
  final String? interactionsJson;

  /// The item as published, so a later FTL can read and check it again.
  final String raw;

  /// `signature` as written: when it changes, the signed content changed,
  /// and the item becomes unread again (F4).
  final String? signature;

  /// The check: status, the key it was checked against, whether that key
  /// came from the item itself, and why it couldn't be checked. The label
  /// (verified, unknown key, ...) is computed from these and the keys of
  /// followed feeds (D12), never stored.
  final SignatureStatus signatureStatus;
  final String? signedBy;
  final bool keyFromItem;
  final String? checkProblem;
  final bool read;
  final bool starred;

  /// Hidden by a 1.1 redaction (Phase 6).
  final bool removedByPublisher;
  final DateTime firstSeenAt;
  final DateTime updatedAt;
  const Item({
    required this.id,
    required this.feedId,
    required this.itemId,
    this.guid,
    this.url,
    this.title,
    this.summary,
    this.contentText,
    this.contentHtml,
    this.contentMarkdown,
    this.datePublished,
    this.published,
    this.modified,
    this.authorName,
    this.authorKey,
    this.authorUrl,
    this.authorAvatar,
    this.inReplyTo,
    required this.tagsJson,
    required this.attachmentsJson,
    this.interactionsJson,
    required this.raw,
    this.signature,
    required this.signatureStatus,
    this.signedBy,
    required this.keyFromItem,
    this.checkProblem,
    required this.read,
    required this.starred,
    required this.removedByPublisher,
    required this.firstSeenAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['feed_id'] = Variable<int>(feedId);
    map['item_id'] = Variable<String>(itemId);
    if (!nullToAbsent || guid != null) {
      map['guid'] = Variable<String>(guid);
    }
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || summary != null) {
      map['summary'] = Variable<String>(summary);
    }
    if (!nullToAbsent || contentText != null) {
      map['content_text'] = Variable<String>(contentText);
    }
    if (!nullToAbsent || contentHtml != null) {
      map['content_html'] = Variable<String>(contentHtml);
    }
    if (!nullToAbsent || contentMarkdown != null) {
      map['content_markdown'] = Variable<String>(contentMarkdown);
    }
    if (!nullToAbsent || datePublished != null) {
      map['date_published'] = Variable<String>(datePublished);
    }
    if (!nullToAbsent || published != null) {
      map['published'] = Variable<DateTime>(published);
    }
    if (!nullToAbsent || modified != null) {
      map['modified'] = Variable<DateTime>(modified);
    }
    if (!nullToAbsent || authorName != null) {
      map['author_name'] = Variable<String>(authorName);
    }
    if (!nullToAbsent || authorKey != null) {
      map['author_key'] = Variable<String>(authorKey);
    }
    if (!nullToAbsent || authorUrl != null) {
      map['author_url'] = Variable<String>(authorUrl);
    }
    if (!nullToAbsent || authorAvatar != null) {
      map['author_avatar'] = Variable<String>(authorAvatar);
    }
    if (!nullToAbsent || inReplyTo != null) {
      map['in_reply_to'] = Variable<String>(inReplyTo);
    }
    map['tags_json'] = Variable<String>(tagsJson);
    map['attachments_json'] = Variable<String>(attachmentsJson);
    if (!nullToAbsent || interactionsJson != null) {
      map['interactions_json'] = Variable<String>(interactionsJson);
    }
    map['raw'] = Variable<String>(raw);
    if (!nullToAbsent || signature != null) {
      map['signature'] = Variable<String>(signature);
    }
    {
      map['signature_status'] = Variable<String>(
        $ItemsTable.$convertersignatureStatus.toSql(signatureStatus),
      );
    }
    if (!nullToAbsent || signedBy != null) {
      map['signed_by'] = Variable<String>(signedBy);
    }
    map['key_from_item'] = Variable<bool>(keyFromItem);
    if (!nullToAbsent || checkProblem != null) {
      map['check_problem'] = Variable<String>(checkProblem);
    }
    map['read'] = Variable<bool>(read);
    map['starred'] = Variable<bool>(starred);
    map['removed_by_publisher'] = Variable<bool>(removedByPublisher);
    map['first_seen_at'] = Variable<DateTime>(firstSeenAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      feedId: Value(feedId),
      itemId: Value(itemId),
      guid: guid == null && nullToAbsent ? const Value.absent() : Value(guid),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      summary: summary == null && nullToAbsent
          ? const Value.absent()
          : Value(summary),
      contentText: contentText == null && nullToAbsent
          ? const Value.absent()
          : Value(contentText),
      contentHtml: contentHtml == null && nullToAbsent
          ? const Value.absent()
          : Value(contentHtml),
      contentMarkdown: contentMarkdown == null && nullToAbsent
          ? const Value.absent()
          : Value(contentMarkdown),
      datePublished: datePublished == null && nullToAbsent
          ? const Value.absent()
          : Value(datePublished),
      published: published == null && nullToAbsent
          ? const Value.absent()
          : Value(published),
      modified: modified == null && nullToAbsent
          ? const Value.absent()
          : Value(modified),
      authorName: authorName == null && nullToAbsent
          ? const Value.absent()
          : Value(authorName),
      authorKey: authorKey == null && nullToAbsent
          ? const Value.absent()
          : Value(authorKey),
      authorUrl: authorUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(authorUrl),
      authorAvatar: authorAvatar == null && nullToAbsent
          ? const Value.absent()
          : Value(authorAvatar),
      inReplyTo: inReplyTo == null && nullToAbsent
          ? const Value.absent()
          : Value(inReplyTo),
      tagsJson: Value(tagsJson),
      attachmentsJson: Value(attachmentsJson),
      interactionsJson: interactionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(interactionsJson),
      raw: Value(raw),
      signature: signature == null && nullToAbsent
          ? const Value.absent()
          : Value(signature),
      signatureStatus: Value(signatureStatus),
      signedBy: signedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(signedBy),
      keyFromItem: Value(keyFromItem),
      checkProblem: checkProblem == null && nullToAbsent
          ? const Value.absent()
          : Value(checkProblem),
      read: Value(read),
      starred: Value(starred),
      removedByPublisher: Value(removedByPublisher),
      firstSeenAt: Value(firstSeenAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Item.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Item(
      id: serializer.fromJson<int>(json['id']),
      feedId: serializer.fromJson<int>(json['feedId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      guid: serializer.fromJson<String?>(json['guid']),
      url: serializer.fromJson<String?>(json['url']),
      title: serializer.fromJson<String?>(json['title']),
      summary: serializer.fromJson<String?>(json['summary']),
      contentText: serializer.fromJson<String?>(json['contentText']),
      contentHtml: serializer.fromJson<String?>(json['contentHtml']),
      contentMarkdown: serializer.fromJson<String?>(json['contentMarkdown']),
      datePublished: serializer.fromJson<String?>(json['datePublished']),
      published: serializer.fromJson<DateTime?>(json['published']),
      modified: serializer.fromJson<DateTime?>(json['modified']),
      authorName: serializer.fromJson<String?>(json['authorName']),
      authorKey: serializer.fromJson<String?>(json['authorKey']),
      authorUrl: serializer.fromJson<String?>(json['authorUrl']),
      authorAvatar: serializer.fromJson<String?>(json['authorAvatar']),
      inReplyTo: serializer.fromJson<String?>(json['inReplyTo']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      attachmentsJson: serializer.fromJson<String>(json['attachmentsJson']),
      interactionsJson: serializer.fromJson<String?>(json['interactionsJson']),
      raw: serializer.fromJson<String>(json['raw']),
      signature: serializer.fromJson<String?>(json['signature']),
      signatureStatus: $ItemsTable.$convertersignatureStatus.fromJson(
        serializer.fromJson<String>(json['signatureStatus']),
      ),
      signedBy: serializer.fromJson<String?>(json['signedBy']),
      keyFromItem: serializer.fromJson<bool>(json['keyFromItem']),
      checkProblem: serializer.fromJson<String?>(json['checkProblem']),
      read: serializer.fromJson<bool>(json['read']),
      starred: serializer.fromJson<bool>(json['starred']),
      removedByPublisher: serializer.fromJson<bool>(json['removedByPublisher']),
      firstSeenAt: serializer.fromJson<DateTime>(json['firstSeenAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'feedId': serializer.toJson<int>(feedId),
      'itemId': serializer.toJson<String>(itemId),
      'guid': serializer.toJson<String?>(guid),
      'url': serializer.toJson<String?>(url),
      'title': serializer.toJson<String?>(title),
      'summary': serializer.toJson<String?>(summary),
      'contentText': serializer.toJson<String?>(contentText),
      'contentHtml': serializer.toJson<String?>(contentHtml),
      'contentMarkdown': serializer.toJson<String?>(contentMarkdown),
      'datePublished': serializer.toJson<String?>(datePublished),
      'published': serializer.toJson<DateTime?>(published),
      'modified': serializer.toJson<DateTime?>(modified),
      'authorName': serializer.toJson<String?>(authorName),
      'authorKey': serializer.toJson<String?>(authorKey),
      'authorUrl': serializer.toJson<String?>(authorUrl),
      'authorAvatar': serializer.toJson<String?>(authorAvatar),
      'inReplyTo': serializer.toJson<String?>(inReplyTo),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'attachmentsJson': serializer.toJson<String>(attachmentsJson),
      'interactionsJson': serializer.toJson<String?>(interactionsJson),
      'raw': serializer.toJson<String>(raw),
      'signature': serializer.toJson<String?>(signature),
      'signatureStatus': serializer.toJson<String>(
        $ItemsTable.$convertersignatureStatus.toJson(signatureStatus),
      ),
      'signedBy': serializer.toJson<String?>(signedBy),
      'keyFromItem': serializer.toJson<bool>(keyFromItem),
      'checkProblem': serializer.toJson<String?>(checkProblem),
      'read': serializer.toJson<bool>(read),
      'starred': serializer.toJson<bool>(starred),
      'removedByPublisher': serializer.toJson<bool>(removedByPublisher),
      'firstSeenAt': serializer.toJson<DateTime>(firstSeenAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Item copyWith({
    int? id,
    int? feedId,
    String? itemId,
    Value<String?> guid = const Value.absent(),
    Value<String?> url = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<String?> summary = const Value.absent(),
    Value<String?> contentText = const Value.absent(),
    Value<String?> contentHtml = const Value.absent(),
    Value<String?> contentMarkdown = const Value.absent(),
    Value<String?> datePublished = const Value.absent(),
    Value<DateTime?> published = const Value.absent(),
    Value<DateTime?> modified = const Value.absent(),
    Value<String?> authorName = const Value.absent(),
    Value<String?> authorKey = const Value.absent(),
    Value<String?> authorUrl = const Value.absent(),
    Value<String?> authorAvatar = const Value.absent(),
    Value<String?> inReplyTo = const Value.absent(),
    String? tagsJson,
    String? attachmentsJson,
    Value<String?> interactionsJson = const Value.absent(),
    String? raw,
    Value<String?> signature = const Value.absent(),
    SignatureStatus? signatureStatus,
    Value<String?> signedBy = const Value.absent(),
    bool? keyFromItem,
    Value<String?> checkProblem = const Value.absent(),
    bool? read,
    bool? starred,
    bool? removedByPublisher,
    DateTime? firstSeenAt,
    DateTime? updatedAt,
  }) => Item(
    id: id ?? this.id,
    feedId: feedId ?? this.feedId,
    itemId: itemId ?? this.itemId,
    guid: guid.present ? guid.value : this.guid,
    url: url.present ? url.value : this.url,
    title: title.present ? title.value : this.title,
    summary: summary.present ? summary.value : this.summary,
    contentText: contentText.present ? contentText.value : this.contentText,
    contentHtml: contentHtml.present ? contentHtml.value : this.contentHtml,
    contentMarkdown: contentMarkdown.present
        ? contentMarkdown.value
        : this.contentMarkdown,
    datePublished: datePublished.present
        ? datePublished.value
        : this.datePublished,
    published: published.present ? published.value : this.published,
    modified: modified.present ? modified.value : this.modified,
    authorName: authorName.present ? authorName.value : this.authorName,
    authorKey: authorKey.present ? authorKey.value : this.authorKey,
    authorUrl: authorUrl.present ? authorUrl.value : this.authorUrl,
    authorAvatar: authorAvatar.present ? authorAvatar.value : this.authorAvatar,
    inReplyTo: inReplyTo.present ? inReplyTo.value : this.inReplyTo,
    tagsJson: tagsJson ?? this.tagsJson,
    attachmentsJson: attachmentsJson ?? this.attachmentsJson,
    interactionsJson: interactionsJson.present
        ? interactionsJson.value
        : this.interactionsJson,
    raw: raw ?? this.raw,
    signature: signature.present ? signature.value : this.signature,
    signatureStatus: signatureStatus ?? this.signatureStatus,
    signedBy: signedBy.present ? signedBy.value : this.signedBy,
    keyFromItem: keyFromItem ?? this.keyFromItem,
    checkProblem: checkProblem.present ? checkProblem.value : this.checkProblem,
    read: read ?? this.read,
    starred: starred ?? this.starred,
    removedByPublisher: removedByPublisher ?? this.removedByPublisher,
    firstSeenAt: firstSeenAt ?? this.firstSeenAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Item copyWithCompanion(ItemsCompanion data) {
    return Item(
      id: data.id.present ? data.id.value : this.id,
      feedId: data.feedId.present ? data.feedId.value : this.feedId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      guid: data.guid.present ? data.guid.value : this.guid,
      url: data.url.present ? data.url.value : this.url,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      contentText: data.contentText.present
          ? data.contentText.value
          : this.contentText,
      contentHtml: data.contentHtml.present
          ? data.contentHtml.value
          : this.contentHtml,
      contentMarkdown: data.contentMarkdown.present
          ? data.contentMarkdown.value
          : this.contentMarkdown,
      datePublished: data.datePublished.present
          ? data.datePublished.value
          : this.datePublished,
      published: data.published.present ? data.published.value : this.published,
      modified: data.modified.present ? data.modified.value : this.modified,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      authorKey: data.authorKey.present ? data.authorKey.value : this.authorKey,
      authorUrl: data.authorUrl.present ? data.authorUrl.value : this.authorUrl,
      authorAvatar: data.authorAvatar.present
          ? data.authorAvatar.value
          : this.authorAvatar,
      inReplyTo: data.inReplyTo.present ? data.inReplyTo.value : this.inReplyTo,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      attachmentsJson: data.attachmentsJson.present
          ? data.attachmentsJson.value
          : this.attachmentsJson,
      interactionsJson: data.interactionsJson.present
          ? data.interactionsJson.value
          : this.interactionsJson,
      raw: data.raw.present ? data.raw.value : this.raw,
      signature: data.signature.present ? data.signature.value : this.signature,
      signatureStatus: data.signatureStatus.present
          ? data.signatureStatus.value
          : this.signatureStatus,
      signedBy: data.signedBy.present ? data.signedBy.value : this.signedBy,
      keyFromItem: data.keyFromItem.present
          ? data.keyFromItem.value
          : this.keyFromItem,
      checkProblem: data.checkProblem.present
          ? data.checkProblem.value
          : this.checkProblem,
      read: data.read.present ? data.read.value : this.read,
      starred: data.starred.present ? data.starred.value : this.starred,
      removedByPublisher: data.removedByPublisher.present
          ? data.removedByPublisher.value
          : this.removedByPublisher,
      firstSeenAt: data.firstSeenAt.present
          ? data.firstSeenAt.value
          : this.firstSeenAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Item(')
          ..write('id: $id, ')
          ..write('feedId: $feedId, ')
          ..write('itemId: $itemId, ')
          ..write('guid: $guid, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('contentText: $contentText, ')
          ..write('contentHtml: $contentHtml, ')
          ..write('contentMarkdown: $contentMarkdown, ')
          ..write('datePublished: $datePublished, ')
          ..write('published: $published, ')
          ..write('modified: $modified, ')
          ..write('authorName: $authorName, ')
          ..write('authorKey: $authorKey, ')
          ..write('authorUrl: $authorUrl, ')
          ..write('authorAvatar: $authorAvatar, ')
          ..write('inReplyTo: $inReplyTo, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('attachmentsJson: $attachmentsJson, ')
          ..write('interactionsJson: $interactionsJson, ')
          ..write('raw: $raw, ')
          ..write('signature: $signature, ')
          ..write('signatureStatus: $signatureStatus, ')
          ..write('signedBy: $signedBy, ')
          ..write('keyFromItem: $keyFromItem, ')
          ..write('checkProblem: $checkProblem, ')
          ..write('read: $read, ')
          ..write('starred: $starred, ')
          ..write('removedByPublisher: $removedByPublisher, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    feedId,
    itemId,
    guid,
    url,
    title,
    summary,
    contentText,
    contentHtml,
    contentMarkdown,
    datePublished,
    published,
    modified,
    authorName,
    authorKey,
    authorUrl,
    authorAvatar,
    inReplyTo,
    tagsJson,
    attachmentsJson,
    interactionsJson,
    raw,
    signature,
    signatureStatus,
    signedBy,
    keyFromItem,
    checkProblem,
    read,
    starred,
    removedByPublisher,
    firstSeenAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Item &&
          other.id == this.id &&
          other.feedId == this.feedId &&
          other.itemId == this.itemId &&
          other.guid == this.guid &&
          other.url == this.url &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.contentText == this.contentText &&
          other.contentHtml == this.contentHtml &&
          other.contentMarkdown == this.contentMarkdown &&
          other.datePublished == this.datePublished &&
          other.published == this.published &&
          other.modified == this.modified &&
          other.authorName == this.authorName &&
          other.authorKey == this.authorKey &&
          other.authorUrl == this.authorUrl &&
          other.authorAvatar == this.authorAvatar &&
          other.inReplyTo == this.inReplyTo &&
          other.tagsJson == this.tagsJson &&
          other.attachmentsJson == this.attachmentsJson &&
          other.interactionsJson == this.interactionsJson &&
          other.raw == this.raw &&
          other.signature == this.signature &&
          other.signatureStatus == this.signatureStatus &&
          other.signedBy == this.signedBy &&
          other.keyFromItem == this.keyFromItem &&
          other.checkProblem == this.checkProblem &&
          other.read == this.read &&
          other.starred == this.starred &&
          other.removedByPublisher == this.removedByPublisher &&
          other.firstSeenAt == this.firstSeenAt &&
          other.updatedAt == this.updatedAt);
}

class ItemsCompanion extends UpdateCompanion<Item> {
  final Value<int> id;
  final Value<int> feedId;
  final Value<String> itemId;
  final Value<String?> guid;
  final Value<String?> url;
  final Value<String?> title;
  final Value<String?> summary;
  final Value<String?> contentText;
  final Value<String?> contentHtml;
  final Value<String?> contentMarkdown;
  final Value<String?> datePublished;
  final Value<DateTime?> published;
  final Value<DateTime?> modified;
  final Value<String?> authorName;
  final Value<String?> authorKey;
  final Value<String?> authorUrl;
  final Value<String?> authorAvatar;
  final Value<String?> inReplyTo;
  final Value<String> tagsJson;
  final Value<String> attachmentsJson;
  final Value<String?> interactionsJson;
  final Value<String> raw;
  final Value<String?> signature;
  final Value<SignatureStatus> signatureStatus;
  final Value<String?> signedBy;
  final Value<bool> keyFromItem;
  final Value<String?> checkProblem;
  final Value<bool> read;
  final Value<bool> starred;
  final Value<bool> removedByPublisher;
  final Value<DateTime> firstSeenAt;
  final Value<DateTime> updatedAt;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.feedId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.guid = const Value.absent(),
    this.url = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.contentText = const Value.absent(),
    this.contentHtml = const Value.absent(),
    this.contentMarkdown = const Value.absent(),
    this.datePublished = const Value.absent(),
    this.published = const Value.absent(),
    this.modified = const Value.absent(),
    this.authorName = const Value.absent(),
    this.authorKey = const Value.absent(),
    this.authorUrl = const Value.absent(),
    this.authorAvatar = const Value.absent(),
    this.inReplyTo = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.attachmentsJson = const Value.absent(),
    this.interactionsJson = const Value.absent(),
    this.raw = const Value.absent(),
    this.signature = const Value.absent(),
    this.signatureStatus = const Value.absent(),
    this.signedBy = const Value.absent(),
    this.keyFromItem = const Value.absent(),
    this.checkProblem = const Value.absent(),
    this.read = const Value.absent(),
    this.starred = const Value.absent(),
    this.removedByPublisher = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ItemsCompanion.insert({
    this.id = const Value.absent(),
    required int feedId,
    required String itemId,
    this.guid = const Value.absent(),
    this.url = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.contentText = const Value.absent(),
    this.contentHtml = const Value.absent(),
    this.contentMarkdown = const Value.absent(),
    this.datePublished = const Value.absent(),
    this.published = const Value.absent(),
    this.modified = const Value.absent(),
    this.authorName = const Value.absent(),
    this.authorKey = const Value.absent(),
    this.authorUrl = const Value.absent(),
    this.authorAvatar = const Value.absent(),
    this.inReplyTo = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.attachmentsJson = const Value.absent(),
    this.interactionsJson = const Value.absent(),
    required String raw,
    this.signature = const Value.absent(),
    required SignatureStatus signatureStatus,
    this.signedBy = const Value.absent(),
    this.keyFromItem = const Value.absent(),
    this.checkProblem = const Value.absent(),
    this.read = const Value.absent(),
    this.starred = const Value.absent(),
    this.removedByPublisher = const Value.absent(),
    required DateTime firstSeenAt,
    required DateTime updatedAt,
  }) : feedId = Value(feedId),
       itemId = Value(itemId),
       raw = Value(raw),
       signatureStatus = Value(signatureStatus),
       firstSeenAt = Value(firstSeenAt),
       updatedAt = Value(updatedAt);
  static Insertable<Item> custom({
    Expression<int>? id,
    Expression<int>? feedId,
    Expression<String>? itemId,
    Expression<String>? guid,
    Expression<String>? url,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? contentText,
    Expression<String>? contentHtml,
    Expression<String>? contentMarkdown,
    Expression<String>? datePublished,
    Expression<DateTime>? published,
    Expression<DateTime>? modified,
    Expression<String>? authorName,
    Expression<String>? authorKey,
    Expression<String>? authorUrl,
    Expression<String>? authorAvatar,
    Expression<String>? inReplyTo,
    Expression<String>? tagsJson,
    Expression<String>? attachmentsJson,
    Expression<String>? interactionsJson,
    Expression<String>? raw,
    Expression<String>? signature,
    Expression<String>? signatureStatus,
    Expression<String>? signedBy,
    Expression<bool>? keyFromItem,
    Expression<String>? checkProblem,
    Expression<bool>? read,
    Expression<bool>? starred,
    Expression<bool>? removedByPublisher,
    Expression<DateTime>? firstSeenAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (feedId != null) 'feed_id': feedId,
      if (itemId != null) 'item_id': itemId,
      if (guid != null) 'guid': guid,
      if (url != null) 'url': url,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (contentText != null) 'content_text': contentText,
      if (contentHtml != null) 'content_html': contentHtml,
      if (contentMarkdown != null) 'content_markdown': contentMarkdown,
      if (datePublished != null) 'date_published': datePublished,
      if (published != null) 'published': published,
      if (modified != null) 'modified': modified,
      if (authorName != null) 'author_name': authorName,
      if (authorKey != null) 'author_key': authorKey,
      if (authorUrl != null) 'author_url': authorUrl,
      if (authorAvatar != null) 'author_avatar': authorAvatar,
      if (inReplyTo != null) 'in_reply_to': inReplyTo,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (attachmentsJson != null) 'attachments_json': attachmentsJson,
      if (interactionsJson != null) 'interactions_json': interactionsJson,
      if (raw != null) 'raw': raw,
      if (signature != null) 'signature': signature,
      if (signatureStatus != null) 'signature_status': signatureStatus,
      if (signedBy != null) 'signed_by': signedBy,
      if (keyFromItem != null) 'key_from_item': keyFromItem,
      if (checkProblem != null) 'check_problem': checkProblem,
      if (read != null) 'read': read,
      if (starred != null) 'starred': starred,
      if (removedByPublisher != null)
        'removed_by_publisher': removedByPublisher,
      if (firstSeenAt != null) 'first_seen_at': firstSeenAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? feedId,
    Value<String>? itemId,
    Value<String?>? guid,
    Value<String?>? url,
    Value<String?>? title,
    Value<String?>? summary,
    Value<String?>? contentText,
    Value<String?>? contentHtml,
    Value<String?>? contentMarkdown,
    Value<String?>? datePublished,
    Value<DateTime?>? published,
    Value<DateTime?>? modified,
    Value<String?>? authorName,
    Value<String?>? authorKey,
    Value<String?>? authorUrl,
    Value<String?>? authorAvatar,
    Value<String?>? inReplyTo,
    Value<String>? tagsJson,
    Value<String>? attachmentsJson,
    Value<String?>? interactionsJson,
    Value<String>? raw,
    Value<String?>? signature,
    Value<SignatureStatus>? signatureStatus,
    Value<String?>? signedBy,
    Value<bool>? keyFromItem,
    Value<String?>? checkProblem,
    Value<bool>? read,
    Value<bool>? starred,
    Value<bool>? removedByPublisher,
    Value<DateTime>? firstSeenAt,
    Value<DateTime>? updatedAt,
  }) {
    return ItemsCompanion(
      id: id ?? this.id,
      feedId: feedId ?? this.feedId,
      itemId: itemId ?? this.itemId,
      guid: guid ?? this.guid,
      url: url ?? this.url,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      contentText: contentText ?? this.contentText,
      contentHtml: contentHtml ?? this.contentHtml,
      contentMarkdown: contentMarkdown ?? this.contentMarkdown,
      datePublished: datePublished ?? this.datePublished,
      published: published ?? this.published,
      modified: modified ?? this.modified,
      authorName: authorName ?? this.authorName,
      authorKey: authorKey ?? this.authorKey,
      authorUrl: authorUrl ?? this.authorUrl,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      inReplyTo: inReplyTo ?? this.inReplyTo,
      tagsJson: tagsJson ?? this.tagsJson,
      attachmentsJson: attachmentsJson ?? this.attachmentsJson,
      interactionsJson: interactionsJson ?? this.interactionsJson,
      raw: raw ?? this.raw,
      signature: signature ?? this.signature,
      signatureStatus: signatureStatus ?? this.signatureStatus,
      signedBy: signedBy ?? this.signedBy,
      keyFromItem: keyFromItem ?? this.keyFromItem,
      checkProblem: checkProblem ?? this.checkProblem,
      read: read ?? this.read,
      starred: starred ?? this.starred,
      removedByPublisher: removedByPublisher ?? this.removedByPublisher,
      firstSeenAt: firstSeenAt ?? this.firstSeenAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (feedId.present) {
      map['feed_id'] = Variable<int>(feedId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (contentText.present) {
      map['content_text'] = Variable<String>(contentText.value);
    }
    if (contentHtml.present) {
      map['content_html'] = Variable<String>(contentHtml.value);
    }
    if (contentMarkdown.present) {
      map['content_markdown'] = Variable<String>(contentMarkdown.value);
    }
    if (datePublished.present) {
      map['date_published'] = Variable<String>(datePublished.value);
    }
    if (published.present) {
      map['published'] = Variable<DateTime>(published.value);
    }
    if (modified.present) {
      map['modified'] = Variable<DateTime>(modified.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (authorKey.present) {
      map['author_key'] = Variable<String>(authorKey.value);
    }
    if (authorUrl.present) {
      map['author_url'] = Variable<String>(authorUrl.value);
    }
    if (authorAvatar.present) {
      map['author_avatar'] = Variable<String>(authorAvatar.value);
    }
    if (inReplyTo.present) {
      map['in_reply_to'] = Variable<String>(inReplyTo.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (attachmentsJson.present) {
      map['attachments_json'] = Variable<String>(attachmentsJson.value);
    }
    if (interactionsJson.present) {
      map['interactions_json'] = Variable<String>(interactionsJson.value);
    }
    if (raw.present) {
      map['raw'] = Variable<String>(raw.value);
    }
    if (signature.present) {
      map['signature'] = Variable<String>(signature.value);
    }
    if (signatureStatus.present) {
      map['signature_status'] = Variable<String>(
        $ItemsTable.$convertersignatureStatus.toSql(signatureStatus.value),
      );
    }
    if (signedBy.present) {
      map['signed_by'] = Variable<String>(signedBy.value);
    }
    if (keyFromItem.present) {
      map['key_from_item'] = Variable<bool>(keyFromItem.value);
    }
    if (checkProblem.present) {
      map['check_problem'] = Variable<String>(checkProblem.value);
    }
    if (read.present) {
      map['read'] = Variable<bool>(read.value);
    }
    if (starred.present) {
      map['starred'] = Variable<bool>(starred.value);
    }
    if (removedByPublisher.present) {
      map['removed_by_publisher'] = Variable<bool>(removedByPublisher.value);
    }
    if (firstSeenAt.present) {
      map['first_seen_at'] = Variable<DateTime>(firstSeenAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('feedId: $feedId, ')
          ..write('itemId: $itemId, ')
          ..write('guid: $guid, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('contentText: $contentText, ')
          ..write('contentHtml: $contentHtml, ')
          ..write('contentMarkdown: $contentMarkdown, ')
          ..write('datePublished: $datePublished, ')
          ..write('published: $published, ')
          ..write('modified: $modified, ')
          ..write('authorName: $authorName, ')
          ..write('authorKey: $authorKey, ')
          ..write('authorUrl: $authorUrl, ')
          ..write('authorAvatar: $authorAvatar, ')
          ..write('inReplyTo: $inReplyTo, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('attachmentsJson: $attachmentsJson, ')
          ..write('interactionsJson: $interactionsJson, ')
          ..write('raw: $raw, ')
          ..write('signature: $signature, ')
          ..write('signatureStatus: $signatureStatus, ')
          ..write('signedBy: $signedBy, ')
          ..write('keyFromItem: $keyFromItem, ')
          ..write('checkProblem: $checkProblem, ')
          ..write('read: $read, ')
          ..write('starred: $starred, ')
          ..write('removedByPublisher: $removedByPublisher, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStatesTable extends SyncStates
    with TableInfo<$SyncStatesTable, SyncState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _feedIdMeta = const VerificationMeta('feedId');
  @override
  late final GeneratedColumn<int> feedId = GeneratedColumn<int>(
    'feed_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES feeds (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _stateJsonMeta = const VerificationMeta(
    'stateJson',
  );
  @override
  late final GeneratedColumn<String> stateJson = GeneratedColumn<String>(
    'state_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _problemsJsonMeta = const VerificationMeta(
    'problemsJson',
  );
  @override
  late final GeneratedColumn<String> problemsJson = GeneratedColumn<String>(
    'problems_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _movedToMeta = const VerificationMeta(
    'movedTo',
  );
  @override
  late final GeneratedColumn<String> movedTo = GeneratedColumn<String>(
    'moved_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noticeMeta = const VerificationMeta('notice');
  @override
  late final GeneratedColumn<String> notice = GeneratedColumn<String>(
    'notice',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    feedId,
    stateJson,
    problemsJson,
    movedTo,
    notice,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('feed_id')) {
      context.handle(
        _feedIdMeta,
        feedId.isAcceptableOrUnknown(data['feed_id']!, _feedIdMeta),
      );
    }
    if (data.containsKey('state_json')) {
      context.handle(
        _stateJsonMeta,
        stateJson.isAcceptableOrUnknown(data['state_json']!, _stateJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_stateJsonMeta);
    }
    if (data.containsKey('problems_json')) {
      context.handle(
        _problemsJsonMeta,
        problemsJson.isAcceptableOrUnknown(
          data['problems_json']!,
          _problemsJsonMeta,
        ),
      );
    }
    if (data.containsKey('moved_to')) {
      context.handle(
        _movedToMeta,
        movedTo.isAcceptableOrUnknown(data['moved_to']!, _movedToMeta),
      );
    }
    if (data.containsKey('notice')) {
      context.handle(
        _noticeMeta,
        notice.isAcceptableOrUnknown(data['notice']!, _noticeMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {feedId};
  @override
  SyncState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncState(
      feedId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}feed_id'],
      )!,
      stateJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_json'],
      )!,
      problemsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}problems_json'],
      )!,
      movedTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moved_to'],
      ),
      notice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notice'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SyncStatesTable createAlias(String alias) {
    return $SyncStatesTable(attachedDatabase, alias);
  }
}

class SyncState extends DataClass implements Insertable<SyncState> {
  final int feedId;
  final String stateJson;

  /// `[{"kind":...,"where":...,"message":...}]`; empty when the last
  /// refresh checked out.
  final String problemsJson;

  /// Where the feed says it moved (CORE §9), until it's followed or
  /// refused.
  final String? movedTo;

  /// What the person is to be told about a move (CORE §9, PM §2.6), as
  /// JSON: `{"kind":"rotation","from":…,"to":…}` for a rotation followed,
  /// until they acknowledge it; `{"kind":"refused","to":…,"reason":…}` for
  /// a move FTL won't follow. `null` for nothing to tell.
  final String? notice;
  final DateTime updatedAt;
  const SyncState({
    required this.feedId,
    required this.stateJson,
    required this.problemsJson,
    this.movedTo,
    this.notice,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['feed_id'] = Variable<int>(feedId);
    map['state_json'] = Variable<String>(stateJson);
    map['problems_json'] = Variable<String>(problemsJson);
    if (!nullToAbsent || movedTo != null) {
      map['moved_to'] = Variable<String>(movedTo);
    }
    if (!nullToAbsent || notice != null) {
      map['notice'] = Variable<String>(notice);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SyncStatesCompanion toCompanion(bool nullToAbsent) {
    return SyncStatesCompanion(
      feedId: Value(feedId),
      stateJson: Value(stateJson),
      problemsJson: Value(problemsJson),
      movedTo: movedTo == null && nullToAbsent
          ? const Value.absent()
          : Value(movedTo),
      notice: notice == null && nullToAbsent
          ? const Value.absent()
          : Value(notice),
      updatedAt: Value(updatedAt),
    );
  }

  factory SyncState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncState(
      feedId: serializer.fromJson<int>(json['feedId']),
      stateJson: serializer.fromJson<String>(json['stateJson']),
      problemsJson: serializer.fromJson<String>(json['problemsJson']),
      movedTo: serializer.fromJson<String?>(json['movedTo']),
      notice: serializer.fromJson<String?>(json['notice']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'feedId': serializer.toJson<int>(feedId),
      'stateJson': serializer.toJson<String>(stateJson),
      'problemsJson': serializer.toJson<String>(problemsJson),
      'movedTo': serializer.toJson<String?>(movedTo),
      'notice': serializer.toJson<String?>(notice),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SyncState copyWith({
    int? feedId,
    String? stateJson,
    String? problemsJson,
    Value<String?> movedTo = const Value.absent(),
    Value<String?> notice = const Value.absent(),
    DateTime? updatedAt,
  }) => SyncState(
    feedId: feedId ?? this.feedId,
    stateJson: stateJson ?? this.stateJson,
    problemsJson: problemsJson ?? this.problemsJson,
    movedTo: movedTo.present ? movedTo.value : this.movedTo,
    notice: notice.present ? notice.value : this.notice,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SyncState copyWithCompanion(SyncStatesCompanion data) {
    return SyncState(
      feedId: data.feedId.present ? data.feedId.value : this.feedId,
      stateJson: data.stateJson.present ? data.stateJson.value : this.stateJson,
      problemsJson: data.problemsJson.present
          ? data.problemsJson.value
          : this.problemsJson,
      movedTo: data.movedTo.present ? data.movedTo.value : this.movedTo,
      notice: data.notice.present ? data.notice.value : this.notice,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncState(')
          ..write('feedId: $feedId, ')
          ..write('stateJson: $stateJson, ')
          ..write('problemsJson: $problemsJson, ')
          ..write('movedTo: $movedTo, ')
          ..write('notice: $notice, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(feedId, stateJson, problemsJson, movedTo, notice, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncState &&
          other.feedId == this.feedId &&
          other.stateJson == this.stateJson &&
          other.problemsJson == this.problemsJson &&
          other.movedTo == this.movedTo &&
          other.notice == this.notice &&
          other.updatedAt == this.updatedAt);
}

class SyncStatesCompanion extends UpdateCompanion<SyncState> {
  final Value<int> feedId;
  final Value<String> stateJson;
  final Value<String> problemsJson;
  final Value<String?> movedTo;
  final Value<String?> notice;
  final Value<DateTime> updatedAt;
  const SyncStatesCompanion({
    this.feedId = const Value.absent(),
    this.stateJson = const Value.absent(),
    this.problemsJson = const Value.absent(),
    this.movedTo = const Value.absent(),
    this.notice = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SyncStatesCompanion.insert({
    this.feedId = const Value.absent(),
    required String stateJson,
    this.problemsJson = const Value.absent(),
    this.movedTo = const Value.absent(),
    this.notice = const Value.absent(),
    required DateTime updatedAt,
  }) : stateJson = Value(stateJson),
       updatedAt = Value(updatedAt);
  static Insertable<SyncState> custom({
    Expression<int>? feedId,
    Expression<String>? stateJson,
    Expression<String>? problemsJson,
    Expression<String>? movedTo,
    Expression<String>? notice,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (feedId != null) 'feed_id': feedId,
      if (stateJson != null) 'state_json': stateJson,
      if (problemsJson != null) 'problems_json': problemsJson,
      if (movedTo != null) 'moved_to': movedTo,
      if (notice != null) 'notice': notice,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SyncStatesCompanion copyWith({
    Value<int>? feedId,
    Value<String>? stateJson,
    Value<String>? problemsJson,
    Value<String?>? movedTo,
    Value<String?>? notice,
    Value<DateTime>? updatedAt,
  }) {
    return SyncStatesCompanion(
      feedId: feedId ?? this.feedId,
      stateJson: stateJson ?? this.stateJson,
      problemsJson: problemsJson ?? this.problemsJson,
      movedTo: movedTo ?? this.movedTo,
      notice: notice ?? this.notice,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (feedId.present) {
      map['feed_id'] = Variable<int>(feedId.value);
    }
    if (stateJson.present) {
      map['state_json'] = Variable<String>(stateJson.value);
    }
    if (problemsJson.present) {
      map['problems_json'] = Variable<String>(problemsJson.value);
    }
    if (movedTo.present) {
      map['moved_to'] = Variable<String>(movedTo.value);
    }
    if (notice.present) {
      map['notice'] = Variable<String>(notice.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStatesCompanion(')
          ..write('feedId: $feedId, ')
          ..write('stateJson: $stateJson, ')
          ..write('problemsJson: $problemsJson, ')
          ..write('movedTo: $movedTo, ')
          ..write('notice: $notice, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $FeedListsTable feedLists = $FeedListsTable(this);
  late final $FeedsTable feeds = $FeedsTable(this);
  late final $FeedKeysTable feedKeys = $FeedKeysTable(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $SyncStatesTable syncStates = $SyncStatesTable(this);
  late final Index feedKeysKey = Index(
    'feed_keys_key',
    'CREATE INDEX feed_keys_key ON feed_keys ("key")',
  );
  late final Index itemsFeedPublished = Index(
    'items_feed_published',
    'CREATE INDEX items_feed_published ON items (feed_id, published)',
  );
  late final Index itemsSignedBy = Index(
    'items_signed_by',
    'CREATE INDEX items_signed_by ON items (signed_by)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    feedLists,
    feeds,
    feedKeys,
    items,
    settings,
    syncStates,
    feedKeysKey,
    itemsFeedPublished,
    itemsSignedBy,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'feed_lists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('feeds', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'feeds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('feed_keys', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'feeds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'feeds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sync_states', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$FeedListsTableCreateCompanionBuilder = FeedListsCompanion Function({
  Value<int> id,
  required String url,
  Value<String> title,
  Value<String?> description,
  Value<String?> publisher,
  Value<String?> fingerprint,
  Value<bool> unlisted,
  Value<String> sourcesJson,
  Value<String> problemsJson,
  required DateTime addedAt,
  Value<DateTime?> lastFetchAt,
});
typedef $$FeedListsTableUpdateCompanionBuilder = FeedListsCompanion Function({
  Value<int> id,
  Value<String> url,
  Value<String> title,
  Value<String?> description,
  Value<String?> publisher,
  Value<String?> fingerprint,
  Value<bool> unlisted,
  Value<String> sourcesJson,
  Value<String> problemsJson,
  Value<DateTime> addedAt,
  Value<DateTime?> lastFetchAt,
});

final class $$FeedListsTableReferences
    extends BaseReferences<_$AppDatabase, $FeedListsTable, FeedList> {
  $$FeedListsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FeedsTable, List<Feed>> _feedsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.feeds,
    aliasName: 'feed_lists__id__feeds__list_id',
  );

  $$FeedsTableProcessedTableManager get feedsRefs {
    final manager = $$FeedsTableTableManager(
      $_db,
      $_db.feeds,
    ).filter((f) => f.listId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_feedsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FeedListsTableFilterComposer
    extends Composer<_$AppDatabase, $FeedListsTable> {
  $$FeedListsTableFilterComposer({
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

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get unlisted => $composableBuilder(
    column: $table.unlisted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourcesJson => $composableBuilder(
    column: $table.sourcesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get problemsJson => $composableBuilder(
    column: $table.problemsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastFetchAt => $composableBuilder(
    column: $table.lastFetchAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> feedsRefs(
    Expression<bool> Function($$FeedsTableFilterComposer f) f,
  ) {
    final $$FeedsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.feeds,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedsTableFilterComposer(
            $db: $db,
            $table: $db.feeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FeedListsTableOrderingComposer
    extends Composer<_$AppDatabase, $FeedListsTable> {
  $$FeedListsTableOrderingComposer({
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

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get unlisted => $composableBuilder(
    column: $table.unlisted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourcesJson => $composableBuilder(
    column: $table.sourcesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get problemsJson => $composableBuilder(
    column: $table.problemsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastFetchAt => $composableBuilder(
    column: $table.lastFetchAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeedListsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeedListsTable> {
  $$FeedListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get unlisted =>
      $composableBuilder(column: $table.unlisted, builder: (column) => column);

  GeneratedColumn<String> get sourcesJson => $composableBuilder(
    column: $table.sourcesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get problemsJson => $composableBuilder(
    column: $table.problemsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastFetchAt => $composableBuilder(
    column: $table.lastFetchAt,
    builder: (column) => column,
  );

  Expression<T> feedsRefs<T extends Object>(
    Expression<T> Function($$FeedsTableAnnotationComposer a) f,
  ) {
    final $$FeedsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.feeds,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedsTableAnnotationComposer(
            $db: $db,
            $table: $db.feeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FeedListsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeedListsTable,
          FeedList,
          $$FeedListsTableFilterComposer,
          $$FeedListsTableOrderingComposer,
          $$FeedListsTableAnnotationComposer,
          $$FeedListsTableCreateCompanionBuilder,
          $$FeedListsTableUpdateCompanionBuilder,
          (FeedList, $$FeedListsTableReferences),
          FeedList,
          PrefetchHooks Function({bool feedsRefs})
        > {
  $$FeedListsTableTableManager(_$AppDatabase db, $FeedListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> publisher = const Value.absent(),
                Value<String?> fingerprint = const Value.absent(),
                Value<bool> unlisted = const Value.absent(),
                Value<String> sourcesJson = const Value.absent(),
                Value<String> problemsJson = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> lastFetchAt = const Value.absent(),
              }) => FeedListsCompanion(
                id: id,
                url: url,
                title: title,
                description: description,
                publisher: publisher,
                fingerprint: fingerprint,
                unlisted: unlisted,
                sourcesJson: sourcesJson,
                problemsJson: problemsJson,
                addedAt: addedAt,
                lastFetchAt: lastFetchAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String url,
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> publisher = const Value.absent(),
                Value<String?> fingerprint = const Value.absent(),
                Value<bool> unlisted = const Value.absent(),
                Value<String> sourcesJson = const Value.absent(),
                Value<String> problemsJson = const Value.absent(),
                required DateTime addedAt,
                Value<DateTime?> lastFetchAt = const Value.absent(),
              }) => FeedListsCompanion.insert(
                id: id,
                url: url,
                title: title,
                description: description,
                publisher: publisher,
                fingerprint: fingerprint,
                unlisted: unlisted,
                sourcesJson: sourcesJson,
                problemsJson: problemsJson,
                addedAt: addedAt,
                lastFetchAt: lastFetchAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FeedListsTable, FeedList>(table),
                  $$FeedListsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({feedsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (feedsRefs) db.feeds],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (feedsRefs)
                    await $_getPrefetchedDataByColumns<
                      FeedList,
                      $FeedListsTable,
                      Feed,
                      $FeedsTable
                    >(
                      currentTable: table,
                      referencedTable: $$FeedListsTableReferences
                          ._feedsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FeedListsTableReferences(db, table, p0).feedsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'list_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FeedListsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeedListsTable,
      FeedList,
      $$FeedListsTableFilterComposer,
      $$FeedListsTableOrderingComposer,
      $$FeedListsTableAnnotationComposer,
      $$FeedListsTableCreateCompanionBuilder,
      $$FeedListsTableUpdateCompanionBuilder,
      (FeedList, $$FeedListsTableReferences),
      FeedList,
      PrefetchHooks Function({bool feedsRefs})
    >;
typedef $$FeedsTableCreateCompanionBuilder = FeedsCompanion Function({
  Value<int> id,
  required String url,
  Value<bool> followed,
  Value<String?> versionText,
  Value<String?> support,
  Value<String> title,
  Value<String?> description,
  Value<String?> iconUrl,
  Value<String?> homePageUrl,
  Value<String?> language,
  Value<String?> authorName,
  Value<String?> authorUrl,
  Value<String?> authorAvatar,
  Value<String> notesJson,
  Value<String?> etag,
  Value<String?> lastModified,
  required DateTime addedAt,
  Value<DateTime?> lastFetchAt,
  Value<DateTime?> lastSuccessAt,
  Value<DateTime?> lastChangeAt,
  Value<String?> lastError,
  Value<String?> lastErrorMessage,
  Value<int> failureCount,
  Value<DateTime?> nextAttemptAt,
  Value<String?> unsupportedByAppVersion,
  Value<int?> listId,
});
typedef $$FeedsTableUpdateCompanionBuilder = FeedsCompanion Function({
  Value<int> id,
  Value<String> url,
  Value<bool> followed,
  Value<String?> versionText,
  Value<String?> support,
  Value<String> title,
  Value<String?> description,
  Value<String?> iconUrl,
  Value<String?> homePageUrl,
  Value<String?> language,
  Value<String?> authorName,
  Value<String?> authorUrl,
  Value<String?> authorAvatar,
  Value<String> notesJson,
  Value<String?> etag,
  Value<String?> lastModified,
  Value<DateTime> addedAt,
  Value<DateTime?> lastFetchAt,
  Value<DateTime?> lastSuccessAt,
  Value<DateTime?> lastChangeAt,
  Value<String?> lastError,
  Value<String?> lastErrorMessage,
  Value<int> failureCount,
  Value<DateTime?> nextAttemptAt,
  Value<String?> unsupportedByAppVersion,
  Value<int?> listId,
});

final class $$FeedsTableReferences
    extends BaseReferences<_$AppDatabase, $FeedsTable, Feed> {
  $$FeedsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FeedListsTable _listIdTable(_$AppDatabase db) =>
      db.feedLists.createAlias('feeds__list_id__feed_lists__id');

  $$FeedListsTableProcessedTableManager? get listId {
    final $_column = $_itemColumn<int>('list_id');
    if ($_column == null) return null;
    final manager = $$FeedListsTableTableManager(
      $_db,
      $_db.feedLists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$FeedKeysTable, List<FeedKey>> _feedKeysRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.feedKeys,
    aliasName: 'feeds__id__feed_keys__feed_id',
  );

  $$FeedKeysTableProcessedTableManager get feedKeysRefs {
    final manager = $$FeedKeysTableTableManager(
      $_db,
      $_db.feedKeys,
    ).filter((f) => f.feedId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_feedKeysRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ItemsTable, List<Item>> _itemsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.items,
    aliasName: 'feeds__id__items__feed_id',
  );

  $$ItemsTableProcessedTableManager get itemsRefs {
    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.feedId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SyncStatesTable, List<SyncState>>
  _syncStatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.syncStates,
    aliasName: 'feeds__id__sync_states__feed_id',
  );

  $$SyncStatesTableProcessedTableManager get syncStatesRefs {
    final manager = $$SyncStatesTableTableManager(
      $_db,
      $_db.syncStates,
    ).filter((f) => f.feedId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_syncStatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FeedsTableFilterComposer extends Composer<_$AppDatabase, $FeedsTable> {
  $$FeedsTableFilterComposer({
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

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get followed => $composableBuilder(
    column: $table.followed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionText => $composableBuilder(
    column: $table.versionText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get support => $composableBuilder(
    column: $table.support,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconUrl => $composableBuilder(
    column: $table.iconUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get homePageUrl => $composableBuilder(
    column: $table.homePageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorUrl => $composableBuilder(
    column: $table.authorUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notesJson => $composableBuilder(
    column: $table.notesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastFetchAt => $composableBuilder(
    column: $table.lastFetchAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSuccessAt => $composableBuilder(
    column: $table.lastSuccessAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastChangeAt => $composableBuilder(
    column: $table.lastChangeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get failureCount => $composableBuilder(
    column: $table.failureCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unsupportedByAppVersion => $composableBuilder(
    column: $table.unsupportedByAppVersion,
    builder: (column) => ColumnFilters(column),
  );

  $$FeedListsTableFilterComposer get listId {
    final $$FeedListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.feedLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedListsTableFilterComposer(
            $db: $db,
            $table: $db.feedLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> feedKeysRefs(
    Expression<bool> Function($$FeedKeysTableFilterComposer f) f,
  ) {
    final $$FeedKeysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.feedKeys,
      getReferencedColumn: (t) => t.feedId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedKeysTableFilterComposer(
            $db: $db,
            $table: $db.feedKeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> itemsRefs(
    Expression<bool> Function($$ItemsTableFilterComposer f) f,
  ) {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.feedId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> syncStatesRefs(
    Expression<bool> Function($$SyncStatesTableFilterComposer f) f,
  ) {
    final $$SyncStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syncStates,
      getReferencedColumn: (t) => t.feedId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncStatesTableFilterComposer(
            $db: $db,
            $table: $db.syncStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FeedsTableOrderingComposer
    extends Composer<_$AppDatabase, $FeedsTable> {
  $$FeedsTableOrderingComposer({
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

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get followed => $composableBuilder(
    column: $table.followed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionText => $composableBuilder(
    column: $table.versionText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get support => $composableBuilder(
    column: $table.support,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconUrl => $composableBuilder(
    column: $table.iconUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get homePageUrl => $composableBuilder(
    column: $table.homePageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorUrl => $composableBuilder(
    column: $table.authorUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notesJson => $composableBuilder(
    column: $table.notesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastFetchAt => $composableBuilder(
    column: $table.lastFetchAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSuccessAt => $composableBuilder(
    column: $table.lastSuccessAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastChangeAt => $composableBuilder(
    column: $table.lastChangeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get failureCount => $composableBuilder(
    column: $table.failureCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unsupportedByAppVersion => $composableBuilder(
    column: $table.unsupportedByAppVersion,
    builder: (column) => ColumnOrderings(column),
  );

  $$FeedListsTableOrderingComposer get listId {
    final $$FeedListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.feedLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedListsTableOrderingComposer(
            $db: $db,
            $table: $db.feedLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FeedsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeedsTable> {
  $$FeedsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<bool> get followed =>
      $composableBuilder(column: $table.followed, builder: (column) => column);

  GeneratedColumn<String> get versionText => $composableBuilder(
    column: $table.versionText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get support =>
      $composableBuilder(column: $table.support, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconUrl =>
      $composableBuilder(column: $table.iconUrl, builder: (column) => column);

  GeneratedColumn<String> get homePageUrl => $composableBuilder(
    column: $table.homePageUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorUrl =>
      $composableBuilder(column: $table.authorUrl, builder: (column) => column);

  GeneratedColumn<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notesJson =>
      $composableBuilder(column: $table.notesJson, builder: (column) => column);

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastFetchAt => $composableBuilder(
    column: $table.lastFetchAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSuccessAt => $composableBuilder(
    column: $table.lastSuccessAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastChangeAt => $composableBuilder(
    column: $table.lastChangeAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get failureCount => $composableBuilder(
    column: $table.failureCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unsupportedByAppVersion => $composableBuilder(
    column: $table.unsupportedByAppVersion,
    builder: (column) => column,
  );

  $$FeedListsTableAnnotationComposer get listId {
    final $$FeedListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.feedLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedListsTableAnnotationComposer(
            $db: $db,
            $table: $db.feedLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> feedKeysRefs<T extends Object>(
    Expression<T> Function($$FeedKeysTableAnnotationComposer a) f,
  ) {
    final $$FeedKeysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.feedKeys,
      getReferencedColumn: (t) => t.feedId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedKeysTableAnnotationComposer(
            $db: $db,
            $table: $db.feedKeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> itemsRefs<T extends Object>(
    Expression<T> Function($$ItemsTableAnnotationComposer a) f,
  ) {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.feedId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> syncStatesRefs<T extends Object>(
    Expression<T> Function($$SyncStatesTableAnnotationComposer a) f,
  ) {
    final $$SyncStatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syncStates,
      getReferencedColumn: (t) => t.feedId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncStatesTableAnnotationComposer(
            $db: $db,
            $table: $db.syncStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FeedsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeedsTable,
          Feed,
          $$FeedsTableFilterComposer,
          $$FeedsTableOrderingComposer,
          $$FeedsTableAnnotationComposer,
          $$FeedsTableCreateCompanionBuilder,
          $$FeedsTableUpdateCompanionBuilder,
          (Feed, $$FeedsTableReferences),
          Feed,
          PrefetchHooks Function({
            bool listId,
            bool feedKeysRefs,
            bool itemsRefs,
            bool syncStatesRefs,
          })
        > {
  $$FeedsTableTableManager(_$AppDatabase db, $FeedsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<bool> followed = const Value.absent(),
                Value<String?> versionText = const Value.absent(),
                Value<String?> support = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> iconUrl = const Value.absent(),
                Value<String?> homePageUrl = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                Value<String?> authorUrl = const Value.absent(),
                Value<String?> authorAvatar = const Value.absent(),
                Value<String> notesJson = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> lastModified = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> lastFetchAt = const Value.absent(),
                Value<DateTime?> lastSuccessAt = const Value.absent(),
                Value<DateTime?> lastChangeAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> lastErrorMessage = const Value.absent(),
                Value<int> failureCount = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> unsupportedByAppVersion = const Value.absent(),
                Value<int?> listId = const Value.absent(),
              }) => FeedsCompanion(
                id: id,
                url: url,
                followed: followed,
                versionText: versionText,
                support: support,
                title: title,
                description: description,
                iconUrl: iconUrl,
                homePageUrl: homePageUrl,
                language: language,
                authorName: authorName,
                authorUrl: authorUrl,
                authorAvatar: authorAvatar,
                notesJson: notesJson,
                etag: etag,
                lastModified: lastModified,
                addedAt: addedAt,
                lastFetchAt: lastFetchAt,
                lastSuccessAt: lastSuccessAt,
                lastChangeAt: lastChangeAt,
                lastError: lastError,
                lastErrorMessage: lastErrorMessage,
                failureCount: failureCount,
                nextAttemptAt: nextAttemptAt,
                unsupportedByAppVersion: unsupportedByAppVersion,
                listId: listId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String url,
                Value<bool> followed = const Value.absent(),
                Value<String?> versionText = const Value.absent(),
                Value<String?> support = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> iconUrl = const Value.absent(),
                Value<String?> homePageUrl = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                Value<String?> authorUrl = const Value.absent(),
                Value<String?> authorAvatar = const Value.absent(),
                Value<String> notesJson = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> lastModified = const Value.absent(),
                required DateTime addedAt,
                Value<DateTime?> lastFetchAt = const Value.absent(),
                Value<DateTime?> lastSuccessAt = const Value.absent(),
                Value<DateTime?> lastChangeAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> lastErrorMessage = const Value.absent(),
                Value<int> failureCount = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> unsupportedByAppVersion = const Value.absent(),
                Value<int?> listId = const Value.absent(),
              }) => FeedsCompanion.insert(
                id: id,
                url: url,
                followed: followed,
                versionText: versionText,
                support: support,
                title: title,
                description: description,
                iconUrl: iconUrl,
                homePageUrl: homePageUrl,
                language: language,
                authorName: authorName,
                authorUrl: authorUrl,
                authorAvatar: authorAvatar,
                notesJson: notesJson,
                etag: etag,
                lastModified: lastModified,
                addedAt: addedAt,
                lastFetchAt: lastFetchAt,
                lastSuccessAt: lastSuccessAt,
                lastChangeAt: lastChangeAt,
                lastError: lastError,
                lastErrorMessage: lastErrorMessage,
                failureCount: failureCount,
                nextAttemptAt: nextAttemptAt,
                unsupportedByAppVersion: unsupportedByAppVersion,
                listId: listId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FeedsTable, Feed>(table),
                  $$FeedsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                listId = false,
                feedKeysRefs = false,
                itemsRefs = false,
                syncStatesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (feedKeysRefs) db.feedKeys,
                    if (itemsRefs) db.items,
                    if (syncStatesRefs) db.syncStates,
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
                        if (listId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.listId,
                            referencedTable: $$FeedsTableReferences
                                ._listIdTable(db),
                            referencedColumn: $$FeedsTableReferences
                                ._listIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (feedKeysRefs)
                        await $_getPrefetchedDataByColumns<
                          Feed,
                          $FeedsTable,
                          FeedKey,
                          $FeedKeysTable
                        >(
                          currentTable: table,
                          referencedTable: $$FeedsTableReferences
                              ._feedKeysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FeedsTableReferences(
                                db,
                                table,
                                p0,
                              ).feedKeysRefs,
                          currentColumn: 'id',
                          referencedColumn: 'feed_id',
                          typedResults: items,
                        ),
                      if (itemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Feed,
                          $FeedsTable,
                          Item,
                          $ItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FeedsTableReferences
                              ._itemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FeedsTableReferences(db, table, p0).itemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'feed_id',
                          typedResults: items,
                        ),
                      if (syncStatesRefs)
                        await $_getPrefetchedDataByColumns<
                          Feed,
                          $FeedsTable,
                          SyncState,
                          $SyncStatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FeedsTableReferences
                              ._syncStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FeedsTableReferences(
                                db,
                                table,
                                p0,
                              ).syncStatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'feed_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FeedsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeedsTable,
      Feed,
      $$FeedsTableFilterComposer,
      $$FeedsTableOrderingComposer,
      $$FeedsTableAnnotationComposer,
      $$FeedsTableCreateCompanionBuilder,
      $$FeedsTableUpdateCompanionBuilder,
      (Feed, $$FeedsTableReferences),
      Feed,
      PrefetchHooks Function({
        bool listId,
        bool feedKeysRefs,
        bool itemsRefs,
        bool syncStatesRefs,
      })
    >;
typedef $$FeedKeysTableCreateCompanionBuilder = FeedKeysCompanion Function({
  Value<int> id,
  required int feedId,
  required String key,
  required KeyStatus status,
  required DateTime firstSeenAt,
  required DateTime lastSeenAt,
});
typedef $$FeedKeysTableUpdateCompanionBuilder = FeedKeysCompanion Function({
  Value<int> id,
  Value<int> feedId,
  Value<String> key,
  Value<KeyStatus> status,
  Value<DateTime> firstSeenAt,
  Value<DateTime> lastSeenAt,
});

final class $$FeedKeysTableReferences
    extends BaseReferences<_$AppDatabase, $FeedKeysTable, FeedKey> {
  $$FeedKeysTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FeedsTable _feedIdTable(_$AppDatabase db) =>
      db.feeds.createAlias('feed_keys__feed_id__feeds__id');

  $$FeedsTableProcessedTableManager get feedId {
    final $_column = $_itemColumn<int>('feed_id')!;

    final manager = $$FeedsTableTableManager(
      $_db,
      $_db.feeds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_feedIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FeedKeysTableFilterComposer
    extends Composer<_$AppDatabase, $FeedKeysTable> {
  $$FeedKeysTableFilterComposer({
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

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<KeyStatus, KeyStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  $$FeedsTableFilterComposer get feedId {
    final $$FeedsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.feedId,
      referencedTable: $db.feeds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedsTableFilterComposer(
            $db: $db,
            $table: $db.feeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FeedKeysTableOrderingComposer
    extends Composer<_$AppDatabase, $FeedKeysTable> {
  $$FeedKeysTableOrderingComposer({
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

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FeedsTableOrderingComposer get feedId {
    final $$FeedsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.feedId,
      referencedTable: $db.feeds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedsTableOrderingComposer(
            $db: $db,
            $table: $db.feeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FeedKeysTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeedKeysTable> {
  $$FeedKeysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumnWithTypeConverter<KeyStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );

  $$FeedsTableAnnotationComposer get feedId {
    final $$FeedsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.feedId,
      referencedTable: $db.feeds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedsTableAnnotationComposer(
            $db: $db,
            $table: $db.feeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FeedKeysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeedKeysTable,
          FeedKey,
          $$FeedKeysTableFilterComposer,
          $$FeedKeysTableOrderingComposer,
          $$FeedKeysTableAnnotationComposer,
          $$FeedKeysTableCreateCompanionBuilder,
          $$FeedKeysTableUpdateCompanionBuilder,
          (FeedKey, $$FeedKeysTableReferences),
          FeedKey,
          PrefetchHooks Function({bool feedId})
        > {
  $$FeedKeysTableTableManager(_$AppDatabase db, $FeedKeysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedKeysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedKeysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedKeysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> feedId = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<KeyStatus> status = const Value.absent(),
                Value<DateTime> firstSeenAt = const Value.absent(),
                Value<DateTime> lastSeenAt = const Value.absent(),
              }) => FeedKeysCompanion(
                id: id,
                feedId: feedId,
                key: key,
                status: status,
                firstSeenAt: firstSeenAt,
                lastSeenAt: lastSeenAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int feedId,
                required String key,
                required KeyStatus status,
                required DateTime firstSeenAt,
                required DateTime lastSeenAt,
              }) => FeedKeysCompanion.insert(
                id: id,
                feedId: feedId,
                key: key,
                status: status,
                firstSeenAt: firstSeenAt,
                lastSeenAt: lastSeenAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FeedKeysTable, FeedKey>(table),
                  $$FeedKeysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({feedId = false}) {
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
                    if (feedId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.feedId,
                        referencedTable: $$FeedKeysTableReferences._feedIdTable(
                          db,
                        ),
                        referencedColumn: $$FeedKeysTableReferences
                            ._feedIdTable(db)
                            .id,
                      ) as T;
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

typedef $$FeedKeysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeedKeysTable,
      FeedKey,
      $$FeedKeysTableFilterComposer,
      $$FeedKeysTableOrderingComposer,
      $$FeedKeysTableAnnotationComposer,
      $$FeedKeysTableCreateCompanionBuilder,
      $$FeedKeysTableUpdateCompanionBuilder,
      (FeedKey, $$FeedKeysTableReferences),
      FeedKey,
      PrefetchHooks Function({bool feedId})
    >;
typedef $$ItemsTableCreateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  required int feedId,
  required String itemId,
  Value<String?> guid,
  Value<String?> url,
  Value<String?> title,
  Value<String?> summary,
  Value<String?> contentText,
  Value<String?> contentHtml,
  Value<String?> contentMarkdown,
  Value<String?> datePublished,
  Value<DateTime?> published,
  Value<DateTime?> modified,
  Value<String?> authorName,
  Value<String?> authorKey,
  Value<String?> authorUrl,
  Value<String?> authorAvatar,
  Value<String?> inReplyTo,
  Value<String> tagsJson,
  Value<String> attachmentsJson,
  Value<String?> interactionsJson,
  required String raw,
  Value<String?> signature,
  required SignatureStatus signatureStatus,
  Value<String?> signedBy,
  Value<bool> keyFromItem,
  Value<String?> checkProblem,
  Value<bool> read,
  Value<bool> starred,
  Value<bool> removedByPublisher,
  required DateTime firstSeenAt,
  required DateTime updatedAt,
});
typedef $$ItemsTableUpdateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  Value<int> feedId,
  Value<String> itemId,
  Value<String?> guid,
  Value<String?> url,
  Value<String?> title,
  Value<String?> summary,
  Value<String?> contentText,
  Value<String?> contentHtml,
  Value<String?> contentMarkdown,
  Value<String?> datePublished,
  Value<DateTime?> published,
  Value<DateTime?> modified,
  Value<String?> authorName,
  Value<String?> authorKey,
  Value<String?> authorUrl,
  Value<String?> authorAvatar,
  Value<String?> inReplyTo,
  Value<String> tagsJson,
  Value<String> attachmentsJson,
  Value<String?> interactionsJson,
  Value<String> raw,
  Value<String?> signature,
  Value<SignatureStatus> signatureStatus,
  Value<String?> signedBy,
  Value<bool> keyFromItem,
  Value<String?> checkProblem,
  Value<bool> read,
  Value<bool> starred,
  Value<bool> removedByPublisher,
  Value<DateTime> firstSeenAt,
  Value<DateTime> updatedAt,
});

final class $$ItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ItemsTable, Item> {
  $$ItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FeedsTable _feedIdTable(_$AppDatabase db) =>
      db.feeds.createAlias('items__feed_id__feeds__id');

  $$FeedsTableProcessedTableManager get feedId {
    final $_column = $_itemColumn<int>('feed_id')!;

    final manager = $$FeedsTableTableManager(
      $_db,
      $_db.feeds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_feedIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ItemsTableFilterComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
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

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentText => $composableBuilder(
    column: $table.contentText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHtml => $composableBuilder(
    column: $table.contentHtml,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentMarkdown => $composableBuilder(
    column: $table.contentMarkdown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datePublished => $composableBuilder(
    column: $table.datePublished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get published => $composableBuilder(
    column: $table.published,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorKey => $composableBuilder(
    column: $table.authorKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorUrl => $composableBuilder(
    column: $table.authorUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inReplyTo => $composableBuilder(
    column: $table.inReplyTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attachmentsJson => $composableBuilder(
    column: $table.attachmentsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get interactionsJson => $composableBuilder(
    column: $table.interactionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get raw => $composableBuilder(
    column: $table.raw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SignatureStatus, SignatureStatus, String>
  get signatureStatus => $composableBuilder(
    column: $table.signatureStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get signedBy => $composableBuilder(
    column: $table.signedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get keyFromItem => $composableBuilder(
    column: $table.keyFromItem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkProblem => $composableBuilder(
    column: $table.checkProblem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get read => $composableBuilder(
    column: $table.read,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get starred => $composableBuilder(
    column: $table.starred,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get removedByPublisher => $composableBuilder(
    column: $table.removedByPublisher,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$FeedsTableFilterComposer get feedId {
    final $$FeedsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.feedId,
      referencedTable: $db.feeds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedsTableFilterComposer(
            $db: $db,
            $table: $db.feeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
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

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentText => $composableBuilder(
    column: $table.contentText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHtml => $composableBuilder(
    column: $table.contentHtml,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentMarkdown => $composableBuilder(
    column: $table.contentMarkdown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datePublished => $composableBuilder(
    column: $table.datePublished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get published => $composableBuilder(
    column: $table.published,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorKey => $composableBuilder(
    column: $table.authorKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorUrl => $composableBuilder(
    column: $table.authorUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inReplyTo => $composableBuilder(
    column: $table.inReplyTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attachmentsJson => $composableBuilder(
    column: $table.attachmentsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get interactionsJson => $composableBuilder(
    column: $table.interactionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get raw => $composableBuilder(
    column: $table.raw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signatureStatus => $composableBuilder(
    column: $table.signatureStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signedBy => $composableBuilder(
    column: $table.signedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get keyFromItem => $composableBuilder(
    column: $table.keyFromItem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkProblem => $composableBuilder(
    column: $table.checkProblem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get read => $composableBuilder(
    column: $table.read,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get starred => $composableBuilder(
    column: $table.starred,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get removedByPublisher => $composableBuilder(
    column: $table.removedByPublisher,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FeedsTableOrderingComposer get feedId {
    final $$FeedsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.feedId,
      referencedTable: $db.feeds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedsTableOrderingComposer(
            $db: $db,
            $table: $db.feeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get contentText => $composableBuilder(
    column: $table.contentText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHtml => $composableBuilder(
    column: $table.contentHtml,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentMarkdown => $composableBuilder(
    column: $table.contentMarkdown,
    builder: (column) => column,
  );

  GeneratedColumn<String> get datePublished => $composableBuilder(
    column: $table.datePublished,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get published =>
      $composableBuilder(column: $table.published, builder: (column) => column);

  GeneratedColumn<DateTime> get modified =>
      $composableBuilder(column: $table.modified, builder: (column) => column);

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorKey =>
      $composableBuilder(column: $table.authorKey, builder: (column) => column);

  GeneratedColumn<String> get authorUrl =>
      $composableBuilder(column: $table.authorUrl, builder: (column) => column);

  GeneratedColumn<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inReplyTo =>
      $composableBuilder(column: $table.inReplyTo, builder: (column) => column);

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get attachmentsJson => $composableBuilder(
    column: $table.attachmentsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get interactionsJson => $composableBuilder(
    column: $table.interactionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get raw =>
      $composableBuilder(column: $table.raw, builder: (column) => column);

  GeneratedColumn<String> get signature =>
      $composableBuilder(column: $table.signature, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SignatureStatus, String>
  get signatureStatus => $composableBuilder(
    column: $table.signatureStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get signedBy =>
      $composableBuilder(column: $table.signedBy, builder: (column) => column);

  GeneratedColumn<bool> get keyFromItem => $composableBuilder(
    column: $table.keyFromItem,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checkProblem => $composableBuilder(
    column: $table.checkProblem,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get read =>
      $composableBuilder(column: $table.read, builder: (column) => column);

  GeneratedColumn<bool> get starred =>
      $composableBuilder(column: $table.starred, builder: (column) => column);

  GeneratedColumn<bool> get removedByPublisher => $composableBuilder(
    column: $table.removedByPublisher,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$FeedsTableAnnotationComposer get feedId {
    final $$FeedsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.feedId,
      referencedTable: $db.feeds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedsTableAnnotationComposer(
            $db: $db,
            $table: $db.feeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemsTable,
          Item,
          $$ItemsTableFilterComposer,
          $$ItemsTableOrderingComposer,
          $$ItemsTableAnnotationComposer,
          $$ItemsTableCreateCompanionBuilder,
          $$ItemsTableUpdateCompanionBuilder,
          (Item, $$ItemsTableReferences),
          Item,
          PrefetchHooks Function({bool feedId})
        > {
  $$ItemsTableTableManager(_$AppDatabase db, $ItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> feedId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String?> guid = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> summary = const Value.absent(),
                Value<String?> contentText = const Value.absent(),
                Value<String?> contentHtml = const Value.absent(),
                Value<String?> contentMarkdown = const Value.absent(),
                Value<String?> datePublished = const Value.absent(),
                Value<DateTime?> published = const Value.absent(),
                Value<DateTime?> modified = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                Value<String?> authorKey = const Value.absent(),
                Value<String?> authorUrl = const Value.absent(),
                Value<String?> authorAvatar = const Value.absent(),
                Value<String?> inReplyTo = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> attachmentsJson = const Value.absent(),
                Value<String?> interactionsJson = const Value.absent(),
                Value<String> raw = const Value.absent(),
                Value<String?> signature = const Value.absent(),
                Value<SignatureStatus> signatureStatus = const Value.absent(),
                Value<String?> signedBy = const Value.absent(),
                Value<bool> keyFromItem = const Value.absent(),
                Value<String?> checkProblem = const Value.absent(),
                Value<bool> read = const Value.absent(),
                Value<bool> starred = const Value.absent(),
                Value<bool> removedByPublisher = const Value.absent(),
                Value<DateTime> firstSeenAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ItemsCompanion(
                id: id,
                feedId: feedId,
                itemId: itemId,
                guid: guid,
                url: url,
                title: title,
                summary: summary,
                contentText: contentText,
                contentHtml: contentHtml,
                contentMarkdown: contentMarkdown,
                datePublished: datePublished,
                published: published,
                modified: modified,
                authorName: authorName,
                authorKey: authorKey,
                authorUrl: authorUrl,
                authorAvatar: authorAvatar,
                inReplyTo: inReplyTo,
                tagsJson: tagsJson,
                attachmentsJson: attachmentsJson,
                interactionsJson: interactionsJson,
                raw: raw,
                signature: signature,
                signatureStatus: signatureStatus,
                signedBy: signedBy,
                keyFromItem: keyFromItem,
                checkProblem: checkProblem,
                read: read,
                starred: starred,
                removedByPublisher: removedByPublisher,
                firstSeenAt: firstSeenAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int feedId,
                required String itemId,
                Value<String?> guid = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> summary = const Value.absent(),
                Value<String?> contentText = const Value.absent(),
                Value<String?> contentHtml = const Value.absent(),
                Value<String?> contentMarkdown = const Value.absent(),
                Value<String?> datePublished = const Value.absent(),
                Value<DateTime?> published = const Value.absent(),
                Value<DateTime?> modified = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                Value<String?> authorKey = const Value.absent(),
                Value<String?> authorUrl = const Value.absent(),
                Value<String?> authorAvatar = const Value.absent(),
                Value<String?> inReplyTo = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> attachmentsJson = const Value.absent(),
                Value<String?> interactionsJson = const Value.absent(),
                required String raw,
                Value<String?> signature = const Value.absent(),
                required SignatureStatus signatureStatus,
                Value<String?> signedBy = const Value.absent(),
                Value<bool> keyFromItem = const Value.absent(),
                Value<String?> checkProblem = const Value.absent(),
                Value<bool> read = const Value.absent(),
                Value<bool> starred = const Value.absent(),
                Value<bool> removedByPublisher = const Value.absent(),
                required DateTime firstSeenAt,
                required DateTime updatedAt,
              }) => ItemsCompanion.insert(
                id: id,
                feedId: feedId,
                itemId: itemId,
                guid: guid,
                url: url,
                title: title,
                summary: summary,
                contentText: contentText,
                contentHtml: contentHtml,
                contentMarkdown: contentMarkdown,
                datePublished: datePublished,
                published: published,
                modified: modified,
                authorName: authorName,
                authorKey: authorKey,
                authorUrl: authorUrl,
                authorAvatar: authorAvatar,
                inReplyTo: inReplyTo,
                tagsJson: tagsJson,
                attachmentsJson: attachmentsJson,
                interactionsJson: interactionsJson,
                raw: raw,
                signature: signature,
                signatureStatus: signatureStatus,
                signedBy: signedBy,
                keyFromItem: keyFromItem,
                checkProblem: checkProblem,
                read: read,
                starred: starred,
                removedByPublisher: removedByPublisher,
                firstSeenAt: firstSeenAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemsTable, Item>(table),
                  $$ItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({feedId = false}) {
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
                    if (feedId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.feedId,
                        referencedTable: $$ItemsTableReferences._feedIdTable(
                          db,
                        ),
                        referencedColumn: $$ItemsTableReferences
                            ._feedIdTable(db)
                            .id,
                      ) as T;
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

typedef $$ItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemsTable,
      Item,
      $$ItemsTableFilterComposer,
      $$ItemsTableOrderingComposer,
      $$ItemsTableAnnotationComposer,
      $$ItemsTableCreateCompanionBuilder,
      $$ItemsTableUpdateCompanionBuilder,
      (Item, $$ItemsTableReferences),
      Item,
      PrefetchHooks Function({bool feedId})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$SyncStatesTableCreateCompanionBuilder = SyncStatesCompanion Function({
  Value<int> feedId,
  required String stateJson,
  Value<String> problemsJson,
  Value<String?> movedTo,
  Value<String?> notice,
  required DateTime updatedAt,
});
typedef $$SyncStatesTableUpdateCompanionBuilder = SyncStatesCompanion Function({
  Value<int> feedId,
  Value<String> stateJson,
  Value<String> problemsJson,
  Value<String?> movedTo,
  Value<String?> notice,
  Value<DateTime> updatedAt,
});

final class $$SyncStatesTableReferences
    extends BaseReferences<_$AppDatabase, $SyncStatesTable, SyncState> {
  $$SyncStatesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FeedsTable _feedIdTable(_$AppDatabase db) =>
      db.feeds.createAlias('sync_states__feed_id__feeds__id');

  $$FeedsTableProcessedTableManager get feedId {
    final $_column = $_itemColumn<int>('feed_id')!;

    final manager = $$FeedsTableTableManager(
      $_db,
      $_db.feeds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_feedIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SyncStatesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get stateJson => $composableBuilder(
    column: $table.stateJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get problemsJson => $composableBuilder(
    column: $table.problemsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get movedTo => $composableBuilder(
    column: $table.movedTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notice => $composableBuilder(
    column: $table.notice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$FeedsTableFilterComposer get feedId {
    final $$FeedsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.feedId,
      referencedTable: $db.feeds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedsTableFilterComposer(
            $db: $db,
            $table: $db.feeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get stateJson => $composableBuilder(
    column: $table.stateJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get problemsJson => $composableBuilder(
    column: $table.problemsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get movedTo => $composableBuilder(
    column: $table.movedTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notice => $composableBuilder(
    column: $table.notice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FeedsTableOrderingComposer get feedId {
    final $$FeedsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.feedId,
      referencedTable: $db.feeds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedsTableOrderingComposer(
            $db: $db,
            $table: $db.feeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get stateJson =>
      $composableBuilder(column: $table.stateJson, builder: (column) => column);

  GeneratedColumn<String> get problemsJson => $composableBuilder(
    column: $table.problemsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get movedTo =>
      $composableBuilder(column: $table.movedTo, builder: (column) => column);

  GeneratedColumn<String> get notice =>
      $composableBuilder(column: $table.notice, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$FeedsTableAnnotationComposer get feedId {
    final $$FeedsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.feedId,
      referencedTable: $db.feeds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedsTableAnnotationComposer(
            $db: $db,
            $table: $db.feeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStatesTable,
          SyncState,
          $$SyncStatesTableFilterComposer,
          $$SyncStatesTableOrderingComposer,
          $$SyncStatesTableAnnotationComposer,
          $$SyncStatesTableCreateCompanionBuilder,
          $$SyncStatesTableUpdateCompanionBuilder,
          (SyncState, $$SyncStatesTableReferences),
          SyncState,
          PrefetchHooks Function({bool feedId})
        > {
  $$SyncStatesTableTableManager(_$AppDatabase db, $SyncStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> feedId = const Value.absent(),
                Value<String> stateJson = const Value.absent(),
                Value<String> problemsJson = const Value.absent(),
                Value<String?> movedTo = const Value.absent(),
                Value<String?> notice = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SyncStatesCompanion(
                feedId: feedId,
                stateJson: stateJson,
                problemsJson: problemsJson,
                movedTo: movedTo,
                notice: notice,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> feedId = const Value.absent(),
                required String stateJson,
                Value<String> problemsJson = const Value.absent(),
                Value<String?> movedTo = const Value.absent(),
                Value<String?> notice = const Value.absent(),
                required DateTime updatedAt,
              }) => SyncStatesCompanion.insert(
                feedId: feedId,
                stateJson: stateJson,
                problemsJson: problemsJson,
                movedTo: movedTo,
                notice: notice,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStatesTable, SyncState>(table),
                  $$SyncStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({feedId = false}) {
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
                    if (feedId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.feedId,
                        referencedTable: $$SyncStatesTableReferences
                            ._feedIdTable(db),
                        referencedColumn: $$SyncStatesTableReferences
                            ._feedIdTable(db)
                            .id,
                      ) as T;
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

typedef $$SyncStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStatesTable,
      SyncState,
      $$SyncStatesTableFilterComposer,
      $$SyncStatesTableOrderingComposer,
      $$SyncStatesTableAnnotationComposer,
      $$SyncStatesTableCreateCompanionBuilder,
      $$SyncStatesTableUpdateCompanionBuilder,
      (SyncState, $$SyncStatesTableReferences),
      SyncState,
      PrefetchHooks Function({bool feedId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$FeedListsTableTableManager get feedLists =>
      $$FeedListsTableTableManager(_db, _db.feedLists);
  $$FeedsTableTableManager get feeds =>
      $$FeedsTableTableManager(_db, _db.feeds);
  $$FeedKeysTableTableManager get feedKeys =>
      $$FeedKeysTableTableManager(_db, _db.feedKeys);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$SyncStatesTableTableManager get syncStates =>
      $$SyncStatesTableTableManager(_db, _db.syncStates);
}
