// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tables.dart';

// ignore_for_file: type=lint
class $WalletsTable extends Wallets
    with TableInfo<$WalletsTable, TransactionWallet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WalletsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _walletPkMeta =
      const VerificationMeta('walletPk');
  @override
  late final GeneratedColumn<String> walletPk = GeneratedColumn<String>(
      'wallet_pk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => uuid.v4());
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<String> colour = GeneratedColumn<String>(
      'colour', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _iconNameMeta =
      const VerificationMeta('iconName');
  @override
  late final GeneratedColumn<String> iconName = GeneratedColumn<String>(
      'icon_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dateCreatedMeta =
      const VerificationMeta('dateCreated');
  @override
  late final GeneratedColumn<DateTime> dateCreated = GeneratedColumn<DateTime>(
      'date_created', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: () => new DateTime.now());
  static const VerificationMeta _dateTimeModifiedMeta =
      const VerificationMeta('dateTimeModified');
  @override
  late final GeneratedColumn<DateTime> dateTimeModified =
      GeneratedColumn<DateTime>('date_time_modified', aliasedName, true,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: Constant(DateTime.now()));
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<int> order = GeneratedColumn<int>(
      'order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _currencyFormatMeta =
      const VerificationMeta('currencyFormat');
  @override
  late final GeneratedColumn<String> currencyFormat = GeneratedColumn<String>(
      'currency_format', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _decimalsMeta =
      const VerificationMeta('decimals');
  @override
  late final GeneratedColumn<int> decimals = GeneratedColumn<int>(
      'decimals', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: Constant(2));
  static const VerificationMeta _homePageWidgetDisplayMeta =
      const VerificationMeta('homePageWidgetDisplay');
  @override
  late final GeneratedColumnWithTypeConverter<List<HomePageWidgetDisplay>?,
      String> homePageWidgetDisplay = GeneratedColumn<String>(
          'home_page_widget_display', aliasedName, true,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant(null))
      .withConverter<List<HomePageWidgetDisplay>?>(
          $WalletsTable.$converterhomePageWidgetDisplayn);
  @override
  List<GeneratedColumn> get $columns => [
        walletPk,
        name,
        colour,
        iconName,
        dateCreated,
        dateTimeModified,
        order,
        currency,
        currencyFormat,
        decimals,
        homePageWidgetDisplay
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallets';
  @override
  VerificationContext validateIntegrity(Insertable<TransactionWallet> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('wallet_pk')) {
      context.handle(_walletPkMeta,
          walletPk.isAcceptableOrUnknown(data['wallet_pk']!, _walletPkMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('colour')) {
      context.handle(_colourMeta,
          colour.isAcceptableOrUnknown(data['colour']!, _colourMeta));
    }
    if (data.containsKey('icon_name')) {
      context.handle(_iconNameMeta,
          iconName.isAcceptableOrUnknown(data['icon_name']!, _iconNameMeta));
    }
    if (data.containsKey('date_created')) {
      context.handle(
          _dateCreatedMeta,
          dateCreated.isAcceptableOrUnknown(
              data['date_created']!, _dateCreatedMeta));
    }
    if (data.containsKey('date_time_modified')) {
      context.handle(
          _dateTimeModifiedMeta,
          dateTimeModified.isAcceptableOrUnknown(
              data['date_time_modified']!, _dateTimeModifiedMeta));
    }
    if (data.containsKey('order')) {
      context.handle(
          _orderMeta, order.isAcceptableOrUnknown(data['order']!, _orderMeta));
    } else if (isInserting) {
      context.missing(_orderMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('currency_format')) {
      context.handle(
          _currencyFormatMeta,
          currencyFormat.isAcceptableOrUnknown(
              data['currency_format']!, _currencyFormatMeta));
    }
    if (data.containsKey('decimals')) {
      context.handle(_decimalsMeta,
          decimals.isAcceptableOrUnknown(data['decimals']!, _decimalsMeta));
    }
    context.handle(
        _homePageWidgetDisplayMeta, const VerificationResult.success());
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {walletPk};
  @override
  TransactionWallet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionWallet(
      walletPk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wallet_pk'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      colour: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}colour']),
      iconName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon_name']),
      dateCreated: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_created'])!,
      dateTimeModified: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}date_time_modified']),
      order: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency']),
      currencyFormat: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency_format']),
      decimals: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}decimals'])!,
      homePageWidgetDisplay: $WalletsTable.$converterhomePageWidgetDisplayn
          .fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}home_page_widget_display'])),
    );
  }

  @override
  $WalletsTable createAlias(String alias) {
    return $WalletsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<HomePageWidgetDisplay>, String>
      $converterhomePageWidgetDisplay =
      const HomePageWidgetDisplayListInColumnConverter();
  static TypeConverter<List<HomePageWidgetDisplay>?, String?>
      $converterhomePageWidgetDisplayn =
      NullAwareTypeConverter.wrap($converterhomePageWidgetDisplay);
}

class TransactionWallet extends DataClass
    implements Insertable<TransactionWallet> {
  final String walletPk;
  final String name;
  final String? colour;
  final String? iconName;
  final DateTime dateCreated;
  final DateTime? dateTimeModified;
  final int order;
  final String? currency;
  final String? currencyFormat;
  final int decimals;
  final List<HomePageWidgetDisplay>? homePageWidgetDisplay;
  const TransactionWallet(
      {required this.walletPk,
      required this.name,
      this.colour,
      this.iconName,
      required this.dateCreated,
      this.dateTimeModified,
      required this.order,
      this.currency,
      this.currencyFormat,
      required this.decimals,
      this.homePageWidgetDisplay});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['wallet_pk'] = Variable<String>(walletPk);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || colour != null) {
      map['colour'] = Variable<String>(colour);
    }
    if (!nullToAbsent || iconName != null) {
      map['icon_name'] = Variable<String>(iconName);
    }
    map['date_created'] = Variable<DateTime>(dateCreated);
    if (!nullToAbsent || dateTimeModified != null) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified);
    }
    map['order'] = Variable<int>(order);
    if (!nullToAbsent || currency != null) {
      map['currency'] = Variable<String>(currency);
    }
    if (!nullToAbsent || currencyFormat != null) {
      map['currency_format'] = Variable<String>(currencyFormat);
    }
    map['decimals'] = Variable<int>(decimals);
    if (!nullToAbsent || homePageWidgetDisplay != null) {
      map['home_page_widget_display'] = Variable<String>($WalletsTable
          .$converterhomePageWidgetDisplayn
          .toSql(homePageWidgetDisplay));
    }
    return map;
  }

  WalletsCompanion toCompanion(bool nullToAbsent) {
    return WalletsCompanion(
      walletPk: Value(walletPk),
      name: Value(name),
      colour:
          colour == null && nullToAbsent ? const Value.absent() : Value(colour),
      iconName: iconName == null && nullToAbsent
          ? const Value.absent()
          : Value(iconName),
      dateCreated: Value(dateCreated),
      dateTimeModified: dateTimeModified == null && nullToAbsent
          ? const Value.absent()
          : Value(dateTimeModified),
      order: Value(order),
      currency: currency == null && nullToAbsent
          ? const Value.absent()
          : Value(currency),
      currencyFormat: currencyFormat == null && nullToAbsent
          ? const Value.absent()
          : Value(currencyFormat),
      decimals: Value(decimals),
      homePageWidgetDisplay: homePageWidgetDisplay == null && nullToAbsent
          ? const Value.absent()
          : Value(homePageWidgetDisplay),
    );
  }

  factory TransactionWallet.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionWallet(
      walletPk: serializer.fromJson<String>(json['walletPk']),
      name: serializer.fromJson<String>(json['name']),
      colour: serializer.fromJson<String?>(json['colour']),
      iconName: serializer.fromJson<String?>(json['iconName']),
      dateCreated: serializer.fromJson<DateTime>(json['dateCreated']),
      dateTimeModified:
          serializer.fromJson<DateTime?>(json['dateTimeModified']),
      order: serializer.fromJson<int>(json['order']),
      currency: serializer.fromJson<String?>(json['currency']),
      currencyFormat: serializer.fromJson<String?>(json['currencyFormat']),
      decimals: serializer.fromJson<int>(json['decimals']),
      homePageWidgetDisplay: serializer.fromJson<List<HomePageWidgetDisplay>?>(
          json['homePageWidgetDisplay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'walletPk': serializer.toJson<String>(walletPk),
      'name': serializer.toJson<String>(name),
      'colour': serializer.toJson<String?>(colour),
      'iconName': serializer.toJson<String?>(iconName),
      'dateCreated': serializer.toJson<DateTime>(dateCreated),
      'dateTimeModified': serializer.toJson<DateTime?>(dateTimeModified),
      'order': serializer.toJson<int>(order),
      'currency': serializer.toJson<String?>(currency),
      'currencyFormat': serializer.toJson<String?>(currencyFormat),
      'decimals': serializer.toJson<int>(decimals),
      'homePageWidgetDisplay': serializer
          .toJson<List<HomePageWidgetDisplay>?>(homePageWidgetDisplay),
    };
  }

  TransactionWallet copyWith(
          {String? walletPk,
          String? name,
          Value<String?> colour = const Value.absent(),
          Value<String?> iconName = const Value.absent(),
          DateTime? dateCreated,
          Value<DateTime?> dateTimeModified = const Value.absent(),
          int? order,
          Value<String?> currency = const Value.absent(),
          Value<String?> currencyFormat = const Value.absent(),
          int? decimals,
          Value<List<HomePageWidgetDisplay>?> homePageWidgetDisplay =
              const Value.absent()}) =>
      TransactionWallet(
        walletPk: walletPk ?? this.walletPk,
        name: name ?? this.name,
        colour: colour.present ? colour.value : this.colour,
        iconName: iconName.present ? iconName.value : this.iconName,
        dateCreated: dateCreated ?? this.dateCreated,
        dateTimeModified: dateTimeModified.present
            ? dateTimeModified.value
            : this.dateTimeModified,
        order: order ?? this.order,
        currency: currency.present ? currency.value : this.currency,
        currencyFormat:
            currencyFormat.present ? currencyFormat.value : this.currencyFormat,
        decimals: decimals ?? this.decimals,
        homePageWidgetDisplay: homePageWidgetDisplay.present
            ? homePageWidgetDisplay.value
            : this.homePageWidgetDisplay,
      );
  TransactionWallet copyWithCompanion(WalletsCompanion data) {
    return TransactionWallet(
      walletPk: data.walletPk.present ? data.walletPk.value : this.walletPk,
      name: data.name.present ? data.name.value : this.name,
      colour: data.colour.present ? data.colour.value : this.colour,
      iconName: data.iconName.present ? data.iconName.value : this.iconName,
      dateCreated:
          data.dateCreated.present ? data.dateCreated.value : this.dateCreated,
      dateTimeModified: data.dateTimeModified.present
          ? data.dateTimeModified.value
          : this.dateTimeModified,
      order: data.order.present ? data.order.value : this.order,
      currency: data.currency.present ? data.currency.value : this.currency,
      currencyFormat: data.currencyFormat.present
          ? data.currencyFormat.value
          : this.currencyFormat,
      decimals: data.decimals.present ? data.decimals.value : this.decimals,
      homePageWidgetDisplay: data.homePageWidgetDisplay.present
          ? data.homePageWidgetDisplay.value
          : this.homePageWidgetDisplay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionWallet(')
          ..write('walletPk: $walletPk, ')
          ..write('name: $name, ')
          ..write('colour: $colour, ')
          ..write('iconName: $iconName, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('order: $order, ')
          ..write('currency: $currency, ')
          ..write('currencyFormat: $currencyFormat, ')
          ..write('decimals: $decimals, ')
          ..write('homePageWidgetDisplay: $homePageWidgetDisplay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      walletPk,
      name,
      colour,
      iconName,
      dateCreated,
      dateTimeModified,
      order,
      currency,
      currencyFormat,
      decimals,
      homePageWidgetDisplay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionWallet &&
          other.walletPk == this.walletPk &&
          other.name == this.name &&
          other.colour == this.colour &&
          other.iconName == this.iconName &&
          other.dateCreated == this.dateCreated &&
          other.dateTimeModified == this.dateTimeModified &&
          other.order == this.order &&
          other.currency == this.currency &&
          other.currencyFormat == this.currencyFormat &&
          other.decimals == this.decimals &&
          other.homePageWidgetDisplay == this.homePageWidgetDisplay);
}

class WalletsCompanion extends UpdateCompanion<TransactionWallet> {
  final Value<String> walletPk;
  final Value<String> name;
  final Value<String?> colour;
  final Value<String?> iconName;
  final Value<DateTime> dateCreated;
  final Value<DateTime?> dateTimeModified;
  final Value<int> order;
  final Value<String?> currency;
  final Value<String?> currencyFormat;
  final Value<int> decimals;
  final Value<List<HomePageWidgetDisplay>?> homePageWidgetDisplay;
  final Value<int> rowid;
  const WalletsCompanion({
    this.walletPk = const Value.absent(),
    this.name = const Value.absent(),
    this.colour = const Value.absent(),
    this.iconName = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.order = const Value.absent(),
    this.currency = const Value.absent(),
    this.currencyFormat = const Value.absent(),
    this.decimals = const Value.absent(),
    this.homePageWidgetDisplay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WalletsCompanion.insert({
    this.walletPk = const Value.absent(),
    required String name,
    this.colour = const Value.absent(),
    this.iconName = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    required int order,
    this.currency = const Value.absent(),
    this.currencyFormat = const Value.absent(),
    this.decimals = const Value.absent(),
    this.homePageWidgetDisplay = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : name = Value(name),
        order = Value(order);
  static Insertable<TransactionWallet> custom({
    Expression<String>? walletPk,
    Expression<String>? name,
    Expression<String>? colour,
    Expression<String>? iconName,
    Expression<DateTime>? dateCreated,
    Expression<DateTime>? dateTimeModified,
    Expression<int>? order,
    Expression<String>? currency,
    Expression<String>? currencyFormat,
    Expression<int>? decimals,
    Expression<String>? homePageWidgetDisplay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (walletPk != null) 'wallet_pk': walletPk,
      if (name != null) 'name': name,
      if (colour != null) 'colour': colour,
      if (iconName != null) 'icon_name': iconName,
      if (dateCreated != null) 'date_created': dateCreated,
      if (dateTimeModified != null) 'date_time_modified': dateTimeModified,
      if (order != null) 'order': order,
      if (currency != null) 'currency': currency,
      if (currencyFormat != null) 'currency_format': currencyFormat,
      if (decimals != null) 'decimals': decimals,
      if (homePageWidgetDisplay != null)
        'home_page_widget_display': homePageWidgetDisplay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WalletsCompanion copyWith(
      {Value<String>? walletPk,
      Value<String>? name,
      Value<String?>? colour,
      Value<String?>? iconName,
      Value<DateTime>? dateCreated,
      Value<DateTime?>? dateTimeModified,
      Value<int>? order,
      Value<String?>? currency,
      Value<String?>? currencyFormat,
      Value<int>? decimals,
      Value<List<HomePageWidgetDisplay>?>? homePageWidgetDisplay,
      Value<int>? rowid}) {
    return WalletsCompanion(
      walletPk: walletPk ?? this.walletPk,
      name: name ?? this.name,
      colour: colour ?? this.colour,
      iconName: iconName ?? this.iconName,
      dateCreated: dateCreated ?? this.dateCreated,
      dateTimeModified: dateTimeModified ?? this.dateTimeModified,
      order: order ?? this.order,
      currency: currency ?? this.currency,
      currencyFormat: currencyFormat ?? this.currencyFormat,
      decimals: decimals ?? this.decimals,
      homePageWidgetDisplay:
          homePageWidgetDisplay ?? this.homePageWidgetDisplay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (walletPk.present) {
      map['wallet_pk'] = Variable<String>(walletPk.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colour.present) {
      map['colour'] = Variable<String>(colour.value);
    }
    if (iconName.present) {
      map['icon_name'] = Variable<String>(iconName.value);
    }
    if (dateCreated.present) {
      map['date_created'] = Variable<DateTime>(dateCreated.value);
    }
    if (dateTimeModified.present) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified.value);
    }
    if (order.present) {
      map['order'] = Variable<int>(order.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (currencyFormat.present) {
      map['currency_format'] = Variable<String>(currencyFormat.value);
    }
    if (decimals.present) {
      map['decimals'] = Variable<int>(decimals.value);
    }
    if (homePageWidgetDisplay.present) {
      map['home_page_widget_display'] = Variable<String>($WalletsTable
          .$converterhomePageWidgetDisplayn
          .toSql(homePageWidgetDisplay.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalletsCompanion(')
          ..write('walletPk: $walletPk, ')
          ..write('name: $name, ')
          ..write('colour: $colour, ')
          ..write('iconName: $iconName, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('order: $order, ')
          ..write('currency: $currency, ')
          ..write('currencyFormat: $currencyFormat, ')
          ..write('decimals: $decimals, ')
          ..write('homePageWidgetDisplay: $homePageWidgetDisplay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, TransactionCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoryPkMeta =
      const VerificationMeta('categoryPk');
  @override
  late final GeneratedColumn<String> categoryPk = GeneratedColumn<String>(
      'category_pk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => uuid.v4());
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<String> colour = GeneratedColumn<String>(
      'colour', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _iconNameMeta =
      const VerificationMeta('iconName');
  @override
  late final GeneratedColumn<String> iconName = GeneratedColumn<String>(
      'icon_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emojiIconNameMeta =
      const VerificationMeta('emojiIconName');
  @override
  late final GeneratedColumn<String> emojiIconName = GeneratedColumn<String>(
      'emoji_icon_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dateCreatedMeta =
      const VerificationMeta('dateCreated');
  @override
  late final GeneratedColumn<DateTime> dateCreated = GeneratedColumn<DateTime>(
      'date_created', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: () => new DateTime.now());
  static const VerificationMeta _dateTimeModifiedMeta =
      const VerificationMeta('dateTimeModified');
  @override
  late final GeneratedColumn<DateTime> dateTimeModified =
      GeneratedColumn<DateTime>('date_time_modified', aliasedName, true,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: Constant(DateTime.now()));
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<int> order = GeneratedColumn<int>(
      'order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _incomeMeta = const VerificationMeta('income');
  @override
  late final GeneratedColumn<bool> income = GeneratedColumn<bool>(
      'income', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("income" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _methodAddedMeta =
      const VerificationMeta('methodAdded');
  @override
  late final GeneratedColumnWithTypeConverter<MethodAdded?, int> methodAdded =
      GeneratedColumn<int>('method_added', aliasedName, true,
              type: DriftSqlType.int, requiredDuringInsert: false)
          .withConverter<MethodAdded?>($CategoriesTable.$convertermethodAddedn);
  static const VerificationMeta _mainCategoryPkMeta =
      const VerificationMeta('mainCategoryPk');
  @override
  late final GeneratedColumn<String> mainCategoryPk = GeneratedColumn<String>(
      'main_category_pk', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES categories (category_pk)'),
      defaultValue: const Constant(null));
  @override
  List<GeneratedColumn> get $columns => [
        categoryPk,
        name,
        colour,
        iconName,
        emojiIconName,
        dateCreated,
        dateTimeModified,
        order,
        income,
        methodAdded,
        mainCategoryPk
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
      Insertable<TransactionCategory> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('category_pk')) {
      context.handle(
          _categoryPkMeta,
          categoryPk.isAcceptableOrUnknown(
              data['category_pk']!, _categoryPkMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('colour')) {
      context.handle(_colourMeta,
          colour.isAcceptableOrUnknown(data['colour']!, _colourMeta));
    }
    if (data.containsKey('icon_name')) {
      context.handle(_iconNameMeta,
          iconName.isAcceptableOrUnknown(data['icon_name']!, _iconNameMeta));
    }
    if (data.containsKey('emoji_icon_name')) {
      context.handle(
          _emojiIconNameMeta,
          emojiIconName.isAcceptableOrUnknown(
              data['emoji_icon_name']!, _emojiIconNameMeta));
    }
    if (data.containsKey('date_created')) {
      context.handle(
          _dateCreatedMeta,
          dateCreated.isAcceptableOrUnknown(
              data['date_created']!, _dateCreatedMeta));
    }
    if (data.containsKey('date_time_modified')) {
      context.handle(
          _dateTimeModifiedMeta,
          dateTimeModified.isAcceptableOrUnknown(
              data['date_time_modified']!, _dateTimeModifiedMeta));
    }
    if (data.containsKey('order')) {
      context.handle(
          _orderMeta, order.isAcceptableOrUnknown(data['order']!, _orderMeta));
    } else if (isInserting) {
      context.missing(_orderMeta);
    }
    if (data.containsKey('income')) {
      context.handle(_incomeMeta,
          income.isAcceptableOrUnknown(data['income']!, _incomeMeta));
    }
    context.handle(_methodAddedMeta, const VerificationResult.success());
    if (data.containsKey('main_category_pk')) {
      context.handle(
          _mainCategoryPkMeta,
          mainCategoryPk.isAcceptableOrUnknown(
              data['main_category_pk']!, _mainCategoryPkMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {categoryPk};
  @override
  TransactionCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionCategory(
      categoryPk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_pk'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      colour: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}colour']),
      iconName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon_name']),
      emojiIconName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}emoji_icon_name']),
      dateCreated: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_created'])!,
      dateTimeModified: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}date_time_modified']),
      order: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order'])!,
      income: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}income'])!,
      methodAdded: $CategoriesTable.$convertermethodAddedn.fromSql(
          attachedDatabase.typeMapping
              .read(DriftSqlType.int, data['${effectivePrefix}method_added'])),
      mainCategoryPk: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}main_category_pk']),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MethodAdded, int, int> $convertermethodAdded =
      const EnumIndexConverter<MethodAdded>(MethodAdded.values);
  static JsonTypeConverter2<MethodAdded?, int?, int?> $convertermethodAddedn =
      JsonTypeConverter2.asNullable($convertermethodAdded);
}

class TransactionCategory extends DataClass
    implements Insertable<TransactionCategory> {
  final String categoryPk;
  final String name;
  final String? colour;
  final String? iconName;
  final String? emojiIconName;
  final DateTime dateCreated;
  final DateTime? dateTimeModified;
  final int order;
  final bool income;
  final MethodAdded? methodAdded;
  final String? mainCategoryPk;
  const TransactionCategory(
      {required this.categoryPk,
      required this.name,
      this.colour,
      this.iconName,
      this.emojiIconName,
      required this.dateCreated,
      this.dateTimeModified,
      required this.order,
      required this.income,
      this.methodAdded,
      this.mainCategoryPk});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['category_pk'] = Variable<String>(categoryPk);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || colour != null) {
      map['colour'] = Variable<String>(colour);
    }
    if (!nullToAbsent || iconName != null) {
      map['icon_name'] = Variable<String>(iconName);
    }
    if (!nullToAbsent || emojiIconName != null) {
      map['emoji_icon_name'] = Variable<String>(emojiIconName);
    }
    map['date_created'] = Variable<DateTime>(dateCreated);
    if (!nullToAbsent || dateTimeModified != null) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified);
    }
    map['order'] = Variable<int>(order);
    map['income'] = Variable<bool>(income);
    if (!nullToAbsent || methodAdded != null) {
      map['method_added'] = Variable<int>(
          $CategoriesTable.$convertermethodAddedn.toSql(methodAdded));
    }
    if (!nullToAbsent || mainCategoryPk != null) {
      map['main_category_pk'] = Variable<String>(mainCategoryPk);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      categoryPk: Value(categoryPk),
      name: Value(name),
      colour:
          colour == null && nullToAbsent ? const Value.absent() : Value(colour),
      iconName: iconName == null && nullToAbsent
          ? const Value.absent()
          : Value(iconName),
      emojiIconName: emojiIconName == null && nullToAbsent
          ? const Value.absent()
          : Value(emojiIconName),
      dateCreated: Value(dateCreated),
      dateTimeModified: dateTimeModified == null && nullToAbsent
          ? const Value.absent()
          : Value(dateTimeModified),
      order: Value(order),
      income: Value(income),
      methodAdded: methodAdded == null && nullToAbsent
          ? const Value.absent()
          : Value(methodAdded),
      mainCategoryPk: mainCategoryPk == null && nullToAbsent
          ? const Value.absent()
          : Value(mainCategoryPk),
    );
  }

  factory TransactionCategory.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionCategory(
      categoryPk: serializer.fromJson<String>(json['categoryPk']),
      name: serializer.fromJson<String>(json['name']),
      colour: serializer.fromJson<String?>(json['colour']),
      iconName: serializer.fromJson<String?>(json['iconName']),
      emojiIconName: serializer.fromJson<String?>(json['emojiIconName']),
      dateCreated: serializer.fromJson<DateTime>(json['dateCreated']),
      dateTimeModified:
          serializer.fromJson<DateTime?>(json['dateTimeModified']),
      order: serializer.fromJson<int>(json['order']),
      income: serializer.fromJson<bool>(json['income']),
      methodAdded: $CategoriesTable.$convertermethodAddedn
          .fromJson(serializer.fromJson<int?>(json['methodAdded'])),
      mainCategoryPk: serializer.fromJson<String?>(json['mainCategoryPk']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'categoryPk': serializer.toJson<String>(categoryPk),
      'name': serializer.toJson<String>(name),
      'colour': serializer.toJson<String?>(colour),
      'iconName': serializer.toJson<String?>(iconName),
      'emojiIconName': serializer.toJson<String?>(emojiIconName),
      'dateCreated': serializer.toJson<DateTime>(dateCreated),
      'dateTimeModified': serializer.toJson<DateTime?>(dateTimeModified),
      'order': serializer.toJson<int>(order),
      'income': serializer.toJson<bool>(income),
      'methodAdded': serializer.toJson<int?>(
          $CategoriesTable.$convertermethodAddedn.toJson(methodAdded)),
      'mainCategoryPk': serializer.toJson<String?>(mainCategoryPk),
    };
  }

  TransactionCategory copyWith(
          {String? categoryPk,
          String? name,
          Value<String?> colour = const Value.absent(),
          Value<String?> iconName = const Value.absent(),
          Value<String?> emojiIconName = const Value.absent(),
          DateTime? dateCreated,
          Value<DateTime?> dateTimeModified = const Value.absent(),
          int? order,
          bool? income,
          Value<MethodAdded?> methodAdded = const Value.absent(),
          Value<String?> mainCategoryPk = const Value.absent()}) =>
      TransactionCategory(
        categoryPk: categoryPk ?? this.categoryPk,
        name: name ?? this.name,
        colour: colour.present ? colour.value : this.colour,
        iconName: iconName.present ? iconName.value : this.iconName,
        emojiIconName:
            emojiIconName.present ? emojiIconName.value : this.emojiIconName,
        dateCreated: dateCreated ?? this.dateCreated,
        dateTimeModified: dateTimeModified.present
            ? dateTimeModified.value
            : this.dateTimeModified,
        order: order ?? this.order,
        income: income ?? this.income,
        methodAdded: methodAdded.present ? methodAdded.value : this.methodAdded,
        mainCategoryPk:
            mainCategoryPk.present ? mainCategoryPk.value : this.mainCategoryPk,
      );
  TransactionCategory copyWithCompanion(CategoriesCompanion data) {
    return TransactionCategory(
      categoryPk:
          data.categoryPk.present ? data.categoryPk.value : this.categoryPk,
      name: data.name.present ? data.name.value : this.name,
      colour: data.colour.present ? data.colour.value : this.colour,
      iconName: data.iconName.present ? data.iconName.value : this.iconName,
      emojiIconName: data.emojiIconName.present
          ? data.emojiIconName.value
          : this.emojiIconName,
      dateCreated:
          data.dateCreated.present ? data.dateCreated.value : this.dateCreated,
      dateTimeModified: data.dateTimeModified.present
          ? data.dateTimeModified.value
          : this.dateTimeModified,
      order: data.order.present ? data.order.value : this.order,
      income: data.income.present ? data.income.value : this.income,
      methodAdded:
          data.methodAdded.present ? data.methodAdded.value : this.methodAdded,
      mainCategoryPk: data.mainCategoryPk.present
          ? data.mainCategoryPk.value
          : this.mainCategoryPk,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionCategory(')
          ..write('categoryPk: $categoryPk, ')
          ..write('name: $name, ')
          ..write('colour: $colour, ')
          ..write('iconName: $iconName, ')
          ..write('emojiIconName: $emojiIconName, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('order: $order, ')
          ..write('income: $income, ')
          ..write('methodAdded: $methodAdded, ')
          ..write('mainCategoryPk: $mainCategoryPk')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      categoryPk,
      name,
      colour,
      iconName,
      emojiIconName,
      dateCreated,
      dateTimeModified,
      order,
      income,
      methodAdded,
      mainCategoryPk);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionCategory &&
          other.categoryPk == this.categoryPk &&
          other.name == this.name &&
          other.colour == this.colour &&
          other.iconName == this.iconName &&
          other.emojiIconName == this.emojiIconName &&
          other.dateCreated == this.dateCreated &&
          other.dateTimeModified == this.dateTimeModified &&
          other.order == this.order &&
          other.income == this.income &&
          other.methodAdded == this.methodAdded &&
          other.mainCategoryPk == this.mainCategoryPk);
}

class CategoriesCompanion extends UpdateCompanion<TransactionCategory> {
  final Value<String> categoryPk;
  final Value<String> name;
  final Value<String?> colour;
  final Value<String?> iconName;
  final Value<String?> emojiIconName;
  final Value<DateTime> dateCreated;
  final Value<DateTime?> dateTimeModified;
  final Value<int> order;
  final Value<bool> income;
  final Value<MethodAdded?> methodAdded;
  final Value<String?> mainCategoryPk;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.categoryPk = const Value.absent(),
    this.name = const Value.absent(),
    this.colour = const Value.absent(),
    this.iconName = const Value.absent(),
    this.emojiIconName = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.order = const Value.absent(),
    this.income = const Value.absent(),
    this.methodAdded = const Value.absent(),
    this.mainCategoryPk = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.categoryPk = const Value.absent(),
    required String name,
    this.colour = const Value.absent(),
    this.iconName = const Value.absent(),
    this.emojiIconName = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    required int order,
    this.income = const Value.absent(),
    this.methodAdded = const Value.absent(),
    this.mainCategoryPk = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : name = Value(name),
        order = Value(order);
  static Insertable<TransactionCategory> custom({
    Expression<String>? categoryPk,
    Expression<String>? name,
    Expression<String>? colour,
    Expression<String>? iconName,
    Expression<String>? emojiIconName,
    Expression<DateTime>? dateCreated,
    Expression<DateTime>? dateTimeModified,
    Expression<int>? order,
    Expression<bool>? income,
    Expression<int>? methodAdded,
    Expression<String>? mainCategoryPk,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (categoryPk != null) 'category_pk': categoryPk,
      if (name != null) 'name': name,
      if (colour != null) 'colour': colour,
      if (iconName != null) 'icon_name': iconName,
      if (emojiIconName != null) 'emoji_icon_name': emojiIconName,
      if (dateCreated != null) 'date_created': dateCreated,
      if (dateTimeModified != null) 'date_time_modified': dateTimeModified,
      if (order != null) 'order': order,
      if (income != null) 'income': income,
      if (methodAdded != null) 'method_added': methodAdded,
      if (mainCategoryPk != null) 'main_category_pk': mainCategoryPk,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith(
      {Value<String>? categoryPk,
      Value<String>? name,
      Value<String?>? colour,
      Value<String?>? iconName,
      Value<String?>? emojiIconName,
      Value<DateTime>? dateCreated,
      Value<DateTime?>? dateTimeModified,
      Value<int>? order,
      Value<bool>? income,
      Value<MethodAdded?>? methodAdded,
      Value<String?>? mainCategoryPk,
      Value<int>? rowid}) {
    return CategoriesCompanion(
      categoryPk: categoryPk ?? this.categoryPk,
      name: name ?? this.name,
      colour: colour ?? this.colour,
      iconName: iconName ?? this.iconName,
      emojiIconName: emojiIconName ?? this.emojiIconName,
      dateCreated: dateCreated ?? this.dateCreated,
      dateTimeModified: dateTimeModified ?? this.dateTimeModified,
      order: order ?? this.order,
      income: income ?? this.income,
      methodAdded: methodAdded ?? this.methodAdded,
      mainCategoryPk: mainCategoryPk ?? this.mainCategoryPk,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (categoryPk.present) {
      map['category_pk'] = Variable<String>(categoryPk.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colour.present) {
      map['colour'] = Variable<String>(colour.value);
    }
    if (iconName.present) {
      map['icon_name'] = Variable<String>(iconName.value);
    }
    if (emojiIconName.present) {
      map['emoji_icon_name'] = Variable<String>(emojiIconName.value);
    }
    if (dateCreated.present) {
      map['date_created'] = Variable<DateTime>(dateCreated.value);
    }
    if (dateTimeModified.present) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified.value);
    }
    if (order.present) {
      map['order'] = Variable<int>(order.value);
    }
    if (income.present) {
      map['income'] = Variable<bool>(income.value);
    }
    if (methodAdded.present) {
      map['method_added'] = Variable<int>(
          $CategoriesTable.$convertermethodAddedn.toSql(methodAdded.value));
    }
    if (mainCategoryPk.present) {
      map['main_category_pk'] = Variable<String>(mainCategoryPk.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('categoryPk: $categoryPk, ')
          ..write('name: $name, ')
          ..write('colour: $colour, ')
          ..write('iconName: $iconName, ')
          ..write('emojiIconName: $emojiIconName, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('order: $order, ')
          ..write('income: $income, ')
          ..write('methodAdded: $methodAdded, ')
          ..write('mainCategoryPk: $mainCategoryPk, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ObjectivesTable extends Objectives
    with TableInfo<$ObjectivesTable, Objective> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObjectivesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _objectivePkMeta =
      const VerificationMeta('objectivePk');
  @override
  late final GeneratedColumn<String> objectivePk = GeneratedColumn<String>(
      'objective_pk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => uuid.v4());
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumnWithTypeConverter<ObjectiveType, int> type =
      GeneratedColumn<int>('type', aliasedName, false,
              type: DriftSqlType.int,
              requiredDuringInsert: false,
              defaultValue: Constant(0))
          .withConverter<ObjectiveType>($ObjectivesTable.$convertertype);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<int> order = GeneratedColumn<int>(
      'order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<String> colour = GeneratedColumn<String>(
      'colour', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _dateCreatedMeta =
      const VerificationMeta('dateCreated');
  @override
  late final GeneratedColumn<DateTime> dateCreated = GeneratedColumn<DateTime>(
      'date_created', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: () => new DateTime.now());
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
      'end_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _dateTimeModifiedMeta =
      const VerificationMeta('dateTimeModified');
  @override
  late final GeneratedColumn<DateTime> dateTimeModified =
      GeneratedColumn<DateTime>('date_time_modified', aliasedName, true,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: Constant(DateTime.now()));
  static const VerificationMeta _iconNameMeta =
      const VerificationMeta('iconName');
  @override
  late final GeneratedColumn<String> iconName = GeneratedColumn<String>(
      'icon_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emojiIconNameMeta =
      const VerificationMeta('emojiIconName');
  @override
  late final GeneratedColumn<String> emojiIconName = GeneratedColumn<String>(
      'emoji_icon_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _incomeMeta = const VerificationMeta('income');
  @override
  late final GeneratedColumn<bool> income = GeneratedColumn<bool>(
      'income', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("income" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
      'pinned', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("pinned" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _archivedMeta =
      const VerificationMeta('archived');
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
      'archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("archived" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _walletFkMeta =
      const VerificationMeta('walletFk');
  @override
  late final GeneratedColumn<String> walletFk = GeneratedColumn<String>(
      'wallet_fk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES wallets (wallet_pk)'),
      defaultValue: const Constant("0"));
  @override
  List<GeneratedColumn> get $columns => [
        objectivePk,
        type,
        name,
        amount,
        order,
        colour,
        dateCreated,
        endDate,
        dateTimeModified,
        iconName,
        emojiIconName,
        income,
        pinned,
        archived,
        walletFk
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'objectives';
  @override
  VerificationContext validateIntegrity(Insertable<Objective> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('objective_pk')) {
      context.handle(
          _objectivePkMeta,
          objectivePk.isAcceptableOrUnknown(
              data['objective_pk']!, _objectivePkMeta));
    }
    context.handle(_typeMeta, const VerificationResult.success());
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('order')) {
      context.handle(
          _orderMeta, order.isAcceptableOrUnknown(data['order']!, _orderMeta));
    } else if (isInserting) {
      context.missing(_orderMeta);
    }
    if (data.containsKey('colour')) {
      context.handle(_colourMeta,
          colour.isAcceptableOrUnknown(data['colour']!, _colourMeta));
    }
    if (data.containsKey('date_created')) {
      context.handle(
          _dateCreatedMeta,
          dateCreated.isAcceptableOrUnknown(
              data['date_created']!, _dateCreatedMeta));
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    }
    if (data.containsKey('date_time_modified')) {
      context.handle(
          _dateTimeModifiedMeta,
          dateTimeModified.isAcceptableOrUnknown(
              data['date_time_modified']!, _dateTimeModifiedMeta));
    }
    if (data.containsKey('icon_name')) {
      context.handle(_iconNameMeta,
          iconName.isAcceptableOrUnknown(data['icon_name']!, _iconNameMeta));
    }
    if (data.containsKey('emoji_icon_name')) {
      context.handle(
          _emojiIconNameMeta,
          emojiIconName.isAcceptableOrUnknown(
              data['emoji_icon_name']!, _emojiIconNameMeta));
    }
    if (data.containsKey('income')) {
      context.handle(_incomeMeta,
          income.isAcceptableOrUnknown(data['income']!, _incomeMeta));
    }
    if (data.containsKey('pinned')) {
      context.handle(_pinnedMeta,
          pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta));
    }
    if (data.containsKey('archived')) {
      context.handle(_archivedMeta,
          archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta));
    }
    if (data.containsKey('wallet_fk')) {
      context.handle(_walletFkMeta,
          walletFk.isAcceptableOrUnknown(data['wallet_fk']!, _walletFkMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {objectivePk};
  @override
  Objective map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Objective(
      objectivePk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}objective_pk'])!,
      type: $ObjectivesTable.$convertertype.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}type'])!),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      order: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order'])!,
      colour: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}colour']),
      dateCreated: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_created'])!,
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}end_date']),
      dateTimeModified: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}date_time_modified']),
      iconName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon_name']),
      emojiIconName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}emoji_icon_name']),
      income: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}income'])!,
      pinned: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}pinned'])!,
      archived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}archived'])!,
      walletFk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wallet_fk'])!,
    );
  }

  @override
  $ObjectivesTable createAlias(String alias) {
    return $ObjectivesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ObjectiveType, int, int> $convertertype =
      const EnumIndexConverter<ObjectiveType>(ObjectiveType.values);
}

class Objective extends DataClass implements Insertable<Objective> {
  final String objectivePk;
  final ObjectiveType type;
  final String name;
  final double amount;
  final int order;
  final String? colour;
  final DateTime dateCreated;
  final DateTime? endDate;
  final DateTime? dateTimeModified;
  final String? iconName;
  final String? emojiIconName;
  final bool income;
  final bool pinned;
  final bool archived;
  final String walletFk;
  const Objective(
      {required this.objectivePk,
      required this.type,
      required this.name,
      required this.amount,
      required this.order,
      this.colour,
      required this.dateCreated,
      this.endDate,
      this.dateTimeModified,
      this.iconName,
      this.emojiIconName,
      required this.income,
      required this.pinned,
      required this.archived,
      required this.walletFk});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['objective_pk'] = Variable<String>(objectivePk);
    {
      map['type'] = Variable<int>($ObjectivesTable.$convertertype.toSql(type));
    }
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<double>(amount);
    map['order'] = Variable<int>(order);
    if (!nullToAbsent || colour != null) {
      map['colour'] = Variable<String>(colour);
    }
    map['date_created'] = Variable<DateTime>(dateCreated);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    if (!nullToAbsent || dateTimeModified != null) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified);
    }
    if (!nullToAbsent || iconName != null) {
      map['icon_name'] = Variable<String>(iconName);
    }
    if (!nullToAbsent || emojiIconName != null) {
      map['emoji_icon_name'] = Variable<String>(emojiIconName);
    }
    map['income'] = Variable<bool>(income);
    map['pinned'] = Variable<bool>(pinned);
    map['archived'] = Variable<bool>(archived);
    map['wallet_fk'] = Variable<String>(walletFk);
    return map;
  }

  ObjectivesCompanion toCompanion(bool nullToAbsent) {
    return ObjectivesCompanion(
      objectivePk: Value(objectivePk),
      type: Value(type),
      name: Value(name),
      amount: Value(amount),
      order: Value(order),
      colour:
          colour == null && nullToAbsent ? const Value.absent() : Value(colour),
      dateCreated: Value(dateCreated),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      dateTimeModified: dateTimeModified == null && nullToAbsent
          ? const Value.absent()
          : Value(dateTimeModified),
      iconName: iconName == null && nullToAbsent
          ? const Value.absent()
          : Value(iconName),
      emojiIconName: emojiIconName == null && nullToAbsent
          ? const Value.absent()
          : Value(emojiIconName),
      income: Value(income),
      pinned: Value(pinned),
      archived: Value(archived),
      walletFk: Value(walletFk),
    );
  }

  factory Objective.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Objective(
      objectivePk: serializer.fromJson<String>(json['objectivePk']),
      type: $ObjectivesTable.$convertertype
          .fromJson(serializer.fromJson<int>(json['type'])),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<double>(json['amount']),
      order: serializer.fromJson<int>(json['order']),
      colour: serializer.fromJson<String?>(json['colour']),
      dateCreated: serializer.fromJson<DateTime>(json['dateCreated']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      dateTimeModified:
          serializer.fromJson<DateTime?>(json['dateTimeModified']),
      iconName: serializer.fromJson<String?>(json['iconName']),
      emojiIconName: serializer.fromJson<String?>(json['emojiIconName']),
      income: serializer.fromJson<bool>(json['income']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      archived: serializer.fromJson<bool>(json['archived']),
      walletFk: serializer.fromJson<String>(json['walletFk']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'objectivePk': serializer.toJson<String>(objectivePk),
      'type':
          serializer.toJson<int>($ObjectivesTable.$convertertype.toJson(type)),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<double>(amount),
      'order': serializer.toJson<int>(order),
      'colour': serializer.toJson<String?>(colour),
      'dateCreated': serializer.toJson<DateTime>(dateCreated),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'dateTimeModified': serializer.toJson<DateTime?>(dateTimeModified),
      'iconName': serializer.toJson<String?>(iconName),
      'emojiIconName': serializer.toJson<String?>(emojiIconName),
      'income': serializer.toJson<bool>(income),
      'pinned': serializer.toJson<bool>(pinned),
      'archived': serializer.toJson<bool>(archived),
      'walletFk': serializer.toJson<String>(walletFk),
    };
  }

  Objective copyWith(
          {String? objectivePk,
          ObjectiveType? type,
          String? name,
          double? amount,
          int? order,
          Value<String?> colour = const Value.absent(),
          DateTime? dateCreated,
          Value<DateTime?> endDate = const Value.absent(),
          Value<DateTime?> dateTimeModified = const Value.absent(),
          Value<String?> iconName = const Value.absent(),
          Value<String?> emojiIconName = const Value.absent(),
          bool? income,
          bool? pinned,
          bool? archived,
          String? walletFk}) =>
      Objective(
        objectivePk: objectivePk ?? this.objectivePk,
        type: type ?? this.type,
        name: name ?? this.name,
        amount: amount ?? this.amount,
        order: order ?? this.order,
        colour: colour.present ? colour.value : this.colour,
        dateCreated: dateCreated ?? this.dateCreated,
        endDate: endDate.present ? endDate.value : this.endDate,
        dateTimeModified: dateTimeModified.present
            ? dateTimeModified.value
            : this.dateTimeModified,
        iconName: iconName.present ? iconName.value : this.iconName,
        emojiIconName:
            emojiIconName.present ? emojiIconName.value : this.emojiIconName,
        income: income ?? this.income,
        pinned: pinned ?? this.pinned,
        archived: archived ?? this.archived,
        walletFk: walletFk ?? this.walletFk,
      );
  Objective copyWithCompanion(ObjectivesCompanion data) {
    return Objective(
      objectivePk:
          data.objectivePk.present ? data.objectivePk.value : this.objectivePk,
      type: data.type.present ? data.type.value : this.type,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
      order: data.order.present ? data.order.value : this.order,
      colour: data.colour.present ? data.colour.value : this.colour,
      dateCreated:
          data.dateCreated.present ? data.dateCreated.value : this.dateCreated,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      dateTimeModified: data.dateTimeModified.present
          ? data.dateTimeModified.value
          : this.dateTimeModified,
      iconName: data.iconName.present ? data.iconName.value : this.iconName,
      emojiIconName: data.emojiIconName.present
          ? data.emojiIconName.value
          : this.emojiIconName,
      income: data.income.present ? data.income.value : this.income,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      archived: data.archived.present ? data.archived.value : this.archived,
      walletFk: data.walletFk.present ? data.walletFk.value : this.walletFk,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Objective(')
          ..write('objectivePk: $objectivePk, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('order: $order, ')
          ..write('colour: $colour, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('endDate: $endDate, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('iconName: $iconName, ')
          ..write('emojiIconName: $emojiIconName, ')
          ..write('income: $income, ')
          ..write('pinned: $pinned, ')
          ..write('archived: $archived, ')
          ..write('walletFk: $walletFk')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      objectivePk,
      type,
      name,
      amount,
      order,
      colour,
      dateCreated,
      endDate,
      dateTimeModified,
      iconName,
      emojiIconName,
      income,
      pinned,
      archived,
      walletFk);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Objective &&
          other.objectivePk == this.objectivePk &&
          other.type == this.type &&
          other.name == this.name &&
          other.amount == this.amount &&
          other.order == this.order &&
          other.colour == this.colour &&
          other.dateCreated == this.dateCreated &&
          other.endDate == this.endDate &&
          other.dateTimeModified == this.dateTimeModified &&
          other.iconName == this.iconName &&
          other.emojiIconName == this.emojiIconName &&
          other.income == this.income &&
          other.pinned == this.pinned &&
          other.archived == this.archived &&
          other.walletFk == this.walletFk);
}

class ObjectivesCompanion extends UpdateCompanion<Objective> {
  final Value<String> objectivePk;
  final Value<ObjectiveType> type;
  final Value<String> name;
  final Value<double> amount;
  final Value<int> order;
  final Value<String?> colour;
  final Value<DateTime> dateCreated;
  final Value<DateTime?> endDate;
  final Value<DateTime?> dateTimeModified;
  final Value<String?> iconName;
  final Value<String?> emojiIconName;
  final Value<bool> income;
  final Value<bool> pinned;
  final Value<bool> archived;
  final Value<String> walletFk;
  final Value<int> rowid;
  const ObjectivesCompanion({
    this.objectivePk = const Value.absent(),
    this.type = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.order = const Value.absent(),
    this.colour = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.endDate = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.iconName = const Value.absent(),
    this.emojiIconName = const Value.absent(),
    this.income = const Value.absent(),
    this.pinned = const Value.absent(),
    this.archived = const Value.absent(),
    this.walletFk = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ObjectivesCompanion.insert({
    this.objectivePk = const Value.absent(),
    this.type = const Value.absent(),
    required String name,
    required double amount,
    required int order,
    this.colour = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.endDate = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.iconName = const Value.absent(),
    this.emojiIconName = const Value.absent(),
    this.income = const Value.absent(),
    this.pinned = const Value.absent(),
    this.archived = const Value.absent(),
    this.walletFk = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : name = Value(name),
        amount = Value(amount),
        order = Value(order);
  static Insertable<Objective> custom({
    Expression<String>? objectivePk,
    Expression<int>? type,
    Expression<String>? name,
    Expression<double>? amount,
    Expression<int>? order,
    Expression<String>? colour,
    Expression<DateTime>? dateCreated,
    Expression<DateTime>? endDate,
    Expression<DateTime>? dateTimeModified,
    Expression<String>? iconName,
    Expression<String>? emojiIconName,
    Expression<bool>? income,
    Expression<bool>? pinned,
    Expression<bool>? archived,
    Expression<String>? walletFk,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (objectivePk != null) 'objective_pk': objectivePk,
      if (type != null) 'type': type,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (order != null) 'order': order,
      if (colour != null) 'colour': colour,
      if (dateCreated != null) 'date_created': dateCreated,
      if (endDate != null) 'end_date': endDate,
      if (dateTimeModified != null) 'date_time_modified': dateTimeModified,
      if (iconName != null) 'icon_name': iconName,
      if (emojiIconName != null) 'emoji_icon_name': emojiIconName,
      if (income != null) 'income': income,
      if (pinned != null) 'pinned': pinned,
      if (archived != null) 'archived': archived,
      if (walletFk != null) 'wallet_fk': walletFk,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ObjectivesCompanion copyWith(
      {Value<String>? objectivePk,
      Value<ObjectiveType>? type,
      Value<String>? name,
      Value<double>? amount,
      Value<int>? order,
      Value<String?>? colour,
      Value<DateTime>? dateCreated,
      Value<DateTime?>? endDate,
      Value<DateTime?>? dateTimeModified,
      Value<String?>? iconName,
      Value<String?>? emojiIconName,
      Value<bool>? income,
      Value<bool>? pinned,
      Value<bool>? archived,
      Value<String>? walletFk,
      Value<int>? rowid}) {
    return ObjectivesCompanion(
      objectivePk: objectivePk ?? this.objectivePk,
      type: type ?? this.type,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      order: order ?? this.order,
      colour: colour ?? this.colour,
      dateCreated: dateCreated ?? this.dateCreated,
      endDate: endDate ?? this.endDate,
      dateTimeModified: dateTimeModified ?? this.dateTimeModified,
      iconName: iconName ?? this.iconName,
      emojiIconName: emojiIconName ?? this.emojiIconName,
      income: income ?? this.income,
      pinned: pinned ?? this.pinned,
      archived: archived ?? this.archived,
      walletFk: walletFk ?? this.walletFk,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (objectivePk.present) {
      map['objective_pk'] = Variable<String>(objectivePk.value);
    }
    if (type.present) {
      map['type'] =
          Variable<int>($ObjectivesTable.$convertertype.toSql(type.value));
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (order.present) {
      map['order'] = Variable<int>(order.value);
    }
    if (colour.present) {
      map['colour'] = Variable<String>(colour.value);
    }
    if (dateCreated.present) {
      map['date_created'] = Variable<DateTime>(dateCreated.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (dateTimeModified.present) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified.value);
    }
    if (iconName.present) {
      map['icon_name'] = Variable<String>(iconName.value);
    }
    if (emojiIconName.present) {
      map['emoji_icon_name'] = Variable<String>(emojiIconName.value);
    }
    if (income.present) {
      map['income'] = Variable<bool>(income.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (walletFk.present) {
      map['wallet_fk'] = Variable<String>(walletFk.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObjectivesCompanion(')
          ..write('objectivePk: $objectivePk, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('order: $order, ')
          ..write('colour: $colour, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('endDate: $endDate, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('iconName: $iconName, ')
          ..write('emojiIconName: $emojiIconName, ')
          ..write('income: $income, ')
          ..write('pinned: $pinned, ')
          ..write('archived: $archived, ')
          ..write('walletFk: $walletFk, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Transaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionPkMeta =
      const VerificationMeta('transactionPk');
  @override
  late final GeneratedColumn<String> transactionPk = GeneratedColumn<String>(
      'transaction_pk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => uuid.v4());
  static const VerificationMeta _pairedTransactionFkMeta =
      const VerificationMeta('pairedTransactionFk');
  @override
  late final GeneratedColumn<String> pairedTransactionFk =
      GeneratedColumn<String>('paired_transaction_fk', aliasedName, true,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'REFERENCES transactions (transaction_pk)'),
          defaultValue: const Constant(null));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _categoryFkMeta =
      const VerificationMeta('categoryFk');
  @override
  late final GeneratedColumn<String> categoryFk = GeneratedColumn<String>(
      'category_fk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES categories (category_pk)'));
  static const VerificationMeta _subCategoryFkMeta =
      const VerificationMeta('subCategoryFk');
  @override
  late final GeneratedColumn<String> subCategoryFk = GeneratedColumn<String>(
      'sub_category_fk', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES categories (category_pk)'),
      defaultValue: const Constant(null));
  static const VerificationMeta _walletFkMeta =
      const VerificationMeta('walletFk');
  @override
  late final GeneratedColumn<String> walletFk = GeneratedColumn<String>(
      'wallet_fk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES wallets (wallet_pk)'),
      defaultValue: const Constant("0"));
  static const VerificationMeta _dateCreatedMeta =
      const VerificationMeta('dateCreated');
  @override
  late final GeneratedColumn<DateTime> dateCreated = GeneratedColumn<DateTime>(
      'date_created', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: () => new DateTime.now());
  static const VerificationMeta _dateTimeModifiedMeta =
      const VerificationMeta('dateTimeModified');
  @override
  late final GeneratedColumn<DateTime> dateTimeModified =
      GeneratedColumn<DateTime>('date_time_modified', aliasedName, true,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: Constant(DateTime.now()));
  static const VerificationMeta _originalDateDueMeta =
      const VerificationMeta('originalDateDue');
  @override
  late final GeneratedColumn<DateTime> originalDateDue =
      GeneratedColumn<DateTime>('original_date_due', aliasedName, true,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: Constant(DateTime.now()));
  static const VerificationMeta _incomeMeta = const VerificationMeta('income');
  @override
  late final GeneratedColumn<bool> income = GeneratedColumn<bool>(
      'income', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("income" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _periodLengthMeta =
      const VerificationMeta('periodLength');
  @override
  late final GeneratedColumn<int> periodLength = GeneratedColumn<int>(
      'period_length', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _reoccurrenceMeta =
      const VerificationMeta('reoccurrence');
  @override
  late final GeneratedColumnWithTypeConverter<BudgetReoccurence?, int>
      reoccurrence = GeneratedColumn<int>('reoccurrence', aliasedName, true,
              type: DriftSqlType.int, requiredDuringInsert: false)
          .withConverter<BudgetReoccurence?>(
              $TransactionsTable.$converterreoccurrencen);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
      'end_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _upcomingTransactionNotificationMeta =
      const VerificationMeta('upcomingTransactionNotification');
  @override
  late final GeneratedColumn<bool> upcomingTransactionNotification =
      GeneratedColumn<bool>(
          'upcoming_transaction_notification', aliasedName, true,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("upcoming_transaction_notification" IN (0, 1))'),
          defaultValue: const Constant(true));
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumnWithTypeConverter<TransactionSpecialType?, int>
      type = GeneratedColumn<int>('type', aliasedName, true,
              type: DriftSqlType.int, requiredDuringInsert: false)
          .withConverter<TransactionSpecialType?>(
              $TransactionsTable.$convertertypen);
  static const VerificationMeta _paidMeta = const VerificationMeta('paid');
  @override
  late final GeneratedColumn<bool> paid = GeneratedColumn<bool>(
      'paid', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("paid" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAnotherFutureTransactionMeta =
      const VerificationMeta('createdAnotherFutureTransaction');
  @override
  late final GeneratedColumn<bool> createdAnotherFutureTransaction =
      GeneratedColumn<bool>(
          'created_another_future_transaction', aliasedName, true,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("created_another_future_transaction" IN (0, 1))'),
          defaultValue: const Constant(false));
  static const VerificationMeta _skipPaidMeta =
      const VerificationMeta('skipPaid');
  @override
  late final GeneratedColumn<bool> skipPaid = GeneratedColumn<bool>(
      'skip_paid', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("skip_paid" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _methodAddedMeta =
      const VerificationMeta('methodAdded');
  @override
  late final GeneratedColumnWithTypeConverter<MethodAdded?, int> methodAdded =
      GeneratedColumn<int>('method_added', aliasedName, true,
              type: DriftSqlType.int, requiredDuringInsert: false)
          .withConverter<MethodAdded?>(
              $TransactionsTable.$convertermethodAddedn);
  static const VerificationMeta _transactionOwnerEmailMeta =
      const VerificationMeta('transactionOwnerEmail');
  @override
  late final GeneratedColumn<String> transactionOwnerEmail =
      GeneratedColumn<String>('transaction_owner_email', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _transactionOriginalOwnerEmailMeta =
      const VerificationMeta('transactionOriginalOwnerEmail');
  @override
  late final GeneratedColumn<String> transactionOriginalOwnerEmail =
      GeneratedColumn<String>(
          'transaction_original_owner_email', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sharedKeyMeta =
      const VerificationMeta('sharedKey');
  @override
  late final GeneratedColumn<String> sharedKey = GeneratedColumn<String>(
      'shared_key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sharedOldKeyMeta =
      const VerificationMeta('sharedOldKey');
  @override
  late final GeneratedColumn<String> sharedOldKey = GeneratedColumn<String>(
      'shared_old_key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sharedStatusMeta =
      const VerificationMeta('sharedStatus');
  @override
  late final GeneratedColumnWithTypeConverter<SharedStatus?, int> sharedStatus =
      GeneratedColumn<int>('shared_status', aliasedName, true,
              type: DriftSqlType.int, requiredDuringInsert: false)
          .withConverter<SharedStatus?>(
              $TransactionsTable.$convertersharedStatusn);
  static const VerificationMeta _sharedDateUpdatedMeta =
      const VerificationMeta('sharedDateUpdated');
  @override
  late final GeneratedColumn<DateTime> sharedDateUpdated =
      GeneratedColumn<DateTime>('shared_date_updated', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _sharedReferenceBudgetPkMeta =
      const VerificationMeta('sharedReferenceBudgetPk');
  @override
  late final GeneratedColumn<String> sharedReferenceBudgetPk =
      GeneratedColumn<String>('shared_reference_budget_pk', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _objectiveFkMeta =
      const VerificationMeta('objectiveFk');
  @override
  late final GeneratedColumn<String> objectiveFk = GeneratedColumn<String>(
      'objective_fk', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES objectives (objective_pk)'));
  static const VerificationMeta _objectiveLoanFkMeta =
      const VerificationMeta('objectiveLoanFk');
  @override
  late final GeneratedColumn<String> objectiveLoanFk = GeneratedColumn<String>(
      'objective_loan_fk', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES objectives (objective_pk)'));
  static const VerificationMeta _budgetFksExcludeMeta =
      const VerificationMeta('budgetFksExclude');
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
      budgetFksExclude = GeneratedColumn<String>(
              'budget_fks_exclude', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<List<String>?>(
              $TransactionsTable.$converterbudgetFksExcluden);
  static const VerificationMeta _itemsJsonMeta =
      const VerificationMeta('itemsJson');
  @override
  late final GeneratedColumn<String> itemsJson = GeneratedColumn<String>(
      'items_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        transactionPk,
        pairedTransactionFk,
        name,
        amount,
        note,
        categoryFk,
        subCategoryFk,
        walletFk,
        dateCreated,
        dateTimeModified,
        originalDateDue,
        income,
        periodLength,
        reoccurrence,
        endDate,
        upcomingTransactionNotification,
        type,
        paid,
        createdAnotherFutureTransaction,
        skipPaid,
        methodAdded,
        transactionOwnerEmail,
        transactionOriginalOwnerEmail,
        sharedKey,
        sharedOldKey,
        sharedStatus,
        sharedDateUpdated,
        sharedReferenceBudgetPk,
        objectiveFk,
        objectiveLoanFk,
        budgetFksExclude,
        itemsJson
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(Insertable<Transaction> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_pk')) {
      context.handle(
          _transactionPkMeta,
          transactionPk.isAcceptableOrUnknown(
              data['transaction_pk']!, _transactionPkMeta));
    }
    if (data.containsKey('paired_transaction_fk')) {
      context.handle(
          _pairedTransactionFkMeta,
          pairedTransactionFk.isAcceptableOrUnknown(
              data['paired_transaction_fk']!, _pairedTransactionFkMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('category_fk')) {
      context.handle(
          _categoryFkMeta,
          categoryFk.isAcceptableOrUnknown(
              data['category_fk']!, _categoryFkMeta));
    } else if (isInserting) {
      context.missing(_categoryFkMeta);
    }
    if (data.containsKey('sub_category_fk')) {
      context.handle(
          _subCategoryFkMeta,
          subCategoryFk.isAcceptableOrUnknown(
              data['sub_category_fk']!, _subCategoryFkMeta));
    }
    if (data.containsKey('wallet_fk')) {
      context.handle(_walletFkMeta,
          walletFk.isAcceptableOrUnknown(data['wallet_fk']!, _walletFkMeta));
    }
    if (data.containsKey('date_created')) {
      context.handle(
          _dateCreatedMeta,
          dateCreated.isAcceptableOrUnknown(
              data['date_created']!, _dateCreatedMeta));
    }
    if (data.containsKey('date_time_modified')) {
      context.handle(
          _dateTimeModifiedMeta,
          dateTimeModified.isAcceptableOrUnknown(
              data['date_time_modified']!, _dateTimeModifiedMeta));
    }
    if (data.containsKey('original_date_due')) {
      context.handle(
          _originalDateDueMeta,
          originalDateDue.isAcceptableOrUnknown(
              data['original_date_due']!, _originalDateDueMeta));
    }
    if (data.containsKey('income')) {
      context.handle(_incomeMeta,
          income.isAcceptableOrUnknown(data['income']!, _incomeMeta));
    }
    if (data.containsKey('period_length')) {
      context.handle(
          _periodLengthMeta,
          periodLength.isAcceptableOrUnknown(
              data['period_length']!, _periodLengthMeta));
    }
    context.handle(_reoccurrenceMeta, const VerificationResult.success());
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    }
    if (data.containsKey('upcoming_transaction_notification')) {
      context.handle(
          _upcomingTransactionNotificationMeta,
          upcomingTransactionNotification.isAcceptableOrUnknown(
              data['upcoming_transaction_notification']!,
              _upcomingTransactionNotificationMeta));
    }
    context.handle(_typeMeta, const VerificationResult.success());
    if (data.containsKey('paid')) {
      context.handle(
          _paidMeta, paid.isAcceptableOrUnknown(data['paid']!, _paidMeta));
    }
    if (data.containsKey('created_another_future_transaction')) {
      context.handle(
          _createdAnotherFutureTransactionMeta,
          createdAnotherFutureTransaction.isAcceptableOrUnknown(
              data['created_another_future_transaction']!,
              _createdAnotherFutureTransactionMeta));
    }
    if (data.containsKey('skip_paid')) {
      context.handle(_skipPaidMeta,
          skipPaid.isAcceptableOrUnknown(data['skip_paid']!, _skipPaidMeta));
    }
    context.handle(_methodAddedMeta, const VerificationResult.success());
    if (data.containsKey('transaction_owner_email')) {
      context.handle(
          _transactionOwnerEmailMeta,
          transactionOwnerEmail.isAcceptableOrUnknown(
              data['transaction_owner_email']!, _transactionOwnerEmailMeta));
    }
    if (data.containsKey('transaction_original_owner_email')) {
      context.handle(
          _transactionOriginalOwnerEmailMeta,
          transactionOriginalOwnerEmail.isAcceptableOrUnknown(
              data['transaction_original_owner_email']!,
              _transactionOriginalOwnerEmailMeta));
    }
    if (data.containsKey('shared_key')) {
      context.handle(_sharedKeyMeta,
          sharedKey.isAcceptableOrUnknown(data['shared_key']!, _sharedKeyMeta));
    }
    if (data.containsKey('shared_old_key')) {
      context.handle(
          _sharedOldKeyMeta,
          sharedOldKey.isAcceptableOrUnknown(
              data['shared_old_key']!, _sharedOldKeyMeta));
    }
    context.handle(_sharedStatusMeta, const VerificationResult.success());
    if (data.containsKey('shared_date_updated')) {
      context.handle(
          _sharedDateUpdatedMeta,
          sharedDateUpdated.isAcceptableOrUnknown(
              data['shared_date_updated']!, _sharedDateUpdatedMeta));
    }
    if (data.containsKey('shared_reference_budget_pk')) {
      context.handle(
          _sharedReferenceBudgetPkMeta,
          sharedReferenceBudgetPk.isAcceptableOrUnknown(
              data['shared_reference_budget_pk']!,
              _sharedReferenceBudgetPkMeta));
    }
    if (data.containsKey('objective_fk')) {
      context.handle(
          _objectiveFkMeta,
          objectiveFk.isAcceptableOrUnknown(
              data['objective_fk']!, _objectiveFkMeta));
    }
    if (data.containsKey('objective_loan_fk')) {
      context.handle(
          _objectiveLoanFkMeta,
          objectiveLoanFk.isAcceptableOrUnknown(
              data['objective_loan_fk']!, _objectiveLoanFkMeta));
    }
    context.handle(_budgetFksExcludeMeta, const VerificationResult.success());
    if (data.containsKey('items_json')) {
      context.handle(_itemsJsonMeta,
          itemsJson.isAcceptableOrUnknown(data['items_json']!, _itemsJsonMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionPk};
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      transactionPk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transaction_pk'])!,
      pairedTransactionFk: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}paired_transaction_fk']),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      categoryFk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_fk'])!,
      subCategoryFk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sub_category_fk']),
      walletFk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wallet_fk'])!,
      dateCreated: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_created'])!,
      dateTimeModified: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}date_time_modified']),
      originalDateDue: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}original_date_due']),
      income: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}income'])!,
      periodLength: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}period_length']),
      reoccurrence: $TransactionsTable.$converterreoccurrencen.fromSql(
          attachedDatabase.typeMapping
              .read(DriftSqlType.int, data['${effectivePrefix}reoccurrence'])),
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}end_date']),
      upcomingTransactionNotification: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}upcoming_transaction_notification']),
      type: $TransactionsTable.$convertertypen.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}type'])),
      paid: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}paid'])!,
      createdAnotherFutureTransaction: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}created_another_future_transaction']),
      skipPaid: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}skip_paid'])!,
      methodAdded: $TransactionsTable.$convertermethodAddedn.fromSql(
          attachedDatabase.typeMapping
              .read(DriftSqlType.int, data['${effectivePrefix}method_added'])),
      transactionOwnerEmail: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}transaction_owner_email']),
      transactionOriginalOwnerEmail: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}transaction_original_owner_email']),
      sharedKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shared_key']),
      sharedOldKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shared_old_key']),
      sharedStatus: $TransactionsTable.$convertersharedStatusn.fromSql(
          attachedDatabase.typeMapping
              .read(DriftSqlType.int, data['${effectivePrefix}shared_status'])),
      sharedDateUpdated: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}shared_date_updated']),
      sharedReferenceBudgetPk: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}shared_reference_budget_pk']),
      objectiveFk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}objective_fk']),
      objectiveLoanFk: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}objective_loan_fk']),
      budgetFksExclude: $TransactionsTable.$converterbudgetFksExcluden.fromSql(
          attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}budget_fks_exclude'])),
      itemsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}items_json']),
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BudgetReoccurence, int, int>
      $converterreoccurrence =
      const EnumIndexConverter<BudgetReoccurence>(BudgetReoccurence.values);
  static JsonTypeConverter2<BudgetReoccurence?, int?, int?>
      $converterreoccurrencen =
      JsonTypeConverter2.asNullable($converterreoccurrence);
  static JsonTypeConverter2<TransactionSpecialType, int, int> $convertertype =
      const EnumIndexConverter<TransactionSpecialType>(
          TransactionSpecialType.values);
  static JsonTypeConverter2<TransactionSpecialType?, int?, int?>
      $convertertypen = JsonTypeConverter2.asNullable($convertertype);
  static JsonTypeConverter2<MethodAdded, int, int> $convertermethodAdded =
      const EnumIndexConverter<MethodAdded>(MethodAdded.values);
  static JsonTypeConverter2<MethodAdded?, int?, int?> $convertermethodAddedn =
      JsonTypeConverter2.asNullable($convertermethodAdded);
  static JsonTypeConverter2<SharedStatus, int, int> $convertersharedStatus =
      const EnumIndexConverter<SharedStatus>(SharedStatus.values);
  static JsonTypeConverter2<SharedStatus?, int?, int?> $convertersharedStatusn =
      JsonTypeConverter2.asNullable($convertersharedStatus);
  static TypeConverter<List<String>, String> $converterbudgetFksExclude =
      const StringListInColumnConverter();
  static TypeConverter<List<String>?, String?> $converterbudgetFksExcluden =
      NullAwareTypeConverter.wrap($converterbudgetFksExclude);
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final String transactionPk;
  final String? pairedTransactionFk;
  final String name;
  final double amount;
  final String note;
  final String categoryFk;
  final String? subCategoryFk;
  final String walletFk;
  final DateTime dateCreated;
  final DateTime? dateTimeModified;
  final DateTime? originalDateDue;
  final bool income;
  final int? periodLength;
  final BudgetReoccurence? reoccurrence;
  final DateTime? endDate;
  final bool? upcomingTransactionNotification;
  final TransactionSpecialType? type;
  final bool paid;
  final bool? createdAnotherFutureTransaction;
  final bool skipPaid;
  final MethodAdded? methodAdded;
  final String? transactionOwnerEmail;
  final String? transactionOriginalOwnerEmail;
  final String? sharedKey;
  final String? sharedOldKey;
  final SharedStatus? sharedStatus;
  final DateTime? sharedDateUpdated;
  final String? sharedReferenceBudgetPk;
  final String? objectiveFk;
  final String? objectiveLoanFk;
  final List<String>? budgetFksExclude;

  /// JSON array of line items: name, amount, categoryId?, isGroupItem. Null/empty = none.
  final String? itemsJson;
  const Transaction(
      {required this.transactionPk,
      this.pairedTransactionFk,
      required this.name,
      required this.amount,
      required this.note,
      required this.categoryFk,
      this.subCategoryFk,
      required this.walletFk,
      required this.dateCreated,
      this.dateTimeModified,
      this.originalDateDue,
      required this.income,
      this.periodLength,
      this.reoccurrence,
      this.endDate,
      this.upcomingTransactionNotification,
      this.type,
      required this.paid,
      this.createdAnotherFutureTransaction,
      required this.skipPaid,
      this.methodAdded,
      this.transactionOwnerEmail,
      this.transactionOriginalOwnerEmail,
      this.sharedKey,
      this.sharedOldKey,
      this.sharedStatus,
      this.sharedDateUpdated,
      this.sharedReferenceBudgetPk,
      this.objectiveFk,
      this.objectiveLoanFk,
      this.budgetFksExclude,
      this.itemsJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_pk'] = Variable<String>(transactionPk);
    if (!nullToAbsent || pairedTransactionFk != null) {
      map['paired_transaction_fk'] = Variable<String>(pairedTransactionFk);
    }
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<double>(amount);
    map['note'] = Variable<String>(note);
    map['category_fk'] = Variable<String>(categoryFk);
    if (!nullToAbsent || subCategoryFk != null) {
      map['sub_category_fk'] = Variable<String>(subCategoryFk);
    }
    map['wallet_fk'] = Variable<String>(walletFk);
    map['date_created'] = Variable<DateTime>(dateCreated);
    if (!nullToAbsent || dateTimeModified != null) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified);
    }
    if (!nullToAbsent || originalDateDue != null) {
      map['original_date_due'] = Variable<DateTime>(originalDateDue);
    }
    map['income'] = Variable<bool>(income);
    if (!nullToAbsent || periodLength != null) {
      map['period_length'] = Variable<int>(periodLength);
    }
    if (!nullToAbsent || reoccurrence != null) {
      map['reoccurrence'] = Variable<int>(
          $TransactionsTable.$converterreoccurrencen.toSql(reoccurrence));
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    if (!nullToAbsent || upcomingTransactionNotification != null) {
      map['upcoming_transaction_notification'] =
          Variable<bool>(upcomingTransactionNotification);
    }
    if (!nullToAbsent || type != null) {
      map['type'] =
          Variable<int>($TransactionsTable.$convertertypen.toSql(type));
    }
    map['paid'] = Variable<bool>(paid);
    if (!nullToAbsent || createdAnotherFutureTransaction != null) {
      map['created_another_future_transaction'] =
          Variable<bool>(createdAnotherFutureTransaction);
    }
    map['skip_paid'] = Variable<bool>(skipPaid);
    if (!nullToAbsent || methodAdded != null) {
      map['method_added'] = Variable<int>(
          $TransactionsTable.$convertermethodAddedn.toSql(methodAdded));
    }
    if (!nullToAbsent || transactionOwnerEmail != null) {
      map['transaction_owner_email'] = Variable<String>(transactionOwnerEmail);
    }
    if (!nullToAbsent || transactionOriginalOwnerEmail != null) {
      map['transaction_original_owner_email'] =
          Variable<String>(transactionOriginalOwnerEmail);
    }
    if (!nullToAbsent || sharedKey != null) {
      map['shared_key'] = Variable<String>(sharedKey);
    }
    if (!nullToAbsent || sharedOldKey != null) {
      map['shared_old_key'] = Variable<String>(sharedOldKey);
    }
    if (!nullToAbsent || sharedStatus != null) {
      map['shared_status'] = Variable<int>(
          $TransactionsTable.$convertersharedStatusn.toSql(sharedStatus));
    }
    if (!nullToAbsent || sharedDateUpdated != null) {
      map['shared_date_updated'] = Variable<DateTime>(sharedDateUpdated);
    }
    if (!nullToAbsent || sharedReferenceBudgetPk != null) {
      map['shared_reference_budget_pk'] =
          Variable<String>(sharedReferenceBudgetPk);
    }
    if (!nullToAbsent || objectiveFk != null) {
      map['objective_fk'] = Variable<String>(objectiveFk);
    }
    if (!nullToAbsent || objectiveLoanFk != null) {
      map['objective_loan_fk'] = Variable<String>(objectiveLoanFk);
    }
    if (!nullToAbsent || budgetFksExclude != null) {
      map['budget_fks_exclude'] = Variable<String>($TransactionsTable
          .$converterbudgetFksExcluden
          .toSql(budgetFksExclude));
    }
    if (!nullToAbsent || itemsJson != null) {
      map['items_json'] = Variable<String>(itemsJson);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      transactionPk: Value(transactionPk),
      pairedTransactionFk: pairedTransactionFk == null && nullToAbsent
          ? const Value.absent()
          : Value(pairedTransactionFk),
      name: Value(name),
      amount: Value(amount),
      note: Value(note),
      categoryFk: Value(categoryFk),
      subCategoryFk: subCategoryFk == null && nullToAbsent
          ? const Value.absent()
          : Value(subCategoryFk),
      walletFk: Value(walletFk),
      dateCreated: Value(dateCreated),
      dateTimeModified: dateTimeModified == null && nullToAbsent
          ? const Value.absent()
          : Value(dateTimeModified),
      originalDateDue: originalDateDue == null && nullToAbsent
          ? const Value.absent()
          : Value(originalDateDue),
      income: Value(income),
      periodLength: periodLength == null && nullToAbsent
          ? const Value.absent()
          : Value(periodLength),
      reoccurrence: reoccurrence == null && nullToAbsent
          ? const Value.absent()
          : Value(reoccurrence),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      upcomingTransactionNotification:
          upcomingTransactionNotification == null && nullToAbsent
              ? const Value.absent()
              : Value(upcomingTransactionNotification),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      paid: Value(paid),
      createdAnotherFutureTransaction:
          createdAnotherFutureTransaction == null && nullToAbsent
              ? const Value.absent()
              : Value(createdAnotherFutureTransaction),
      skipPaid: Value(skipPaid),
      methodAdded: methodAdded == null && nullToAbsent
          ? const Value.absent()
          : Value(methodAdded),
      transactionOwnerEmail: transactionOwnerEmail == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionOwnerEmail),
      transactionOriginalOwnerEmail:
          transactionOriginalOwnerEmail == null && nullToAbsent
              ? const Value.absent()
              : Value(transactionOriginalOwnerEmail),
      sharedKey: sharedKey == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedKey),
      sharedOldKey: sharedOldKey == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedOldKey),
      sharedStatus: sharedStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedStatus),
      sharedDateUpdated: sharedDateUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedDateUpdated),
      sharedReferenceBudgetPk: sharedReferenceBudgetPk == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedReferenceBudgetPk),
      objectiveFk: objectiveFk == null && nullToAbsent
          ? const Value.absent()
          : Value(objectiveFk),
      objectiveLoanFk: objectiveLoanFk == null && nullToAbsent
          ? const Value.absent()
          : Value(objectiveLoanFk),
      budgetFksExclude: budgetFksExclude == null && nullToAbsent
          ? const Value.absent()
          : Value(budgetFksExclude),
      itemsJson: itemsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(itemsJson),
    );
  }

  factory Transaction.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      transactionPk: serializer.fromJson<String>(json['transactionPk']),
      pairedTransactionFk:
          serializer.fromJson<String?>(json['pairedTransactionFk']),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<double>(json['amount']),
      note: serializer.fromJson<String>(json['note']),
      categoryFk: serializer.fromJson<String>(json['categoryFk']),
      subCategoryFk: serializer.fromJson<String?>(json['subCategoryFk']),
      walletFk: serializer.fromJson<String>(json['walletFk']),
      dateCreated: serializer.fromJson<DateTime>(json['dateCreated']),
      dateTimeModified:
          serializer.fromJson<DateTime?>(json['dateTimeModified']),
      originalDateDue: serializer.fromJson<DateTime?>(json['originalDateDue']),
      income: serializer.fromJson<bool>(json['income']),
      periodLength: serializer.fromJson<int?>(json['periodLength']),
      reoccurrence: $TransactionsTable.$converterreoccurrencen
          .fromJson(serializer.fromJson<int?>(json['reoccurrence'])),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      upcomingTransactionNotification:
          serializer.fromJson<bool?>(json['upcomingTransactionNotification']),
      type: $TransactionsTable.$convertertypen
          .fromJson(serializer.fromJson<int?>(json['type'])),
      paid: serializer.fromJson<bool>(json['paid']),
      createdAnotherFutureTransaction:
          serializer.fromJson<bool?>(json['createdAnotherFutureTransaction']),
      skipPaid: serializer.fromJson<bool>(json['skipPaid']),
      methodAdded: $TransactionsTable.$convertermethodAddedn
          .fromJson(serializer.fromJson<int?>(json['methodAdded'])),
      transactionOwnerEmail:
          serializer.fromJson<String?>(json['transactionOwnerEmail']),
      transactionOriginalOwnerEmail:
          serializer.fromJson<String?>(json['transactionOriginalOwnerEmail']),
      sharedKey: serializer.fromJson<String?>(json['sharedKey']),
      sharedOldKey: serializer.fromJson<String?>(json['sharedOldKey']),
      sharedStatus: $TransactionsTable.$convertersharedStatusn
          .fromJson(serializer.fromJson<int?>(json['sharedStatus'])),
      sharedDateUpdated:
          serializer.fromJson<DateTime?>(json['sharedDateUpdated']),
      sharedReferenceBudgetPk:
          serializer.fromJson<String?>(json['sharedReferenceBudgetPk']),
      objectiveFk: serializer.fromJson<String?>(json['objectiveFk']),
      objectiveLoanFk: serializer.fromJson<String?>(json['objectiveLoanFk']),
      budgetFksExclude:
          serializer.fromJson<List<String>?>(json['budgetFksExclude']),
      itemsJson: serializer.fromJson<String?>(json['itemsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionPk': serializer.toJson<String>(transactionPk),
      'pairedTransactionFk': serializer.toJson<String?>(pairedTransactionFk),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<double>(amount),
      'note': serializer.toJson<String>(note),
      'categoryFk': serializer.toJson<String>(categoryFk),
      'subCategoryFk': serializer.toJson<String?>(subCategoryFk),
      'walletFk': serializer.toJson<String>(walletFk),
      'dateCreated': serializer.toJson<DateTime>(dateCreated),
      'dateTimeModified': serializer.toJson<DateTime?>(dateTimeModified),
      'originalDateDue': serializer.toJson<DateTime?>(originalDateDue),
      'income': serializer.toJson<bool>(income),
      'periodLength': serializer.toJson<int?>(periodLength),
      'reoccurrence': serializer.toJson<int?>(
          $TransactionsTable.$converterreoccurrencen.toJson(reoccurrence)),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'upcomingTransactionNotification':
          serializer.toJson<bool?>(upcomingTransactionNotification),
      'type': serializer
          .toJson<int?>($TransactionsTable.$convertertypen.toJson(type)),
      'paid': serializer.toJson<bool>(paid),
      'createdAnotherFutureTransaction':
          serializer.toJson<bool?>(createdAnotherFutureTransaction),
      'skipPaid': serializer.toJson<bool>(skipPaid),
      'methodAdded': serializer.toJson<int?>(
          $TransactionsTable.$convertermethodAddedn.toJson(methodAdded)),
      'transactionOwnerEmail':
          serializer.toJson<String?>(transactionOwnerEmail),
      'transactionOriginalOwnerEmail':
          serializer.toJson<String?>(transactionOriginalOwnerEmail),
      'sharedKey': serializer.toJson<String?>(sharedKey),
      'sharedOldKey': serializer.toJson<String?>(sharedOldKey),
      'sharedStatus': serializer.toJson<int?>(
          $TransactionsTable.$convertersharedStatusn.toJson(sharedStatus)),
      'sharedDateUpdated': serializer.toJson<DateTime?>(sharedDateUpdated),
      'sharedReferenceBudgetPk':
          serializer.toJson<String?>(sharedReferenceBudgetPk),
      'objectiveFk': serializer.toJson<String?>(objectiveFk),
      'objectiveLoanFk': serializer.toJson<String?>(objectiveLoanFk),
      'budgetFksExclude': serializer.toJson<List<String>?>(budgetFksExclude),
      'itemsJson': serializer.toJson<String?>(itemsJson),
    };
  }

  Transaction copyWith(
          {String? transactionPk,
          Value<String?> pairedTransactionFk = const Value.absent(),
          String? name,
          double? amount,
          String? note,
          String? categoryFk,
          Value<String?> subCategoryFk = const Value.absent(),
          String? walletFk,
          DateTime? dateCreated,
          Value<DateTime?> dateTimeModified = const Value.absent(),
          Value<DateTime?> originalDateDue = const Value.absent(),
          bool? income,
          Value<int?> periodLength = const Value.absent(),
          Value<BudgetReoccurence?> reoccurrence = const Value.absent(),
          Value<DateTime?> endDate = const Value.absent(),
          Value<bool?> upcomingTransactionNotification = const Value.absent(),
          Value<TransactionSpecialType?> type = const Value.absent(),
          bool? paid,
          Value<bool?> createdAnotherFutureTransaction = const Value.absent(),
          bool? skipPaid,
          Value<MethodAdded?> methodAdded = const Value.absent(),
          Value<String?> transactionOwnerEmail = const Value.absent(),
          Value<String?> transactionOriginalOwnerEmail = const Value.absent(),
          Value<String?> sharedKey = const Value.absent(),
          Value<String?> sharedOldKey = const Value.absent(),
          Value<SharedStatus?> sharedStatus = const Value.absent(),
          Value<DateTime?> sharedDateUpdated = const Value.absent(),
          Value<String?> sharedReferenceBudgetPk = const Value.absent(),
          Value<String?> objectiveFk = const Value.absent(),
          Value<String?> objectiveLoanFk = const Value.absent(),
          Value<List<String>?> budgetFksExclude = const Value.absent(),
          Value<String?> itemsJson = const Value.absent()}) =>
      Transaction(
        transactionPk: transactionPk ?? this.transactionPk,
        pairedTransactionFk: pairedTransactionFk.present
            ? pairedTransactionFk.value
            : this.pairedTransactionFk,
        name: name ?? this.name,
        amount: amount ?? this.amount,
        note: note ?? this.note,
        categoryFk: categoryFk ?? this.categoryFk,
        subCategoryFk:
            subCategoryFk.present ? subCategoryFk.value : this.subCategoryFk,
        walletFk: walletFk ?? this.walletFk,
        dateCreated: dateCreated ?? this.dateCreated,
        dateTimeModified: dateTimeModified.present
            ? dateTimeModified.value
            : this.dateTimeModified,
        originalDateDue: originalDateDue.present
            ? originalDateDue.value
            : this.originalDateDue,
        income: income ?? this.income,
        periodLength:
            periodLength.present ? periodLength.value : this.periodLength,
        reoccurrence:
            reoccurrence.present ? reoccurrence.value : this.reoccurrence,
        endDate: endDate.present ? endDate.value : this.endDate,
        upcomingTransactionNotification: upcomingTransactionNotification.present
            ? upcomingTransactionNotification.value
            : this.upcomingTransactionNotification,
        type: type.present ? type.value : this.type,
        paid: paid ?? this.paid,
        createdAnotherFutureTransaction: createdAnotherFutureTransaction.present
            ? createdAnotherFutureTransaction.value
            : this.createdAnotherFutureTransaction,
        skipPaid: skipPaid ?? this.skipPaid,
        methodAdded: methodAdded.present ? methodAdded.value : this.methodAdded,
        transactionOwnerEmail: transactionOwnerEmail.present
            ? transactionOwnerEmail.value
            : this.transactionOwnerEmail,
        transactionOriginalOwnerEmail: transactionOriginalOwnerEmail.present
            ? transactionOriginalOwnerEmail.value
            : this.transactionOriginalOwnerEmail,
        sharedKey: sharedKey.present ? sharedKey.value : this.sharedKey,
        sharedOldKey:
            sharedOldKey.present ? sharedOldKey.value : this.sharedOldKey,
        sharedStatus:
            sharedStatus.present ? sharedStatus.value : this.sharedStatus,
        sharedDateUpdated: sharedDateUpdated.present
            ? sharedDateUpdated.value
            : this.sharedDateUpdated,
        sharedReferenceBudgetPk: sharedReferenceBudgetPk.present
            ? sharedReferenceBudgetPk.value
            : this.sharedReferenceBudgetPk,
        objectiveFk: objectiveFk.present ? objectiveFk.value : this.objectiveFk,
        objectiveLoanFk: objectiveLoanFk.present
            ? objectiveLoanFk.value
            : this.objectiveLoanFk,
        budgetFksExclude: budgetFksExclude.present
            ? budgetFksExclude.value
            : this.budgetFksExclude,
        itemsJson: itemsJson.present ? itemsJson.value : this.itemsJson,
      );
  Transaction copyWithCompanion(TransactionsCompanion data) {
    return Transaction(
      transactionPk: data.transactionPk.present
          ? data.transactionPk.value
          : this.transactionPk,
      pairedTransactionFk: data.pairedTransactionFk.present
          ? data.pairedTransactionFk.value
          : this.pairedTransactionFk,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
      note: data.note.present ? data.note.value : this.note,
      categoryFk:
          data.categoryFk.present ? data.categoryFk.value : this.categoryFk,
      subCategoryFk: data.subCategoryFk.present
          ? data.subCategoryFk.value
          : this.subCategoryFk,
      walletFk: data.walletFk.present ? data.walletFk.value : this.walletFk,
      dateCreated:
          data.dateCreated.present ? data.dateCreated.value : this.dateCreated,
      dateTimeModified: data.dateTimeModified.present
          ? data.dateTimeModified.value
          : this.dateTimeModified,
      originalDateDue: data.originalDateDue.present
          ? data.originalDateDue.value
          : this.originalDateDue,
      income: data.income.present ? data.income.value : this.income,
      periodLength: data.periodLength.present
          ? data.periodLength.value
          : this.periodLength,
      reoccurrence: data.reoccurrence.present
          ? data.reoccurrence.value
          : this.reoccurrence,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      upcomingTransactionNotification:
          data.upcomingTransactionNotification.present
              ? data.upcomingTransactionNotification.value
              : this.upcomingTransactionNotification,
      type: data.type.present ? data.type.value : this.type,
      paid: data.paid.present ? data.paid.value : this.paid,
      createdAnotherFutureTransaction:
          data.createdAnotherFutureTransaction.present
              ? data.createdAnotherFutureTransaction.value
              : this.createdAnotherFutureTransaction,
      skipPaid: data.skipPaid.present ? data.skipPaid.value : this.skipPaid,
      methodAdded:
          data.methodAdded.present ? data.methodAdded.value : this.methodAdded,
      transactionOwnerEmail: data.transactionOwnerEmail.present
          ? data.transactionOwnerEmail.value
          : this.transactionOwnerEmail,
      transactionOriginalOwnerEmail: data.transactionOriginalOwnerEmail.present
          ? data.transactionOriginalOwnerEmail.value
          : this.transactionOriginalOwnerEmail,
      sharedKey: data.sharedKey.present ? data.sharedKey.value : this.sharedKey,
      sharedOldKey: data.sharedOldKey.present
          ? data.sharedOldKey.value
          : this.sharedOldKey,
      sharedStatus: data.sharedStatus.present
          ? data.sharedStatus.value
          : this.sharedStatus,
      sharedDateUpdated: data.sharedDateUpdated.present
          ? data.sharedDateUpdated.value
          : this.sharedDateUpdated,
      sharedReferenceBudgetPk: data.sharedReferenceBudgetPk.present
          ? data.sharedReferenceBudgetPk.value
          : this.sharedReferenceBudgetPk,
      objectiveFk:
          data.objectiveFk.present ? data.objectiveFk.value : this.objectiveFk,
      objectiveLoanFk: data.objectiveLoanFk.present
          ? data.objectiveLoanFk.value
          : this.objectiveLoanFk,
      budgetFksExclude: data.budgetFksExclude.present
          ? data.budgetFksExclude.value
          : this.budgetFksExclude,
      itemsJson: data.itemsJson.present ? data.itemsJson.value : this.itemsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('transactionPk: $transactionPk, ')
          ..write('pairedTransactionFk: $pairedTransactionFk, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('categoryFk: $categoryFk, ')
          ..write('subCategoryFk: $subCategoryFk, ')
          ..write('walletFk: $walletFk, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('originalDateDue: $originalDateDue, ')
          ..write('income: $income, ')
          ..write('periodLength: $periodLength, ')
          ..write('reoccurrence: $reoccurrence, ')
          ..write('endDate: $endDate, ')
          ..write(
              'upcomingTransactionNotification: $upcomingTransactionNotification, ')
          ..write('type: $type, ')
          ..write('paid: $paid, ')
          ..write(
              'createdAnotherFutureTransaction: $createdAnotherFutureTransaction, ')
          ..write('skipPaid: $skipPaid, ')
          ..write('methodAdded: $methodAdded, ')
          ..write('transactionOwnerEmail: $transactionOwnerEmail, ')
          ..write(
              'transactionOriginalOwnerEmail: $transactionOriginalOwnerEmail, ')
          ..write('sharedKey: $sharedKey, ')
          ..write('sharedOldKey: $sharedOldKey, ')
          ..write('sharedStatus: $sharedStatus, ')
          ..write('sharedDateUpdated: $sharedDateUpdated, ')
          ..write('sharedReferenceBudgetPk: $sharedReferenceBudgetPk, ')
          ..write('objectiveFk: $objectiveFk, ')
          ..write('objectiveLoanFk: $objectiveLoanFk, ')
          ..write('budgetFksExclude: $budgetFksExclude, ')
          ..write('itemsJson: $itemsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        transactionPk,
        pairedTransactionFk,
        name,
        amount,
        note,
        categoryFk,
        subCategoryFk,
        walletFk,
        dateCreated,
        dateTimeModified,
        originalDateDue,
        income,
        periodLength,
        reoccurrence,
        endDate,
        upcomingTransactionNotification,
        type,
        paid,
        createdAnotherFutureTransaction,
        skipPaid,
        methodAdded,
        transactionOwnerEmail,
        transactionOriginalOwnerEmail,
        sharedKey,
        sharedOldKey,
        sharedStatus,
        sharedDateUpdated,
        sharedReferenceBudgetPk,
        objectiveFk,
        objectiveLoanFk,
        budgetFksExclude,
        itemsJson
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.transactionPk == this.transactionPk &&
          other.pairedTransactionFk == this.pairedTransactionFk &&
          other.name == this.name &&
          other.amount == this.amount &&
          other.note == this.note &&
          other.categoryFk == this.categoryFk &&
          other.subCategoryFk == this.subCategoryFk &&
          other.walletFk == this.walletFk &&
          other.dateCreated == this.dateCreated &&
          other.dateTimeModified == this.dateTimeModified &&
          other.originalDateDue == this.originalDateDue &&
          other.income == this.income &&
          other.periodLength == this.periodLength &&
          other.reoccurrence == this.reoccurrence &&
          other.endDate == this.endDate &&
          other.upcomingTransactionNotification ==
              this.upcomingTransactionNotification &&
          other.type == this.type &&
          other.paid == this.paid &&
          other.createdAnotherFutureTransaction ==
              this.createdAnotherFutureTransaction &&
          other.skipPaid == this.skipPaid &&
          other.methodAdded == this.methodAdded &&
          other.transactionOwnerEmail == this.transactionOwnerEmail &&
          other.transactionOriginalOwnerEmail ==
              this.transactionOriginalOwnerEmail &&
          other.sharedKey == this.sharedKey &&
          other.sharedOldKey == this.sharedOldKey &&
          other.sharedStatus == this.sharedStatus &&
          other.sharedDateUpdated == this.sharedDateUpdated &&
          other.sharedReferenceBudgetPk == this.sharedReferenceBudgetPk &&
          other.objectiveFk == this.objectiveFk &&
          other.objectiveLoanFk == this.objectiveLoanFk &&
          other.budgetFksExclude == this.budgetFksExclude &&
          other.itemsJson == this.itemsJson);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<String> transactionPk;
  final Value<String?> pairedTransactionFk;
  final Value<String> name;
  final Value<double> amount;
  final Value<String> note;
  final Value<String> categoryFk;
  final Value<String?> subCategoryFk;
  final Value<String> walletFk;
  final Value<DateTime> dateCreated;
  final Value<DateTime?> dateTimeModified;
  final Value<DateTime?> originalDateDue;
  final Value<bool> income;
  final Value<int?> periodLength;
  final Value<BudgetReoccurence?> reoccurrence;
  final Value<DateTime?> endDate;
  final Value<bool?> upcomingTransactionNotification;
  final Value<TransactionSpecialType?> type;
  final Value<bool> paid;
  final Value<bool?> createdAnotherFutureTransaction;
  final Value<bool> skipPaid;
  final Value<MethodAdded?> methodAdded;
  final Value<String?> transactionOwnerEmail;
  final Value<String?> transactionOriginalOwnerEmail;
  final Value<String?> sharedKey;
  final Value<String?> sharedOldKey;
  final Value<SharedStatus?> sharedStatus;
  final Value<DateTime?> sharedDateUpdated;
  final Value<String?> sharedReferenceBudgetPk;
  final Value<String?> objectiveFk;
  final Value<String?> objectiveLoanFk;
  final Value<List<String>?> budgetFksExclude;
  final Value<String?> itemsJson;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.transactionPk = const Value.absent(),
    this.pairedTransactionFk = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.note = const Value.absent(),
    this.categoryFk = const Value.absent(),
    this.subCategoryFk = const Value.absent(),
    this.walletFk = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.originalDateDue = const Value.absent(),
    this.income = const Value.absent(),
    this.periodLength = const Value.absent(),
    this.reoccurrence = const Value.absent(),
    this.endDate = const Value.absent(),
    this.upcomingTransactionNotification = const Value.absent(),
    this.type = const Value.absent(),
    this.paid = const Value.absent(),
    this.createdAnotherFutureTransaction = const Value.absent(),
    this.skipPaid = const Value.absent(),
    this.methodAdded = const Value.absent(),
    this.transactionOwnerEmail = const Value.absent(),
    this.transactionOriginalOwnerEmail = const Value.absent(),
    this.sharedKey = const Value.absent(),
    this.sharedOldKey = const Value.absent(),
    this.sharedStatus = const Value.absent(),
    this.sharedDateUpdated = const Value.absent(),
    this.sharedReferenceBudgetPk = const Value.absent(),
    this.objectiveFk = const Value.absent(),
    this.objectiveLoanFk = const Value.absent(),
    this.budgetFksExclude = const Value.absent(),
    this.itemsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.transactionPk = const Value.absent(),
    this.pairedTransactionFk = const Value.absent(),
    required String name,
    required double amount,
    required String note,
    required String categoryFk,
    this.subCategoryFk = const Value.absent(),
    this.walletFk = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.originalDateDue = const Value.absent(),
    this.income = const Value.absent(),
    this.periodLength = const Value.absent(),
    this.reoccurrence = const Value.absent(),
    this.endDate = const Value.absent(),
    this.upcomingTransactionNotification = const Value.absent(),
    this.type = const Value.absent(),
    this.paid = const Value.absent(),
    this.createdAnotherFutureTransaction = const Value.absent(),
    this.skipPaid = const Value.absent(),
    this.methodAdded = const Value.absent(),
    this.transactionOwnerEmail = const Value.absent(),
    this.transactionOriginalOwnerEmail = const Value.absent(),
    this.sharedKey = const Value.absent(),
    this.sharedOldKey = const Value.absent(),
    this.sharedStatus = const Value.absent(),
    this.sharedDateUpdated = const Value.absent(),
    this.sharedReferenceBudgetPk = const Value.absent(),
    this.objectiveFk = const Value.absent(),
    this.objectiveLoanFk = const Value.absent(),
    this.budgetFksExclude = const Value.absent(),
    this.itemsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : name = Value(name),
        amount = Value(amount),
        note = Value(note),
        categoryFk = Value(categoryFk);
  static Insertable<Transaction> custom({
    Expression<String>? transactionPk,
    Expression<String>? pairedTransactionFk,
    Expression<String>? name,
    Expression<double>? amount,
    Expression<String>? note,
    Expression<String>? categoryFk,
    Expression<String>? subCategoryFk,
    Expression<String>? walletFk,
    Expression<DateTime>? dateCreated,
    Expression<DateTime>? dateTimeModified,
    Expression<DateTime>? originalDateDue,
    Expression<bool>? income,
    Expression<int>? periodLength,
    Expression<int>? reoccurrence,
    Expression<DateTime>? endDate,
    Expression<bool>? upcomingTransactionNotification,
    Expression<int>? type,
    Expression<bool>? paid,
    Expression<bool>? createdAnotherFutureTransaction,
    Expression<bool>? skipPaid,
    Expression<int>? methodAdded,
    Expression<String>? transactionOwnerEmail,
    Expression<String>? transactionOriginalOwnerEmail,
    Expression<String>? sharedKey,
    Expression<String>? sharedOldKey,
    Expression<int>? sharedStatus,
    Expression<DateTime>? sharedDateUpdated,
    Expression<String>? sharedReferenceBudgetPk,
    Expression<String>? objectiveFk,
    Expression<String>? objectiveLoanFk,
    Expression<String>? budgetFksExclude,
    Expression<String>? itemsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (transactionPk != null) 'transaction_pk': transactionPk,
      if (pairedTransactionFk != null)
        'paired_transaction_fk': pairedTransactionFk,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (note != null) 'note': note,
      if (categoryFk != null) 'category_fk': categoryFk,
      if (subCategoryFk != null) 'sub_category_fk': subCategoryFk,
      if (walletFk != null) 'wallet_fk': walletFk,
      if (dateCreated != null) 'date_created': dateCreated,
      if (dateTimeModified != null) 'date_time_modified': dateTimeModified,
      if (originalDateDue != null) 'original_date_due': originalDateDue,
      if (income != null) 'income': income,
      if (periodLength != null) 'period_length': periodLength,
      if (reoccurrence != null) 'reoccurrence': reoccurrence,
      if (endDate != null) 'end_date': endDate,
      if (upcomingTransactionNotification != null)
        'upcoming_transaction_notification': upcomingTransactionNotification,
      if (type != null) 'type': type,
      if (paid != null) 'paid': paid,
      if (createdAnotherFutureTransaction != null)
        'created_another_future_transaction': createdAnotherFutureTransaction,
      if (skipPaid != null) 'skip_paid': skipPaid,
      if (methodAdded != null) 'method_added': methodAdded,
      if (transactionOwnerEmail != null)
        'transaction_owner_email': transactionOwnerEmail,
      if (transactionOriginalOwnerEmail != null)
        'transaction_original_owner_email': transactionOriginalOwnerEmail,
      if (sharedKey != null) 'shared_key': sharedKey,
      if (sharedOldKey != null) 'shared_old_key': sharedOldKey,
      if (sharedStatus != null) 'shared_status': sharedStatus,
      if (sharedDateUpdated != null) 'shared_date_updated': sharedDateUpdated,
      if (sharedReferenceBudgetPk != null)
        'shared_reference_budget_pk': sharedReferenceBudgetPk,
      if (objectiveFk != null) 'objective_fk': objectiveFk,
      if (objectiveLoanFk != null) 'objective_loan_fk': objectiveLoanFk,
      if (budgetFksExclude != null) 'budget_fks_exclude': budgetFksExclude,
      if (itemsJson != null) 'items_json': itemsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith(
      {Value<String>? transactionPk,
      Value<String?>? pairedTransactionFk,
      Value<String>? name,
      Value<double>? amount,
      Value<String>? note,
      Value<String>? categoryFk,
      Value<String?>? subCategoryFk,
      Value<String>? walletFk,
      Value<DateTime>? dateCreated,
      Value<DateTime?>? dateTimeModified,
      Value<DateTime?>? originalDateDue,
      Value<bool>? income,
      Value<int?>? periodLength,
      Value<BudgetReoccurence?>? reoccurrence,
      Value<DateTime?>? endDate,
      Value<bool?>? upcomingTransactionNotification,
      Value<TransactionSpecialType?>? type,
      Value<bool>? paid,
      Value<bool?>? createdAnotherFutureTransaction,
      Value<bool>? skipPaid,
      Value<MethodAdded?>? methodAdded,
      Value<String?>? transactionOwnerEmail,
      Value<String?>? transactionOriginalOwnerEmail,
      Value<String?>? sharedKey,
      Value<String?>? sharedOldKey,
      Value<SharedStatus?>? sharedStatus,
      Value<DateTime?>? sharedDateUpdated,
      Value<String?>? sharedReferenceBudgetPk,
      Value<String?>? objectiveFk,
      Value<String?>? objectiveLoanFk,
      Value<List<String>?>? budgetFksExclude,
      Value<String?>? itemsJson,
      Value<int>? rowid}) {
    return TransactionsCompanion(
      transactionPk: transactionPk ?? this.transactionPk,
      pairedTransactionFk: pairedTransactionFk ?? this.pairedTransactionFk,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      categoryFk: categoryFk ?? this.categoryFk,
      subCategoryFk: subCategoryFk ?? this.subCategoryFk,
      walletFk: walletFk ?? this.walletFk,
      dateCreated: dateCreated ?? this.dateCreated,
      dateTimeModified: dateTimeModified ?? this.dateTimeModified,
      originalDateDue: originalDateDue ?? this.originalDateDue,
      income: income ?? this.income,
      periodLength: periodLength ?? this.periodLength,
      reoccurrence: reoccurrence ?? this.reoccurrence,
      endDate: endDate ?? this.endDate,
      upcomingTransactionNotification: upcomingTransactionNotification ??
          this.upcomingTransactionNotification,
      type: type ?? this.type,
      paid: paid ?? this.paid,
      createdAnotherFutureTransaction: createdAnotherFutureTransaction ??
          this.createdAnotherFutureTransaction,
      skipPaid: skipPaid ?? this.skipPaid,
      methodAdded: methodAdded ?? this.methodAdded,
      transactionOwnerEmail:
          transactionOwnerEmail ?? this.transactionOwnerEmail,
      transactionOriginalOwnerEmail:
          transactionOriginalOwnerEmail ?? this.transactionOriginalOwnerEmail,
      sharedKey: sharedKey ?? this.sharedKey,
      sharedOldKey: sharedOldKey ?? this.sharedOldKey,
      sharedStatus: sharedStatus ?? this.sharedStatus,
      sharedDateUpdated: sharedDateUpdated ?? this.sharedDateUpdated,
      sharedReferenceBudgetPk:
          sharedReferenceBudgetPk ?? this.sharedReferenceBudgetPk,
      objectiveFk: objectiveFk ?? this.objectiveFk,
      objectiveLoanFk: objectiveLoanFk ?? this.objectiveLoanFk,
      budgetFksExclude: budgetFksExclude ?? this.budgetFksExclude,
      itemsJson: itemsJson ?? this.itemsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionPk.present) {
      map['transaction_pk'] = Variable<String>(transactionPk.value);
    }
    if (pairedTransactionFk.present) {
      map['paired_transaction_fk'] =
          Variable<String>(pairedTransactionFk.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (categoryFk.present) {
      map['category_fk'] = Variable<String>(categoryFk.value);
    }
    if (subCategoryFk.present) {
      map['sub_category_fk'] = Variable<String>(subCategoryFk.value);
    }
    if (walletFk.present) {
      map['wallet_fk'] = Variable<String>(walletFk.value);
    }
    if (dateCreated.present) {
      map['date_created'] = Variable<DateTime>(dateCreated.value);
    }
    if (dateTimeModified.present) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified.value);
    }
    if (originalDateDue.present) {
      map['original_date_due'] = Variable<DateTime>(originalDateDue.value);
    }
    if (income.present) {
      map['income'] = Variable<bool>(income.value);
    }
    if (periodLength.present) {
      map['period_length'] = Variable<int>(periodLength.value);
    }
    if (reoccurrence.present) {
      map['reoccurrence'] = Variable<int>(
          $TransactionsTable.$converterreoccurrencen.toSql(reoccurrence.value));
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (upcomingTransactionNotification.present) {
      map['upcoming_transaction_notification'] =
          Variable<bool>(upcomingTransactionNotification.value);
    }
    if (type.present) {
      map['type'] =
          Variable<int>($TransactionsTable.$convertertypen.toSql(type.value));
    }
    if (paid.present) {
      map['paid'] = Variable<bool>(paid.value);
    }
    if (createdAnotherFutureTransaction.present) {
      map['created_another_future_transaction'] =
          Variable<bool>(createdAnotherFutureTransaction.value);
    }
    if (skipPaid.present) {
      map['skip_paid'] = Variable<bool>(skipPaid.value);
    }
    if (methodAdded.present) {
      map['method_added'] = Variable<int>(
          $TransactionsTable.$convertermethodAddedn.toSql(methodAdded.value));
    }
    if (transactionOwnerEmail.present) {
      map['transaction_owner_email'] =
          Variable<String>(transactionOwnerEmail.value);
    }
    if (transactionOriginalOwnerEmail.present) {
      map['transaction_original_owner_email'] =
          Variable<String>(transactionOriginalOwnerEmail.value);
    }
    if (sharedKey.present) {
      map['shared_key'] = Variable<String>(sharedKey.value);
    }
    if (sharedOldKey.present) {
      map['shared_old_key'] = Variable<String>(sharedOldKey.value);
    }
    if (sharedStatus.present) {
      map['shared_status'] = Variable<int>(
          $TransactionsTable.$convertersharedStatusn.toSql(sharedStatus.value));
    }
    if (sharedDateUpdated.present) {
      map['shared_date_updated'] = Variable<DateTime>(sharedDateUpdated.value);
    }
    if (sharedReferenceBudgetPk.present) {
      map['shared_reference_budget_pk'] =
          Variable<String>(sharedReferenceBudgetPk.value);
    }
    if (objectiveFk.present) {
      map['objective_fk'] = Variable<String>(objectiveFk.value);
    }
    if (objectiveLoanFk.present) {
      map['objective_loan_fk'] = Variable<String>(objectiveLoanFk.value);
    }
    if (budgetFksExclude.present) {
      map['budget_fks_exclude'] = Variable<String>($TransactionsTable
          .$converterbudgetFksExcluden
          .toSql(budgetFksExclude.value));
    }
    if (itemsJson.present) {
      map['items_json'] = Variable<String>(itemsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('transactionPk: $transactionPk, ')
          ..write('pairedTransactionFk: $pairedTransactionFk, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('categoryFk: $categoryFk, ')
          ..write('subCategoryFk: $subCategoryFk, ')
          ..write('walletFk: $walletFk, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('originalDateDue: $originalDateDue, ')
          ..write('income: $income, ')
          ..write('periodLength: $periodLength, ')
          ..write('reoccurrence: $reoccurrence, ')
          ..write('endDate: $endDate, ')
          ..write(
              'upcomingTransactionNotification: $upcomingTransactionNotification, ')
          ..write('type: $type, ')
          ..write('paid: $paid, ')
          ..write(
              'createdAnotherFutureTransaction: $createdAnotherFutureTransaction, ')
          ..write('skipPaid: $skipPaid, ')
          ..write('methodAdded: $methodAdded, ')
          ..write('transactionOwnerEmail: $transactionOwnerEmail, ')
          ..write(
              'transactionOriginalOwnerEmail: $transactionOriginalOwnerEmail, ')
          ..write('sharedKey: $sharedKey, ')
          ..write('sharedOldKey: $sharedOldKey, ')
          ..write('sharedStatus: $sharedStatus, ')
          ..write('sharedDateUpdated: $sharedDateUpdated, ')
          ..write('sharedReferenceBudgetPk: $sharedReferenceBudgetPk, ')
          ..write('objectiveFk: $objectiveFk, ')
          ..write('objectiveLoanFk: $objectiveLoanFk, ')
          ..write('budgetFksExclude: $budgetFksExclude, ')
          ..write('itemsJson: $itemsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BudgetsTable extends Budgets with TableInfo<$BudgetsTable, Budget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _budgetPkMeta =
      const VerificationMeta('budgetPk');
  @override
  late final GeneratedColumn<String> budgetPk = GeneratedColumn<String>(
      'budget_pk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => uuid.v4());
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<String> colour = GeneratedColumn<String>(
      'colour', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
      'start_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
      'end_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _walletFksMeta =
      const VerificationMeta('walletFks');
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String> walletFks =
      GeneratedColumn<String>('wallet_fks', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<List<String>?>($BudgetsTable.$converterwalletFksn);
  static const VerificationMeta _categoryFksMeta =
      const VerificationMeta('categoryFks');
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
      categoryFks = GeneratedColumn<String>('category_fks', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<List<String>?>($BudgetsTable.$convertercategoryFksn);
  static const VerificationMeta _categoryFksExcludeMeta =
      const VerificationMeta('categoryFksExclude');
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
      categoryFksExclude = GeneratedColumn<String>(
              'category_fks_exclude', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<List<String>?>(
              $BudgetsTable.$convertercategoryFksExcluden);
  static const VerificationMeta _incomeMeta = const VerificationMeta('income');
  @override
  late final GeneratedColumn<bool> income = GeneratedColumn<bool>(
      'income', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("income" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _archivedMeta =
      const VerificationMeta('archived');
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
      'archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("archived" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _addedTransactionsOnlyMeta =
      const VerificationMeta('addedTransactionsOnly');
  @override
  late final GeneratedColumn<bool> addedTransactionsOnly =
      GeneratedColumn<bool>('added_transactions_only', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("added_transactions_only" IN (0, 1))'),
          defaultValue: const Constant(false));
  static const VerificationMeta _periodLengthMeta =
      const VerificationMeta('periodLength');
  @override
  late final GeneratedColumn<int> periodLength = GeneratedColumn<int>(
      'period_length', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _reoccurrenceMeta =
      const VerificationMeta('reoccurrence');
  @override
  late final GeneratedColumnWithTypeConverter<BudgetReoccurence?, int>
      reoccurrence = GeneratedColumn<int>('reoccurrence', aliasedName, true,
              type: DriftSqlType.int, requiredDuringInsert: false)
          .withConverter<BudgetReoccurence?>(
              $BudgetsTable.$converterreoccurrencen);
  static const VerificationMeta _dateCreatedMeta =
      const VerificationMeta('dateCreated');
  @override
  late final GeneratedColumn<DateTime> dateCreated = GeneratedColumn<DateTime>(
      'date_created', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: () => new DateTime.now());
  static const VerificationMeta _dateTimeModifiedMeta =
      const VerificationMeta('dateTimeModified');
  @override
  late final GeneratedColumn<DateTime> dateTimeModified =
      GeneratedColumn<DateTime>('date_time_modified', aliasedName, true,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: Constant(DateTime.now()));
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
      'pinned', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("pinned" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<int> order = GeneratedColumn<int>(
      'order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _walletFkMeta =
      const VerificationMeta('walletFk');
  @override
  late final GeneratedColumn<String> walletFk = GeneratedColumn<String>(
      'wallet_fk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES wallets (wallet_pk)'),
      defaultValue: const Constant("0"));
  static const VerificationMeta _budgetTransactionFiltersMeta =
      const VerificationMeta('budgetTransactionFilters');
  @override
  late final GeneratedColumnWithTypeConverter<List<BudgetTransactionFilters>?,
      String> budgetTransactionFilters = GeneratedColumn<String>(
          'budget_transaction_filters', aliasedName, true,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant(null))
      .withConverter<List<BudgetTransactionFilters>?>(
          $BudgetsTable.$converterbudgetTransactionFiltersn);
  static const VerificationMeta _memberTransactionFiltersMeta =
      const VerificationMeta('memberTransactionFilters');
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
      memberTransactionFilters = GeneratedColumn<String>(
              'member_transaction_filters', aliasedName, true,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant(null))
          .withConverter<List<String>?>(
              $BudgetsTable.$convertermemberTransactionFiltersn);
  static const VerificationMeta _sharedKeyMeta =
      const VerificationMeta('sharedKey');
  @override
  late final GeneratedColumn<String> sharedKey = GeneratedColumn<String>(
      'shared_key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sharedOwnerMemberMeta =
      const VerificationMeta('sharedOwnerMember');
  @override
  late final GeneratedColumnWithTypeConverter<SharedOwnerMember?, int>
      sharedOwnerMember = GeneratedColumn<int>(
              'shared_owner_member', aliasedName, true,
              type: DriftSqlType.int, requiredDuringInsert: false)
          .withConverter<SharedOwnerMember?>(
              $BudgetsTable.$convertersharedOwnerMembern);
  static const VerificationMeta _sharedDateUpdatedMeta =
      const VerificationMeta('sharedDateUpdated');
  @override
  late final GeneratedColumn<DateTime> sharedDateUpdated =
      GeneratedColumn<DateTime>('shared_date_updated', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _sharedMembersMeta =
      const VerificationMeta('sharedMembers');
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
      sharedMembers = GeneratedColumn<String>(
              'shared_members', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<List<String>?>($BudgetsTable.$convertersharedMembersn);
  static const VerificationMeta _sharedAllMembersEverMeta =
      const VerificationMeta('sharedAllMembersEver');
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
      sharedAllMembersEver = GeneratedColumn<String>(
              'shared_all_members_ever', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<List<String>?>(
              $BudgetsTable.$convertersharedAllMembersEvern);
  static const VerificationMeta _isAbsoluteSpendingLimitMeta =
      const VerificationMeta('isAbsoluteSpendingLimit');
  @override
  late final GeneratedColumn<bool> isAbsoluteSpendingLimit =
      GeneratedColumn<bool>('is_absolute_spending_limit', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("is_absolute_spending_limit" IN (0, 1))'),
          defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        budgetPk,
        name,
        amount,
        colour,
        startDate,
        endDate,
        walletFks,
        categoryFks,
        categoryFksExclude,
        income,
        archived,
        addedTransactionsOnly,
        periodLength,
        reoccurrence,
        dateCreated,
        dateTimeModified,
        pinned,
        order,
        walletFk,
        budgetTransactionFilters,
        memberTransactionFilters,
        sharedKey,
        sharedOwnerMember,
        sharedDateUpdated,
        sharedMembers,
        sharedAllMembersEver,
        isAbsoluteSpendingLimit
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(Insertable<Budget> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('budget_pk')) {
      context.handle(_budgetPkMeta,
          budgetPk.isAcceptableOrUnknown(data['budget_pk']!, _budgetPkMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('colour')) {
      context.handle(_colourMeta,
          colour.isAcceptableOrUnknown(data['colour']!, _colourMeta));
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    context.handle(_walletFksMeta, const VerificationResult.success());
    context.handle(_categoryFksMeta, const VerificationResult.success());
    context.handle(_categoryFksExcludeMeta, const VerificationResult.success());
    if (data.containsKey('income')) {
      context.handle(_incomeMeta,
          income.isAcceptableOrUnknown(data['income']!, _incomeMeta));
    }
    if (data.containsKey('archived')) {
      context.handle(_archivedMeta,
          archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta));
    }
    if (data.containsKey('added_transactions_only')) {
      context.handle(
          _addedTransactionsOnlyMeta,
          addedTransactionsOnly.isAcceptableOrUnknown(
              data['added_transactions_only']!, _addedTransactionsOnlyMeta));
    }
    if (data.containsKey('period_length')) {
      context.handle(
          _periodLengthMeta,
          periodLength.isAcceptableOrUnknown(
              data['period_length']!, _periodLengthMeta));
    } else if (isInserting) {
      context.missing(_periodLengthMeta);
    }
    context.handle(_reoccurrenceMeta, const VerificationResult.success());
    if (data.containsKey('date_created')) {
      context.handle(
          _dateCreatedMeta,
          dateCreated.isAcceptableOrUnknown(
              data['date_created']!, _dateCreatedMeta));
    }
    if (data.containsKey('date_time_modified')) {
      context.handle(
          _dateTimeModifiedMeta,
          dateTimeModified.isAcceptableOrUnknown(
              data['date_time_modified']!, _dateTimeModifiedMeta));
    }
    if (data.containsKey('pinned')) {
      context.handle(_pinnedMeta,
          pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta));
    }
    if (data.containsKey('order')) {
      context.handle(
          _orderMeta, order.isAcceptableOrUnknown(data['order']!, _orderMeta));
    } else if (isInserting) {
      context.missing(_orderMeta);
    }
    if (data.containsKey('wallet_fk')) {
      context.handle(_walletFkMeta,
          walletFk.isAcceptableOrUnknown(data['wallet_fk']!, _walletFkMeta));
    }
    context.handle(
        _budgetTransactionFiltersMeta, const VerificationResult.success());
    context.handle(
        _memberTransactionFiltersMeta, const VerificationResult.success());
    if (data.containsKey('shared_key')) {
      context.handle(_sharedKeyMeta,
          sharedKey.isAcceptableOrUnknown(data['shared_key']!, _sharedKeyMeta));
    }
    context.handle(_sharedOwnerMemberMeta, const VerificationResult.success());
    if (data.containsKey('shared_date_updated')) {
      context.handle(
          _sharedDateUpdatedMeta,
          sharedDateUpdated.isAcceptableOrUnknown(
              data['shared_date_updated']!, _sharedDateUpdatedMeta));
    }
    context.handle(_sharedMembersMeta, const VerificationResult.success());
    context.handle(
        _sharedAllMembersEverMeta, const VerificationResult.success());
    if (data.containsKey('is_absolute_spending_limit')) {
      context.handle(
          _isAbsoluteSpendingLimitMeta,
          isAbsoluteSpendingLimit.isAcceptableOrUnknown(
              data['is_absolute_spending_limit']!,
              _isAbsoluteSpendingLimitMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {budgetPk};
  @override
  Budget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Budget(
      budgetPk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}budget_pk'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      colour: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}colour']),
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}start_date'])!,
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}end_date'])!,
      walletFks: $BudgetsTable.$converterwalletFksn.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wallet_fks'])),
      categoryFks: $BudgetsTable.$convertercategoryFksn.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_fks'])),
      categoryFksExclude: $BudgetsTable.$convertercategoryFksExcluden.fromSql(
          attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}category_fks_exclude'])),
      income: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}income'])!,
      archived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}archived'])!,
      addedTransactionsOnly: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}added_transactions_only'])!,
      periodLength: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}period_length'])!,
      reoccurrence: $BudgetsTable.$converterreoccurrencen.fromSql(
          attachedDatabase.typeMapping
              .read(DriftSqlType.int, data['${effectivePrefix}reoccurrence'])),
      dateCreated: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_created'])!,
      dateTimeModified: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}date_time_modified']),
      pinned: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}pinned'])!,
      order: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order'])!,
      walletFk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wallet_fk'])!,
      budgetTransactionFilters: $BudgetsTable
          .$converterbudgetTransactionFiltersn
          .fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}budget_transaction_filters'])),
      memberTransactionFilters: $BudgetsTable
          .$convertermemberTransactionFiltersn
          .fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}member_transaction_filters'])),
      sharedKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shared_key']),
      sharedOwnerMember: $BudgetsTable.$convertersharedOwnerMembern.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.int, data['${effectivePrefix}shared_owner_member'])),
      sharedDateUpdated: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}shared_date_updated']),
      sharedMembers: $BudgetsTable.$convertersharedMembersn.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}shared_members'])),
      sharedAllMembersEver: $BudgetsTable.$convertersharedAllMembersEvern
          .fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}shared_all_members_ever'])),
      isAbsoluteSpendingLimit: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}is_absolute_spending_limit'])!,
    );
  }

  @override
  $BudgetsTable createAlias(String alias) {
    return $BudgetsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterwalletFks =
      const StringListInColumnConverter();
  static TypeConverter<List<String>?, String?> $converterwalletFksn =
      NullAwareTypeConverter.wrap($converterwalletFks);
  static TypeConverter<List<String>, String> $convertercategoryFks =
      const StringListInColumnConverter();
  static TypeConverter<List<String>?, String?> $convertercategoryFksn =
      NullAwareTypeConverter.wrap($convertercategoryFks);
  static TypeConverter<List<String>, String> $convertercategoryFksExclude =
      const StringListInColumnConverter();
  static TypeConverter<List<String>?, String?> $convertercategoryFksExcluden =
      NullAwareTypeConverter.wrap($convertercategoryFksExclude);
  static JsonTypeConverter2<BudgetReoccurence, int, int>
      $converterreoccurrence =
      const EnumIndexConverter<BudgetReoccurence>(BudgetReoccurence.values);
  static JsonTypeConverter2<BudgetReoccurence?, int?, int?>
      $converterreoccurrencen =
      JsonTypeConverter2.asNullable($converterreoccurrence);
  static TypeConverter<List<BudgetTransactionFilters>, String>
      $converterbudgetTransactionFilters =
      const BudgetTransactionFiltersListInColumnConverter();
  static TypeConverter<List<BudgetTransactionFilters>?, String?>
      $converterbudgetTransactionFiltersn =
      NullAwareTypeConverter.wrap($converterbudgetTransactionFilters);
  static TypeConverter<List<String>, String>
      $convertermemberTransactionFilters = const StringListInColumnConverter();
  static TypeConverter<List<String>?, String?>
      $convertermemberTransactionFiltersn =
      NullAwareTypeConverter.wrap($convertermemberTransactionFilters);
  static JsonTypeConverter2<SharedOwnerMember, int, int>
      $convertersharedOwnerMember =
      const EnumIndexConverter<SharedOwnerMember>(SharedOwnerMember.values);
  static JsonTypeConverter2<SharedOwnerMember?, int?, int?>
      $convertersharedOwnerMembern =
      JsonTypeConverter2.asNullable($convertersharedOwnerMember);
  static TypeConverter<List<String>, String> $convertersharedMembers =
      const StringListInColumnConverter();
  static TypeConverter<List<String>?, String?> $convertersharedMembersn =
      NullAwareTypeConverter.wrap($convertersharedMembers);
  static TypeConverter<List<String>, String> $convertersharedAllMembersEver =
      const StringListInColumnConverter();
  static TypeConverter<List<String>?, String?> $convertersharedAllMembersEvern =
      NullAwareTypeConverter.wrap($convertersharedAllMembersEver);
}

class Budget extends DataClass implements Insertable<Budget> {
  final String budgetPk;
  final String name;
  final double amount;
  final String? colour;
  final DateTime startDate;
  final DateTime endDate;
  final List<String>? walletFks;
  final List<String>? categoryFks;
  final List<String>? categoryFksExclude;
  final bool income;
  final bool archived;
  final bool addedTransactionsOnly;
  final int periodLength;
  final BudgetReoccurence? reoccurrence;
  final DateTime dateCreated;
  final DateTime? dateTimeModified;
  final bool pinned;
  final int order;
  final String walletFk;
  final List<BudgetTransactionFilters>? budgetTransactionFilters;
  final List<String>? memberTransactionFilters;
  final String? sharedKey;
  final SharedOwnerMember? sharedOwnerMember;
  final DateTime? sharedDateUpdated;
  final List<String>? sharedMembers;
  final List<String>? sharedAllMembersEver;
  final bool isAbsoluteSpendingLimit;
  const Budget(
      {required this.budgetPk,
      required this.name,
      required this.amount,
      this.colour,
      required this.startDate,
      required this.endDate,
      this.walletFks,
      this.categoryFks,
      this.categoryFksExclude,
      required this.income,
      required this.archived,
      required this.addedTransactionsOnly,
      required this.periodLength,
      this.reoccurrence,
      required this.dateCreated,
      this.dateTimeModified,
      required this.pinned,
      required this.order,
      required this.walletFk,
      this.budgetTransactionFilters,
      this.memberTransactionFilters,
      this.sharedKey,
      this.sharedOwnerMember,
      this.sharedDateUpdated,
      this.sharedMembers,
      this.sharedAllMembersEver,
      required this.isAbsoluteSpendingLimit});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['budget_pk'] = Variable<String>(budgetPk);
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || colour != null) {
      map['colour'] = Variable<String>(colour);
    }
    map['start_date'] = Variable<DateTime>(startDate);
    map['end_date'] = Variable<DateTime>(endDate);
    if (!nullToAbsent || walletFks != null) {
      map['wallet_fks'] =
          Variable<String>($BudgetsTable.$converterwalletFksn.toSql(walletFks));
    }
    if (!nullToAbsent || categoryFks != null) {
      map['category_fks'] = Variable<String>(
          $BudgetsTable.$convertercategoryFksn.toSql(categoryFks));
    }
    if (!nullToAbsent || categoryFksExclude != null) {
      map['category_fks_exclude'] = Variable<String>($BudgetsTable
          .$convertercategoryFksExcluden
          .toSql(categoryFksExclude));
    }
    map['income'] = Variable<bool>(income);
    map['archived'] = Variable<bool>(archived);
    map['added_transactions_only'] = Variable<bool>(addedTransactionsOnly);
    map['period_length'] = Variable<int>(periodLength);
    if (!nullToAbsent || reoccurrence != null) {
      map['reoccurrence'] = Variable<int>(
          $BudgetsTable.$converterreoccurrencen.toSql(reoccurrence));
    }
    map['date_created'] = Variable<DateTime>(dateCreated);
    if (!nullToAbsent || dateTimeModified != null) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified);
    }
    map['pinned'] = Variable<bool>(pinned);
    map['order'] = Variable<int>(order);
    map['wallet_fk'] = Variable<String>(walletFk);
    if (!nullToAbsent || budgetTransactionFilters != null) {
      map['budget_transaction_filters'] = Variable<String>($BudgetsTable
          .$converterbudgetTransactionFiltersn
          .toSql(budgetTransactionFilters));
    }
    if (!nullToAbsent || memberTransactionFilters != null) {
      map['member_transaction_filters'] = Variable<String>($BudgetsTable
          .$convertermemberTransactionFiltersn
          .toSql(memberTransactionFilters));
    }
    if (!nullToAbsent || sharedKey != null) {
      map['shared_key'] = Variable<String>(sharedKey);
    }
    if (!nullToAbsent || sharedOwnerMember != null) {
      map['shared_owner_member'] = Variable<int>(
          $BudgetsTable.$convertersharedOwnerMembern.toSql(sharedOwnerMember));
    }
    if (!nullToAbsent || sharedDateUpdated != null) {
      map['shared_date_updated'] = Variable<DateTime>(sharedDateUpdated);
    }
    if (!nullToAbsent || sharedMembers != null) {
      map['shared_members'] = Variable<String>(
          $BudgetsTable.$convertersharedMembersn.toSql(sharedMembers));
    }
    if (!nullToAbsent || sharedAllMembersEver != null) {
      map['shared_all_members_ever'] = Variable<String>($BudgetsTable
          .$convertersharedAllMembersEvern
          .toSql(sharedAllMembersEver));
    }
    map['is_absolute_spending_limit'] = Variable<bool>(isAbsoluteSpendingLimit);
    return map;
  }

  BudgetsCompanion toCompanion(bool nullToAbsent) {
    return BudgetsCompanion(
      budgetPk: Value(budgetPk),
      name: Value(name),
      amount: Value(amount),
      colour:
          colour == null && nullToAbsent ? const Value.absent() : Value(colour),
      startDate: Value(startDate),
      endDate: Value(endDate),
      walletFks: walletFks == null && nullToAbsent
          ? const Value.absent()
          : Value(walletFks),
      categoryFks: categoryFks == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryFks),
      categoryFksExclude: categoryFksExclude == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryFksExclude),
      income: Value(income),
      archived: Value(archived),
      addedTransactionsOnly: Value(addedTransactionsOnly),
      periodLength: Value(periodLength),
      reoccurrence: reoccurrence == null && nullToAbsent
          ? const Value.absent()
          : Value(reoccurrence),
      dateCreated: Value(dateCreated),
      dateTimeModified: dateTimeModified == null && nullToAbsent
          ? const Value.absent()
          : Value(dateTimeModified),
      pinned: Value(pinned),
      order: Value(order),
      walletFk: Value(walletFk),
      budgetTransactionFilters: budgetTransactionFilters == null && nullToAbsent
          ? const Value.absent()
          : Value(budgetTransactionFilters),
      memberTransactionFilters: memberTransactionFilters == null && nullToAbsent
          ? const Value.absent()
          : Value(memberTransactionFilters),
      sharedKey: sharedKey == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedKey),
      sharedOwnerMember: sharedOwnerMember == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedOwnerMember),
      sharedDateUpdated: sharedDateUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedDateUpdated),
      sharedMembers: sharedMembers == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedMembers),
      sharedAllMembersEver: sharedAllMembersEver == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedAllMembersEver),
      isAbsoluteSpendingLimit: Value(isAbsoluteSpendingLimit),
    );
  }

  factory Budget.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Budget(
      budgetPk: serializer.fromJson<String>(json['budgetPk']),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<double>(json['amount']),
      colour: serializer.fromJson<String?>(json['colour']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime>(json['endDate']),
      walletFks: serializer.fromJson<List<String>?>(json['walletFks']),
      categoryFks: serializer.fromJson<List<String>?>(json['categoryFks']),
      categoryFksExclude:
          serializer.fromJson<List<String>?>(json['categoryFksExclude']),
      income: serializer.fromJson<bool>(json['income']),
      archived: serializer.fromJson<bool>(json['archived']),
      addedTransactionsOnly:
          serializer.fromJson<bool>(json['addedTransactionsOnly']),
      periodLength: serializer.fromJson<int>(json['periodLength']),
      reoccurrence: $BudgetsTable.$converterreoccurrencen
          .fromJson(serializer.fromJson<int?>(json['reoccurrence'])),
      dateCreated: serializer.fromJson<DateTime>(json['dateCreated']),
      dateTimeModified:
          serializer.fromJson<DateTime?>(json['dateTimeModified']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      order: serializer.fromJson<int>(json['order']),
      walletFk: serializer.fromJson<String>(json['walletFk']),
      budgetTransactionFilters:
          serializer.fromJson<List<BudgetTransactionFilters>?>(
              json['budgetTransactionFilters']),
      memberTransactionFilters:
          serializer.fromJson<List<String>?>(json['memberTransactionFilters']),
      sharedKey: serializer.fromJson<String?>(json['sharedKey']),
      sharedOwnerMember: $BudgetsTable.$convertersharedOwnerMembern
          .fromJson(serializer.fromJson<int?>(json['sharedOwnerMember'])),
      sharedDateUpdated:
          serializer.fromJson<DateTime?>(json['sharedDateUpdated']),
      sharedMembers: serializer.fromJson<List<String>?>(json['sharedMembers']),
      sharedAllMembersEver:
          serializer.fromJson<List<String>?>(json['sharedAllMembersEver']),
      isAbsoluteSpendingLimit:
          serializer.fromJson<bool>(json['isAbsoluteSpendingLimit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'budgetPk': serializer.toJson<String>(budgetPk),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<double>(amount),
      'colour': serializer.toJson<String?>(colour),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime>(endDate),
      'walletFks': serializer.toJson<List<String>?>(walletFks),
      'categoryFks': serializer.toJson<List<String>?>(categoryFks),
      'categoryFksExclude':
          serializer.toJson<List<String>?>(categoryFksExclude),
      'income': serializer.toJson<bool>(income),
      'archived': serializer.toJson<bool>(archived),
      'addedTransactionsOnly': serializer.toJson<bool>(addedTransactionsOnly),
      'periodLength': serializer.toJson<int>(periodLength),
      'reoccurrence': serializer.toJson<int?>(
          $BudgetsTable.$converterreoccurrencen.toJson(reoccurrence)),
      'dateCreated': serializer.toJson<DateTime>(dateCreated),
      'dateTimeModified': serializer.toJson<DateTime?>(dateTimeModified),
      'pinned': serializer.toJson<bool>(pinned),
      'order': serializer.toJson<int>(order),
      'walletFk': serializer.toJson<String>(walletFk),
      'budgetTransactionFilters': serializer
          .toJson<List<BudgetTransactionFilters>?>(budgetTransactionFilters),
      'memberTransactionFilters':
          serializer.toJson<List<String>?>(memberTransactionFilters),
      'sharedKey': serializer.toJson<String?>(sharedKey),
      'sharedOwnerMember': serializer.toJson<int?>(
          $BudgetsTable.$convertersharedOwnerMembern.toJson(sharedOwnerMember)),
      'sharedDateUpdated': serializer.toJson<DateTime?>(sharedDateUpdated),
      'sharedMembers': serializer.toJson<List<String>?>(sharedMembers),
      'sharedAllMembersEver':
          serializer.toJson<List<String>?>(sharedAllMembersEver),
      'isAbsoluteSpendingLimit':
          serializer.toJson<bool>(isAbsoluteSpendingLimit),
    };
  }

  Budget copyWith(
          {String? budgetPk,
          String? name,
          double? amount,
          Value<String?> colour = const Value.absent(),
          DateTime? startDate,
          DateTime? endDate,
          Value<List<String>?> walletFks = const Value.absent(),
          Value<List<String>?> categoryFks = const Value.absent(),
          Value<List<String>?> categoryFksExclude = const Value.absent(),
          bool? income,
          bool? archived,
          bool? addedTransactionsOnly,
          int? periodLength,
          Value<BudgetReoccurence?> reoccurrence = const Value.absent(),
          DateTime? dateCreated,
          Value<DateTime?> dateTimeModified = const Value.absent(),
          bool? pinned,
          int? order,
          String? walletFk,
          Value<List<BudgetTransactionFilters>?> budgetTransactionFilters =
              const Value.absent(),
          Value<List<String>?> memberTransactionFilters = const Value.absent(),
          Value<String?> sharedKey = const Value.absent(),
          Value<SharedOwnerMember?> sharedOwnerMember = const Value.absent(),
          Value<DateTime?> sharedDateUpdated = const Value.absent(),
          Value<List<String>?> sharedMembers = const Value.absent(),
          Value<List<String>?> sharedAllMembersEver = const Value.absent(),
          bool? isAbsoluteSpendingLimit}) =>
      Budget(
        budgetPk: budgetPk ?? this.budgetPk,
        name: name ?? this.name,
        amount: amount ?? this.amount,
        colour: colour.present ? colour.value : this.colour,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        walletFks: walletFks.present ? walletFks.value : this.walletFks,
        categoryFks: categoryFks.present ? categoryFks.value : this.categoryFks,
        categoryFksExclude: categoryFksExclude.present
            ? categoryFksExclude.value
            : this.categoryFksExclude,
        income: income ?? this.income,
        archived: archived ?? this.archived,
        addedTransactionsOnly:
            addedTransactionsOnly ?? this.addedTransactionsOnly,
        periodLength: periodLength ?? this.periodLength,
        reoccurrence:
            reoccurrence.present ? reoccurrence.value : this.reoccurrence,
        dateCreated: dateCreated ?? this.dateCreated,
        dateTimeModified: dateTimeModified.present
            ? dateTimeModified.value
            : this.dateTimeModified,
        pinned: pinned ?? this.pinned,
        order: order ?? this.order,
        walletFk: walletFk ?? this.walletFk,
        budgetTransactionFilters: budgetTransactionFilters.present
            ? budgetTransactionFilters.value
            : this.budgetTransactionFilters,
        memberTransactionFilters: memberTransactionFilters.present
            ? memberTransactionFilters.value
            : this.memberTransactionFilters,
        sharedKey: sharedKey.present ? sharedKey.value : this.sharedKey,
        sharedOwnerMember: sharedOwnerMember.present
            ? sharedOwnerMember.value
            : this.sharedOwnerMember,
        sharedDateUpdated: sharedDateUpdated.present
            ? sharedDateUpdated.value
            : this.sharedDateUpdated,
        sharedMembers:
            sharedMembers.present ? sharedMembers.value : this.sharedMembers,
        sharedAllMembersEver: sharedAllMembersEver.present
            ? sharedAllMembersEver.value
            : this.sharedAllMembersEver,
        isAbsoluteSpendingLimit:
            isAbsoluteSpendingLimit ?? this.isAbsoluteSpendingLimit,
      );
  Budget copyWithCompanion(BudgetsCompanion data) {
    return Budget(
      budgetPk: data.budgetPk.present ? data.budgetPk.value : this.budgetPk,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
      colour: data.colour.present ? data.colour.value : this.colour,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      walletFks: data.walletFks.present ? data.walletFks.value : this.walletFks,
      categoryFks:
          data.categoryFks.present ? data.categoryFks.value : this.categoryFks,
      categoryFksExclude: data.categoryFksExclude.present
          ? data.categoryFksExclude.value
          : this.categoryFksExclude,
      income: data.income.present ? data.income.value : this.income,
      archived: data.archived.present ? data.archived.value : this.archived,
      addedTransactionsOnly: data.addedTransactionsOnly.present
          ? data.addedTransactionsOnly.value
          : this.addedTransactionsOnly,
      periodLength: data.periodLength.present
          ? data.periodLength.value
          : this.periodLength,
      reoccurrence: data.reoccurrence.present
          ? data.reoccurrence.value
          : this.reoccurrence,
      dateCreated:
          data.dateCreated.present ? data.dateCreated.value : this.dateCreated,
      dateTimeModified: data.dateTimeModified.present
          ? data.dateTimeModified.value
          : this.dateTimeModified,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      order: data.order.present ? data.order.value : this.order,
      walletFk: data.walletFk.present ? data.walletFk.value : this.walletFk,
      budgetTransactionFilters: data.budgetTransactionFilters.present
          ? data.budgetTransactionFilters.value
          : this.budgetTransactionFilters,
      memberTransactionFilters: data.memberTransactionFilters.present
          ? data.memberTransactionFilters.value
          : this.memberTransactionFilters,
      sharedKey: data.sharedKey.present ? data.sharedKey.value : this.sharedKey,
      sharedOwnerMember: data.sharedOwnerMember.present
          ? data.sharedOwnerMember.value
          : this.sharedOwnerMember,
      sharedDateUpdated: data.sharedDateUpdated.present
          ? data.sharedDateUpdated.value
          : this.sharedDateUpdated,
      sharedMembers: data.sharedMembers.present
          ? data.sharedMembers.value
          : this.sharedMembers,
      sharedAllMembersEver: data.sharedAllMembersEver.present
          ? data.sharedAllMembersEver.value
          : this.sharedAllMembersEver,
      isAbsoluteSpendingLimit: data.isAbsoluteSpendingLimit.present
          ? data.isAbsoluteSpendingLimit.value
          : this.isAbsoluteSpendingLimit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Budget(')
          ..write('budgetPk: $budgetPk, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('colour: $colour, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('walletFks: $walletFks, ')
          ..write('categoryFks: $categoryFks, ')
          ..write('categoryFksExclude: $categoryFksExclude, ')
          ..write('income: $income, ')
          ..write('archived: $archived, ')
          ..write('addedTransactionsOnly: $addedTransactionsOnly, ')
          ..write('periodLength: $periodLength, ')
          ..write('reoccurrence: $reoccurrence, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('pinned: $pinned, ')
          ..write('order: $order, ')
          ..write('walletFk: $walletFk, ')
          ..write('budgetTransactionFilters: $budgetTransactionFilters, ')
          ..write('memberTransactionFilters: $memberTransactionFilters, ')
          ..write('sharedKey: $sharedKey, ')
          ..write('sharedOwnerMember: $sharedOwnerMember, ')
          ..write('sharedDateUpdated: $sharedDateUpdated, ')
          ..write('sharedMembers: $sharedMembers, ')
          ..write('sharedAllMembersEver: $sharedAllMembersEver, ')
          ..write('isAbsoluteSpendingLimit: $isAbsoluteSpendingLimit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        budgetPk,
        name,
        amount,
        colour,
        startDate,
        endDate,
        walletFks,
        categoryFks,
        categoryFksExclude,
        income,
        archived,
        addedTransactionsOnly,
        periodLength,
        reoccurrence,
        dateCreated,
        dateTimeModified,
        pinned,
        order,
        walletFk,
        budgetTransactionFilters,
        memberTransactionFilters,
        sharedKey,
        sharedOwnerMember,
        sharedDateUpdated,
        sharedMembers,
        sharedAllMembersEver,
        isAbsoluteSpendingLimit
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Budget &&
          other.budgetPk == this.budgetPk &&
          other.name == this.name &&
          other.amount == this.amount &&
          other.colour == this.colour &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.walletFks == this.walletFks &&
          other.categoryFks == this.categoryFks &&
          other.categoryFksExclude == this.categoryFksExclude &&
          other.income == this.income &&
          other.archived == this.archived &&
          other.addedTransactionsOnly == this.addedTransactionsOnly &&
          other.periodLength == this.periodLength &&
          other.reoccurrence == this.reoccurrence &&
          other.dateCreated == this.dateCreated &&
          other.dateTimeModified == this.dateTimeModified &&
          other.pinned == this.pinned &&
          other.order == this.order &&
          other.walletFk == this.walletFk &&
          other.budgetTransactionFilters == this.budgetTransactionFilters &&
          other.memberTransactionFilters == this.memberTransactionFilters &&
          other.sharedKey == this.sharedKey &&
          other.sharedOwnerMember == this.sharedOwnerMember &&
          other.sharedDateUpdated == this.sharedDateUpdated &&
          other.sharedMembers == this.sharedMembers &&
          other.sharedAllMembersEver == this.sharedAllMembersEver &&
          other.isAbsoluteSpendingLimit == this.isAbsoluteSpendingLimit);
}

class BudgetsCompanion extends UpdateCompanion<Budget> {
  final Value<String> budgetPk;
  final Value<String> name;
  final Value<double> amount;
  final Value<String?> colour;
  final Value<DateTime> startDate;
  final Value<DateTime> endDate;
  final Value<List<String>?> walletFks;
  final Value<List<String>?> categoryFks;
  final Value<List<String>?> categoryFksExclude;
  final Value<bool> income;
  final Value<bool> archived;
  final Value<bool> addedTransactionsOnly;
  final Value<int> periodLength;
  final Value<BudgetReoccurence?> reoccurrence;
  final Value<DateTime> dateCreated;
  final Value<DateTime?> dateTimeModified;
  final Value<bool> pinned;
  final Value<int> order;
  final Value<String> walletFk;
  final Value<List<BudgetTransactionFilters>?> budgetTransactionFilters;
  final Value<List<String>?> memberTransactionFilters;
  final Value<String?> sharedKey;
  final Value<SharedOwnerMember?> sharedOwnerMember;
  final Value<DateTime?> sharedDateUpdated;
  final Value<List<String>?> sharedMembers;
  final Value<List<String>?> sharedAllMembersEver;
  final Value<bool> isAbsoluteSpendingLimit;
  final Value<int> rowid;
  const BudgetsCompanion({
    this.budgetPk = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.colour = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.walletFks = const Value.absent(),
    this.categoryFks = const Value.absent(),
    this.categoryFksExclude = const Value.absent(),
    this.income = const Value.absent(),
    this.archived = const Value.absent(),
    this.addedTransactionsOnly = const Value.absent(),
    this.periodLength = const Value.absent(),
    this.reoccurrence = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.pinned = const Value.absent(),
    this.order = const Value.absent(),
    this.walletFk = const Value.absent(),
    this.budgetTransactionFilters = const Value.absent(),
    this.memberTransactionFilters = const Value.absent(),
    this.sharedKey = const Value.absent(),
    this.sharedOwnerMember = const Value.absent(),
    this.sharedDateUpdated = const Value.absent(),
    this.sharedMembers = const Value.absent(),
    this.sharedAllMembersEver = const Value.absent(),
    this.isAbsoluteSpendingLimit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetsCompanion.insert({
    this.budgetPk = const Value.absent(),
    required String name,
    required double amount,
    this.colour = const Value.absent(),
    required DateTime startDate,
    required DateTime endDate,
    this.walletFks = const Value.absent(),
    this.categoryFks = const Value.absent(),
    this.categoryFksExclude = const Value.absent(),
    this.income = const Value.absent(),
    this.archived = const Value.absent(),
    this.addedTransactionsOnly = const Value.absent(),
    required int periodLength,
    this.reoccurrence = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.pinned = const Value.absent(),
    required int order,
    this.walletFk = const Value.absent(),
    this.budgetTransactionFilters = const Value.absent(),
    this.memberTransactionFilters = const Value.absent(),
    this.sharedKey = const Value.absent(),
    this.sharedOwnerMember = const Value.absent(),
    this.sharedDateUpdated = const Value.absent(),
    this.sharedMembers = const Value.absent(),
    this.sharedAllMembersEver = const Value.absent(),
    this.isAbsoluteSpendingLimit = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : name = Value(name),
        amount = Value(amount),
        startDate = Value(startDate),
        endDate = Value(endDate),
        periodLength = Value(periodLength),
        order = Value(order);
  static Insertable<Budget> custom({
    Expression<String>? budgetPk,
    Expression<String>? name,
    Expression<double>? amount,
    Expression<String>? colour,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<String>? walletFks,
    Expression<String>? categoryFks,
    Expression<String>? categoryFksExclude,
    Expression<bool>? income,
    Expression<bool>? archived,
    Expression<bool>? addedTransactionsOnly,
    Expression<int>? periodLength,
    Expression<int>? reoccurrence,
    Expression<DateTime>? dateCreated,
    Expression<DateTime>? dateTimeModified,
    Expression<bool>? pinned,
    Expression<int>? order,
    Expression<String>? walletFk,
    Expression<String>? budgetTransactionFilters,
    Expression<String>? memberTransactionFilters,
    Expression<String>? sharedKey,
    Expression<int>? sharedOwnerMember,
    Expression<DateTime>? sharedDateUpdated,
    Expression<String>? sharedMembers,
    Expression<String>? sharedAllMembersEver,
    Expression<bool>? isAbsoluteSpendingLimit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (budgetPk != null) 'budget_pk': budgetPk,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (colour != null) 'colour': colour,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (walletFks != null) 'wallet_fks': walletFks,
      if (categoryFks != null) 'category_fks': categoryFks,
      if (categoryFksExclude != null)
        'category_fks_exclude': categoryFksExclude,
      if (income != null) 'income': income,
      if (archived != null) 'archived': archived,
      if (addedTransactionsOnly != null)
        'added_transactions_only': addedTransactionsOnly,
      if (periodLength != null) 'period_length': periodLength,
      if (reoccurrence != null) 'reoccurrence': reoccurrence,
      if (dateCreated != null) 'date_created': dateCreated,
      if (dateTimeModified != null) 'date_time_modified': dateTimeModified,
      if (pinned != null) 'pinned': pinned,
      if (order != null) 'order': order,
      if (walletFk != null) 'wallet_fk': walletFk,
      if (budgetTransactionFilters != null)
        'budget_transaction_filters': budgetTransactionFilters,
      if (memberTransactionFilters != null)
        'member_transaction_filters': memberTransactionFilters,
      if (sharedKey != null) 'shared_key': sharedKey,
      if (sharedOwnerMember != null) 'shared_owner_member': sharedOwnerMember,
      if (sharedDateUpdated != null) 'shared_date_updated': sharedDateUpdated,
      if (sharedMembers != null) 'shared_members': sharedMembers,
      if (sharedAllMembersEver != null)
        'shared_all_members_ever': sharedAllMembersEver,
      if (isAbsoluteSpendingLimit != null)
        'is_absolute_spending_limit': isAbsoluteSpendingLimit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetsCompanion copyWith(
      {Value<String>? budgetPk,
      Value<String>? name,
      Value<double>? amount,
      Value<String?>? colour,
      Value<DateTime>? startDate,
      Value<DateTime>? endDate,
      Value<List<String>?>? walletFks,
      Value<List<String>?>? categoryFks,
      Value<List<String>?>? categoryFksExclude,
      Value<bool>? income,
      Value<bool>? archived,
      Value<bool>? addedTransactionsOnly,
      Value<int>? periodLength,
      Value<BudgetReoccurence?>? reoccurrence,
      Value<DateTime>? dateCreated,
      Value<DateTime?>? dateTimeModified,
      Value<bool>? pinned,
      Value<int>? order,
      Value<String>? walletFk,
      Value<List<BudgetTransactionFilters>?>? budgetTransactionFilters,
      Value<List<String>?>? memberTransactionFilters,
      Value<String?>? sharedKey,
      Value<SharedOwnerMember?>? sharedOwnerMember,
      Value<DateTime?>? sharedDateUpdated,
      Value<List<String>?>? sharedMembers,
      Value<List<String>?>? sharedAllMembersEver,
      Value<bool>? isAbsoluteSpendingLimit,
      Value<int>? rowid}) {
    return BudgetsCompanion(
      budgetPk: budgetPk ?? this.budgetPk,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      colour: colour ?? this.colour,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      walletFks: walletFks ?? this.walletFks,
      categoryFks: categoryFks ?? this.categoryFks,
      categoryFksExclude: categoryFksExclude ?? this.categoryFksExclude,
      income: income ?? this.income,
      archived: archived ?? this.archived,
      addedTransactionsOnly:
          addedTransactionsOnly ?? this.addedTransactionsOnly,
      periodLength: periodLength ?? this.periodLength,
      reoccurrence: reoccurrence ?? this.reoccurrence,
      dateCreated: dateCreated ?? this.dateCreated,
      dateTimeModified: dateTimeModified ?? this.dateTimeModified,
      pinned: pinned ?? this.pinned,
      order: order ?? this.order,
      walletFk: walletFk ?? this.walletFk,
      budgetTransactionFilters:
          budgetTransactionFilters ?? this.budgetTransactionFilters,
      memberTransactionFilters:
          memberTransactionFilters ?? this.memberTransactionFilters,
      sharedKey: sharedKey ?? this.sharedKey,
      sharedOwnerMember: sharedOwnerMember ?? this.sharedOwnerMember,
      sharedDateUpdated: sharedDateUpdated ?? this.sharedDateUpdated,
      sharedMembers: sharedMembers ?? this.sharedMembers,
      sharedAllMembersEver: sharedAllMembersEver ?? this.sharedAllMembersEver,
      isAbsoluteSpendingLimit:
          isAbsoluteSpendingLimit ?? this.isAbsoluteSpendingLimit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (budgetPk.present) {
      map['budget_pk'] = Variable<String>(budgetPk.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (colour.present) {
      map['colour'] = Variable<String>(colour.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (walletFks.present) {
      map['wallet_fks'] = Variable<String>(
          $BudgetsTable.$converterwalletFksn.toSql(walletFks.value));
    }
    if (categoryFks.present) {
      map['category_fks'] = Variable<String>(
          $BudgetsTable.$convertercategoryFksn.toSql(categoryFks.value));
    }
    if (categoryFksExclude.present) {
      map['category_fks_exclude'] = Variable<String>($BudgetsTable
          .$convertercategoryFksExcluden
          .toSql(categoryFksExclude.value));
    }
    if (income.present) {
      map['income'] = Variable<bool>(income.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (addedTransactionsOnly.present) {
      map['added_transactions_only'] =
          Variable<bool>(addedTransactionsOnly.value);
    }
    if (periodLength.present) {
      map['period_length'] = Variable<int>(periodLength.value);
    }
    if (reoccurrence.present) {
      map['reoccurrence'] = Variable<int>(
          $BudgetsTable.$converterreoccurrencen.toSql(reoccurrence.value));
    }
    if (dateCreated.present) {
      map['date_created'] = Variable<DateTime>(dateCreated.value);
    }
    if (dateTimeModified.present) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (order.present) {
      map['order'] = Variable<int>(order.value);
    }
    if (walletFk.present) {
      map['wallet_fk'] = Variable<String>(walletFk.value);
    }
    if (budgetTransactionFilters.present) {
      map['budget_transaction_filters'] = Variable<String>($BudgetsTable
          .$converterbudgetTransactionFiltersn
          .toSql(budgetTransactionFilters.value));
    }
    if (memberTransactionFilters.present) {
      map['member_transaction_filters'] = Variable<String>($BudgetsTable
          .$convertermemberTransactionFiltersn
          .toSql(memberTransactionFilters.value));
    }
    if (sharedKey.present) {
      map['shared_key'] = Variable<String>(sharedKey.value);
    }
    if (sharedOwnerMember.present) {
      map['shared_owner_member'] = Variable<int>($BudgetsTable
          .$convertersharedOwnerMembern
          .toSql(sharedOwnerMember.value));
    }
    if (sharedDateUpdated.present) {
      map['shared_date_updated'] = Variable<DateTime>(sharedDateUpdated.value);
    }
    if (sharedMembers.present) {
      map['shared_members'] = Variable<String>(
          $BudgetsTable.$convertersharedMembersn.toSql(sharedMembers.value));
    }
    if (sharedAllMembersEver.present) {
      map['shared_all_members_ever'] = Variable<String>($BudgetsTable
          .$convertersharedAllMembersEvern
          .toSql(sharedAllMembersEver.value));
    }
    if (isAbsoluteSpendingLimit.present) {
      map['is_absolute_spending_limit'] =
          Variable<bool>(isAbsoluteSpendingLimit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsCompanion(')
          ..write('budgetPk: $budgetPk, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('colour: $colour, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('walletFks: $walletFks, ')
          ..write('categoryFks: $categoryFks, ')
          ..write('categoryFksExclude: $categoryFksExclude, ')
          ..write('income: $income, ')
          ..write('archived: $archived, ')
          ..write('addedTransactionsOnly: $addedTransactionsOnly, ')
          ..write('periodLength: $periodLength, ')
          ..write('reoccurrence: $reoccurrence, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('pinned: $pinned, ')
          ..write('order: $order, ')
          ..write('walletFk: $walletFk, ')
          ..write('budgetTransactionFilters: $budgetTransactionFilters, ')
          ..write('memberTransactionFilters: $memberTransactionFilters, ')
          ..write('sharedKey: $sharedKey, ')
          ..write('sharedOwnerMember: $sharedOwnerMember, ')
          ..write('sharedDateUpdated: $sharedDateUpdated, ')
          ..write('sharedMembers: $sharedMembers, ')
          ..write('sharedAllMembersEver: $sharedAllMembersEver, ')
          ..write('isAbsoluteSpendingLimit: $isAbsoluteSpendingLimit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoryBudgetLimitsTable extends CategoryBudgetLimits
    with TableInfo<$CategoryBudgetLimitsTable, CategoryBudgetLimit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryBudgetLimitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoryLimitPkMeta =
      const VerificationMeta('categoryLimitPk');
  @override
  late final GeneratedColumn<String> categoryLimitPk = GeneratedColumn<String>(
      'category_limit_pk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => uuid.v4());
  static const VerificationMeta _categoryFkMeta =
      const VerificationMeta('categoryFk');
  @override
  late final GeneratedColumn<String> categoryFk = GeneratedColumn<String>(
      'category_fk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES categories (category_pk)'));
  static const VerificationMeta _budgetFkMeta =
      const VerificationMeta('budgetFk');
  @override
  late final GeneratedColumn<String> budgetFk = GeneratedColumn<String>(
      'budget_fk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES budgets (budget_pk)'));
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _dateTimeModifiedMeta =
      const VerificationMeta('dateTimeModified');
  @override
  late final GeneratedColumn<DateTime> dateTimeModified =
      GeneratedColumn<DateTime>('date_time_modified', aliasedName, true,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: Constant(DateTime.now()));
  static const VerificationMeta _walletFkMeta =
      const VerificationMeta('walletFk');
  @override
  late final GeneratedColumn<String> walletFk = GeneratedColumn<String>(
      'wallet_fk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES wallets (wallet_pk)'),
      defaultValue: const Constant("0"));
  @override
  List<GeneratedColumn> get $columns => [
        categoryLimitPk,
        categoryFk,
        budgetFk,
        amount,
        dateTimeModified,
        walletFk
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_budget_limits';
  @override
  VerificationContext validateIntegrity(
      Insertable<CategoryBudgetLimit> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('category_limit_pk')) {
      context.handle(
          _categoryLimitPkMeta,
          categoryLimitPk.isAcceptableOrUnknown(
              data['category_limit_pk']!, _categoryLimitPkMeta));
    }
    if (data.containsKey('category_fk')) {
      context.handle(
          _categoryFkMeta,
          categoryFk.isAcceptableOrUnknown(
              data['category_fk']!, _categoryFkMeta));
    } else if (isInserting) {
      context.missing(_categoryFkMeta);
    }
    if (data.containsKey('budget_fk')) {
      context.handle(_budgetFkMeta,
          budgetFk.isAcceptableOrUnknown(data['budget_fk']!, _budgetFkMeta));
    } else if (isInserting) {
      context.missing(_budgetFkMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date_time_modified')) {
      context.handle(
          _dateTimeModifiedMeta,
          dateTimeModified.isAcceptableOrUnknown(
              data['date_time_modified']!, _dateTimeModifiedMeta));
    }
    if (data.containsKey('wallet_fk')) {
      context.handle(_walletFkMeta,
          walletFk.isAcceptableOrUnknown(data['wallet_fk']!, _walletFkMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {categoryLimitPk};
  @override
  CategoryBudgetLimit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryBudgetLimit(
      categoryLimitPk: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}category_limit_pk'])!,
      categoryFk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_fk'])!,
      budgetFk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}budget_fk'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      dateTimeModified: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}date_time_modified']),
      walletFk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wallet_fk'])!,
    );
  }

  @override
  $CategoryBudgetLimitsTable createAlias(String alias) {
    return $CategoryBudgetLimitsTable(attachedDatabase, alias);
  }
}

class CategoryBudgetLimit extends DataClass
    implements Insertable<CategoryBudgetLimit> {
  final String categoryLimitPk;
  final String categoryFk;
  final String budgetFk;
  final double amount;
  final DateTime? dateTimeModified;
  final String walletFk;
  const CategoryBudgetLimit(
      {required this.categoryLimitPk,
      required this.categoryFk,
      required this.budgetFk,
      required this.amount,
      this.dateTimeModified,
      required this.walletFk});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['category_limit_pk'] = Variable<String>(categoryLimitPk);
    map['category_fk'] = Variable<String>(categoryFk);
    map['budget_fk'] = Variable<String>(budgetFk);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || dateTimeModified != null) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified);
    }
    map['wallet_fk'] = Variable<String>(walletFk);
    return map;
  }

  CategoryBudgetLimitsCompanion toCompanion(bool nullToAbsent) {
    return CategoryBudgetLimitsCompanion(
      categoryLimitPk: Value(categoryLimitPk),
      categoryFk: Value(categoryFk),
      budgetFk: Value(budgetFk),
      amount: Value(amount),
      dateTimeModified: dateTimeModified == null && nullToAbsent
          ? const Value.absent()
          : Value(dateTimeModified),
      walletFk: Value(walletFk),
    );
  }

  factory CategoryBudgetLimit.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryBudgetLimit(
      categoryLimitPk: serializer.fromJson<String>(json['categoryLimitPk']),
      categoryFk: serializer.fromJson<String>(json['categoryFk']),
      budgetFk: serializer.fromJson<String>(json['budgetFk']),
      amount: serializer.fromJson<double>(json['amount']),
      dateTimeModified:
          serializer.fromJson<DateTime?>(json['dateTimeModified']),
      walletFk: serializer.fromJson<String>(json['walletFk']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'categoryLimitPk': serializer.toJson<String>(categoryLimitPk),
      'categoryFk': serializer.toJson<String>(categoryFk),
      'budgetFk': serializer.toJson<String>(budgetFk),
      'amount': serializer.toJson<double>(amount),
      'dateTimeModified': serializer.toJson<DateTime?>(dateTimeModified),
      'walletFk': serializer.toJson<String>(walletFk),
    };
  }

  CategoryBudgetLimit copyWith(
          {String? categoryLimitPk,
          String? categoryFk,
          String? budgetFk,
          double? amount,
          Value<DateTime?> dateTimeModified = const Value.absent(),
          String? walletFk}) =>
      CategoryBudgetLimit(
        categoryLimitPk: categoryLimitPk ?? this.categoryLimitPk,
        categoryFk: categoryFk ?? this.categoryFk,
        budgetFk: budgetFk ?? this.budgetFk,
        amount: amount ?? this.amount,
        dateTimeModified: dateTimeModified.present
            ? dateTimeModified.value
            : this.dateTimeModified,
        walletFk: walletFk ?? this.walletFk,
      );
  CategoryBudgetLimit copyWithCompanion(CategoryBudgetLimitsCompanion data) {
    return CategoryBudgetLimit(
      categoryLimitPk: data.categoryLimitPk.present
          ? data.categoryLimitPk.value
          : this.categoryLimitPk,
      categoryFk:
          data.categoryFk.present ? data.categoryFk.value : this.categoryFk,
      budgetFk: data.budgetFk.present ? data.budgetFk.value : this.budgetFk,
      amount: data.amount.present ? data.amount.value : this.amount,
      dateTimeModified: data.dateTimeModified.present
          ? data.dateTimeModified.value
          : this.dateTimeModified,
      walletFk: data.walletFk.present ? data.walletFk.value : this.walletFk,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryBudgetLimit(')
          ..write('categoryLimitPk: $categoryLimitPk, ')
          ..write('categoryFk: $categoryFk, ')
          ..write('budgetFk: $budgetFk, ')
          ..write('amount: $amount, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('walletFk: $walletFk')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(categoryLimitPk, categoryFk, budgetFk, amount,
      dateTimeModified, walletFk);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryBudgetLimit &&
          other.categoryLimitPk == this.categoryLimitPk &&
          other.categoryFk == this.categoryFk &&
          other.budgetFk == this.budgetFk &&
          other.amount == this.amount &&
          other.dateTimeModified == this.dateTimeModified &&
          other.walletFk == this.walletFk);
}

class CategoryBudgetLimitsCompanion
    extends UpdateCompanion<CategoryBudgetLimit> {
  final Value<String> categoryLimitPk;
  final Value<String> categoryFk;
  final Value<String> budgetFk;
  final Value<double> amount;
  final Value<DateTime?> dateTimeModified;
  final Value<String> walletFk;
  final Value<int> rowid;
  const CategoryBudgetLimitsCompanion({
    this.categoryLimitPk = const Value.absent(),
    this.categoryFk = const Value.absent(),
    this.budgetFk = const Value.absent(),
    this.amount = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.walletFk = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoryBudgetLimitsCompanion.insert({
    this.categoryLimitPk = const Value.absent(),
    required String categoryFk,
    required String budgetFk,
    required double amount,
    this.dateTimeModified = const Value.absent(),
    this.walletFk = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : categoryFk = Value(categoryFk),
        budgetFk = Value(budgetFk),
        amount = Value(amount);
  static Insertable<CategoryBudgetLimit> custom({
    Expression<String>? categoryLimitPk,
    Expression<String>? categoryFk,
    Expression<String>? budgetFk,
    Expression<double>? amount,
    Expression<DateTime>? dateTimeModified,
    Expression<String>? walletFk,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (categoryLimitPk != null) 'category_limit_pk': categoryLimitPk,
      if (categoryFk != null) 'category_fk': categoryFk,
      if (budgetFk != null) 'budget_fk': budgetFk,
      if (amount != null) 'amount': amount,
      if (dateTimeModified != null) 'date_time_modified': dateTimeModified,
      if (walletFk != null) 'wallet_fk': walletFk,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoryBudgetLimitsCompanion copyWith(
      {Value<String>? categoryLimitPk,
      Value<String>? categoryFk,
      Value<String>? budgetFk,
      Value<double>? amount,
      Value<DateTime?>? dateTimeModified,
      Value<String>? walletFk,
      Value<int>? rowid}) {
    return CategoryBudgetLimitsCompanion(
      categoryLimitPk: categoryLimitPk ?? this.categoryLimitPk,
      categoryFk: categoryFk ?? this.categoryFk,
      budgetFk: budgetFk ?? this.budgetFk,
      amount: amount ?? this.amount,
      dateTimeModified: dateTimeModified ?? this.dateTimeModified,
      walletFk: walletFk ?? this.walletFk,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (categoryLimitPk.present) {
      map['category_limit_pk'] = Variable<String>(categoryLimitPk.value);
    }
    if (categoryFk.present) {
      map['category_fk'] = Variable<String>(categoryFk.value);
    }
    if (budgetFk.present) {
      map['budget_fk'] = Variable<String>(budgetFk.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (dateTimeModified.present) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified.value);
    }
    if (walletFk.present) {
      map['wallet_fk'] = Variable<String>(walletFk.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryBudgetLimitsCompanion(')
          ..write('categoryLimitPk: $categoryLimitPk, ')
          ..write('categoryFk: $categoryFk, ')
          ..write('budgetFk: $budgetFk, ')
          ..write('amount: $amount, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('walletFk: $walletFk, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssociatedTitlesTable extends AssociatedTitles
    with TableInfo<$AssociatedTitlesTable, TransactionAssociatedTitle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssociatedTitlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _associatedTitlePkMeta =
      const VerificationMeta('associatedTitlePk');
  @override
  late final GeneratedColumn<String> associatedTitlePk =
      GeneratedColumn<String>('associated_title_pk', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          clientDefault: () => uuid.v4());
  static const VerificationMeta _categoryFkMeta =
      const VerificationMeta('categoryFk');
  @override
  late final GeneratedColumn<String> categoryFk = GeneratedColumn<String>(
      'category_fk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES categories (category_pk)'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _dateCreatedMeta =
      const VerificationMeta('dateCreated');
  @override
  late final GeneratedColumn<DateTime> dateCreated = GeneratedColumn<DateTime>(
      'date_created', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: () => new DateTime.now());
  static const VerificationMeta _dateTimeModifiedMeta =
      const VerificationMeta('dateTimeModified');
  @override
  late final GeneratedColumn<DateTime> dateTimeModified =
      GeneratedColumn<DateTime>('date_time_modified', aliasedName, true,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: Constant(DateTime.now()));
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<int> order = GeneratedColumn<int>(
      'order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _isExactMatchMeta =
      const VerificationMeta('isExactMatch');
  @override
  late final GeneratedColumn<bool> isExactMatch = GeneratedColumn<bool>(
      'is_exact_match', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_exact_match" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        associatedTitlePk,
        categoryFk,
        title,
        dateCreated,
        dateTimeModified,
        order,
        isExactMatch
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'associated_titles';
  @override
  VerificationContext validateIntegrity(
      Insertable<TransactionAssociatedTitle> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('associated_title_pk')) {
      context.handle(
          _associatedTitlePkMeta,
          associatedTitlePk.isAcceptableOrUnknown(
              data['associated_title_pk']!, _associatedTitlePkMeta));
    }
    if (data.containsKey('category_fk')) {
      context.handle(
          _categoryFkMeta,
          categoryFk.isAcceptableOrUnknown(
              data['category_fk']!, _categoryFkMeta));
    } else if (isInserting) {
      context.missing(_categoryFkMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('date_created')) {
      context.handle(
          _dateCreatedMeta,
          dateCreated.isAcceptableOrUnknown(
              data['date_created']!, _dateCreatedMeta));
    }
    if (data.containsKey('date_time_modified')) {
      context.handle(
          _dateTimeModifiedMeta,
          dateTimeModified.isAcceptableOrUnknown(
              data['date_time_modified']!, _dateTimeModifiedMeta));
    }
    if (data.containsKey('order')) {
      context.handle(
          _orderMeta, order.isAcceptableOrUnknown(data['order']!, _orderMeta));
    } else if (isInserting) {
      context.missing(_orderMeta);
    }
    if (data.containsKey('is_exact_match')) {
      context.handle(
          _isExactMatchMeta,
          isExactMatch.isAcceptableOrUnknown(
              data['is_exact_match']!, _isExactMatchMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {associatedTitlePk};
  @override
  TransactionAssociatedTitle map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionAssociatedTitle(
      associatedTitlePk: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}associated_title_pk'])!,
      categoryFk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_fk'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      dateCreated: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_created'])!,
      dateTimeModified: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}date_time_modified']),
      order: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order'])!,
      isExactMatch: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_exact_match'])!,
    );
  }

  @override
  $AssociatedTitlesTable createAlias(String alias) {
    return $AssociatedTitlesTable(attachedDatabase, alias);
  }
}

class TransactionAssociatedTitle extends DataClass
    implements Insertable<TransactionAssociatedTitle> {
  final String associatedTitlePk;
  final String categoryFk;
  final String title;
  final DateTime dateCreated;
  final DateTime? dateTimeModified;
  final int order;
  final bool isExactMatch;
  const TransactionAssociatedTitle(
      {required this.associatedTitlePk,
      required this.categoryFk,
      required this.title,
      required this.dateCreated,
      this.dateTimeModified,
      required this.order,
      required this.isExactMatch});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['associated_title_pk'] = Variable<String>(associatedTitlePk);
    map['category_fk'] = Variable<String>(categoryFk);
    map['title'] = Variable<String>(title);
    map['date_created'] = Variable<DateTime>(dateCreated);
    if (!nullToAbsent || dateTimeModified != null) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified);
    }
    map['order'] = Variable<int>(order);
    map['is_exact_match'] = Variable<bool>(isExactMatch);
    return map;
  }

  AssociatedTitlesCompanion toCompanion(bool nullToAbsent) {
    return AssociatedTitlesCompanion(
      associatedTitlePk: Value(associatedTitlePk),
      categoryFk: Value(categoryFk),
      title: Value(title),
      dateCreated: Value(dateCreated),
      dateTimeModified: dateTimeModified == null && nullToAbsent
          ? const Value.absent()
          : Value(dateTimeModified),
      order: Value(order),
      isExactMatch: Value(isExactMatch),
    );
  }

  factory TransactionAssociatedTitle.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionAssociatedTitle(
      associatedTitlePk: serializer.fromJson<String>(json['associatedTitlePk']),
      categoryFk: serializer.fromJson<String>(json['categoryFk']),
      title: serializer.fromJson<String>(json['title']),
      dateCreated: serializer.fromJson<DateTime>(json['dateCreated']),
      dateTimeModified:
          serializer.fromJson<DateTime?>(json['dateTimeModified']),
      order: serializer.fromJson<int>(json['order']),
      isExactMatch: serializer.fromJson<bool>(json['isExactMatch']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'associatedTitlePk': serializer.toJson<String>(associatedTitlePk),
      'categoryFk': serializer.toJson<String>(categoryFk),
      'title': serializer.toJson<String>(title),
      'dateCreated': serializer.toJson<DateTime>(dateCreated),
      'dateTimeModified': serializer.toJson<DateTime?>(dateTimeModified),
      'order': serializer.toJson<int>(order),
      'isExactMatch': serializer.toJson<bool>(isExactMatch),
    };
  }

  TransactionAssociatedTitle copyWith(
          {String? associatedTitlePk,
          String? categoryFk,
          String? title,
          DateTime? dateCreated,
          Value<DateTime?> dateTimeModified = const Value.absent(),
          int? order,
          bool? isExactMatch}) =>
      TransactionAssociatedTitle(
        associatedTitlePk: associatedTitlePk ?? this.associatedTitlePk,
        categoryFk: categoryFk ?? this.categoryFk,
        title: title ?? this.title,
        dateCreated: dateCreated ?? this.dateCreated,
        dateTimeModified: dateTimeModified.present
            ? dateTimeModified.value
            : this.dateTimeModified,
        order: order ?? this.order,
        isExactMatch: isExactMatch ?? this.isExactMatch,
      );
  TransactionAssociatedTitle copyWithCompanion(AssociatedTitlesCompanion data) {
    return TransactionAssociatedTitle(
      associatedTitlePk: data.associatedTitlePk.present
          ? data.associatedTitlePk.value
          : this.associatedTitlePk,
      categoryFk:
          data.categoryFk.present ? data.categoryFk.value : this.categoryFk,
      title: data.title.present ? data.title.value : this.title,
      dateCreated:
          data.dateCreated.present ? data.dateCreated.value : this.dateCreated,
      dateTimeModified: data.dateTimeModified.present
          ? data.dateTimeModified.value
          : this.dateTimeModified,
      order: data.order.present ? data.order.value : this.order,
      isExactMatch: data.isExactMatch.present
          ? data.isExactMatch.value
          : this.isExactMatch,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionAssociatedTitle(')
          ..write('associatedTitlePk: $associatedTitlePk, ')
          ..write('categoryFk: $categoryFk, ')
          ..write('title: $title, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('order: $order, ')
          ..write('isExactMatch: $isExactMatch')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(associatedTitlePk, categoryFk, title,
      dateCreated, dateTimeModified, order, isExactMatch);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionAssociatedTitle &&
          other.associatedTitlePk == this.associatedTitlePk &&
          other.categoryFk == this.categoryFk &&
          other.title == this.title &&
          other.dateCreated == this.dateCreated &&
          other.dateTimeModified == this.dateTimeModified &&
          other.order == this.order &&
          other.isExactMatch == this.isExactMatch);
}

class AssociatedTitlesCompanion
    extends UpdateCompanion<TransactionAssociatedTitle> {
  final Value<String> associatedTitlePk;
  final Value<String> categoryFk;
  final Value<String> title;
  final Value<DateTime> dateCreated;
  final Value<DateTime?> dateTimeModified;
  final Value<int> order;
  final Value<bool> isExactMatch;
  final Value<int> rowid;
  const AssociatedTitlesCompanion({
    this.associatedTitlePk = const Value.absent(),
    this.categoryFk = const Value.absent(),
    this.title = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.order = const Value.absent(),
    this.isExactMatch = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssociatedTitlesCompanion.insert({
    this.associatedTitlePk = const Value.absent(),
    required String categoryFk,
    required String title,
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    required int order,
    this.isExactMatch = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : categoryFk = Value(categoryFk),
        title = Value(title),
        order = Value(order);
  static Insertable<TransactionAssociatedTitle> custom({
    Expression<String>? associatedTitlePk,
    Expression<String>? categoryFk,
    Expression<String>? title,
    Expression<DateTime>? dateCreated,
    Expression<DateTime>? dateTimeModified,
    Expression<int>? order,
    Expression<bool>? isExactMatch,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (associatedTitlePk != null) 'associated_title_pk': associatedTitlePk,
      if (categoryFk != null) 'category_fk': categoryFk,
      if (title != null) 'title': title,
      if (dateCreated != null) 'date_created': dateCreated,
      if (dateTimeModified != null) 'date_time_modified': dateTimeModified,
      if (order != null) 'order': order,
      if (isExactMatch != null) 'is_exact_match': isExactMatch,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssociatedTitlesCompanion copyWith(
      {Value<String>? associatedTitlePk,
      Value<String>? categoryFk,
      Value<String>? title,
      Value<DateTime>? dateCreated,
      Value<DateTime?>? dateTimeModified,
      Value<int>? order,
      Value<bool>? isExactMatch,
      Value<int>? rowid}) {
    return AssociatedTitlesCompanion(
      associatedTitlePk: associatedTitlePk ?? this.associatedTitlePk,
      categoryFk: categoryFk ?? this.categoryFk,
      title: title ?? this.title,
      dateCreated: dateCreated ?? this.dateCreated,
      dateTimeModified: dateTimeModified ?? this.dateTimeModified,
      order: order ?? this.order,
      isExactMatch: isExactMatch ?? this.isExactMatch,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (associatedTitlePk.present) {
      map['associated_title_pk'] = Variable<String>(associatedTitlePk.value);
    }
    if (categoryFk.present) {
      map['category_fk'] = Variable<String>(categoryFk.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (dateCreated.present) {
      map['date_created'] = Variable<DateTime>(dateCreated.value);
    }
    if (dateTimeModified.present) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified.value);
    }
    if (order.present) {
      map['order'] = Variable<int>(order.value);
    }
    if (isExactMatch.present) {
      map['is_exact_match'] = Variable<bool>(isExactMatch.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssociatedTitlesCompanion(')
          ..write('associatedTitlePk: $associatedTitlePk, ')
          ..write('categoryFk: $categoryFk, ')
          ..write('title: $title, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('order: $order, ')
          ..write('isExactMatch: $isExactMatch, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _settingsPkMeta =
      const VerificationMeta('settingsPk');
  @override
  late final GeneratedColumn<int> settingsPk = GeneratedColumn<int>(
      'settings_pk', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _settingsJSONMeta =
      const VerificationMeta('settingsJSON');
  @override
  late final GeneratedColumn<String> settingsJSON = GeneratedColumn<String>(
      'settings_j_s_o_n', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateUpdatedMeta =
      const VerificationMeta('dateUpdated');
  @override
  late final GeneratedColumn<DateTime> dateUpdated = GeneratedColumn<DateTime>(
      'date_updated', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: () => new DateTime.now());
  @override
  List<GeneratedColumn> get $columns => [settingsPk, settingsJSON, dateUpdated];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(Insertable<AppSetting> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('settings_pk')) {
      context.handle(
          _settingsPkMeta,
          settingsPk.isAcceptableOrUnknown(
              data['settings_pk']!, _settingsPkMeta));
    }
    if (data.containsKey('settings_j_s_o_n')) {
      context.handle(
          _settingsJSONMeta,
          settingsJSON.isAcceptableOrUnknown(
              data['settings_j_s_o_n']!, _settingsJSONMeta));
    } else if (isInserting) {
      context.missing(_settingsJSONMeta);
    }
    if (data.containsKey('date_updated')) {
      context.handle(
          _dateUpdatedMeta,
          dateUpdated.isAcceptableOrUnknown(
              data['date_updated']!, _dateUpdatedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {settingsPk};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      settingsPk: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}settings_pk'])!,
      settingsJSON: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}settings_j_s_o_n'])!,
      dateUpdated: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_updated'])!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int settingsPk;
  final String settingsJSON;
  final DateTime dateUpdated;
  const AppSetting(
      {required this.settingsPk,
      required this.settingsJSON,
      required this.dateUpdated});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['settings_pk'] = Variable<int>(settingsPk);
    map['settings_j_s_o_n'] = Variable<String>(settingsJSON);
    map['date_updated'] = Variable<DateTime>(dateUpdated);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      settingsPk: Value(settingsPk),
      settingsJSON: Value(settingsJSON),
      dateUpdated: Value(dateUpdated),
    );
  }

  factory AppSetting.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      settingsPk: serializer.fromJson<int>(json['settingsPk']),
      settingsJSON: serializer.fromJson<String>(json['settingsJSON']),
      dateUpdated: serializer.fromJson<DateTime>(json['dateUpdated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'settingsPk': serializer.toJson<int>(settingsPk),
      'settingsJSON': serializer.toJson<String>(settingsJSON),
      'dateUpdated': serializer.toJson<DateTime>(dateUpdated),
    };
  }

  AppSetting copyWith(
          {int? settingsPk, String? settingsJSON, DateTime? dateUpdated}) =>
      AppSetting(
        settingsPk: settingsPk ?? this.settingsPk,
        settingsJSON: settingsJSON ?? this.settingsJSON,
        dateUpdated: dateUpdated ?? this.dateUpdated,
      );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      settingsPk:
          data.settingsPk.present ? data.settingsPk.value : this.settingsPk,
      settingsJSON: data.settingsJSON.present
          ? data.settingsJSON.value
          : this.settingsJSON,
      dateUpdated:
          data.dateUpdated.present ? data.dateUpdated.value : this.dateUpdated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('settingsPk: $settingsPk, ')
          ..write('settingsJSON: $settingsJSON, ')
          ..write('dateUpdated: $dateUpdated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(settingsPk, settingsJSON, dateUpdated);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.settingsPk == this.settingsPk &&
          other.settingsJSON == this.settingsJSON &&
          other.dateUpdated == this.dateUpdated);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> settingsPk;
  final Value<String> settingsJSON;
  final Value<DateTime> dateUpdated;
  const AppSettingsCompanion({
    this.settingsPk = const Value.absent(),
    this.settingsJSON = const Value.absent(),
    this.dateUpdated = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.settingsPk = const Value.absent(),
    required String settingsJSON,
    this.dateUpdated = const Value.absent(),
  }) : settingsJSON = Value(settingsJSON);
  static Insertable<AppSetting> custom({
    Expression<int>? settingsPk,
    Expression<String>? settingsJSON,
    Expression<DateTime>? dateUpdated,
  }) {
    return RawValuesInsertable({
      if (settingsPk != null) 'settings_pk': settingsPk,
      if (settingsJSON != null) 'settings_j_s_o_n': settingsJSON,
      if (dateUpdated != null) 'date_updated': dateUpdated,
    });
  }

  AppSettingsCompanion copyWith(
      {Value<int>? settingsPk,
      Value<String>? settingsJSON,
      Value<DateTime>? dateUpdated}) {
    return AppSettingsCompanion(
      settingsPk: settingsPk ?? this.settingsPk,
      settingsJSON: settingsJSON ?? this.settingsJSON,
      dateUpdated: dateUpdated ?? this.dateUpdated,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (settingsPk.present) {
      map['settings_pk'] = Variable<int>(settingsPk.value);
    }
    if (settingsJSON.present) {
      map['settings_j_s_o_n'] = Variable<String>(settingsJSON.value);
    }
    if (dateUpdated.present) {
      map['date_updated'] = Variable<DateTime>(dateUpdated.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('settingsPk: $settingsPk, ')
          ..write('settingsJSON: $settingsJSON, ')
          ..write('dateUpdated: $dateUpdated')
          ..write(')'))
        .toString();
  }
}

class $ScannerTemplatesTable extends ScannerTemplates
    with TableInfo<$ScannerTemplatesTable, ScannerTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScannerTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scannerTemplatePkMeta =
      const VerificationMeta('scannerTemplatePk');
  @override
  late final GeneratedColumn<String> scannerTemplatePk =
      GeneratedColumn<String>('scanner_template_pk', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          clientDefault: () => uuid.v4());
  static const VerificationMeta _dateCreatedMeta =
      const VerificationMeta('dateCreated');
  @override
  late final GeneratedColumn<DateTime> dateCreated = GeneratedColumn<DateTime>(
      'date_created', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: () => new DateTime.now());
  static const VerificationMeta _dateTimeModifiedMeta =
      const VerificationMeta('dateTimeModified');
  @override
  late final GeneratedColumn<DateTime> dateTimeModified =
      GeneratedColumn<DateTime>('date_time_modified', aliasedName, true,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: Constant(DateTime.now()));
  static const VerificationMeta _templateNameMeta =
      const VerificationMeta('templateName');
  @override
  late final GeneratedColumn<String> templateName = GeneratedColumn<String>(
      'template_name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _containsMeta =
      const VerificationMeta('contains');
  @override
  late final GeneratedColumn<String> contains = GeneratedColumn<String>(
      'contains', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _titleTransactionBeforeMeta =
      const VerificationMeta('titleTransactionBefore');
  @override
  late final GeneratedColumn<String> titleTransactionBefore =
      GeneratedColumn<String>('title_transaction_before', aliasedName, false,
          additionalChecks: GeneratedColumn.checkTextLength(),
          type: DriftSqlType.string,
          requiredDuringInsert: true);
  static const VerificationMeta _titleTransactionAfterMeta =
      const VerificationMeta('titleTransactionAfter');
  @override
  late final GeneratedColumn<String> titleTransactionAfter =
      GeneratedColumn<String>('title_transaction_after', aliasedName, false,
          additionalChecks: GeneratedColumn.checkTextLength(),
          type: DriftSqlType.string,
          requiredDuringInsert: true);
  static const VerificationMeta _amountTransactionBeforeMeta =
      const VerificationMeta('amountTransactionBefore');
  @override
  late final GeneratedColumn<String> amountTransactionBefore =
      GeneratedColumn<String>('amount_transaction_before', aliasedName, false,
          additionalChecks: GeneratedColumn.checkTextLength(),
          type: DriftSqlType.string,
          requiredDuringInsert: true);
  static const VerificationMeta _amountTransactionAfterMeta =
      const VerificationMeta('amountTransactionAfter');
  @override
  late final GeneratedColumn<String> amountTransactionAfter =
      GeneratedColumn<String>('amount_transaction_after', aliasedName, false,
          additionalChecks: GeneratedColumn.checkTextLength(),
          type: DriftSqlType.string,
          requiredDuringInsert: true);
  static const VerificationMeta _defaultCategoryFkMeta =
      const VerificationMeta('defaultCategoryFk');
  @override
  late final GeneratedColumn<String> defaultCategoryFk =
      GeneratedColumn<String>('default_category_fk', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: true,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'REFERENCES categories (category_pk)'));
  static const VerificationMeta _walletFkMeta =
      const VerificationMeta('walletFk');
  @override
  late final GeneratedColumn<String> walletFk = GeneratedColumn<String>(
      'wallet_fk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES wallets (wallet_pk)'),
      defaultValue: const Constant("0"));
  static const VerificationMeta _ignoreMeta = const VerificationMeta('ignore');
  @override
  late final GeneratedColumn<bool> ignore = GeneratedColumn<bool>(
      'ignore', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("ignore" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        scannerTemplatePk,
        dateCreated,
        dateTimeModified,
        templateName,
        contains,
        titleTransactionBefore,
        titleTransactionAfter,
        amountTransactionBefore,
        amountTransactionAfter,
        defaultCategoryFk,
        walletFk,
        ignore
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scanner_templates';
  @override
  VerificationContext validateIntegrity(Insertable<ScannerTemplate> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scanner_template_pk')) {
      context.handle(
          _scannerTemplatePkMeta,
          scannerTemplatePk.isAcceptableOrUnknown(
              data['scanner_template_pk']!, _scannerTemplatePkMeta));
    }
    if (data.containsKey('date_created')) {
      context.handle(
          _dateCreatedMeta,
          dateCreated.isAcceptableOrUnknown(
              data['date_created']!, _dateCreatedMeta));
    }
    if (data.containsKey('date_time_modified')) {
      context.handle(
          _dateTimeModifiedMeta,
          dateTimeModified.isAcceptableOrUnknown(
              data['date_time_modified']!, _dateTimeModifiedMeta));
    }
    if (data.containsKey('template_name')) {
      context.handle(
          _templateNameMeta,
          templateName.isAcceptableOrUnknown(
              data['template_name']!, _templateNameMeta));
    } else if (isInserting) {
      context.missing(_templateNameMeta);
    }
    if (data.containsKey('contains')) {
      context.handle(_containsMeta,
          contains.isAcceptableOrUnknown(data['contains']!, _containsMeta));
    } else if (isInserting) {
      context.missing(_containsMeta);
    }
    if (data.containsKey('title_transaction_before')) {
      context.handle(
          _titleTransactionBeforeMeta,
          titleTransactionBefore.isAcceptableOrUnknown(
              data['title_transaction_before']!, _titleTransactionBeforeMeta));
    } else if (isInserting) {
      context.missing(_titleTransactionBeforeMeta);
    }
    if (data.containsKey('title_transaction_after')) {
      context.handle(
          _titleTransactionAfterMeta,
          titleTransactionAfter.isAcceptableOrUnknown(
              data['title_transaction_after']!, _titleTransactionAfterMeta));
    } else if (isInserting) {
      context.missing(_titleTransactionAfterMeta);
    }
    if (data.containsKey('amount_transaction_before')) {
      context.handle(
          _amountTransactionBeforeMeta,
          amountTransactionBefore.isAcceptableOrUnknown(
              data['amount_transaction_before']!,
              _amountTransactionBeforeMeta));
    } else if (isInserting) {
      context.missing(_amountTransactionBeforeMeta);
    }
    if (data.containsKey('amount_transaction_after')) {
      context.handle(
          _amountTransactionAfterMeta,
          amountTransactionAfter.isAcceptableOrUnknown(
              data['amount_transaction_after']!, _amountTransactionAfterMeta));
    } else if (isInserting) {
      context.missing(_amountTransactionAfterMeta);
    }
    if (data.containsKey('default_category_fk')) {
      context.handle(
          _defaultCategoryFkMeta,
          defaultCategoryFk.isAcceptableOrUnknown(
              data['default_category_fk']!, _defaultCategoryFkMeta));
    } else if (isInserting) {
      context.missing(_defaultCategoryFkMeta);
    }
    if (data.containsKey('wallet_fk')) {
      context.handle(_walletFkMeta,
          walletFk.isAcceptableOrUnknown(data['wallet_fk']!, _walletFkMeta));
    }
    if (data.containsKey('ignore')) {
      context.handle(_ignoreMeta,
          ignore.isAcceptableOrUnknown(data['ignore']!, _ignoreMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scannerTemplatePk};
  @override
  ScannerTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScannerTemplate(
      scannerTemplatePk: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}scanner_template_pk'])!,
      dateCreated: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_created'])!,
      dateTimeModified: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}date_time_modified']),
      templateName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}template_name'])!,
      contains: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contains'])!,
      titleTransactionBefore: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}title_transaction_before'])!,
      titleTransactionAfter: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}title_transaction_after'])!,
      amountTransactionBefore: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}amount_transaction_before'])!,
      amountTransactionAfter: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}amount_transaction_after'])!,
      defaultCategoryFk: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}default_category_fk'])!,
      walletFk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wallet_fk'])!,
      ignore: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}ignore'])!,
    );
  }

  @override
  $ScannerTemplatesTable createAlias(String alias) {
    return $ScannerTemplatesTable(attachedDatabase, alias);
  }
}

class ScannerTemplate extends DataClass implements Insertable<ScannerTemplate> {
  final String scannerTemplatePk;
  final DateTime dateCreated;
  final DateTime? dateTimeModified;
  final String templateName;
  final String contains;
  final String titleTransactionBefore;
  final String titleTransactionAfter;
  final String amountTransactionBefore;
  final String amountTransactionAfter;
  final String defaultCategoryFk;
  final String walletFk;
  final bool ignore;
  const ScannerTemplate(
      {required this.scannerTemplatePk,
      required this.dateCreated,
      this.dateTimeModified,
      required this.templateName,
      required this.contains,
      required this.titleTransactionBefore,
      required this.titleTransactionAfter,
      required this.amountTransactionBefore,
      required this.amountTransactionAfter,
      required this.defaultCategoryFk,
      required this.walletFk,
      required this.ignore});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scanner_template_pk'] = Variable<String>(scannerTemplatePk);
    map['date_created'] = Variable<DateTime>(dateCreated);
    if (!nullToAbsent || dateTimeModified != null) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified);
    }
    map['template_name'] = Variable<String>(templateName);
    map['contains'] = Variable<String>(contains);
    map['title_transaction_before'] = Variable<String>(titleTransactionBefore);
    map['title_transaction_after'] = Variable<String>(titleTransactionAfter);
    map['amount_transaction_before'] =
        Variable<String>(amountTransactionBefore);
    map['amount_transaction_after'] = Variable<String>(amountTransactionAfter);
    map['default_category_fk'] = Variable<String>(defaultCategoryFk);
    map['wallet_fk'] = Variable<String>(walletFk);
    map['ignore'] = Variable<bool>(ignore);
    return map;
  }

  ScannerTemplatesCompanion toCompanion(bool nullToAbsent) {
    return ScannerTemplatesCompanion(
      scannerTemplatePk: Value(scannerTemplatePk),
      dateCreated: Value(dateCreated),
      dateTimeModified: dateTimeModified == null && nullToAbsent
          ? const Value.absent()
          : Value(dateTimeModified),
      templateName: Value(templateName),
      contains: Value(contains),
      titleTransactionBefore: Value(titleTransactionBefore),
      titleTransactionAfter: Value(titleTransactionAfter),
      amountTransactionBefore: Value(amountTransactionBefore),
      amountTransactionAfter: Value(amountTransactionAfter),
      defaultCategoryFk: Value(defaultCategoryFk),
      walletFk: Value(walletFk),
      ignore: Value(ignore),
    );
  }

  factory ScannerTemplate.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScannerTemplate(
      scannerTemplatePk: serializer.fromJson<String>(json['scannerTemplatePk']),
      dateCreated: serializer.fromJson<DateTime>(json['dateCreated']),
      dateTimeModified:
          serializer.fromJson<DateTime?>(json['dateTimeModified']),
      templateName: serializer.fromJson<String>(json['templateName']),
      contains: serializer.fromJson<String>(json['contains']),
      titleTransactionBefore:
          serializer.fromJson<String>(json['titleTransactionBefore']),
      titleTransactionAfter:
          serializer.fromJson<String>(json['titleTransactionAfter']),
      amountTransactionBefore:
          serializer.fromJson<String>(json['amountTransactionBefore']),
      amountTransactionAfter:
          serializer.fromJson<String>(json['amountTransactionAfter']),
      defaultCategoryFk: serializer.fromJson<String>(json['defaultCategoryFk']),
      walletFk: serializer.fromJson<String>(json['walletFk']),
      ignore: serializer.fromJson<bool>(json['ignore']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scannerTemplatePk': serializer.toJson<String>(scannerTemplatePk),
      'dateCreated': serializer.toJson<DateTime>(dateCreated),
      'dateTimeModified': serializer.toJson<DateTime?>(dateTimeModified),
      'templateName': serializer.toJson<String>(templateName),
      'contains': serializer.toJson<String>(contains),
      'titleTransactionBefore':
          serializer.toJson<String>(titleTransactionBefore),
      'titleTransactionAfter': serializer.toJson<String>(titleTransactionAfter),
      'amountTransactionBefore':
          serializer.toJson<String>(amountTransactionBefore),
      'amountTransactionAfter':
          serializer.toJson<String>(amountTransactionAfter),
      'defaultCategoryFk': serializer.toJson<String>(defaultCategoryFk),
      'walletFk': serializer.toJson<String>(walletFk),
      'ignore': serializer.toJson<bool>(ignore),
    };
  }

  ScannerTemplate copyWith(
          {String? scannerTemplatePk,
          DateTime? dateCreated,
          Value<DateTime?> dateTimeModified = const Value.absent(),
          String? templateName,
          String? contains,
          String? titleTransactionBefore,
          String? titleTransactionAfter,
          String? amountTransactionBefore,
          String? amountTransactionAfter,
          String? defaultCategoryFk,
          String? walletFk,
          bool? ignore}) =>
      ScannerTemplate(
        scannerTemplatePk: scannerTemplatePk ?? this.scannerTemplatePk,
        dateCreated: dateCreated ?? this.dateCreated,
        dateTimeModified: dateTimeModified.present
            ? dateTimeModified.value
            : this.dateTimeModified,
        templateName: templateName ?? this.templateName,
        contains: contains ?? this.contains,
        titleTransactionBefore:
            titleTransactionBefore ?? this.titleTransactionBefore,
        titleTransactionAfter:
            titleTransactionAfter ?? this.titleTransactionAfter,
        amountTransactionBefore:
            amountTransactionBefore ?? this.amountTransactionBefore,
        amountTransactionAfter:
            amountTransactionAfter ?? this.amountTransactionAfter,
        defaultCategoryFk: defaultCategoryFk ?? this.defaultCategoryFk,
        walletFk: walletFk ?? this.walletFk,
        ignore: ignore ?? this.ignore,
      );
  ScannerTemplate copyWithCompanion(ScannerTemplatesCompanion data) {
    return ScannerTemplate(
      scannerTemplatePk: data.scannerTemplatePk.present
          ? data.scannerTemplatePk.value
          : this.scannerTemplatePk,
      dateCreated:
          data.dateCreated.present ? data.dateCreated.value : this.dateCreated,
      dateTimeModified: data.dateTimeModified.present
          ? data.dateTimeModified.value
          : this.dateTimeModified,
      templateName: data.templateName.present
          ? data.templateName.value
          : this.templateName,
      contains: data.contains.present ? data.contains.value : this.contains,
      titleTransactionBefore: data.titleTransactionBefore.present
          ? data.titleTransactionBefore.value
          : this.titleTransactionBefore,
      titleTransactionAfter: data.titleTransactionAfter.present
          ? data.titleTransactionAfter.value
          : this.titleTransactionAfter,
      amountTransactionBefore: data.amountTransactionBefore.present
          ? data.amountTransactionBefore.value
          : this.amountTransactionBefore,
      amountTransactionAfter: data.amountTransactionAfter.present
          ? data.amountTransactionAfter.value
          : this.amountTransactionAfter,
      defaultCategoryFk: data.defaultCategoryFk.present
          ? data.defaultCategoryFk.value
          : this.defaultCategoryFk,
      walletFk: data.walletFk.present ? data.walletFk.value : this.walletFk,
      ignore: data.ignore.present ? data.ignore.value : this.ignore,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScannerTemplate(')
          ..write('scannerTemplatePk: $scannerTemplatePk, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('templateName: $templateName, ')
          ..write('contains: $contains, ')
          ..write('titleTransactionBefore: $titleTransactionBefore, ')
          ..write('titleTransactionAfter: $titleTransactionAfter, ')
          ..write('amountTransactionBefore: $amountTransactionBefore, ')
          ..write('amountTransactionAfter: $amountTransactionAfter, ')
          ..write('defaultCategoryFk: $defaultCategoryFk, ')
          ..write('walletFk: $walletFk, ')
          ..write('ignore: $ignore')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      scannerTemplatePk,
      dateCreated,
      dateTimeModified,
      templateName,
      contains,
      titleTransactionBefore,
      titleTransactionAfter,
      amountTransactionBefore,
      amountTransactionAfter,
      defaultCategoryFk,
      walletFk,
      ignore);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScannerTemplate &&
          other.scannerTemplatePk == this.scannerTemplatePk &&
          other.dateCreated == this.dateCreated &&
          other.dateTimeModified == this.dateTimeModified &&
          other.templateName == this.templateName &&
          other.contains == this.contains &&
          other.titleTransactionBefore == this.titleTransactionBefore &&
          other.titleTransactionAfter == this.titleTransactionAfter &&
          other.amountTransactionBefore == this.amountTransactionBefore &&
          other.amountTransactionAfter == this.amountTransactionAfter &&
          other.defaultCategoryFk == this.defaultCategoryFk &&
          other.walletFk == this.walletFk &&
          other.ignore == this.ignore);
}

class ScannerTemplatesCompanion extends UpdateCompanion<ScannerTemplate> {
  final Value<String> scannerTemplatePk;
  final Value<DateTime> dateCreated;
  final Value<DateTime?> dateTimeModified;
  final Value<String> templateName;
  final Value<String> contains;
  final Value<String> titleTransactionBefore;
  final Value<String> titleTransactionAfter;
  final Value<String> amountTransactionBefore;
  final Value<String> amountTransactionAfter;
  final Value<String> defaultCategoryFk;
  final Value<String> walletFk;
  final Value<bool> ignore;
  final Value<int> rowid;
  const ScannerTemplatesCompanion({
    this.scannerTemplatePk = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.templateName = const Value.absent(),
    this.contains = const Value.absent(),
    this.titleTransactionBefore = const Value.absent(),
    this.titleTransactionAfter = const Value.absent(),
    this.amountTransactionBefore = const Value.absent(),
    this.amountTransactionAfter = const Value.absent(),
    this.defaultCategoryFk = const Value.absent(),
    this.walletFk = const Value.absent(),
    this.ignore = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScannerTemplatesCompanion.insert({
    this.scannerTemplatePk = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    required String templateName,
    required String contains,
    required String titleTransactionBefore,
    required String titleTransactionAfter,
    required String amountTransactionBefore,
    required String amountTransactionAfter,
    required String defaultCategoryFk,
    this.walletFk = const Value.absent(),
    this.ignore = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : templateName = Value(templateName),
        contains = Value(contains),
        titleTransactionBefore = Value(titleTransactionBefore),
        titleTransactionAfter = Value(titleTransactionAfter),
        amountTransactionBefore = Value(amountTransactionBefore),
        amountTransactionAfter = Value(amountTransactionAfter),
        defaultCategoryFk = Value(defaultCategoryFk);
  static Insertable<ScannerTemplate> custom({
    Expression<String>? scannerTemplatePk,
    Expression<DateTime>? dateCreated,
    Expression<DateTime>? dateTimeModified,
    Expression<String>? templateName,
    Expression<String>? contains,
    Expression<String>? titleTransactionBefore,
    Expression<String>? titleTransactionAfter,
    Expression<String>? amountTransactionBefore,
    Expression<String>? amountTransactionAfter,
    Expression<String>? defaultCategoryFk,
    Expression<String>? walletFk,
    Expression<bool>? ignore,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scannerTemplatePk != null) 'scanner_template_pk': scannerTemplatePk,
      if (dateCreated != null) 'date_created': dateCreated,
      if (dateTimeModified != null) 'date_time_modified': dateTimeModified,
      if (templateName != null) 'template_name': templateName,
      if (contains != null) 'contains': contains,
      if (titleTransactionBefore != null)
        'title_transaction_before': titleTransactionBefore,
      if (titleTransactionAfter != null)
        'title_transaction_after': titleTransactionAfter,
      if (amountTransactionBefore != null)
        'amount_transaction_before': amountTransactionBefore,
      if (amountTransactionAfter != null)
        'amount_transaction_after': amountTransactionAfter,
      if (defaultCategoryFk != null) 'default_category_fk': defaultCategoryFk,
      if (walletFk != null) 'wallet_fk': walletFk,
      if (ignore != null) 'ignore': ignore,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScannerTemplatesCompanion copyWith(
      {Value<String>? scannerTemplatePk,
      Value<DateTime>? dateCreated,
      Value<DateTime?>? dateTimeModified,
      Value<String>? templateName,
      Value<String>? contains,
      Value<String>? titleTransactionBefore,
      Value<String>? titleTransactionAfter,
      Value<String>? amountTransactionBefore,
      Value<String>? amountTransactionAfter,
      Value<String>? defaultCategoryFk,
      Value<String>? walletFk,
      Value<bool>? ignore,
      Value<int>? rowid}) {
    return ScannerTemplatesCompanion(
      scannerTemplatePk: scannerTemplatePk ?? this.scannerTemplatePk,
      dateCreated: dateCreated ?? this.dateCreated,
      dateTimeModified: dateTimeModified ?? this.dateTimeModified,
      templateName: templateName ?? this.templateName,
      contains: contains ?? this.contains,
      titleTransactionBefore:
          titleTransactionBefore ?? this.titleTransactionBefore,
      titleTransactionAfter:
          titleTransactionAfter ?? this.titleTransactionAfter,
      amountTransactionBefore:
          amountTransactionBefore ?? this.amountTransactionBefore,
      amountTransactionAfter:
          amountTransactionAfter ?? this.amountTransactionAfter,
      defaultCategoryFk: defaultCategoryFk ?? this.defaultCategoryFk,
      walletFk: walletFk ?? this.walletFk,
      ignore: ignore ?? this.ignore,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scannerTemplatePk.present) {
      map['scanner_template_pk'] = Variable<String>(scannerTemplatePk.value);
    }
    if (dateCreated.present) {
      map['date_created'] = Variable<DateTime>(dateCreated.value);
    }
    if (dateTimeModified.present) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified.value);
    }
    if (templateName.present) {
      map['template_name'] = Variable<String>(templateName.value);
    }
    if (contains.present) {
      map['contains'] = Variable<String>(contains.value);
    }
    if (titleTransactionBefore.present) {
      map['title_transaction_before'] =
          Variable<String>(titleTransactionBefore.value);
    }
    if (titleTransactionAfter.present) {
      map['title_transaction_after'] =
          Variable<String>(titleTransactionAfter.value);
    }
    if (amountTransactionBefore.present) {
      map['amount_transaction_before'] =
          Variable<String>(amountTransactionBefore.value);
    }
    if (amountTransactionAfter.present) {
      map['amount_transaction_after'] =
          Variable<String>(amountTransactionAfter.value);
    }
    if (defaultCategoryFk.present) {
      map['default_category_fk'] = Variable<String>(defaultCategoryFk.value);
    }
    if (walletFk.present) {
      map['wallet_fk'] = Variable<String>(walletFk.value);
    }
    if (ignore.present) {
      map['ignore'] = Variable<bool>(ignore.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScannerTemplatesCompanion(')
          ..write('scannerTemplatePk: $scannerTemplatePk, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('templateName: $templateName, ')
          ..write('contains: $contains, ')
          ..write('titleTransactionBefore: $titleTransactionBefore, ')
          ..write('titleTransactionAfter: $titleTransactionAfter, ')
          ..write('amountTransactionBefore: $amountTransactionBefore, ')
          ..write('amountTransactionAfter: $amountTransactionAfter, ')
          ..write('defaultCategoryFk: $defaultCategoryFk, ')
          ..write('walletFk: $walletFk, ')
          ..write('ignore: $ignore, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeleteLogsTable extends DeleteLogs
    with TableInfo<$DeleteLogsTable, DeleteLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeleteLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deleteLogPkMeta =
      const VerificationMeta('deleteLogPk');
  @override
  late final GeneratedColumn<String> deleteLogPk = GeneratedColumn<String>(
      'delete_log_pk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => uuid.v4());
  static const VerificationMeta _entryPkMeta =
      const VerificationMeta('entryPk');
  @override
  late final GeneratedColumn<String> entryPk = GeneratedColumn<String>(
      'entry_pk', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumnWithTypeConverter<DeleteLogType, int> type =
      GeneratedColumn<int>('type', aliasedName, false,
              type: DriftSqlType.int, requiredDuringInsert: true)
          .withConverter<DeleteLogType>($DeleteLogsTable.$convertertype);
  static const VerificationMeta _dateTimeModifiedMeta =
      const VerificationMeta('dateTimeModified');
  @override
  late final GeneratedColumn<DateTime> dateTimeModified =
      GeneratedColumn<DateTime>('date_time_modified', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: Constant(DateTime.now()));
  @override
  List<GeneratedColumn> get $columns =>
      [deleteLogPk, entryPk, type, dateTimeModified];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'delete_logs';
  @override
  VerificationContext validateIntegrity(Insertable<DeleteLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('delete_log_pk')) {
      context.handle(
          _deleteLogPkMeta,
          deleteLogPk.isAcceptableOrUnknown(
              data['delete_log_pk']!, _deleteLogPkMeta));
    }
    if (data.containsKey('entry_pk')) {
      context.handle(_entryPkMeta,
          entryPk.isAcceptableOrUnknown(data['entry_pk']!, _entryPkMeta));
    } else if (isInserting) {
      context.missing(_entryPkMeta);
    }
    context.handle(_typeMeta, const VerificationResult.success());
    if (data.containsKey('date_time_modified')) {
      context.handle(
          _dateTimeModifiedMeta,
          dateTimeModified.isAcceptableOrUnknown(
              data['date_time_modified']!, _dateTimeModifiedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deleteLogPk};
  @override
  DeleteLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeleteLog(
      deleteLogPk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}delete_log_pk'])!,
      entryPk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entry_pk'])!,
      type: $DeleteLogsTable.$convertertype.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}type'])!),
      dateTimeModified: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}date_time_modified'])!,
    );
  }

  @override
  $DeleteLogsTable createAlias(String alias) {
    return $DeleteLogsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DeleteLogType, int, int> $convertertype =
      const EnumIndexConverter<DeleteLogType>(DeleteLogType.values);
}

class DeleteLog extends DataClass implements Insertable<DeleteLog> {
  final String deleteLogPk;
  final String entryPk;
  final DeleteLogType type;
  final DateTime dateTimeModified;
  const DeleteLog(
      {required this.deleteLogPk,
      required this.entryPk,
      required this.type,
      required this.dateTimeModified});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['delete_log_pk'] = Variable<String>(deleteLogPk);
    map['entry_pk'] = Variable<String>(entryPk);
    {
      map['type'] = Variable<int>($DeleteLogsTable.$convertertype.toSql(type));
    }
    map['date_time_modified'] = Variable<DateTime>(dateTimeModified);
    return map;
  }

  DeleteLogsCompanion toCompanion(bool nullToAbsent) {
    return DeleteLogsCompanion(
      deleteLogPk: Value(deleteLogPk),
      entryPk: Value(entryPk),
      type: Value(type),
      dateTimeModified: Value(dateTimeModified),
    );
  }

  factory DeleteLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeleteLog(
      deleteLogPk: serializer.fromJson<String>(json['deleteLogPk']),
      entryPk: serializer.fromJson<String>(json['entryPk']),
      type: $DeleteLogsTable.$convertertype
          .fromJson(serializer.fromJson<int>(json['type'])),
      dateTimeModified: serializer.fromJson<DateTime>(json['dateTimeModified']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deleteLogPk': serializer.toJson<String>(deleteLogPk),
      'entryPk': serializer.toJson<String>(entryPk),
      'type':
          serializer.toJson<int>($DeleteLogsTable.$convertertype.toJson(type)),
      'dateTimeModified': serializer.toJson<DateTime>(dateTimeModified),
    };
  }

  DeleteLog copyWith(
          {String? deleteLogPk,
          String? entryPk,
          DeleteLogType? type,
          DateTime? dateTimeModified}) =>
      DeleteLog(
        deleteLogPk: deleteLogPk ?? this.deleteLogPk,
        entryPk: entryPk ?? this.entryPk,
        type: type ?? this.type,
        dateTimeModified: dateTimeModified ?? this.dateTimeModified,
      );
  DeleteLog copyWithCompanion(DeleteLogsCompanion data) {
    return DeleteLog(
      deleteLogPk:
          data.deleteLogPk.present ? data.deleteLogPk.value : this.deleteLogPk,
      entryPk: data.entryPk.present ? data.entryPk.value : this.entryPk,
      type: data.type.present ? data.type.value : this.type,
      dateTimeModified: data.dateTimeModified.present
          ? data.dateTimeModified.value
          : this.dateTimeModified,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeleteLog(')
          ..write('deleteLogPk: $deleteLogPk, ')
          ..write('entryPk: $entryPk, ')
          ..write('type: $type, ')
          ..write('dateTimeModified: $dateTimeModified')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(deleteLogPk, entryPk, type, dateTimeModified);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeleteLog &&
          other.deleteLogPk == this.deleteLogPk &&
          other.entryPk == this.entryPk &&
          other.type == this.type &&
          other.dateTimeModified == this.dateTimeModified);
}

class DeleteLogsCompanion extends UpdateCompanion<DeleteLog> {
  final Value<String> deleteLogPk;
  final Value<String> entryPk;
  final Value<DeleteLogType> type;
  final Value<DateTime> dateTimeModified;
  final Value<int> rowid;
  const DeleteLogsCompanion({
    this.deleteLogPk = const Value.absent(),
    this.entryPk = const Value.absent(),
    this.type = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeleteLogsCompanion.insert({
    this.deleteLogPk = const Value.absent(),
    required String entryPk,
    required DeleteLogType type,
    this.dateTimeModified = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : entryPk = Value(entryPk),
        type = Value(type);
  static Insertable<DeleteLog> custom({
    Expression<String>? deleteLogPk,
    Expression<String>? entryPk,
    Expression<int>? type,
    Expression<DateTime>? dateTimeModified,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deleteLogPk != null) 'delete_log_pk': deleteLogPk,
      if (entryPk != null) 'entry_pk': entryPk,
      if (type != null) 'type': type,
      if (dateTimeModified != null) 'date_time_modified': dateTimeModified,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeleteLogsCompanion copyWith(
      {Value<String>? deleteLogPk,
      Value<String>? entryPk,
      Value<DeleteLogType>? type,
      Value<DateTime>? dateTimeModified,
      Value<int>? rowid}) {
    return DeleteLogsCompanion(
      deleteLogPk: deleteLogPk ?? this.deleteLogPk,
      entryPk: entryPk ?? this.entryPk,
      type: type ?? this.type,
      dateTimeModified: dateTimeModified ?? this.dateTimeModified,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deleteLogPk.present) {
      map['delete_log_pk'] = Variable<String>(deleteLogPk.value);
    }
    if (entryPk.present) {
      map['entry_pk'] = Variable<String>(entryPk.value);
    }
    if (type.present) {
      map['type'] =
          Variable<int>($DeleteLogsTable.$convertertype.toSql(type.value));
    }
    if (dateTimeModified.present) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeleteLogsCompanion(')
          ..write('deleteLogPk: $deleteLogPk, ')
          ..write('entryPk: $entryPk, ')
          ..write('type: $type, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SmsRulesTable extends SmsRules with TableInfo<$SmsRulesTable, SmsRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SmsRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => uuid.v4());
  static const VerificationMeta _senderNameMeta =
      const VerificationMeta('senderName');
  @override
  late final GeneratedColumn<String> senderName = GeneratedColumn<String>(
      'sender_name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _regexPatternMeta =
      const VerificationMeta('regexPattern');
  @override
  late final GeneratedColumn<String> regexPattern = GeneratedColumn<String>(
      'regex_pattern', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _captureMapJsonMeta =
      const VerificationMeta('captureMapJson');
  @override
  late final GeneratedColumn<String> captureMapJson = GeneratedColumn<String>(
      'capture_map_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _transactionTypeMeta =
      const VerificationMeta('transactionType');
  @override
  late final GeneratedColumn<String> transactionType = GeneratedColumn<String>(
      'transaction_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _dateCreatedMeta =
      const VerificationMeta('dateCreated');
  @override
  late final GeneratedColumn<DateTime> dateCreated = GeneratedColumn<DateTime>(
      'date_created', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: () => new DateTime.now());
  @override
  List<GeneratedColumn> get $columns => [
        id,
        senderName,
        regexPattern,
        captureMapJson,
        transactionType,
        isActive,
        dateCreated
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sms_rules';
  @override
  VerificationContext validateIntegrity(Insertable<SmsRule> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sender_name')) {
      context.handle(
          _senderNameMeta,
          senderName.isAcceptableOrUnknown(
              data['sender_name']!, _senderNameMeta));
    } else if (isInserting) {
      context.missing(_senderNameMeta);
    }
    if (data.containsKey('regex_pattern')) {
      context.handle(
          _regexPatternMeta,
          regexPattern.isAcceptableOrUnknown(
              data['regex_pattern']!, _regexPatternMeta));
    } else if (isInserting) {
      context.missing(_regexPatternMeta);
    }
    if (data.containsKey('capture_map_json')) {
      context.handle(
          _captureMapJsonMeta,
          captureMapJson.isAcceptableOrUnknown(
              data['capture_map_json']!, _captureMapJsonMeta));
    } else if (isInserting) {
      context.missing(_captureMapJsonMeta);
    }
    if (data.containsKey('transaction_type')) {
      context.handle(
          _transactionTypeMeta,
          transactionType.isAcceptableOrUnknown(
              data['transaction_type']!, _transactionTypeMeta));
    } else if (isInserting) {
      context.missing(_transactionTypeMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('date_created')) {
      context.handle(
          _dateCreatedMeta,
          dateCreated.isAcceptableOrUnknown(
              data['date_created']!, _dateCreatedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SmsRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SmsRule(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      senderName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sender_name'])!,
      regexPattern: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}regex_pattern'])!,
      captureMapJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}capture_map_json'])!,
      transactionType: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}transaction_type'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      dateCreated: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_created'])!,
    );
  }

  @override
  $SmsRulesTable createAlias(String alias) {
    return $SmsRulesTable(attachedDatabase, alias);
  }
}

class SmsRule extends DataClass implements Insertable<SmsRule> {
  final String id;
  final String senderName;
  final String regexPattern;
  final String captureMapJson;
  final String transactionType;
  final bool isActive;
  final DateTime dateCreated;
  const SmsRule(
      {required this.id,
      required this.senderName,
      required this.regexPattern,
      required this.captureMapJson,
      required this.transactionType,
      required this.isActive,
      required this.dateCreated});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sender_name'] = Variable<String>(senderName);
    map['regex_pattern'] = Variable<String>(regexPattern);
    map['capture_map_json'] = Variable<String>(captureMapJson);
    map['transaction_type'] = Variable<String>(transactionType);
    map['is_active'] = Variable<bool>(isActive);
    map['date_created'] = Variable<DateTime>(dateCreated);
    return map;
  }

  SmsRulesCompanion toCompanion(bool nullToAbsent) {
    return SmsRulesCompanion(
      id: Value(id),
      senderName: Value(senderName),
      regexPattern: Value(regexPattern),
      captureMapJson: Value(captureMapJson),
      transactionType: Value(transactionType),
      isActive: Value(isActive),
      dateCreated: Value(dateCreated),
    );
  }

  factory SmsRule.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SmsRule(
      id: serializer.fromJson<String>(json['id']),
      senderName: serializer.fromJson<String>(json['senderName']),
      regexPattern: serializer.fromJson<String>(json['regexPattern']),
      captureMapJson: serializer.fromJson<String>(json['captureMapJson']),
      transactionType: serializer.fromJson<String>(json['transactionType']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      dateCreated: serializer.fromJson<DateTime>(json['dateCreated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'senderName': serializer.toJson<String>(senderName),
      'regexPattern': serializer.toJson<String>(regexPattern),
      'captureMapJson': serializer.toJson<String>(captureMapJson),
      'transactionType': serializer.toJson<String>(transactionType),
      'isActive': serializer.toJson<bool>(isActive),
      'dateCreated': serializer.toJson<DateTime>(dateCreated),
    };
  }

  SmsRule copyWith(
          {String? id,
          String? senderName,
          String? regexPattern,
          String? captureMapJson,
          String? transactionType,
          bool? isActive,
          DateTime? dateCreated}) =>
      SmsRule(
        id: id ?? this.id,
        senderName: senderName ?? this.senderName,
        regexPattern: regexPattern ?? this.regexPattern,
        captureMapJson: captureMapJson ?? this.captureMapJson,
        transactionType: transactionType ?? this.transactionType,
        isActive: isActive ?? this.isActive,
        dateCreated: dateCreated ?? this.dateCreated,
      );
  SmsRule copyWithCompanion(SmsRulesCompanion data) {
    return SmsRule(
      id: data.id.present ? data.id.value : this.id,
      senderName:
          data.senderName.present ? data.senderName.value : this.senderName,
      regexPattern: data.regexPattern.present
          ? data.regexPattern.value
          : this.regexPattern,
      captureMapJson: data.captureMapJson.present
          ? data.captureMapJson.value
          : this.captureMapJson,
      transactionType: data.transactionType.present
          ? data.transactionType.value
          : this.transactionType,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      dateCreated:
          data.dateCreated.present ? data.dateCreated.value : this.dateCreated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SmsRule(')
          ..write('id: $id, ')
          ..write('senderName: $senderName, ')
          ..write('regexPattern: $regexPattern, ')
          ..write('captureMapJson: $captureMapJson, ')
          ..write('transactionType: $transactionType, ')
          ..write('isActive: $isActive, ')
          ..write('dateCreated: $dateCreated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, senderName, regexPattern, captureMapJson,
      transactionType, isActive, dateCreated);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SmsRule &&
          other.id == this.id &&
          other.senderName == this.senderName &&
          other.regexPattern == this.regexPattern &&
          other.captureMapJson == this.captureMapJson &&
          other.transactionType == this.transactionType &&
          other.isActive == this.isActive &&
          other.dateCreated == this.dateCreated);
}

class SmsRulesCompanion extends UpdateCompanion<SmsRule> {
  final Value<String> id;
  final Value<String> senderName;
  final Value<String> regexPattern;
  final Value<String> captureMapJson;
  final Value<String> transactionType;
  final Value<bool> isActive;
  final Value<DateTime> dateCreated;
  final Value<int> rowid;
  const SmsRulesCompanion({
    this.id = const Value.absent(),
    this.senderName = const Value.absent(),
    this.regexPattern = const Value.absent(),
    this.captureMapJson = const Value.absent(),
    this.transactionType = const Value.absent(),
    this.isActive = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SmsRulesCompanion.insert({
    this.id = const Value.absent(),
    required String senderName,
    required String regexPattern,
    required String captureMapJson,
    required String transactionType,
    this.isActive = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : senderName = Value(senderName),
        regexPattern = Value(regexPattern),
        captureMapJson = Value(captureMapJson),
        transactionType = Value(transactionType);
  static Insertable<SmsRule> custom({
    Expression<String>? id,
    Expression<String>? senderName,
    Expression<String>? regexPattern,
    Expression<String>? captureMapJson,
    Expression<String>? transactionType,
    Expression<bool>? isActive,
    Expression<DateTime>? dateCreated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (senderName != null) 'sender_name': senderName,
      if (regexPattern != null) 'regex_pattern': regexPattern,
      if (captureMapJson != null) 'capture_map_json': captureMapJson,
      if (transactionType != null) 'transaction_type': transactionType,
      if (isActive != null) 'is_active': isActive,
      if (dateCreated != null) 'date_created': dateCreated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SmsRulesCompanion copyWith(
      {Value<String>? id,
      Value<String>? senderName,
      Value<String>? regexPattern,
      Value<String>? captureMapJson,
      Value<String>? transactionType,
      Value<bool>? isActive,
      Value<DateTime>? dateCreated,
      Value<int>? rowid}) {
    return SmsRulesCompanion(
      id: id ?? this.id,
      senderName: senderName ?? this.senderName,
      regexPattern: regexPattern ?? this.regexPattern,
      captureMapJson: captureMapJson ?? this.captureMapJson,
      transactionType: transactionType ?? this.transactionType,
      isActive: isActive ?? this.isActive,
      dateCreated: dateCreated ?? this.dateCreated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (senderName.present) {
      map['sender_name'] = Variable<String>(senderName.value);
    }
    if (regexPattern.present) {
      map['regex_pattern'] = Variable<String>(regexPattern.value);
    }
    if (captureMapJson.present) {
      map['capture_map_json'] = Variable<String>(captureMapJson.value);
    }
    if (transactionType.present) {
      map['transaction_type'] = Variable<String>(transactionType.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (dateCreated.present) {
      map['date_created'] = Variable<DateTime>(dateCreated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SmsRulesCompanion(')
          ..write('id: $id, ')
          ..write('senderName: $senderName, ')
          ..write('regexPattern: $regexPattern, ')
          ..write('captureMapJson: $captureMapJson, ')
          ..write('transactionType: $transactionType, ')
          ..write('isActive: $isActive, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SmsProcessedTable extends SmsProcessed
    with TableInfo<$SmsProcessedTable, SmsProcessedRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SmsProcessedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _smsDateMeta =
      const VerificationMeta('smsDate');
  @override
  late final GeneratedColumn<DateTime> smsDate = GeneratedColumn<DateTime>(
      'sms_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _transactionPkMeta =
      const VerificationMeta('transactionPk');
  @override
  late final GeneratedColumn<String> transactionPk = GeneratedColumn<String>(
      'transaction_pk', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _processedAtMeta =
      const VerificationMeta('processedAt');
  @override
  late final GeneratedColumn<DateTime> processedAt = GeneratedColumn<DateTime>(
      'processed_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: () => new DateTime.now());
  @override
  List<GeneratedColumn> get $columns =>
      [key, smsDate, transactionPk, processedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sms_processed';
  @override
  VerificationContext validateIntegrity(Insertable<SmsProcessedRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('sms_date')) {
      context.handle(_smsDateMeta,
          smsDate.isAcceptableOrUnknown(data['sms_date']!, _smsDateMeta));
    } else if (isInserting) {
      context.missing(_smsDateMeta);
    }
    if (data.containsKey('transaction_pk')) {
      context.handle(
          _transactionPkMeta,
          transactionPk.isAcceptableOrUnknown(
              data['transaction_pk']!, _transactionPkMeta));
    }
    if (data.containsKey('processed_at')) {
      context.handle(
          _processedAtMeta,
          processedAt.isAcceptableOrUnknown(
              data['processed_at']!, _processedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SmsProcessedRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SmsProcessedRow(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      smsDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}sms_date'])!,
      transactionPk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transaction_pk']),
      processedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}processed_at'])!,
    );
  }

  @override
  $SmsProcessedTable createAlias(String alias) {
    return $SmsProcessedTable(attachedDatabase, alias);
  }
}

class SmsProcessedRow extends DataClass implements Insertable<SmsProcessedRow> {
  final String key;
  final DateTime smsDate;
  final String? transactionPk;
  final DateTime processedAt;
  const SmsProcessedRow(
      {required this.key,
      required this.smsDate,
      this.transactionPk,
      required this.processedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['sms_date'] = Variable<DateTime>(smsDate);
    if (!nullToAbsent || transactionPk != null) {
      map['transaction_pk'] = Variable<String>(transactionPk);
    }
    map['processed_at'] = Variable<DateTime>(processedAt);
    return map;
  }

  SmsProcessedCompanion toCompanion(bool nullToAbsent) {
    return SmsProcessedCompanion(
      key: Value(key),
      smsDate: Value(smsDate),
      transactionPk: transactionPk == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionPk),
      processedAt: Value(processedAt),
    );
  }

  factory SmsProcessedRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SmsProcessedRow(
      key: serializer.fromJson<String>(json['key']),
      smsDate: serializer.fromJson<DateTime>(json['smsDate']),
      transactionPk: serializer.fromJson<String?>(json['transactionPk']),
      processedAt: serializer.fromJson<DateTime>(json['processedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'smsDate': serializer.toJson<DateTime>(smsDate),
      'transactionPk': serializer.toJson<String?>(transactionPk),
      'processedAt': serializer.toJson<DateTime>(processedAt),
    };
  }

  SmsProcessedRow copyWith(
          {String? key,
          DateTime? smsDate,
          Value<String?> transactionPk = const Value.absent(),
          DateTime? processedAt}) =>
      SmsProcessedRow(
        key: key ?? this.key,
        smsDate: smsDate ?? this.smsDate,
        transactionPk:
            transactionPk.present ? transactionPk.value : this.transactionPk,
        processedAt: processedAt ?? this.processedAt,
      );
  SmsProcessedRow copyWithCompanion(SmsProcessedCompanion data) {
    return SmsProcessedRow(
      key: data.key.present ? data.key.value : this.key,
      smsDate: data.smsDate.present ? data.smsDate.value : this.smsDate,
      transactionPk: data.transactionPk.present
          ? data.transactionPk.value
          : this.transactionPk,
      processedAt:
          data.processedAt.present ? data.processedAt.value : this.processedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SmsProcessedRow(')
          ..write('key: $key, ')
          ..write('smsDate: $smsDate, ')
          ..write('transactionPk: $transactionPk, ')
          ..write('processedAt: $processedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, smsDate, transactionPk, processedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SmsProcessedRow &&
          other.key == this.key &&
          other.smsDate == this.smsDate &&
          other.transactionPk == this.transactionPk &&
          other.processedAt == this.processedAt);
}

class SmsProcessedCompanion extends UpdateCompanion<SmsProcessedRow> {
  final Value<String> key;
  final Value<DateTime> smsDate;
  final Value<String?> transactionPk;
  final Value<DateTime> processedAt;
  final Value<int> rowid;
  const SmsProcessedCompanion({
    this.key = const Value.absent(),
    this.smsDate = const Value.absent(),
    this.transactionPk = const Value.absent(),
    this.processedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SmsProcessedCompanion.insert({
    required String key,
    required DateTime smsDate,
    this.transactionPk = const Value.absent(),
    this.processedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        smsDate = Value(smsDate);
  static Insertable<SmsProcessedRow> custom({
    Expression<String>? key,
    Expression<DateTime>? smsDate,
    Expression<String>? transactionPk,
    Expression<DateTime>? processedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (smsDate != null) 'sms_date': smsDate,
      if (transactionPk != null) 'transaction_pk': transactionPk,
      if (processedAt != null) 'processed_at': processedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SmsProcessedCompanion copyWith(
      {Value<String>? key,
      Value<DateTime>? smsDate,
      Value<String?>? transactionPk,
      Value<DateTime>? processedAt,
      Value<int>? rowid}) {
    return SmsProcessedCompanion(
      key: key ?? this.key,
      smsDate: smsDate ?? this.smsDate,
      transactionPk: transactionPk ?? this.transactionPk,
      processedAt: processedAt ?? this.processedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (smsDate.present) {
      map['sms_date'] = Variable<DateTime>(smsDate.value);
    }
    if (transactionPk.present) {
      map['transaction_pk'] = Variable<String>(transactionPk.value);
    }
    if (processedAt.present) {
      map['processed_at'] = Variable<DateTime>(processedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SmsProcessedCompanion(')
          ..write('key: $key, ')
          ..write('smsDate: $smsDate, ')
          ..write('transactionPk: $transactionPk, ')
          ..write('processedAt: $processedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GroupsTable extends Groups with TableInfo<$GroupsTable, Group> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => uuid.v4());
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _groupKeyMeta =
      const VerificationMeta('groupKey');
  @override
  late final GeneratedColumn<String> groupKey = GeneratedColumn<String>(
      'group_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => uuid.v4());
  static const VerificationMeta _colorHexMeta =
      const VerificationMeta('colorHex');
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
      'color_hex', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _dateCreatedMeta =
      const VerificationMeta('dateCreated');
  @override
  late final GeneratedColumn<DateTime> dateCreated = GeneratedColumn<DateTime>(
      'date_created', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: () => new DateTime.now());
  static const VerificationMeta _dateTimeModifiedMeta =
      const VerificationMeta('dateTimeModified');
  @override
  late final GeneratedColumn<DateTime> dateTimeModified =
      GeneratedColumn<DateTime>('date_time_modified', aliasedName, true,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: Constant(DateTime.now()));
  static const VerificationMeta _ownerDeviceIdHashMeta =
      const VerificationMeta('ownerDeviceIdHash');
  @override
  late final GeneratedColumn<String> ownerDeviceIdHash =
      GeneratedColumn<String>('owner_device_id_hash', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _disabledAtMeta =
      const VerificationMeta('disabledAt');
  @override
  late final GeneratedColumn<DateTime> disabledAt = GeneratedColumn<DateTime>(
      'disabled_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        groupKey,
        colorHex,
        dateCreated,
        dateTimeModified,
        ownerDeviceIdHash,
        disabledAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'groups';
  @override
  VerificationContext validateIntegrity(Insertable<Group> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('group_key')) {
      context.handle(_groupKeyMeta,
          groupKey.isAcceptableOrUnknown(data['group_key']!, _groupKeyMeta));
    }
    if (data.containsKey('color_hex')) {
      context.handle(_colorHexMeta,
          colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta));
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    if (data.containsKey('date_created')) {
      context.handle(
          _dateCreatedMeta,
          dateCreated.isAcceptableOrUnknown(
              data['date_created']!, _dateCreatedMeta));
    }
    if (data.containsKey('date_time_modified')) {
      context.handle(
          _dateTimeModifiedMeta,
          dateTimeModified.isAcceptableOrUnknown(
              data['date_time_modified']!, _dateTimeModifiedMeta));
    }
    if (data.containsKey('owner_device_id_hash')) {
      context.handle(
          _ownerDeviceIdHashMeta,
          ownerDeviceIdHash.isAcceptableOrUnknown(
              data['owner_device_id_hash']!, _ownerDeviceIdHashMeta));
    }
    if (data.containsKey('disabled_at')) {
      context.handle(
          _disabledAtMeta,
          disabledAt.isAcceptableOrUnknown(
              data['disabled_at']!, _disabledAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Group map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Group(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      groupKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_key'])!,
      colorHex: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}color_hex'])!,
      dateCreated: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_created'])!,
      dateTimeModified: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}date_time_modified']),
      ownerDeviceIdHash: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}owner_device_id_hash']),
      disabledAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}disabled_at']),
    );
  }

  @override
  $GroupsTable createAlias(String alias) {
    return $GroupsTable(attachedDatabase, alias);
  }
}

class Group extends DataClass implements Insertable<Group> {
  final String id;
  final String name;
  final String groupKey;
  final String colorHex;
  final DateTime dateCreated;
  final DateTime? dateTimeModified;

  /// HMAC device hash of the creator; used to allow soft-disable (settled-only).
  final String? ownerDeviceIdHash;

  /// When non-null, the group is frozen (soft-deleted) for all members.
  final DateTime? disabledAt;
  const Group(
      {required this.id,
      required this.name,
      required this.groupKey,
      required this.colorHex,
      required this.dateCreated,
      this.dateTimeModified,
      this.ownerDeviceIdHash,
      this.disabledAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['group_key'] = Variable<String>(groupKey);
    map['color_hex'] = Variable<String>(colorHex);
    map['date_created'] = Variable<DateTime>(dateCreated);
    if (!nullToAbsent || dateTimeModified != null) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified);
    }
    if (!nullToAbsent || ownerDeviceIdHash != null) {
      map['owner_device_id_hash'] = Variable<String>(ownerDeviceIdHash);
    }
    if (!nullToAbsent || disabledAt != null) {
      map['disabled_at'] = Variable<DateTime>(disabledAt);
    }
    return map;
  }

  GroupsCompanion toCompanion(bool nullToAbsent) {
    return GroupsCompanion(
      id: Value(id),
      name: Value(name),
      groupKey: Value(groupKey),
      colorHex: Value(colorHex),
      dateCreated: Value(dateCreated),
      dateTimeModified: dateTimeModified == null && nullToAbsent
          ? const Value.absent()
          : Value(dateTimeModified),
      ownerDeviceIdHash: ownerDeviceIdHash == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerDeviceIdHash),
      disabledAt: disabledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(disabledAt),
    );
  }

  factory Group.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Group(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      groupKey: serializer.fromJson<String>(json['groupKey']),
      colorHex: serializer.fromJson<String>(json['colorHex']),
      dateCreated: serializer.fromJson<DateTime>(json['dateCreated']),
      dateTimeModified:
          serializer.fromJson<DateTime?>(json['dateTimeModified']),
      ownerDeviceIdHash:
          serializer.fromJson<String?>(json['ownerDeviceIdHash']),
      disabledAt: serializer.fromJson<DateTime?>(json['disabledAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'groupKey': serializer.toJson<String>(groupKey),
      'colorHex': serializer.toJson<String>(colorHex),
      'dateCreated': serializer.toJson<DateTime>(dateCreated),
      'dateTimeModified': serializer.toJson<DateTime?>(dateTimeModified),
      'ownerDeviceIdHash': serializer.toJson<String?>(ownerDeviceIdHash),
      'disabledAt': serializer.toJson<DateTime?>(disabledAt),
    };
  }

  Group copyWith(
          {String? id,
          String? name,
          String? groupKey,
          String? colorHex,
          DateTime? dateCreated,
          Value<DateTime?> dateTimeModified = const Value.absent(),
          Value<String?> ownerDeviceIdHash = const Value.absent(),
          Value<DateTime?> disabledAt = const Value.absent()}) =>
      Group(
        id: id ?? this.id,
        name: name ?? this.name,
        groupKey: groupKey ?? this.groupKey,
        colorHex: colorHex ?? this.colorHex,
        dateCreated: dateCreated ?? this.dateCreated,
        dateTimeModified: dateTimeModified.present
            ? dateTimeModified.value
            : this.dateTimeModified,
        ownerDeviceIdHash: ownerDeviceIdHash.present
            ? ownerDeviceIdHash.value
            : this.ownerDeviceIdHash,
        disabledAt: disabledAt.present ? disabledAt.value : this.disabledAt,
      );
  Group copyWithCompanion(GroupsCompanion data) {
    return Group(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      groupKey: data.groupKey.present ? data.groupKey.value : this.groupKey,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      dateCreated:
          data.dateCreated.present ? data.dateCreated.value : this.dateCreated,
      dateTimeModified: data.dateTimeModified.present
          ? data.dateTimeModified.value
          : this.dateTimeModified,
      ownerDeviceIdHash: data.ownerDeviceIdHash.present
          ? data.ownerDeviceIdHash.value
          : this.ownerDeviceIdHash,
      disabledAt:
          data.disabledAt.present ? data.disabledAt.value : this.disabledAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Group(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('groupKey: $groupKey, ')
          ..write('colorHex: $colorHex, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('ownerDeviceIdHash: $ownerDeviceIdHash, ')
          ..write('disabledAt: $disabledAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, groupKey, colorHex, dateCreated,
      dateTimeModified, ownerDeviceIdHash, disabledAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Group &&
          other.id == this.id &&
          other.name == this.name &&
          other.groupKey == this.groupKey &&
          other.colorHex == this.colorHex &&
          other.dateCreated == this.dateCreated &&
          other.dateTimeModified == this.dateTimeModified &&
          other.ownerDeviceIdHash == this.ownerDeviceIdHash &&
          other.disabledAt == this.disabledAt);
}

class GroupsCompanion extends UpdateCompanion<Group> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> groupKey;
  final Value<String> colorHex;
  final Value<DateTime> dateCreated;
  final Value<DateTime?> dateTimeModified;
  final Value<String?> ownerDeviceIdHash;
  final Value<DateTime?> disabledAt;
  final Value<int> rowid;
  const GroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.groupKey = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.ownerDeviceIdHash = const Value.absent(),
    this.disabledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GroupsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.groupKey = const Value.absent(),
    required String colorHex,
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.ownerDeviceIdHash = const Value.absent(),
    this.disabledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : name = Value(name),
        colorHex = Value(colorHex);
  static Insertable<Group> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? groupKey,
    Expression<String>? colorHex,
    Expression<DateTime>? dateCreated,
    Expression<DateTime>? dateTimeModified,
    Expression<String>? ownerDeviceIdHash,
    Expression<DateTime>? disabledAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (groupKey != null) 'group_key': groupKey,
      if (colorHex != null) 'color_hex': colorHex,
      if (dateCreated != null) 'date_created': dateCreated,
      if (dateTimeModified != null) 'date_time_modified': dateTimeModified,
      if (ownerDeviceIdHash != null) 'owner_device_id_hash': ownerDeviceIdHash,
      if (disabledAt != null) 'disabled_at': disabledAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GroupsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? groupKey,
      Value<String>? colorHex,
      Value<DateTime>? dateCreated,
      Value<DateTime?>? dateTimeModified,
      Value<String?>? ownerDeviceIdHash,
      Value<DateTime?>? disabledAt,
      Value<int>? rowid}) {
    return GroupsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      groupKey: groupKey ?? this.groupKey,
      colorHex: colorHex ?? this.colorHex,
      dateCreated: dateCreated ?? this.dateCreated,
      dateTimeModified: dateTimeModified ?? this.dateTimeModified,
      ownerDeviceIdHash: ownerDeviceIdHash ?? this.ownerDeviceIdHash,
      disabledAt: disabledAt ?? this.disabledAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (groupKey.present) {
      map['group_key'] = Variable<String>(groupKey.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (dateCreated.present) {
      map['date_created'] = Variable<DateTime>(dateCreated.value);
    }
    if (dateTimeModified.present) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified.value);
    }
    if (ownerDeviceIdHash.present) {
      map['owner_device_id_hash'] = Variable<String>(ownerDeviceIdHash.value);
    }
    if (disabledAt.present) {
      map['disabled_at'] = Variable<DateTime>(disabledAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('groupKey: $groupKey, ')
          ..write('colorHex: $colorHex, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('ownerDeviceIdHash: $ownerDeviceIdHash, ')
          ..write('disabledAt: $disabledAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GroupMembersTable extends GroupMembers
    with TableInfo<$GroupMembersTable, GroupMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GroupMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => uuid.v4());
  static const VerificationMeta _groupIdMeta =
      const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
      'group_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES "groups" (id)'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _deviceIdHashMeta =
      const VerificationMeta('deviceIdHash');
  @override
  late final GeneratedColumn<String> deviceIdHash = GeneratedColumn<String>(
      'device_id_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isCurrentDeviceMeta =
      const VerificationMeta('isCurrentDevice');
  @override
  late final GeneratedColumn<bool> isCurrentDevice = GeneratedColumn<bool>(
      'is_current_device', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_current_device" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _dateJoinedMeta =
      const VerificationMeta('dateJoined');
  @override
  late final GeneratedColumn<DateTime> dateJoined = GeneratedColumn<DateTime>(
      'date_joined', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: () => new DateTime.now());
  @override
  List<GeneratedColumn> get $columns =>
      [id, groupId, name, deviceIdHash, isCurrentDevice, dateJoined];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'group_members';
  @override
  VerificationContext validateIntegrity(Insertable<GroupMember> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta,
          groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('device_id_hash')) {
      context.handle(
          _deviceIdHashMeta,
          deviceIdHash.isAcceptableOrUnknown(
              data['device_id_hash']!, _deviceIdHashMeta));
    } else if (isInserting) {
      context.missing(_deviceIdHashMeta);
    }
    if (data.containsKey('is_current_device')) {
      context.handle(
          _isCurrentDeviceMeta,
          isCurrentDevice.isAcceptableOrUnknown(
              data['is_current_device']!, _isCurrentDeviceMeta));
    }
    if (data.containsKey('date_joined')) {
      context.handle(
          _dateJoinedMeta,
          dateJoined.isAcceptableOrUnknown(
              data['date_joined']!, _dateJoinedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GroupMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GroupMember(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      groupId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      deviceIdHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id_hash'])!,
      isCurrentDevice: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_current_device'])!,
      dateJoined: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_joined'])!,
    );
  }

  @override
  $GroupMembersTable createAlias(String alias) {
    return $GroupMembersTable(attachedDatabase, alias);
  }
}

class GroupMember extends DataClass implements Insertable<GroupMember> {
  final String id;
  final String groupId;
  final String name;
  final String deviceIdHash;
  final bool isCurrentDevice;
  final DateTime dateJoined;
  const GroupMember(
      {required this.id,
      required this.groupId,
      required this.name,
      required this.deviceIdHash,
      required this.isCurrentDevice,
      required this.dateJoined});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['name'] = Variable<String>(name);
    map['device_id_hash'] = Variable<String>(deviceIdHash);
    map['is_current_device'] = Variable<bool>(isCurrentDevice);
    map['date_joined'] = Variable<DateTime>(dateJoined);
    return map;
  }

  GroupMembersCompanion toCompanion(bool nullToAbsent) {
    return GroupMembersCompanion(
      id: Value(id),
      groupId: Value(groupId),
      name: Value(name),
      deviceIdHash: Value(deviceIdHash),
      isCurrentDevice: Value(isCurrentDevice),
      dateJoined: Value(dateJoined),
    );
  }

  factory GroupMember.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GroupMember(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      name: serializer.fromJson<String>(json['name']),
      deviceIdHash: serializer.fromJson<String>(json['deviceIdHash']),
      isCurrentDevice: serializer.fromJson<bool>(json['isCurrentDevice']),
      dateJoined: serializer.fromJson<DateTime>(json['dateJoined']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'name': serializer.toJson<String>(name),
      'deviceIdHash': serializer.toJson<String>(deviceIdHash),
      'isCurrentDevice': serializer.toJson<bool>(isCurrentDevice),
      'dateJoined': serializer.toJson<DateTime>(dateJoined),
    };
  }

  GroupMember copyWith(
          {String? id,
          String? groupId,
          String? name,
          String? deviceIdHash,
          bool? isCurrentDevice,
          DateTime? dateJoined}) =>
      GroupMember(
        id: id ?? this.id,
        groupId: groupId ?? this.groupId,
        name: name ?? this.name,
        deviceIdHash: deviceIdHash ?? this.deviceIdHash,
        isCurrentDevice: isCurrentDevice ?? this.isCurrentDevice,
        dateJoined: dateJoined ?? this.dateJoined,
      );
  GroupMember copyWithCompanion(GroupMembersCompanion data) {
    return GroupMember(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      name: data.name.present ? data.name.value : this.name,
      deviceIdHash: data.deviceIdHash.present
          ? data.deviceIdHash.value
          : this.deviceIdHash,
      isCurrentDevice: data.isCurrentDevice.present
          ? data.isCurrentDevice.value
          : this.isCurrentDevice,
      dateJoined:
          data.dateJoined.present ? data.dateJoined.value : this.dateJoined,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GroupMember(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('deviceIdHash: $deviceIdHash, ')
          ..write('isCurrentDevice: $isCurrentDevice, ')
          ..write('dateJoined: $dateJoined')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, groupId, name, deviceIdHash, isCurrentDevice, dateJoined);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GroupMember &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.name == this.name &&
          other.deviceIdHash == this.deviceIdHash &&
          other.isCurrentDevice == this.isCurrentDevice &&
          other.dateJoined == this.dateJoined);
}

class GroupMembersCompanion extends UpdateCompanion<GroupMember> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> name;
  final Value<String> deviceIdHash;
  final Value<bool> isCurrentDevice;
  final Value<DateTime> dateJoined;
  final Value<int> rowid;
  const GroupMembersCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.name = const Value.absent(),
    this.deviceIdHash = const Value.absent(),
    this.isCurrentDevice = const Value.absent(),
    this.dateJoined = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GroupMembersCompanion.insert({
    this.id = const Value.absent(),
    required String groupId,
    required String name,
    required String deviceIdHash,
    this.isCurrentDevice = const Value.absent(),
    this.dateJoined = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : groupId = Value(groupId),
        name = Value(name),
        deviceIdHash = Value(deviceIdHash);
  static Insertable<GroupMember> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? name,
    Expression<String>? deviceIdHash,
    Expression<bool>? isCurrentDevice,
    Expression<DateTime>? dateJoined,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (name != null) 'name': name,
      if (deviceIdHash != null) 'device_id_hash': deviceIdHash,
      if (isCurrentDevice != null) 'is_current_device': isCurrentDevice,
      if (dateJoined != null) 'date_joined': dateJoined,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GroupMembersCompanion copyWith(
      {Value<String>? id,
      Value<String>? groupId,
      Value<String>? name,
      Value<String>? deviceIdHash,
      Value<bool>? isCurrentDevice,
      Value<DateTime>? dateJoined,
      Value<int>? rowid}) {
    return GroupMembersCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      deviceIdHash: deviceIdHash ?? this.deviceIdHash,
      isCurrentDevice: isCurrentDevice ?? this.isCurrentDevice,
      dateJoined: dateJoined ?? this.dateJoined,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (deviceIdHash.present) {
      map['device_id_hash'] = Variable<String>(deviceIdHash.value);
    }
    if (isCurrentDevice.present) {
      map['is_current_device'] = Variable<bool>(isCurrentDevice.value);
    }
    if (dateJoined.present) {
      map['date_joined'] = Variable<DateTime>(dateJoined.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroupMembersCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('deviceIdHash: $deviceIdHash, ')
          ..write('isCurrentDevice: $isCurrentDevice, ')
          ..write('dateJoined: $dateJoined, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SharedExpensesTable extends SharedExpenses
    with TableInfo<$SharedExpensesTable, SharedExpense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SharedExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => uuid.v4());
  static const VerificationMeta _groupIdMeta =
      const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
      'group_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES "groups" (id)'));
  static const VerificationMeta _transactionIdMeta =
      const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
      'transaction_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES transactions (transaction_pk)'));
  static const VerificationMeta _payerIdMeta =
      const VerificationMeta('payerId');
  @override
  late final GeneratedColumn<String> payerId = GeneratedColumn<String>(
      'payer_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES group_members (id)'));
  static const VerificationMeta _splitsJsonMeta =
      const VerificationMeta('splitsJson');
  @override
  late final GeneratedColumn<String> splitsJson = GeneratedColumn<String>(
      'splits_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _totalAmountMeta =
      const VerificationMeta('totalAmount');
  @override
  late final GeneratedColumn<double> totalAmount = GeneratedColumn<double>(
      'total_amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _dateCreatedMeta =
      const VerificationMeta('dateCreated');
  @override
  late final GeneratedColumn<DateTime> dateCreated = GeneratedColumn<DateTime>(
      'date_created', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: () => new DateTime.now());
  static const VerificationMeta _dateTimeModifiedMeta =
      const VerificationMeta('dateTimeModified');
  @override
  late final GeneratedColumn<DateTime> dateTimeModified =
      GeneratedColumn<DateTime>('date_time_modified', aliasedName, true,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: Constant(DateTime.now()));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        groupId,
        transactionId,
        payerId,
        splitsJson,
        totalAmount,
        dateCreated,
        dateTimeModified
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shared_expenses';
  @override
  VerificationContext validateIntegrity(Insertable<SharedExpense> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta,
          groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
          _transactionIdMeta,
          transactionId.isAcceptableOrUnknown(
              data['transaction_id']!, _transactionIdMeta));
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('payer_id')) {
      context.handle(_payerIdMeta,
          payerId.isAcceptableOrUnknown(data['payer_id']!, _payerIdMeta));
    } else if (isInserting) {
      context.missing(_payerIdMeta);
    }
    if (data.containsKey('splits_json')) {
      context.handle(
          _splitsJsonMeta,
          splitsJson.isAcceptableOrUnknown(
              data['splits_json']!, _splitsJsonMeta));
    } else if (isInserting) {
      context.missing(_splitsJsonMeta);
    }
    if (data.containsKey('total_amount')) {
      context.handle(
          _totalAmountMeta,
          totalAmount.isAcceptableOrUnknown(
              data['total_amount']!, _totalAmountMeta));
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    if (data.containsKey('date_created')) {
      context.handle(
          _dateCreatedMeta,
          dateCreated.isAcceptableOrUnknown(
              data['date_created']!, _dateCreatedMeta));
    }
    if (data.containsKey('date_time_modified')) {
      context.handle(
          _dateTimeModifiedMeta,
          dateTimeModified.isAcceptableOrUnknown(
              data['date_time_modified']!, _dateTimeModifiedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SharedExpense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SharedExpense(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      groupId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_id'])!,
      transactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transaction_id'])!,
      payerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payer_id'])!,
      splitsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}splits_json'])!,
      totalAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_amount'])!,
      dateCreated: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_created'])!,
      dateTimeModified: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}date_time_modified']),
    );
  }

  @override
  $SharedExpensesTable createAlias(String alias) {
    return $SharedExpensesTable(attachedDatabase, alias);
  }
}

class SharedExpense extends DataClass implements Insertable<SharedExpense> {
  final String id;
  final String groupId;
  final String transactionId;
  final String payerId;
  final String splitsJson;
  final double totalAmount;
  final DateTime dateCreated;
  final DateTime? dateTimeModified;
  const SharedExpense(
      {required this.id,
      required this.groupId,
      required this.transactionId,
      required this.payerId,
      required this.splitsJson,
      required this.totalAmount,
      required this.dateCreated,
      this.dateTimeModified});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['transaction_id'] = Variable<String>(transactionId);
    map['payer_id'] = Variable<String>(payerId);
    map['splits_json'] = Variable<String>(splitsJson);
    map['total_amount'] = Variable<double>(totalAmount);
    map['date_created'] = Variable<DateTime>(dateCreated);
    if (!nullToAbsent || dateTimeModified != null) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified);
    }
    return map;
  }

  SharedExpensesCompanion toCompanion(bool nullToAbsent) {
    return SharedExpensesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      transactionId: Value(transactionId),
      payerId: Value(payerId),
      splitsJson: Value(splitsJson),
      totalAmount: Value(totalAmount),
      dateCreated: Value(dateCreated),
      dateTimeModified: dateTimeModified == null && nullToAbsent
          ? const Value.absent()
          : Value(dateTimeModified),
    );
  }

  factory SharedExpense.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SharedExpense(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      transactionId: serializer.fromJson<String>(json['transactionId']),
      payerId: serializer.fromJson<String>(json['payerId']),
      splitsJson: serializer.fromJson<String>(json['splitsJson']),
      totalAmount: serializer.fromJson<double>(json['totalAmount']),
      dateCreated: serializer.fromJson<DateTime>(json['dateCreated']),
      dateTimeModified:
          serializer.fromJson<DateTime?>(json['dateTimeModified']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'transactionId': serializer.toJson<String>(transactionId),
      'payerId': serializer.toJson<String>(payerId),
      'splitsJson': serializer.toJson<String>(splitsJson),
      'totalAmount': serializer.toJson<double>(totalAmount),
      'dateCreated': serializer.toJson<DateTime>(dateCreated),
      'dateTimeModified': serializer.toJson<DateTime?>(dateTimeModified),
    };
  }

  SharedExpense copyWith(
          {String? id,
          String? groupId,
          String? transactionId,
          String? payerId,
          String? splitsJson,
          double? totalAmount,
          DateTime? dateCreated,
          Value<DateTime?> dateTimeModified = const Value.absent()}) =>
      SharedExpense(
        id: id ?? this.id,
        groupId: groupId ?? this.groupId,
        transactionId: transactionId ?? this.transactionId,
        payerId: payerId ?? this.payerId,
        splitsJson: splitsJson ?? this.splitsJson,
        totalAmount: totalAmount ?? this.totalAmount,
        dateCreated: dateCreated ?? this.dateCreated,
        dateTimeModified: dateTimeModified.present
            ? dateTimeModified.value
            : this.dateTimeModified,
      );
  SharedExpense copyWithCompanion(SharedExpensesCompanion data) {
    return SharedExpense(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      payerId: data.payerId.present ? data.payerId.value : this.payerId,
      splitsJson:
          data.splitsJson.present ? data.splitsJson.value : this.splitsJson,
      totalAmount:
          data.totalAmount.present ? data.totalAmount.value : this.totalAmount,
      dateCreated:
          data.dateCreated.present ? data.dateCreated.value : this.dateCreated,
      dateTimeModified: data.dateTimeModified.present
          ? data.dateTimeModified.value
          : this.dateTimeModified,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SharedExpense(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('transactionId: $transactionId, ')
          ..write('payerId: $payerId, ')
          ..write('splitsJson: $splitsJson, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, groupId, transactionId, payerId,
      splitsJson, totalAmount, dateCreated, dateTimeModified);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SharedExpense &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.transactionId == this.transactionId &&
          other.payerId == this.payerId &&
          other.splitsJson == this.splitsJson &&
          other.totalAmount == this.totalAmount &&
          other.dateCreated == this.dateCreated &&
          other.dateTimeModified == this.dateTimeModified);
}

class SharedExpensesCompanion extends UpdateCompanion<SharedExpense> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> transactionId;
  final Value<String> payerId;
  final Value<String> splitsJson;
  final Value<double> totalAmount;
  final Value<DateTime> dateCreated;
  final Value<DateTime?> dateTimeModified;
  final Value<int> rowid;
  const SharedExpensesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.payerId = const Value.absent(),
    this.splitsJson = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SharedExpensesCompanion.insert({
    this.id = const Value.absent(),
    required String groupId,
    required String transactionId,
    required String payerId,
    required String splitsJson,
    required double totalAmount,
    this.dateCreated = const Value.absent(),
    this.dateTimeModified = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : groupId = Value(groupId),
        transactionId = Value(transactionId),
        payerId = Value(payerId),
        splitsJson = Value(splitsJson),
        totalAmount = Value(totalAmount);
  static Insertable<SharedExpense> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? transactionId,
    Expression<String>? payerId,
    Expression<String>? splitsJson,
    Expression<double>? totalAmount,
    Expression<DateTime>? dateCreated,
    Expression<DateTime>? dateTimeModified,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (transactionId != null) 'transaction_id': transactionId,
      if (payerId != null) 'payer_id': payerId,
      if (splitsJson != null) 'splits_json': splitsJson,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (dateCreated != null) 'date_created': dateCreated,
      if (dateTimeModified != null) 'date_time_modified': dateTimeModified,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SharedExpensesCompanion copyWith(
      {Value<String>? id,
      Value<String>? groupId,
      Value<String>? transactionId,
      Value<String>? payerId,
      Value<String>? splitsJson,
      Value<double>? totalAmount,
      Value<DateTime>? dateCreated,
      Value<DateTime?>? dateTimeModified,
      Value<int>? rowid}) {
    return SharedExpensesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      transactionId: transactionId ?? this.transactionId,
      payerId: payerId ?? this.payerId,
      splitsJson: splitsJson ?? this.splitsJson,
      totalAmount: totalAmount ?? this.totalAmount,
      dateCreated: dateCreated ?? this.dateCreated,
      dateTimeModified: dateTimeModified ?? this.dateTimeModified,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (payerId.present) {
      map['payer_id'] = Variable<String>(payerId.value);
    }
    if (splitsJson.present) {
      map['splits_json'] = Variable<String>(splitsJson.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<double>(totalAmount.value);
    }
    if (dateCreated.present) {
      map['date_created'] = Variable<DateTime>(dateCreated.value);
    }
    if (dateTimeModified.present) {
      map['date_time_modified'] = Variable<DateTime>(dateTimeModified.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SharedExpensesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('transactionId: $transactionId, ')
          ..write('payerId: $payerId, ')
          ..write('splitsJson: $splitsJson, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('dateCreated: $dateCreated, ')
          ..write('dateTimeModified: $dateTimeModified, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncLogsTable extends SyncLogs with TableInfo<$SyncLogsTable, SyncLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => uuid.v4());
  static const VerificationMeta _groupIdMeta =
      const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
      'group_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES "groups" (id)'));
  static const VerificationMeta _deviceIdHashMeta =
      const VerificationMeta('deviceIdHash');
  @override
  late final GeneratedColumn<String> deviceIdHash = GeneratedColumn<String>(
      'device_id_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
      'last_synced_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, groupId, deviceIdHash, lastSyncedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_logs';
  @override
  VerificationContext validateIntegrity(Insertable<SyncLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta,
          groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('device_id_hash')) {
      context.handle(
          _deviceIdHashMeta,
          deviceIdHash.isAcceptableOrUnknown(
              data['device_id_hash']!, _deviceIdHashMeta));
    } else if (isInserting) {
      context.missing(_deviceIdHashMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    } else if (isInserting) {
      context.missing(_lastSyncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      groupId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_id'])!,
      deviceIdHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id_hash'])!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_synced_at'])!,
    );
  }

  @override
  $SyncLogsTable createAlias(String alias) {
    return $SyncLogsTable(attachedDatabase, alias);
  }
}

class SyncLog extends DataClass implements Insertable<SyncLog> {
  final String id;
  final String groupId;
  final String deviceIdHash;
  final DateTime lastSyncedAt;
  const SyncLog(
      {required this.id,
      required this.groupId,
      required this.deviceIdHash,
      required this.lastSyncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['device_id_hash'] = Variable<String>(deviceIdHash);
    map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    return map;
  }

  SyncLogsCompanion toCompanion(bool nullToAbsent) {
    return SyncLogsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      deviceIdHash: Value(deviceIdHash),
      lastSyncedAt: Value(lastSyncedAt),
    );
  }

  factory SyncLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLog(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      deviceIdHash: serializer.fromJson<String>(json['deviceIdHash']),
      lastSyncedAt: serializer.fromJson<DateTime>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'deviceIdHash': serializer.toJson<String>(deviceIdHash),
      'lastSyncedAt': serializer.toJson<DateTime>(lastSyncedAt),
    };
  }

  SyncLog copyWith(
          {String? id,
          String? groupId,
          String? deviceIdHash,
          DateTime? lastSyncedAt}) =>
      SyncLog(
        id: id ?? this.id,
        groupId: groupId ?? this.groupId,
        deviceIdHash: deviceIdHash ?? this.deviceIdHash,
        lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      );
  SyncLog copyWithCompanion(SyncLogsCompanion data) {
    return SyncLog(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      deviceIdHash: data.deviceIdHash.present
          ? data.deviceIdHash.value
          : this.deviceIdHash,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLog(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('deviceIdHash: $deviceIdHash, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, groupId, deviceIdHash, lastSyncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLog &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.deviceIdHash == this.deviceIdHash &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class SyncLogsCompanion extends UpdateCompanion<SyncLog> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> deviceIdHash;
  final Value<DateTime> lastSyncedAt;
  final Value<int> rowid;
  const SyncLogsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.deviceIdHash = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncLogsCompanion.insert({
    this.id = const Value.absent(),
    required String groupId,
    required String deviceIdHash,
    required DateTime lastSyncedAt,
    this.rowid = const Value.absent(),
  })  : groupId = Value(groupId),
        deviceIdHash = Value(deviceIdHash),
        lastSyncedAt = Value(lastSyncedAt);
  static Insertable<SyncLog> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? deviceIdHash,
    Expression<DateTime>? lastSyncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (deviceIdHash != null) 'device_id_hash': deviceIdHash,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncLogsCompanion copyWith(
      {Value<String>? id,
      Value<String>? groupId,
      Value<String>? deviceIdHash,
      Value<DateTime>? lastSyncedAt,
      Value<int>? rowid}) {
    return SyncLogsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      deviceIdHash: deviceIdHash ?? this.deviceIdHash,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (deviceIdHash.present) {
      map['device_id_hash'] = Variable<String>(deviceIdHash.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('deviceIdHash: $deviceIdHash, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CloudGroupsTable extends CloudGroups
    with TableInfo<$CloudGroupsTable, CloudGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CloudGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _colorHexMeta =
      const VerificationMeta('colorHex');
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
      'color_hex', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _simplifyDebtsMeta =
      const VerificationMeta('simplifyDebts');
  @override
  late final GeneratedColumn<bool> simplifyDebts = GeneratedColumn<bool>(
      'simplify_debts', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("simplify_debts" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _membersCanInviteMeta =
      const VerificationMeta('membersCanInvite');
  @override
  late final GeneratedColumn<bool> membersCanInvite = GeneratedColumn<bool>(
      'members_can_invite', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("members_can_invite" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _archivedAtMeta =
      const VerificationMeta('archivedAt');
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
      'archived_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _myMemberIdMeta =
      const VerificationMeta('myMemberId');
  @override
  late final GeneratedColumn<String> myMemberId = GeneratedColumn<String>(
      'my_member_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _myStatusMeta =
      const VerificationMeta('myStatus');
  @override
  late final GeneratedColumn<String> myStatus = GeneratedColumn<String>(
      'my_status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _myRoleMeta = const VerificationMeta('myRole');
  @override
  late final GeneratedColumn<String> myRole = GeneratedColumn<String>(
      'my_role', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        colorHex,
        currency,
        simplifyDebts,
        membersCanInvite,
        archivedAt,
        updatedAt,
        version,
        myMemberId,
        myStatus,
        myRole
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cloud_groups';
  @override
  VerificationContext validateIntegrity(Insertable<CloudGroup> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(_colorHexMeta,
          colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('simplify_debts')) {
      context.handle(
          _simplifyDebtsMeta,
          simplifyDebts.isAcceptableOrUnknown(
              data['simplify_debts']!, _simplifyDebtsMeta));
    }
    if (data.containsKey('members_can_invite')) {
      context.handle(
          _membersCanInviteMeta,
          membersCanInvite.isAcceptableOrUnknown(
              data['members_can_invite']!, _membersCanInviteMeta));
    }
    if (data.containsKey('archived_at')) {
      context.handle(
          _archivedAtMeta,
          archivedAt.isAcceptableOrUnknown(
              data['archived_at']!, _archivedAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('my_member_id')) {
      context.handle(
          _myMemberIdMeta,
          myMemberId.isAcceptableOrUnknown(
              data['my_member_id']!, _myMemberIdMeta));
    }
    if (data.containsKey('my_status')) {
      context.handle(_myStatusMeta,
          myStatus.isAcceptableOrUnknown(data['my_status']!, _myStatusMeta));
    } else if (isInserting) {
      context.missing(_myStatusMeta);
    }
    if (data.containsKey('my_role')) {
      context.handle(_myRoleMeta,
          myRole.isAcceptableOrUnknown(data['my_role']!, _myRoleMeta));
    } else if (isInserting) {
      context.missing(_myRoleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CloudGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CloudGroup(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      colorHex: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}color_hex']),
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      simplifyDebts: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}simplify_debts'])!,
      membersCanInvite: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}members_can_invite'])!,
      archivedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}archived_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      myMemberId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}my_member_id']),
      myStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}my_status'])!,
      myRole: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}my_role'])!,
    );
  }

  @override
  $CloudGroupsTable createAlias(String alias) {
    return $CloudGroupsTable(attachedDatabase, alias);
  }
}

class CloudGroup extends DataClass implements Insertable<CloudGroup> {
  final String id;
  final String name;
  final String? colorHex;
  final String currency;
  final bool simplifyDebts;
  final bool membersCanInvite;
  final DateTime? archivedAt;
  final DateTime updatedAt;

  /// Server version; 0 = created on this device and not yet synced.
  final int version;
  final String? myMemberId;

  /// active | left | removed
  final String myStatus;

  /// owner | admin | member
  final String myRole;
  const CloudGroup(
      {required this.id,
      required this.name,
      this.colorHex,
      required this.currency,
      required this.simplifyDebts,
      required this.membersCanInvite,
      this.archivedAt,
      required this.updatedAt,
      required this.version,
      this.myMemberId,
      required this.myStatus,
      required this.myRole});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || colorHex != null) {
      map['color_hex'] = Variable<String>(colorHex);
    }
    map['currency'] = Variable<String>(currency);
    map['simplify_debts'] = Variable<bool>(simplifyDebts);
    map['members_can_invite'] = Variable<bool>(membersCanInvite);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || myMemberId != null) {
      map['my_member_id'] = Variable<String>(myMemberId);
    }
    map['my_status'] = Variable<String>(myStatus);
    map['my_role'] = Variable<String>(myRole);
    return map;
  }

  CloudGroupsCompanion toCompanion(bool nullToAbsent) {
    return CloudGroupsCompanion(
      id: Value(id),
      name: Value(name),
      colorHex: colorHex == null && nullToAbsent
          ? const Value.absent()
          : Value(colorHex),
      currency: Value(currency),
      simplifyDebts: Value(simplifyDebts),
      membersCanInvite: Value(membersCanInvite),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      updatedAt: Value(updatedAt),
      version: Value(version),
      myMemberId: myMemberId == null && nullToAbsent
          ? const Value.absent()
          : Value(myMemberId),
      myStatus: Value(myStatus),
      myRole: Value(myRole),
    );
  }

  factory CloudGroup.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CloudGroup(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<String?>(json['colorHex']),
      currency: serializer.fromJson<String>(json['currency']),
      simplifyDebts: serializer.fromJson<bool>(json['simplifyDebts']),
      membersCanInvite: serializer.fromJson<bool>(json['membersCanInvite']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      myMemberId: serializer.fromJson<String?>(json['myMemberId']),
      myStatus: serializer.fromJson<String>(json['myStatus']),
      myRole: serializer.fromJson<String>(json['myRole']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<String?>(colorHex),
      'currency': serializer.toJson<String>(currency),
      'simplifyDebts': serializer.toJson<bool>(simplifyDebts),
      'membersCanInvite': serializer.toJson<bool>(membersCanInvite),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'version': serializer.toJson<int>(version),
      'myMemberId': serializer.toJson<String?>(myMemberId),
      'myStatus': serializer.toJson<String>(myStatus),
      'myRole': serializer.toJson<String>(myRole),
    };
  }

  CloudGroup copyWith(
          {String? id,
          String? name,
          Value<String?> colorHex = const Value.absent(),
          String? currency,
          bool? simplifyDebts,
          bool? membersCanInvite,
          Value<DateTime?> archivedAt = const Value.absent(),
          DateTime? updatedAt,
          int? version,
          Value<String?> myMemberId = const Value.absent(),
          String? myStatus,
          String? myRole}) =>
      CloudGroup(
        id: id ?? this.id,
        name: name ?? this.name,
        colorHex: colorHex.present ? colorHex.value : this.colorHex,
        currency: currency ?? this.currency,
        simplifyDebts: simplifyDebts ?? this.simplifyDebts,
        membersCanInvite: membersCanInvite ?? this.membersCanInvite,
        archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
        updatedAt: updatedAt ?? this.updatedAt,
        version: version ?? this.version,
        myMemberId: myMemberId.present ? myMemberId.value : this.myMemberId,
        myStatus: myStatus ?? this.myStatus,
        myRole: myRole ?? this.myRole,
      );
  CloudGroup copyWithCompanion(CloudGroupsCompanion data) {
    return CloudGroup(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      currency: data.currency.present ? data.currency.value : this.currency,
      simplifyDebts: data.simplifyDebts.present
          ? data.simplifyDebts.value
          : this.simplifyDebts,
      membersCanInvite: data.membersCanInvite.present
          ? data.membersCanInvite.value
          : this.membersCanInvite,
      archivedAt:
          data.archivedAt.present ? data.archivedAt.value : this.archivedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      myMemberId:
          data.myMemberId.present ? data.myMemberId.value : this.myMemberId,
      myStatus: data.myStatus.present ? data.myStatus.value : this.myStatus,
      myRole: data.myRole.present ? data.myRole.value : this.myRole,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CloudGroup(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('currency: $currency, ')
          ..write('simplifyDebts: $simplifyDebts, ')
          ..write('membersCanInvite: $membersCanInvite, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('myMemberId: $myMemberId, ')
          ..write('myStatus: $myStatus, ')
          ..write('myRole: $myRole')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      colorHex,
      currency,
      simplifyDebts,
      membersCanInvite,
      archivedAt,
      updatedAt,
      version,
      myMemberId,
      myStatus,
      myRole);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CloudGroup &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorHex == this.colorHex &&
          other.currency == this.currency &&
          other.simplifyDebts == this.simplifyDebts &&
          other.membersCanInvite == this.membersCanInvite &&
          other.archivedAt == this.archivedAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.myMemberId == this.myMemberId &&
          other.myStatus == this.myStatus &&
          other.myRole == this.myRole);
}

class CloudGroupsCompanion extends UpdateCompanion<CloudGroup> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> colorHex;
  final Value<String> currency;
  final Value<bool> simplifyDebts;
  final Value<bool> membersCanInvite;
  final Value<DateTime?> archivedAt;
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<String?> myMemberId;
  final Value<String> myStatus;
  final Value<String> myRole;
  final Value<int> rowid;
  const CloudGroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.currency = const Value.absent(),
    this.simplifyDebts = const Value.absent(),
    this.membersCanInvite = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.myMemberId = const Value.absent(),
    this.myStatus = const Value.absent(),
    this.myRole = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CloudGroupsCompanion.insert({
    required String id,
    required String name,
    this.colorHex = const Value.absent(),
    required String currency,
    this.simplifyDebts = const Value.absent(),
    this.membersCanInvite = const Value.absent(),
    this.archivedAt = const Value.absent(),
    required DateTime updatedAt,
    required int version,
    this.myMemberId = const Value.absent(),
    required String myStatus,
    required String myRole,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        currency = Value(currency),
        updatedAt = Value(updatedAt),
        version = Value(version),
        myStatus = Value(myStatus),
        myRole = Value(myRole);
  static Insertable<CloudGroup> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? colorHex,
    Expression<String>? currency,
    Expression<bool>? simplifyDebts,
    Expression<bool>? membersCanInvite,
    Expression<DateTime>? archivedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<String>? myMemberId,
    Expression<String>? myStatus,
    Expression<String>? myRole,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (currency != null) 'currency': currency,
      if (simplifyDebts != null) 'simplify_debts': simplifyDebts,
      if (membersCanInvite != null) 'members_can_invite': membersCanInvite,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (myMemberId != null) 'my_member_id': myMemberId,
      if (myStatus != null) 'my_status': myStatus,
      if (myRole != null) 'my_role': myRole,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CloudGroupsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? colorHex,
      Value<String>? currency,
      Value<bool>? simplifyDebts,
      Value<bool>? membersCanInvite,
      Value<DateTime?>? archivedAt,
      Value<DateTime>? updatedAt,
      Value<int>? version,
      Value<String?>? myMemberId,
      Value<String>? myStatus,
      Value<String>? myRole,
      Value<int>? rowid}) {
    return CloudGroupsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      currency: currency ?? this.currency,
      simplifyDebts: simplifyDebts ?? this.simplifyDebts,
      membersCanInvite: membersCanInvite ?? this.membersCanInvite,
      archivedAt: archivedAt ?? this.archivedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      myMemberId: myMemberId ?? this.myMemberId,
      myStatus: myStatus ?? this.myStatus,
      myRole: myRole ?? this.myRole,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (simplifyDebts.present) {
      map['simplify_debts'] = Variable<bool>(simplifyDebts.value);
    }
    if (membersCanInvite.present) {
      map['members_can_invite'] = Variable<bool>(membersCanInvite.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (myMemberId.present) {
      map['my_member_id'] = Variable<String>(myMemberId.value);
    }
    if (myStatus.present) {
      map['my_status'] = Variable<String>(myStatus.value);
    }
    if (myRole.present) {
      map['my_role'] = Variable<String>(myRole.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CloudGroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('currency: $currency, ')
          ..write('simplifyDebts: $simplifyDebts, ')
          ..write('membersCanInvite: $membersCanInvite, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('myMemberId: $myMemberId, ')
          ..write('myStatus: $myStatus, ')
          ..write('myRole: $myRole, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CloudGroupMembersTable extends CloudGroupMembers
    with TableInfo<$CloudGroupMembersTable, CloudGroupMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CloudGroupMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _groupIdMeta =
      const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
      'group_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _displayNameMeta =
      const VerificationMeta('displayName');
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
      'display_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, groupId, userId, displayName, role, status, version, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cloud_group_members';
  @override
  VerificationContext validateIntegrity(Insertable<CloudGroupMember> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta,
          groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    }
    if (data.containsKey('display_name')) {
      context.handle(
          _displayNameMeta,
          displayName.isAcceptableOrUnknown(
              data['display_name']!, _displayNameMeta));
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CloudGroupMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CloudGroupMember(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      groupId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id']),
      displayName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}display_name'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CloudGroupMembersTable createAlias(String alias) {
    return $CloudGroupMembersTable(attachedDatabase, alias);
  }
}

class CloudGroupMember extends DataClass
    implements Insertable<CloudGroupMember> {
  final String id;
  final String groupId;

  /// null = placeholder (not on Gawa yet) or a deleted account.
  final String? userId;
  final String displayName;
  final String role;
  final String status;
  final int version;
  final DateTime updatedAt;
  const CloudGroupMember(
      {required this.id,
      required this.groupId,
      this.userId,
      required this.displayName,
      required this.role,
      required this.status,
      required this.version,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['display_name'] = Variable<String>(displayName);
    map['role'] = Variable<String>(role);
    map['status'] = Variable<String>(status);
    map['version'] = Variable<int>(version);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CloudGroupMembersCompanion toCompanion(bool nullToAbsent) {
    return CloudGroupMembersCompanion(
      id: Value(id),
      groupId: Value(groupId),
      userId:
          userId == null && nullToAbsent ? const Value.absent() : Value(userId),
      displayName: Value(displayName),
      role: Value(role),
      status: Value(status),
      version: Value(version),
      updatedAt: Value(updatedAt),
    );
  }

  factory CloudGroupMember.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CloudGroupMember(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      userId: serializer.fromJson<String?>(json['userId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      role: serializer.fromJson<String>(json['role']),
      status: serializer.fromJson<String>(json['status']),
      version: serializer.fromJson<int>(json['version']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'userId': serializer.toJson<String?>(userId),
      'displayName': serializer.toJson<String>(displayName),
      'role': serializer.toJson<String>(role),
      'status': serializer.toJson<String>(status),
      'version': serializer.toJson<int>(version),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CloudGroupMember copyWith(
          {String? id,
          String? groupId,
          Value<String?> userId = const Value.absent(),
          String? displayName,
          String? role,
          String? status,
          int? version,
          DateTime? updatedAt}) =>
      CloudGroupMember(
        id: id ?? this.id,
        groupId: groupId ?? this.groupId,
        userId: userId.present ? userId.value : this.userId,
        displayName: displayName ?? this.displayName,
        role: role ?? this.role,
        status: status ?? this.status,
        version: version ?? this.version,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  CloudGroupMember copyWithCompanion(CloudGroupMembersCompanion data) {
    return CloudGroupMember(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      userId: data.userId.present ? data.userId.value : this.userId,
      displayName:
          data.displayName.present ? data.displayName.value : this.displayName,
      role: data.role.present ? data.role.value : this.role,
      status: data.status.present ? data.status.value : this.status,
      version: data.version.present ? data.version.value : this.version,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CloudGroupMember(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('userId: $userId, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('status: $status, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, groupId, userId, displayName, role, status, version, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CloudGroupMember &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.userId == this.userId &&
          other.displayName == this.displayName &&
          other.role == this.role &&
          other.status == this.status &&
          other.version == this.version &&
          other.updatedAt == this.updatedAt);
}

class CloudGroupMembersCompanion extends UpdateCompanion<CloudGroupMember> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String?> userId;
  final Value<String> displayName;
  final Value<String> role;
  final Value<String> status;
  final Value<int> version;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CloudGroupMembersCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.userId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.role = const Value.absent(),
    this.status = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CloudGroupMembersCompanion.insert({
    required String id,
    required String groupId,
    this.userId = const Value.absent(),
    required String displayName,
    required String role,
    required String status,
    required int version,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        groupId = Value(groupId),
        displayName = Value(displayName),
        role = Value(role),
        status = Value(status),
        version = Value(version),
        updatedAt = Value(updatedAt);
  static Insertable<CloudGroupMember> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? userId,
    Expression<String>? displayName,
    Expression<String>? role,
    Expression<String>? status,
    Expression<int>? version,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (userId != null) 'user_id': userId,
      if (displayName != null) 'display_name': displayName,
      if (role != null) 'role': role,
      if (status != null) 'status': status,
      if (version != null) 'version': version,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CloudGroupMembersCompanion copyWith(
      {Value<String>? id,
      Value<String>? groupId,
      Value<String?>? userId,
      Value<String>? displayName,
      Value<String>? role,
      Value<String>? status,
      Value<int>? version,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return CloudGroupMembersCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      status: status ?? this.status,
      version: version ?? this.version,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CloudGroupMembersCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('userId: $userId, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('status: $status, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CloudExpensesTable extends CloudExpenses
    with TableInfo<$CloudExpensesTable, CloudExpense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CloudExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _groupIdMeta =
      const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
      'group_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMinorMeta =
      const VerificationMeta('amountMinor');
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
      'amount_minor', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryKeyMeta =
      const VerificationMeta('categoryKey');
  @override
  late final GeneratedColumn<String> categoryKey = GeneratedColumn<String>(
      'category_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _spentAtMeta =
      const VerificationMeta('spentAt');
  @override
  late final GeneratedColumn<DateTime> spentAt = GeneratedColumn<DateTime>(
      'spent_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _splitMethodMeta =
      const VerificationMeta('splitMethod');
  @override
  late final GeneratedColumn<String> splitMethod = GeneratedColumn<String>(
      'split_method', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _revisionsJsonMeta =
      const VerificationMeta('revisionsJson');
  @override
  late final GeneratedColumn<String> revisionsJson = GeneratedColumn<String>(
      'revisions_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        groupId,
        title,
        amountMinor,
        currency,
        categoryKey,
        spentAt,
        splitMethod,
        createdBy,
        deletedAt,
        updatedAt,
        version,
        revisionsJson
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cloud_expenses';
  @override
  VerificationContext validateIntegrity(Insertable<CloudExpense> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta,
          groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
          _amountMinorMeta,
          amountMinor.isAcceptableOrUnknown(
              data['amount_minor']!, _amountMinorMeta));
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('category_key')) {
      context.handle(
          _categoryKeyMeta,
          categoryKey.isAcceptableOrUnknown(
              data['category_key']!, _categoryKeyMeta));
    } else if (isInserting) {
      context.missing(_categoryKeyMeta);
    }
    if (data.containsKey('spent_at')) {
      context.handle(_spentAtMeta,
          spentAt.isAcceptableOrUnknown(data['spent_at']!, _spentAtMeta));
    } else if (isInserting) {
      context.missing(_spentAtMeta);
    }
    if (data.containsKey('split_method')) {
      context.handle(
          _splitMethodMeta,
          splitMethod.isAcceptableOrUnknown(
              data['split_method']!, _splitMethodMeta));
    } else if (isInserting) {
      context.missing(_splitMethodMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('revisions_json')) {
      context.handle(
          _revisionsJsonMeta,
          revisionsJson.isAcceptableOrUnknown(
              data['revisions_json']!, _revisionsJsonMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CloudExpense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CloudExpense(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      groupId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      amountMinor: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_minor'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      categoryKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_key'])!,
      spentAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}spent_at'])!,
      splitMethod: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}split_method'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by']),
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      revisionsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}revisions_json'])!,
    );
  }

  @override
  $CloudExpensesTable createAlias(String alias) {
    return $CloudExpensesTable(attachedDatabase, alias);
  }
}

class CloudExpense extends DataClass implements Insertable<CloudExpense> {
  final String id;
  final String groupId;
  final String title;
  final int amountMinor;
  final String currency;

  /// food | transport | rent | utilities | entertainment | other (§4.2)
  final String categoryKey;
  final DateTime spentAt;

  /// equal | exact | percent | shares | itemized
  final String splitMethod;
  final String? createdBy;
  final DateTime? deletedAt;
  final DateTime updatedAt;

  /// Server version; 0 = created on this device and not yet synced.
  final int version;

  /// Revision metadata from the server, for History: [{id, version, replacedBy,
  /// replacedAt}].
  final String revisionsJson;
  const CloudExpense(
      {required this.id,
      required this.groupId,
      required this.title,
      required this.amountMinor,
      required this.currency,
      required this.categoryKey,
      required this.spentAt,
      required this.splitMethod,
      this.createdBy,
      this.deletedAt,
      required this.updatedAt,
      required this.version,
      required this.revisionsJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['title'] = Variable<String>(title);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['currency'] = Variable<String>(currency);
    map['category_key'] = Variable<String>(categoryKey);
    map['spent_at'] = Variable<DateTime>(spentAt);
    map['split_method'] = Variable<String>(splitMethod);
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['version'] = Variable<int>(version);
    map['revisions_json'] = Variable<String>(revisionsJson);
    return map;
  }

  CloudExpensesCompanion toCompanion(bool nullToAbsent) {
    return CloudExpensesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      title: Value(title),
      amountMinor: Value(amountMinor),
      currency: Value(currency),
      categoryKey: Value(categoryKey),
      spentAt: Value(spentAt),
      splitMethod: Value(splitMethod),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      updatedAt: Value(updatedAt),
      version: Value(version),
      revisionsJson: Value(revisionsJson),
    );
  }

  factory CloudExpense.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CloudExpense(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      title: serializer.fromJson<String>(json['title']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      currency: serializer.fromJson<String>(json['currency']),
      categoryKey: serializer.fromJson<String>(json['categoryKey']),
      spentAt: serializer.fromJson<DateTime>(json['spentAt']),
      splitMethod: serializer.fromJson<String>(json['splitMethod']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      revisionsJson: serializer.fromJson<String>(json['revisionsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'title': serializer.toJson<String>(title),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'currency': serializer.toJson<String>(currency),
      'categoryKey': serializer.toJson<String>(categoryKey),
      'spentAt': serializer.toJson<DateTime>(spentAt),
      'splitMethod': serializer.toJson<String>(splitMethod),
      'createdBy': serializer.toJson<String?>(createdBy),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'version': serializer.toJson<int>(version),
      'revisionsJson': serializer.toJson<String>(revisionsJson),
    };
  }

  CloudExpense copyWith(
          {String? id,
          String? groupId,
          String? title,
          int? amountMinor,
          String? currency,
          String? categoryKey,
          DateTime? spentAt,
          String? splitMethod,
          Value<String?> createdBy = const Value.absent(),
          Value<DateTime?> deletedAt = const Value.absent(),
          DateTime? updatedAt,
          int? version,
          String? revisionsJson}) =>
      CloudExpense(
        id: id ?? this.id,
        groupId: groupId ?? this.groupId,
        title: title ?? this.title,
        amountMinor: amountMinor ?? this.amountMinor,
        currency: currency ?? this.currency,
        categoryKey: categoryKey ?? this.categoryKey,
        spentAt: spentAt ?? this.spentAt,
        splitMethod: splitMethod ?? this.splitMethod,
        createdBy: createdBy.present ? createdBy.value : this.createdBy,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        updatedAt: updatedAt ?? this.updatedAt,
        version: version ?? this.version,
        revisionsJson: revisionsJson ?? this.revisionsJson,
      );
  CloudExpense copyWithCompanion(CloudExpensesCompanion data) {
    return CloudExpense(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      title: data.title.present ? data.title.value : this.title,
      amountMinor:
          data.amountMinor.present ? data.amountMinor.value : this.amountMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      categoryKey:
          data.categoryKey.present ? data.categoryKey.value : this.categoryKey,
      spentAt: data.spentAt.present ? data.spentAt.value : this.spentAt,
      splitMethod:
          data.splitMethod.present ? data.splitMethod.value : this.splitMethod,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      revisionsJson: data.revisionsJson.present
          ? data.revisionsJson.value
          : this.revisionsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CloudExpense(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('title: $title, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('categoryKey: $categoryKey, ')
          ..write('spentAt: $spentAt, ')
          ..write('splitMethod: $splitMethod, ')
          ..write('createdBy: $createdBy, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('revisionsJson: $revisionsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      groupId,
      title,
      amountMinor,
      currency,
      categoryKey,
      spentAt,
      splitMethod,
      createdBy,
      deletedAt,
      updatedAt,
      version,
      revisionsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CloudExpense &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.title == this.title &&
          other.amountMinor == this.amountMinor &&
          other.currency == this.currency &&
          other.categoryKey == this.categoryKey &&
          other.spentAt == this.spentAt &&
          other.splitMethod == this.splitMethod &&
          other.createdBy == this.createdBy &&
          other.deletedAt == this.deletedAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.revisionsJson == this.revisionsJson);
}

class CloudExpensesCompanion extends UpdateCompanion<CloudExpense> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> title;
  final Value<int> amountMinor;
  final Value<String> currency;
  final Value<String> categoryKey;
  final Value<DateTime> spentAt;
  final Value<String> splitMethod;
  final Value<String?> createdBy;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<String> revisionsJson;
  final Value<int> rowid;
  const CloudExpensesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.title = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.categoryKey = const Value.absent(),
    this.spentAt = const Value.absent(),
    this.splitMethod = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.revisionsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CloudExpensesCompanion.insert({
    required String id,
    required String groupId,
    required String title,
    required int amountMinor,
    required String currency,
    required String categoryKey,
    required DateTime spentAt,
    required String splitMethod,
    this.createdBy = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime updatedAt,
    required int version,
    this.revisionsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        groupId = Value(groupId),
        title = Value(title),
        amountMinor = Value(amountMinor),
        currency = Value(currency),
        categoryKey = Value(categoryKey),
        spentAt = Value(spentAt),
        splitMethod = Value(splitMethod),
        updatedAt = Value(updatedAt),
        version = Value(version);
  static Insertable<CloudExpense> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? title,
    Expression<int>? amountMinor,
    Expression<String>? currency,
    Expression<String>? categoryKey,
    Expression<DateTime>? spentAt,
    Expression<String>? splitMethod,
    Expression<String>? createdBy,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<String>? revisionsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (title != null) 'title': title,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (currency != null) 'currency': currency,
      if (categoryKey != null) 'category_key': categoryKey,
      if (spentAt != null) 'spent_at': spentAt,
      if (splitMethod != null) 'split_method': splitMethod,
      if (createdBy != null) 'created_by': createdBy,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (revisionsJson != null) 'revisions_json': revisionsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CloudExpensesCompanion copyWith(
      {Value<String>? id,
      Value<String>? groupId,
      Value<String>? title,
      Value<int>? amountMinor,
      Value<String>? currency,
      Value<String>? categoryKey,
      Value<DateTime>? spentAt,
      Value<String>? splitMethod,
      Value<String?>? createdBy,
      Value<DateTime?>? deletedAt,
      Value<DateTime>? updatedAt,
      Value<int>? version,
      Value<String>? revisionsJson,
      Value<int>? rowid}) {
    return CloudExpensesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      title: title ?? this.title,
      amountMinor: amountMinor ?? this.amountMinor,
      currency: currency ?? this.currency,
      categoryKey: categoryKey ?? this.categoryKey,
      spentAt: spentAt ?? this.spentAt,
      splitMethod: splitMethod ?? this.splitMethod,
      createdBy: createdBy ?? this.createdBy,
      deletedAt: deletedAt ?? this.deletedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      revisionsJson: revisionsJson ?? this.revisionsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (categoryKey.present) {
      map['category_key'] = Variable<String>(categoryKey.value);
    }
    if (spentAt.present) {
      map['spent_at'] = Variable<DateTime>(spentAt.value);
    }
    if (splitMethod.present) {
      map['split_method'] = Variable<String>(splitMethod.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (revisionsJson.present) {
      map['revisions_json'] = Variable<String>(revisionsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CloudExpensesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('title: $title, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('categoryKey: $categoryKey, ')
          ..write('spentAt: $spentAt, ')
          ..write('splitMethod: $splitMethod, ')
          ..write('createdBy: $createdBy, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('revisionsJson: $revisionsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CloudExpensePayersTable extends CloudExpensePayers
    with TableInfo<$CloudExpensePayersTable, CloudExpensePayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CloudExpensePayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _expenseIdMeta =
      const VerificationMeta('expenseId');
  @override
  late final GeneratedColumn<String> expenseId = GeneratedColumn<String>(
      'expense_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _memberIdMeta =
      const VerificationMeta('memberId');
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
      'member_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _paidMinorMeta =
      const VerificationMeta('paidMinor');
  @override
  late final GeneratedColumn<int> paidMinor = GeneratedColumn<int>(
      'paid_minor', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [expenseId, memberId, paidMinor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cloud_expense_payers';
  @override
  VerificationContext validateIntegrity(Insertable<CloudExpensePayer> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('expense_id')) {
      context.handle(_expenseIdMeta,
          expenseId.isAcceptableOrUnknown(data['expense_id']!, _expenseIdMeta));
    } else if (isInserting) {
      context.missing(_expenseIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(_memberIdMeta,
          memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta));
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('paid_minor')) {
      context.handle(_paidMinorMeta,
          paidMinor.isAcceptableOrUnknown(data['paid_minor']!, _paidMinorMeta));
    } else if (isInserting) {
      context.missing(_paidMinorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {expenseId, memberId};
  @override
  CloudExpensePayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CloudExpensePayer(
      expenseId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}expense_id'])!,
      memberId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}member_id'])!,
      paidMinor: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}paid_minor'])!,
    );
  }

  @override
  $CloudExpensePayersTable createAlias(String alias) {
    return $CloudExpensePayersTable(attachedDatabase, alias);
  }
}

class CloudExpensePayer extends DataClass
    implements Insertable<CloudExpensePayer> {
  final String expenseId;
  final String memberId;
  final int paidMinor;
  const CloudExpensePayer(
      {required this.expenseId,
      required this.memberId,
      required this.paidMinor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['expense_id'] = Variable<String>(expenseId);
    map['member_id'] = Variable<String>(memberId);
    map['paid_minor'] = Variable<int>(paidMinor);
    return map;
  }

  CloudExpensePayersCompanion toCompanion(bool nullToAbsent) {
    return CloudExpensePayersCompanion(
      expenseId: Value(expenseId),
      memberId: Value(memberId),
      paidMinor: Value(paidMinor),
    );
  }

  factory CloudExpensePayer.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CloudExpensePayer(
      expenseId: serializer.fromJson<String>(json['expenseId']),
      memberId: serializer.fromJson<String>(json['memberId']),
      paidMinor: serializer.fromJson<int>(json['paidMinor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'expenseId': serializer.toJson<String>(expenseId),
      'memberId': serializer.toJson<String>(memberId),
      'paidMinor': serializer.toJson<int>(paidMinor),
    };
  }

  CloudExpensePayer copyWith(
          {String? expenseId, String? memberId, int? paidMinor}) =>
      CloudExpensePayer(
        expenseId: expenseId ?? this.expenseId,
        memberId: memberId ?? this.memberId,
        paidMinor: paidMinor ?? this.paidMinor,
      );
  CloudExpensePayer copyWithCompanion(CloudExpensePayersCompanion data) {
    return CloudExpensePayer(
      expenseId: data.expenseId.present ? data.expenseId.value : this.expenseId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      paidMinor: data.paidMinor.present ? data.paidMinor.value : this.paidMinor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CloudExpensePayer(')
          ..write('expenseId: $expenseId, ')
          ..write('memberId: $memberId, ')
          ..write('paidMinor: $paidMinor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(expenseId, memberId, paidMinor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CloudExpensePayer &&
          other.expenseId == this.expenseId &&
          other.memberId == this.memberId &&
          other.paidMinor == this.paidMinor);
}

class CloudExpensePayersCompanion extends UpdateCompanion<CloudExpensePayer> {
  final Value<String> expenseId;
  final Value<String> memberId;
  final Value<int> paidMinor;
  final Value<int> rowid;
  const CloudExpensePayersCompanion({
    this.expenseId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.paidMinor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CloudExpensePayersCompanion.insert({
    required String expenseId,
    required String memberId,
    required int paidMinor,
    this.rowid = const Value.absent(),
  })  : expenseId = Value(expenseId),
        memberId = Value(memberId),
        paidMinor = Value(paidMinor);
  static Insertable<CloudExpensePayer> custom({
    Expression<String>? expenseId,
    Expression<String>? memberId,
    Expression<int>? paidMinor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (expenseId != null) 'expense_id': expenseId,
      if (memberId != null) 'member_id': memberId,
      if (paidMinor != null) 'paid_minor': paidMinor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CloudExpensePayersCompanion copyWith(
      {Value<String>? expenseId,
      Value<String>? memberId,
      Value<int>? paidMinor,
      Value<int>? rowid}) {
    return CloudExpensePayersCompanion(
      expenseId: expenseId ?? this.expenseId,
      memberId: memberId ?? this.memberId,
      paidMinor: paidMinor ?? this.paidMinor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (expenseId.present) {
      map['expense_id'] = Variable<String>(expenseId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (paidMinor.present) {
      map['paid_minor'] = Variable<int>(paidMinor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CloudExpensePayersCompanion(')
          ..write('expenseId: $expenseId, ')
          ..write('memberId: $memberId, ')
          ..write('paidMinor: $paidMinor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CloudExpenseSharesTable extends CloudExpenseShares
    with TableInfo<$CloudExpenseSharesTable, CloudExpenseShare> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CloudExpenseSharesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _expenseIdMeta =
      const VerificationMeta('expenseId');
  @override
  late final GeneratedColumn<String> expenseId = GeneratedColumn<String>(
      'expense_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _memberIdMeta =
      const VerificationMeta('memberId');
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
      'member_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _owedMinorMeta =
      const VerificationMeta('owedMinor');
  @override
  late final GeneratedColumn<int> owedMinor = GeneratedColumn<int>(
      'owed_minor', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _shareInputMeta =
      const VerificationMeta('shareInput');
  @override
  late final GeneratedColumn<double> shareInput = GeneratedColumn<double>(
      'share_input', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [expenseId, memberId, owedMinor, shareInput];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cloud_expense_shares';
  @override
  VerificationContext validateIntegrity(Insertable<CloudExpenseShare> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('expense_id')) {
      context.handle(_expenseIdMeta,
          expenseId.isAcceptableOrUnknown(data['expense_id']!, _expenseIdMeta));
    } else if (isInserting) {
      context.missing(_expenseIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(_memberIdMeta,
          memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta));
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('owed_minor')) {
      context.handle(_owedMinorMeta,
          owedMinor.isAcceptableOrUnknown(data['owed_minor']!, _owedMinorMeta));
    } else if (isInserting) {
      context.missing(_owedMinorMeta);
    }
    if (data.containsKey('share_input')) {
      context.handle(
          _shareInputMeta,
          shareInput.isAcceptableOrUnknown(
              data['share_input']!, _shareInputMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {expenseId, memberId};
  @override
  CloudExpenseShare map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CloudExpenseShare(
      expenseId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}expense_id'])!,
      memberId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}member_id'])!,
      owedMinor: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}owed_minor'])!,
      shareInput: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}share_input']),
    );
  }

  @override
  $CloudExpenseSharesTable createAlias(String alias) {
    return $CloudExpenseSharesTable(attachedDatabase, alias);
  }
}

class CloudExpenseShare extends DataClass
    implements Insertable<CloudExpenseShare> {
  final String expenseId;
  final String memberId;
  final int owedMinor;

  /// percent (0–100) or portions weight; null for equal/exact/itemized.
  final double? shareInput;
  const CloudExpenseShare(
      {required this.expenseId,
      required this.memberId,
      required this.owedMinor,
      this.shareInput});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['expense_id'] = Variable<String>(expenseId);
    map['member_id'] = Variable<String>(memberId);
    map['owed_minor'] = Variable<int>(owedMinor);
    if (!nullToAbsent || shareInput != null) {
      map['share_input'] = Variable<double>(shareInput);
    }
    return map;
  }

  CloudExpenseSharesCompanion toCompanion(bool nullToAbsent) {
    return CloudExpenseSharesCompanion(
      expenseId: Value(expenseId),
      memberId: Value(memberId),
      owedMinor: Value(owedMinor),
      shareInput: shareInput == null && nullToAbsent
          ? const Value.absent()
          : Value(shareInput),
    );
  }

  factory CloudExpenseShare.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CloudExpenseShare(
      expenseId: serializer.fromJson<String>(json['expenseId']),
      memberId: serializer.fromJson<String>(json['memberId']),
      owedMinor: serializer.fromJson<int>(json['owedMinor']),
      shareInput: serializer.fromJson<double?>(json['shareInput']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'expenseId': serializer.toJson<String>(expenseId),
      'memberId': serializer.toJson<String>(memberId),
      'owedMinor': serializer.toJson<int>(owedMinor),
      'shareInput': serializer.toJson<double?>(shareInput),
    };
  }

  CloudExpenseShare copyWith(
          {String? expenseId,
          String? memberId,
          int? owedMinor,
          Value<double?> shareInput = const Value.absent()}) =>
      CloudExpenseShare(
        expenseId: expenseId ?? this.expenseId,
        memberId: memberId ?? this.memberId,
        owedMinor: owedMinor ?? this.owedMinor,
        shareInput: shareInput.present ? shareInput.value : this.shareInput,
      );
  CloudExpenseShare copyWithCompanion(CloudExpenseSharesCompanion data) {
    return CloudExpenseShare(
      expenseId: data.expenseId.present ? data.expenseId.value : this.expenseId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      owedMinor: data.owedMinor.present ? data.owedMinor.value : this.owedMinor,
      shareInput:
          data.shareInput.present ? data.shareInput.value : this.shareInput,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CloudExpenseShare(')
          ..write('expenseId: $expenseId, ')
          ..write('memberId: $memberId, ')
          ..write('owedMinor: $owedMinor, ')
          ..write('shareInput: $shareInput')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(expenseId, memberId, owedMinor, shareInput);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CloudExpenseShare &&
          other.expenseId == this.expenseId &&
          other.memberId == this.memberId &&
          other.owedMinor == this.owedMinor &&
          other.shareInput == this.shareInput);
}

class CloudExpenseSharesCompanion extends UpdateCompanion<CloudExpenseShare> {
  final Value<String> expenseId;
  final Value<String> memberId;
  final Value<int> owedMinor;
  final Value<double?> shareInput;
  final Value<int> rowid;
  const CloudExpenseSharesCompanion({
    this.expenseId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.owedMinor = const Value.absent(),
    this.shareInput = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CloudExpenseSharesCompanion.insert({
    required String expenseId,
    required String memberId,
    required int owedMinor,
    this.shareInput = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : expenseId = Value(expenseId),
        memberId = Value(memberId),
        owedMinor = Value(owedMinor);
  static Insertable<CloudExpenseShare> custom({
    Expression<String>? expenseId,
    Expression<String>? memberId,
    Expression<int>? owedMinor,
    Expression<double>? shareInput,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (expenseId != null) 'expense_id': expenseId,
      if (memberId != null) 'member_id': memberId,
      if (owedMinor != null) 'owed_minor': owedMinor,
      if (shareInput != null) 'share_input': shareInput,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CloudExpenseSharesCompanion copyWith(
      {Value<String>? expenseId,
      Value<String>? memberId,
      Value<int>? owedMinor,
      Value<double?>? shareInput,
      Value<int>? rowid}) {
    return CloudExpenseSharesCompanion(
      expenseId: expenseId ?? this.expenseId,
      memberId: memberId ?? this.memberId,
      owedMinor: owedMinor ?? this.owedMinor,
      shareInput: shareInput ?? this.shareInput,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (expenseId.present) {
      map['expense_id'] = Variable<String>(expenseId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (owedMinor.present) {
      map['owed_minor'] = Variable<int>(owedMinor.value);
    }
    if (shareInput.present) {
      map['share_input'] = Variable<double>(shareInput.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CloudExpenseSharesCompanion(')
          ..write('expenseId: $expenseId, ')
          ..write('memberId: $memberId, ')
          ..write('owedMinor: $owedMinor, ')
          ..write('shareInput: $shareInput, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CloudExpenseItemsTable extends CloudExpenseItems
    with TableInfo<$CloudExpenseItemsTable, CloudExpenseItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CloudExpenseItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _expenseIdMeta =
      const VerificationMeta('expenseId');
  @override
  late final GeneratedColumn<String> expenseId = GeneratedColumn<String>(
      'expense_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('item'));
  static const VerificationMeta _splitMeta = const VerificationMeta('split');
  @override
  late final GeneratedColumn<String> split = GeneratedColumn<String>(
      'split', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('equal'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMinorMeta =
      const VerificationMeta('amountMinor');
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
      'amount_minor', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _categoryKeyMeta =
      const VerificationMeta('categoryKey');
  @override
  late final GeneratedColumn<String> categoryKey = GeneratedColumn<String>(
      'category_key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sharesJsonMeta =
      const VerificationMeta('sharesJson');
  @override
  late final GeneratedColumn<String> sharesJson = GeneratedColumn<String>(
      'shares_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        expenseId,
        position,
        kind,
        split,
        name,
        amountMinor,
        categoryKey,
        sharesJson
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cloud_expense_items';
  @override
  VerificationContext validateIntegrity(Insertable<CloudExpenseItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('expense_id')) {
      context.handle(_expenseIdMeta,
          expenseId.isAcceptableOrUnknown(data['expense_id']!, _expenseIdMeta));
    } else if (isInserting) {
      context.missing(_expenseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('split')) {
      context.handle(
          _splitMeta, split.isAcceptableOrUnknown(data['split']!, _splitMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
          _amountMinorMeta,
          amountMinor.isAcceptableOrUnknown(
              data['amount_minor']!, _amountMinorMeta));
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('category_key')) {
      context.handle(
          _categoryKeyMeta,
          categoryKey.isAcceptableOrUnknown(
              data['category_key']!, _categoryKeyMeta));
    }
    if (data.containsKey('shares_json')) {
      context.handle(
          _sharesJsonMeta,
          sharesJson.isAcceptableOrUnknown(
              data['shares_json']!, _sharesJsonMeta));
    } else if (isInserting) {
      context.missing(_sharesJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CloudExpenseItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CloudExpenseItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      expenseId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}expense_id'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      split: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}split'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      amountMinor: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_minor'])!,
      categoryKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_key']),
      sharesJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shares_json'])!,
    );
  }

  @override
  $CloudExpenseItemsTable createAlias(String alias) {
    return $CloudExpenseItemsTable(attachedDatabase, alias);
  }
}

class CloudExpenseItem extends DataClass
    implements Insertable<CloudExpenseItem> {
  final String id;
  final String expenseId;
  final int position;

  /// item | tax | tip | service | discount
  final String kind;

  /// equal | shares | exact | proportional
  final String split;
  final String name;
  final int amountMinor;
  final String? categoryKey;

  /// [{memberId, weight, exactMinor, owedMinor}] (owedMinor from the server).
  final String sharesJson;
  const CloudExpenseItem(
      {required this.id,
      required this.expenseId,
      required this.position,
      required this.kind,
      required this.split,
      required this.name,
      required this.amountMinor,
      this.categoryKey,
      required this.sharesJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['expense_id'] = Variable<String>(expenseId);
    map['position'] = Variable<int>(position);
    map['kind'] = Variable<String>(kind);
    map['split'] = Variable<String>(split);
    map['name'] = Variable<String>(name);
    map['amount_minor'] = Variable<int>(amountMinor);
    if (!nullToAbsent || categoryKey != null) {
      map['category_key'] = Variable<String>(categoryKey);
    }
    map['shares_json'] = Variable<String>(sharesJson);
    return map;
  }

  CloudExpenseItemsCompanion toCompanion(bool nullToAbsent) {
    return CloudExpenseItemsCompanion(
      id: Value(id),
      expenseId: Value(expenseId),
      position: Value(position),
      kind: Value(kind),
      split: Value(split),
      name: Value(name),
      amountMinor: Value(amountMinor),
      categoryKey: categoryKey == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryKey),
      sharesJson: Value(sharesJson),
    );
  }

  factory CloudExpenseItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CloudExpenseItem(
      id: serializer.fromJson<String>(json['id']),
      expenseId: serializer.fromJson<String>(json['expenseId']),
      position: serializer.fromJson<int>(json['position']),
      kind: serializer.fromJson<String>(json['kind']),
      split: serializer.fromJson<String>(json['split']),
      name: serializer.fromJson<String>(json['name']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      categoryKey: serializer.fromJson<String?>(json['categoryKey']),
      sharesJson: serializer.fromJson<String>(json['sharesJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'expenseId': serializer.toJson<String>(expenseId),
      'position': serializer.toJson<int>(position),
      'kind': serializer.toJson<String>(kind),
      'split': serializer.toJson<String>(split),
      'name': serializer.toJson<String>(name),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'categoryKey': serializer.toJson<String?>(categoryKey),
      'sharesJson': serializer.toJson<String>(sharesJson),
    };
  }

  CloudExpenseItem copyWith(
          {String? id,
          String? expenseId,
          int? position,
          String? kind,
          String? split,
          String? name,
          int? amountMinor,
          Value<String?> categoryKey = const Value.absent(),
          String? sharesJson}) =>
      CloudExpenseItem(
        id: id ?? this.id,
        expenseId: expenseId ?? this.expenseId,
        position: position ?? this.position,
        kind: kind ?? this.kind,
        split: split ?? this.split,
        name: name ?? this.name,
        amountMinor: amountMinor ?? this.amountMinor,
        categoryKey: categoryKey.present ? categoryKey.value : this.categoryKey,
        sharesJson: sharesJson ?? this.sharesJson,
      );
  CloudExpenseItem copyWithCompanion(CloudExpenseItemsCompanion data) {
    return CloudExpenseItem(
      id: data.id.present ? data.id.value : this.id,
      expenseId: data.expenseId.present ? data.expenseId.value : this.expenseId,
      position: data.position.present ? data.position.value : this.position,
      kind: data.kind.present ? data.kind.value : this.kind,
      split: data.split.present ? data.split.value : this.split,
      name: data.name.present ? data.name.value : this.name,
      amountMinor:
          data.amountMinor.present ? data.amountMinor.value : this.amountMinor,
      categoryKey:
          data.categoryKey.present ? data.categoryKey.value : this.categoryKey,
      sharesJson:
          data.sharesJson.present ? data.sharesJson.value : this.sharesJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CloudExpenseItem(')
          ..write('id: $id, ')
          ..write('expenseId: $expenseId, ')
          ..write('position: $position, ')
          ..write('kind: $kind, ')
          ..write('split: $split, ')
          ..write('name: $name, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('categoryKey: $categoryKey, ')
          ..write('sharesJson: $sharesJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, expenseId, position, kind, split, name,
      amountMinor, categoryKey, sharesJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CloudExpenseItem &&
          other.id == this.id &&
          other.expenseId == this.expenseId &&
          other.position == this.position &&
          other.kind == this.kind &&
          other.split == this.split &&
          other.name == this.name &&
          other.amountMinor == this.amountMinor &&
          other.categoryKey == this.categoryKey &&
          other.sharesJson == this.sharesJson);
}

class CloudExpenseItemsCompanion extends UpdateCompanion<CloudExpenseItem> {
  final Value<String> id;
  final Value<String> expenseId;
  final Value<int> position;
  final Value<String> kind;
  final Value<String> split;
  final Value<String> name;
  final Value<int> amountMinor;
  final Value<String?> categoryKey;
  final Value<String> sharesJson;
  final Value<int> rowid;
  const CloudExpenseItemsCompanion({
    this.id = const Value.absent(),
    this.expenseId = const Value.absent(),
    this.position = const Value.absent(),
    this.kind = const Value.absent(),
    this.split = const Value.absent(),
    this.name = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.categoryKey = const Value.absent(),
    this.sharesJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CloudExpenseItemsCompanion.insert({
    required String id,
    required String expenseId,
    required int position,
    this.kind = const Value.absent(),
    this.split = const Value.absent(),
    required String name,
    required int amountMinor,
    this.categoryKey = const Value.absent(),
    required String sharesJson,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        expenseId = Value(expenseId),
        position = Value(position),
        name = Value(name),
        amountMinor = Value(amountMinor),
        sharesJson = Value(sharesJson);
  static Insertable<CloudExpenseItem> custom({
    Expression<String>? id,
    Expression<String>? expenseId,
    Expression<int>? position,
    Expression<String>? kind,
    Expression<String>? split,
    Expression<String>? name,
    Expression<int>? amountMinor,
    Expression<String>? categoryKey,
    Expression<String>? sharesJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expenseId != null) 'expense_id': expenseId,
      if (position != null) 'position': position,
      if (kind != null) 'kind': kind,
      if (split != null) 'split': split,
      if (name != null) 'name': name,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (categoryKey != null) 'category_key': categoryKey,
      if (sharesJson != null) 'shares_json': sharesJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CloudExpenseItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? expenseId,
      Value<int>? position,
      Value<String>? kind,
      Value<String>? split,
      Value<String>? name,
      Value<int>? amountMinor,
      Value<String?>? categoryKey,
      Value<String>? sharesJson,
      Value<int>? rowid}) {
    return CloudExpenseItemsCompanion(
      id: id ?? this.id,
      expenseId: expenseId ?? this.expenseId,
      position: position ?? this.position,
      kind: kind ?? this.kind,
      split: split ?? this.split,
      name: name ?? this.name,
      amountMinor: amountMinor ?? this.amountMinor,
      categoryKey: categoryKey ?? this.categoryKey,
      sharesJson: sharesJson ?? this.sharesJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (expenseId.present) {
      map['expense_id'] = Variable<String>(expenseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (split.present) {
      map['split'] = Variable<String>(split.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (categoryKey.present) {
      map['category_key'] = Variable<String>(categoryKey.value);
    }
    if (sharesJson.present) {
      map['shares_json'] = Variable<String>(sharesJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CloudExpenseItemsCompanion(')
          ..write('id: $id, ')
          ..write('expenseId: $expenseId, ')
          ..write('position: $position, ')
          ..write('kind: $kind, ')
          ..write('split: $split, ')
          ..write('name: $name, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('categoryKey: $categoryKey, ')
          ..write('sharesJson: $sharesJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CloudSettlementsTable extends CloudSettlements
    with TableInfo<$CloudSettlementsTable, CloudSettlement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CloudSettlementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _groupIdMeta =
      const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
      'group_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fromMemberIdMeta =
      const VerificationMeta('fromMemberId');
  @override
  late final GeneratedColumn<String> fromMemberId = GeneratedColumn<String>(
      'from_member_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _toMemberIdMeta =
      const VerificationMeta('toMemberId');
  @override
  late final GeneratedColumn<String> toMemberId = GeneratedColumn<String>(
      'to_member_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMinorMeta =
      const VerificationMeta('amountMinor');
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
      'amount_minor', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _settledAtMeta =
      const VerificationMeta('settledAt');
  @override
  late final GeneratedColumn<DateTime> settledAt = GeneratedColumn<DateTime>(
      'settled_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
      'method', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        groupId,
        kind,
        fromMemberId,
        toMemberId,
        amountMinor,
        currency,
        settledAt,
        method,
        createdBy,
        deletedAt,
        updatedAt,
        version
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cloud_settlements';
  @override
  VerificationContext validateIntegrity(Insertable<CloudSettlement> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta,
          groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('from_member_id')) {
      context.handle(
          _fromMemberIdMeta,
          fromMemberId.isAcceptableOrUnknown(
              data['from_member_id']!, _fromMemberIdMeta));
    } else if (isInserting) {
      context.missing(_fromMemberIdMeta);
    }
    if (data.containsKey('to_member_id')) {
      context.handle(
          _toMemberIdMeta,
          toMemberId.isAcceptableOrUnknown(
              data['to_member_id']!, _toMemberIdMeta));
    } else if (isInserting) {
      context.missing(_toMemberIdMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
          _amountMinorMeta,
          amountMinor.isAcceptableOrUnknown(
              data['amount_minor']!, _amountMinorMeta));
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('settled_at')) {
      context.handle(_settledAtMeta,
          settledAt.isAcceptableOrUnknown(data['settled_at']!, _settledAtMeta));
    } else if (isInserting) {
      context.missing(_settledAtMeta);
    }
    if (data.containsKey('method')) {
      context.handle(_methodMeta,
          method.isAcceptableOrUnknown(data['method']!, _methodMeta));
    }
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CloudSettlement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CloudSettlement(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      groupId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_id'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      fromMemberId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}from_member_id'])!,
      toMemberId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}to_member_id'])!,
      amountMinor: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_minor'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      settledAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}settled_at'])!,
      method: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}method']),
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by']),
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
    );
  }

  @override
  $CloudSettlementsTable createAlias(String alias) {
    return $CloudSettlementsTable(attachedDatabase, alias);
  }
}

class CloudSettlement extends DataClass implements Insertable<CloudSettlement> {
  final String id;
  final String groupId;

  /// payment | forgiveness
  final String kind;
  final String fromMemberId;
  final String toMemberId;
  final int amountMinor;
  final String currency;
  final DateTime settledAt;
  final String? method;
  final String? createdBy;
  final DateTime? deletedAt;
  final DateTime updatedAt;
  final int version;
  const CloudSettlement(
      {required this.id,
      required this.groupId,
      required this.kind,
      required this.fromMemberId,
      required this.toMemberId,
      required this.amountMinor,
      required this.currency,
      required this.settledAt,
      this.method,
      this.createdBy,
      this.deletedAt,
      required this.updatedAt,
      required this.version});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['kind'] = Variable<String>(kind);
    map['from_member_id'] = Variable<String>(fromMemberId);
    map['to_member_id'] = Variable<String>(toMemberId);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['currency'] = Variable<String>(currency);
    map['settled_at'] = Variable<DateTime>(settledAt);
    if (!nullToAbsent || method != null) {
      map['method'] = Variable<String>(method);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['version'] = Variable<int>(version);
    return map;
  }

  CloudSettlementsCompanion toCompanion(bool nullToAbsent) {
    return CloudSettlementsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      kind: Value(kind),
      fromMemberId: Value(fromMemberId),
      toMemberId: Value(toMemberId),
      amountMinor: Value(amountMinor),
      currency: Value(currency),
      settledAt: Value(settledAt),
      method:
          method == null && nullToAbsent ? const Value.absent() : Value(method),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      updatedAt: Value(updatedAt),
      version: Value(version),
    );
  }

  factory CloudSettlement.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CloudSettlement(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      kind: serializer.fromJson<String>(json['kind']),
      fromMemberId: serializer.fromJson<String>(json['fromMemberId']),
      toMemberId: serializer.fromJson<String>(json['toMemberId']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      currency: serializer.fromJson<String>(json['currency']),
      settledAt: serializer.fromJson<DateTime>(json['settledAt']),
      method: serializer.fromJson<String?>(json['method']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'kind': serializer.toJson<String>(kind),
      'fromMemberId': serializer.toJson<String>(fromMemberId),
      'toMemberId': serializer.toJson<String>(toMemberId),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'currency': serializer.toJson<String>(currency),
      'settledAt': serializer.toJson<DateTime>(settledAt),
      'method': serializer.toJson<String?>(method),
      'createdBy': serializer.toJson<String?>(createdBy),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'version': serializer.toJson<int>(version),
    };
  }

  CloudSettlement copyWith(
          {String? id,
          String? groupId,
          String? kind,
          String? fromMemberId,
          String? toMemberId,
          int? amountMinor,
          String? currency,
          DateTime? settledAt,
          Value<String?> method = const Value.absent(),
          Value<String?> createdBy = const Value.absent(),
          Value<DateTime?> deletedAt = const Value.absent(),
          DateTime? updatedAt,
          int? version}) =>
      CloudSettlement(
        id: id ?? this.id,
        groupId: groupId ?? this.groupId,
        kind: kind ?? this.kind,
        fromMemberId: fromMemberId ?? this.fromMemberId,
        toMemberId: toMemberId ?? this.toMemberId,
        amountMinor: amountMinor ?? this.amountMinor,
        currency: currency ?? this.currency,
        settledAt: settledAt ?? this.settledAt,
        method: method.present ? method.value : this.method,
        createdBy: createdBy.present ? createdBy.value : this.createdBy,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        updatedAt: updatedAt ?? this.updatedAt,
        version: version ?? this.version,
      );
  CloudSettlement copyWithCompanion(CloudSettlementsCompanion data) {
    return CloudSettlement(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      kind: data.kind.present ? data.kind.value : this.kind,
      fromMemberId: data.fromMemberId.present
          ? data.fromMemberId.value
          : this.fromMemberId,
      toMemberId:
          data.toMemberId.present ? data.toMemberId.value : this.toMemberId,
      amountMinor:
          data.amountMinor.present ? data.amountMinor.value : this.amountMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      settledAt: data.settledAt.present ? data.settledAt.value : this.settledAt,
      method: data.method.present ? data.method.value : this.method,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CloudSettlement(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('kind: $kind, ')
          ..write('fromMemberId: $fromMemberId, ')
          ..write('toMemberId: $toMemberId, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('settledAt: $settledAt, ')
          ..write('method: $method, ')
          ..write('createdBy: $createdBy, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      groupId,
      kind,
      fromMemberId,
      toMemberId,
      amountMinor,
      currency,
      settledAt,
      method,
      createdBy,
      deletedAt,
      updatedAt,
      version);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CloudSettlement &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.kind == this.kind &&
          other.fromMemberId == this.fromMemberId &&
          other.toMemberId == this.toMemberId &&
          other.amountMinor == this.amountMinor &&
          other.currency == this.currency &&
          other.settledAt == this.settledAt &&
          other.method == this.method &&
          other.createdBy == this.createdBy &&
          other.deletedAt == this.deletedAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version);
}

class CloudSettlementsCompanion extends UpdateCompanion<CloudSettlement> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> kind;
  final Value<String> fromMemberId;
  final Value<String> toMemberId;
  final Value<int> amountMinor;
  final Value<String> currency;
  final Value<DateTime> settledAt;
  final Value<String?> method;
  final Value<String?> createdBy;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<int> rowid;
  const CloudSettlementsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.kind = const Value.absent(),
    this.fromMemberId = const Value.absent(),
    this.toMemberId = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.settledAt = const Value.absent(),
    this.method = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CloudSettlementsCompanion.insert({
    required String id,
    required String groupId,
    required String kind,
    required String fromMemberId,
    required String toMemberId,
    required int amountMinor,
    required String currency,
    required DateTime settledAt,
    this.method = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime updatedAt,
    required int version,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        groupId = Value(groupId),
        kind = Value(kind),
        fromMemberId = Value(fromMemberId),
        toMemberId = Value(toMemberId),
        amountMinor = Value(amountMinor),
        currency = Value(currency),
        settledAt = Value(settledAt),
        updatedAt = Value(updatedAt),
        version = Value(version);
  static Insertable<CloudSettlement> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? kind,
    Expression<String>? fromMemberId,
    Expression<String>? toMemberId,
    Expression<int>? amountMinor,
    Expression<String>? currency,
    Expression<DateTime>? settledAt,
    Expression<String>? method,
    Expression<String>? createdBy,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (kind != null) 'kind': kind,
      if (fromMemberId != null) 'from_member_id': fromMemberId,
      if (toMemberId != null) 'to_member_id': toMemberId,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (currency != null) 'currency': currency,
      if (settledAt != null) 'settled_at': settledAt,
      if (method != null) 'method': method,
      if (createdBy != null) 'created_by': createdBy,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CloudSettlementsCompanion copyWith(
      {Value<String>? id,
      Value<String>? groupId,
      Value<String>? kind,
      Value<String>? fromMemberId,
      Value<String>? toMemberId,
      Value<int>? amountMinor,
      Value<String>? currency,
      Value<DateTime>? settledAt,
      Value<String?>? method,
      Value<String?>? createdBy,
      Value<DateTime?>? deletedAt,
      Value<DateTime>? updatedAt,
      Value<int>? version,
      Value<int>? rowid}) {
    return CloudSettlementsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      kind: kind ?? this.kind,
      fromMemberId: fromMemberId ?? this.fromMemberId,
      toMemberId: toMemberId ?? this.toMemberId,
      amountMinor: amountMinor ?? this.amountMinor,
      currency: currency ?? this.currency,
      settledAt: settledAt ?? this.settledAt,
      method: method ?? this.method,
      createdBy: createdBy ?? this.createdBy,
      deletedAt: deletedAt ?? this.deletedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (fromMemberId.present) {
      map['from_member_id'] = Variable<String>(fromMemberId.value);
    }
    if (toMemberId.present) {
      map['to_member_id'] = Variable<String>(toMemberId.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (settledAt.present) {
      map['settled_at'] = Variable<DateTime>(settledAt.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CloudSettlementsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('kind: $kind, ')
          ..write('fromMemberId: $fromMemberId, ')
          ..write('toMemberId: $toMemberId, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('settledAt: $settledAt, ')
          ..write('method: $method, ')
          ..write('createdBy: $createdBy, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CloudActivityTable extends CloudActivity
    with TableInfo<$CloudActivityTable, CloudActivityEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CloudActivityTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _groupIdMeta =
      const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
      'group_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actorIdMeta =
      const VerificationMeta('actorId');
  @override
  late final GeneratedColumn<String> actorId = GeneratedColumn<String>(
      'actor_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _summaryJsonMeta =
      const VerificationMeta('summaryJson');
  @override
  late final GeneratedColumn<String> summaryJson = GeneratedColumn<String>(
      'summary_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, groupId, actorId, kind, entityId, summaryJson, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cloud_activity';
  @override
  VerificationContext validateIntegrity(Insertable<CloudActivityEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta,
          groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('actor_id')) {
      context.handle(_actorIdMeta,
          actorId.isAcceptableOrUnknown(data['actor_id']!, _actorIdMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    }
    if (data.containsKey('summary_json')) {
      context.handle(
          _summaryJsonMeta,
          summaryJson.isAcceptableOrUnknown(
              data['summary_json']!, _summaryJsonMeta));
    } else if (isInserting) {
      context.missing(_summaryJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CloudActivityEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CloudActivityEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      groupId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_id'])!,
      actorId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}actor_id']),
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id']),
      summaryJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}summary_json'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $CloudActivityTable createAlias(String alias) {
    return $CloudActivityTable(attachedDatabase, alias);
  }
}

class CloudActivityEntry extends DataClass
    implements Insertable<CloudActivityEntry> {
  final int id;
  final String groupId;
  final String? actorId;
  final String kind;
  final String? entityId;
  final String summaryJson;
  final DateTime createdAt;
  const CloudActivityEntry(
      {required this.id,
      required this.groupId,
      this.actorId,
      required this.kind,
      this.entityId,
      required this.summaryJson,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['group_id'] = Variable<String>(groupId);
    if (!nullToAbsent || actorId != null) {
      map['actor_id'] = Variable<String>(actorId);
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || entityId != null) {
      map['entity_id'] = Variable<String>(entityId);
    }
    map['summary_json'] = Variable<String>(summaryJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CloudActivityCompanion toCompanion(bool nullToAbsent) {
    return CloudActivityCompanion(
      id: Value(id),
      groupId: Value(groupId),
      actorId: actorId == null && nullToAbsent
          ? const Value.absent()
          : Value(actorId),
      kind: Value(kind),
      entityId: entityId == null && nullToAbsent
          ? const Value.absent()
          : Value(entityId),
      summaryJson: Value(summaryJson),
      createdAt: Value(createdAt),
    );
  }

  factory CloudActivityEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CloudActivityEntry(
      id: serializer.fromJson<int>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      actorId: serializer.fromJson<String?>(json['actorId']),
      kind: serializer.fromJson<String>(json['kind']),
      entityId: serializer.fromJson<String?>(json['entityId']),
      summaryJson: serializer.fromJson<String>(json['summaryJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'groupId': serializer.toJson<String>(groupId),
      'actorId': serializer.toJson<String?>(actorId),
      'kind': serializer.toJson<String>(kind),
      'entityId': serializer.toJson<String?>(entityId),
      'summaryJson': serializer.toJson<String>(summaryJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CloudActivityEntry copyWith(
          {int? id,
          String? groupId,
          Value<String?> actorId = const Value.absent(),
          String? kind,
          Value<String?> entityId = const Value.absent(),
          String? summaryJson,
          DateTime? createdAt}) =>
      CloudActivityEntry(
        id: id ?? this.id,
        groupId: groupId ?? this.groupId,
        actorId: actorId.present ? actorId.value : this.actorId,
        kind: kind ?? this.kind,
        entityId: entityId.present ? entityId.value : this.entityId,
        summaryJson: summaryJson ?? this.summaryJson,
        createdAt: createdAt ?? this.createdAt,
      );
  CloudActivityEntry copyWithCompanion(CloudActivityCompanion data) {
    return CloudActivityEntry(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      actorId: data.actorId.present ? data.actorId.value : this.actorId,
      kind: data.kind.present ? data.kind.value : this.kind,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      summaryJson:
          data.summaryJson.present ? data.summaryJson.value : this.summaryJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CloudActivityEntry(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('actorId: $actorId, ')
          ..write('kind: $kind, ')
          ..write('entityId: $entityId, ')
          ..write('summaryJson: $summaryJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, groupId, actorId, kind, entityId, summaryJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CloudActivityEntry &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.actorId == this.actorId &&
          other.kind == this.kind &&
          other.entityId == this.entityId &&
          other.summaryJson == this.summaryJson &&
          other.createdAt == this.createdAt);
}

class CloudActivityCompanion extends UpdateCompanion<CloudActivityEntry> {
  final Value<int> id;
  final Value<String> groupId;
  final Value<String?> actorId;
  final Value<String> kind;
  final Value<String?> entityId;
  final Value<String> summaryJson;
  final Value<DateTime> createdAt;
  const CloudActivityCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.actorId = const Value.absent(),
    this.kind = const Value.absent(),
    this.entityId = const Value.absent(),
    this.summaryJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CloudActivityCompanion.insert({
    this.id = const Value.absent(),
    required String groupId,
    this.actorId = const Value.absent(),
    required String kind,
    this.entityId = const Value.absent(),
    required String summaryJson,
    required DateTime createdAt,
  })  : groupId = Value(groupId),
        kind = Value(kind),
        summaryJson = Value(summaryJson),
        createdAt = Value(createdAt);
  static Insertable<CloudActivityEntry> custom({
    Expression<int>? id,
    Expression<String>? groupId,
    Expression<String>? actorId,
    Expression<String>? kind,
    Expression<String>? entityId,
    Expression<String>? summaryJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (actorId != null) 'actor_id': actorId,
      if (kind != null) 'kind': kind,
      if (entityId != null) 'entity_id': entityId,
      if (summaryJson != null) 'summary_json': summaryJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CloudActivityCompanion copyWith(
      {Value<int>? id,
      Value<String>? groupId,
      Value<String?>? actorId,
      Value<String>? kind,
      Value<String?>? entityId,
      Value<String>? summaryJson,
      Value<DateTime>? createdAt}) {
    return CloudActivityCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      actorId: actorId ?? this.actorId,
      kind: kind ?? this.kind,
      entityId: entityId ?? this.entityId,
      summaryJson: summaryJson ?? this.summaryJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (actorId.present) {
      map['actor_id'] = Variable<String>(actorId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (summaryJson.present) {
      map['summary_json'] = Variable<String>(summaryJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CloudActivityCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('actorId: $actorId, ')
          ..write('kind: $kind, ')
          ..write('entityId: $entityId, ')
          ..write('summaryJson: $summaryJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
      'op', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _groupIdMeta =
      const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
      'group_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _baseVersionMeta =
      const VerificationMeta('baseVersion');
  @override
  late final GeneratedColumn<int> baseVersion = GeneratedColumn<int>(
      'base_version', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _attemptsMeta =
      const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
      'attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _nextAttemptAtMeta =
      const VerificationMeta('nextAttemptAt');
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>('next_attempt_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        op,
        entityId,
        groupId,
        payloadJson,
        baseVersion,
        status,
        attempts,
        nextAttemptAt,
        lastError,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta,
          groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('base_version')) {
      context.handle(
          _baseVersionMeta,
          baseVersion.isAcceptableOrUnknown(
              data['base_version']!, _baseVersionMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta,
          attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
          _nextAttemptAtMeta,
          nextAttemptAt.isAcceptableOrUnknown(
              data['next_attempt_at']!, _nextAttemptAtMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      op: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}op'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      groupId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_id']),
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      baseVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}base_version']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      attempts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}next_attempt_at']),
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  /// = the RPC's mutation_id, so a retry is idempotent.
  final String id;
  final String op;
  final String entityId;
  final String? groupId;
  final String payloadJson;
  final int? baseVersion;

  /// pending | inflight | failed | conflict
  final String status;
  final int attempts;
  final DateTime? nextAttemptAt;
  final String? lastError;
  final DateTime createdAt;
  const OutboxEntry(
      {required this.id,
      required this.op,
      required this.entityId,
      this.groupId,
      required this.payloadJson,
      this.baseVersion,
      required this.status,
      required this.attempts,
      this.nextAttemptAt,
      this.lastError,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['op'] = Variable<String>(op);
    map['entity_id'] = Variable<String>(entityId);
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<String>(groupId);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    if (!nullToAbsent || baseVersion != null) {
      map['base_version'] = Variable<int>(baseVersion);
    }
    map['status'] = Variable<String>(status);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      op: Value(op),
      entityId: Value(entityId),
      groupId: groupId == null && nullToAbsent
          ? const Value.absent()
          : Value(groupId),
      payloadJson: Value(payloadJson),
      baseVersion: baseVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(baseVersion),
      status: Value(status),
      attempts: Value(attempts),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
    );
  }

  factory OutboxEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      id: serializer.fromJson<String>(json['id']),
      op: serializer.fromJson<String>(json['op']),
      entityId: serializer.fromJson<String>(json['entityId']),
      groupId: serializer.fromJson<String?>(json['groupId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      baseVersion: serializer.fromJson<int?>(json['baseVersion']),
      status: serializer.fromJson<String>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'op': serializer.toJson<String>(op),
      'entityId': serializer.toJson<String>(entityId),
      'groupId': serializer.toJson<String?>(groupId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'baseVersion': serializer.toJson<int?>(baseVersion),
      'status': serializer.toJson<String>(status),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutboxEntry copyWith(
          {String? id,
          String? op,
          String? entityId,
          Value<String?> groupId = const Value.absent(),
          String? payloadJson,
          Value<int?> baseVersion = const Value.absent(),
          String? status,
          int? attempts,
          Value<DateTime?> nextAttemptAt = const Value.absent(),
          Value<String?> lastError = const Value.absent(),
          DateTime? createdAt}) =>
      OutboxEntry(
        id: id ?? this.id,
        op: op ?? this.op,
        entityId: entityId ?? this.entityId,
        groupId: groupId.present ? groupId.value : this.groupId,
        payloadJson: payloadJson ?? this.payloadJson,
        baseVersion: baseVersion.present ? baseVersion.value : this.baseVersion,
        status: status ?? this.status,
        attempts: attempts ?? this.attempts,
        nextAttemptAt:
            nextAttemptAt.present ? nextAttemptAt.value : this.nextAttemptAt,
        lastError: lastError.present ? lastError.value : this.lastError,
        createdAt: createdAt ?? this.createdAt,
      );
  OutboxEntry copyWithCompanion(SyncOutboxCompanion data) {
    return OutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      op: data.op.present ? data.op.value : this.op,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      baseVersion:
          data.baseVersion.present ? data.baseVersion.value : this.baseVersion,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('id: $id, ')
          ..write('op: $op, ')
          ..write('entityId: $entityId, ')
          ..write('groupId: $groupId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, op, entityId, groupId, payloadJson,
      baseVersion, status, attempts, nextAttemptAt, lastError, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.id == this.id &&
          other.op == this.op &&
          other.entityId == this.entityId &&
          other.groupId == this.groupId &&
          other.payloadJson == this.payloadJson &&
          other.baseVersion == this.baseVersion &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt);
}

class SyncOutboxCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<String> id;
  final Value<String> op;
  final Value<String> entityId;
  final Value<String?> groupId;
  final Value<String> payloadJson;
  final Value<int?> baseVersion;
  final Value<String> status;
  final Value<int> attempts;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.op = const Value.absent(),
    this.entityId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    required String id,
    required String op,
    required String entityId,
    this.groupId = const Value.absent(),
    required String payloadJson,
    this.baseVersion = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        op = Value(op),
        entityId = Value(entityId),
        payloadJson = Value(payloadJson),
        createdAt = Value(createdAt);
  static Insertable<OutboxEntry> custom({
    Expression<String>? id,
    Expression<String>? op,
    Expression<String>? entityId,
    Expression<String>? groupId,
    Expression<String>? payloadJson,
    Expression<int>? baseVersion,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (op != null) 'op': op,
      if (entityId != null) 'entity_id': entityId,
      if (groupId != null) 'group_id': groupId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (baseVersion != null) 'base_version': baseVersion,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOutboxCompanion copyWith(
      {Value<String>? id,
      Value<String>? op,
      Value<String>? entityId,
      Value<String?>? groupId,
      Value<String>? payloadJson,
      Value<int?>? baseVersion,
      Value<String>? status,
      Value<int>? attempts,
      Value<DateTime?>? nextAttemptAt,
      Value<String?>? lastError,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      op: op ?? this.op,
      entityId: entityId ?? this.entityId,
      groupId: groupId ?? this.groupId,
      payloadJson: payloadJson ?? this.payloadJson,
      baseVersion: baseVersion ?? this.baseVersion,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<int>(baseVersion.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('op: $op, ')
          ..write('entityId: $entityId, ')
          ..write('groupId: $groupId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _ownerUserIdMeta =
      const VerificationMeta('ownerUserId');
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
      'owner_user_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _pullCursorMeta =
      const VerificationMeta('pullCursor');
  @override
  late final GeneratedColumn<DateTime> pullCursor = GeneratedColumn<DateTime>(
      'pull_cursor', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastActivityIdMeta =
      const VerificationMeta('lastActivityId');
  @override
  late final GeneratedColumn<int> lastActivityId = GeneratedColumn<int>(
      'last_activity_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [id, ownerUserId, pullCursor, lastActivityId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(Insertable<SyncStateRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
          _ownerUserIdMeta,
          ownerUserId.isAcceptableOrUnknown(
              data['owner_user_id']!, _ownerUserIdMeta));
    }
    if (data.containsKey('pull_cursor')) {
      context.handle(
          _pullCursorMeta,
          pullCursor.isAcceptableOrUnknown(
              data['pull_cursor']!, _pullCursorMeta));
    }
    if (data.containsKey('last_activity_id')) {
      context.handle(
          _lastActivityIdMeta,
          lastActivityId.isAcceptableOrUnknown(
              data['last_activity_id']!, _lastActivityIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      ownerUserId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_user_id']),
      pullCursor: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}pull_cursor']),
      lastActivityId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_activity_id'])!,
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final int id;

  /// The account the cache belongs to; a different account wipes it.
  final String? ownerUserId;
  final DateTime? pullCursor;
  final int lastActivityId;
  const SyncStateRow(
      {required this.id,
      this.ownerUserId,
      this.pullCursor,
      required this.lastActivityId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || ownerUserId != null) {
      map['owner_user_id'] = Variable<String>(ownerUserId);
    }
    if (!nullToAbsent || pullCursor != null) {
      map['pull_cursor'] = Variable<DateTime>(pullCursor);
    }
    map['last_activity_id'] = Variable<int>(lastActivityId);
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(
      id: Value(id),
      ownerUserId: ownerUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerUserId),
      pullCursor: pullCursor == null && nullToAbsent
          ? const Value.absent()
          : Value(pullCursor),
      lastActivityId: Value(lastActivityId),
    );
  }

  factory SyncStateRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      id: serializer.fromJson<int>(json['id']),
      ownerUserId: serializer.fromJson<String?>(json['ownerUserId']),
      pullCursor: serializer.fromJson<DateTime?>(json['pullCursor']),
      lastActivityId: serializer.fromJson<int>(json['lastActivityId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ownerUserId': serializer.toJson<String?>(ownerUserId),
      'pullCursor': serializer.toJson<DateTime?>(pullCursor),
      'lastActivityId': serializer.toJson<int>(lastActivityId),
    };
  }

  SyncStateRow copyWith(
          {int? id,
          Value<String?> ownerUserId = const Value.absent(),
          Value<DateTime?> pullCursor = const Value.absent(),
          int? lastActivityId}) =>
      SyncStateRow(
        id: id ?? this.id,
        ownerUserId: ownerUserId.present ? ownerUserId.value : this.ownerUserId,
        pullCursor: pullCursor.present ? pullCursor.value : this.pullCursor,
        lastActivityId: lastActivityId ?? this.lastActivityId,
      );
  SyncStateRow copyWithCompanion(SyncStateCompanion data) {
    return SyncStateRow(
      id: data.id.present ? data.id.value : this.id,
      ownerUserId:
          data.ownerUserId.present ? data.ownerUserId.value : this.ownerUserId,
      pullCursor:
          data.pullCursor.present ? data.pullCursor.value : this.pullCursor,
      lastActivityId: data.lastActivityId.present
          ? data.lastActivityId.value
          : this.lastActivityId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('pullCursor: $pullCursor, ')
          ..write('lastActivityId: $lastActivityId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ownerUserId, pullCursor, lastActivityId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRow &&
          other.id == this.id &&
          other.ownerUserId == this.ownerUserId &&
          other.pullCursor == this.pullCursor &&
          other.lastActivityId == this.lastActivityId);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<int> id;
  final Value<String?> ownerUserId;
  final Value<DateTime?> pullCursor;
  final Value<int> lastActivityId;
  const SyncStateCompanion({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.pullCursor = const Value.absent(),
    this.lastActivityId = const Value.absent(),
  });
  SyncStateCompanion.insert({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.pullCursor = const Value.absent(),
    this.lastActivityId = const Value.absent(),
  });
  static Insertable<SyncStateRow> custom({
    Expression<int>? id,
    Expression<String>? ownerUserId,
    Expression<DateTime>? pullCursor,
    Expression<int>? lastActivityId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (pullCursor != null) 'pull_cursor': pullCursor,
      if (lastActivityId != null) 'last_activity_id': lastActivityId,
    });
  }

  SyncStateCompanion copyWith(
      {Value<int>? id,
      Value<String?>? ownerUserId,
      Value<DateTime?>? pullCursor,
      Value<int>? lastActivityId}) {
    return SyncStateCompanion(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      pullCursor: pullCursor ?? this.pullCursor,
      lastActivityId: lastActivityId ?? this.lastActivityId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (pullCursor.present) {
      map['pull_cursor'] = Variable<DateTime>(pullCursor.value);
    }
    if (lastActivityId.present) {
      map['last_activity_id'] = Variable<int>(lastActivityId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('pullCursor: $pullCursor, ')
          ..write('lastActivityId: $lastActivityId')
          ..write(')'))
        .toString();
  }
}

class $SharedCategoryMapTable extends SharedCategoryMap
    with TableInfo<$SharedCategoryMapTable, SharedCategoryMapping> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SharedCategoryMapTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoryKeyMeta =
      const VerificationMeta('categoryKey');
  @override
  late final GeneratedColumn<String> categoryKey = GeneratedColumn<String>(
      'category_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _localCategoryPkMeta =
      const VerificationMeta('localCategoryPk');
  @override
  late final GeneratedColumn<String> localCategoryPk = GeneratedColumn<String>(
      'local_category_pk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES categories (category_pk)'));
  @override
  List<GeneratedColumn> get $columns => [categoryKey, localCategoryPk];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shared_category_map';
  @override
  VerificationContext validateIntegrity(
      Insertable<SharedCategoryMapping> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('category_key')) {
      context.handle(
          _categoryKeyMeta,
          categoryKey.isAcceptableOrUnknown(
              data['category_key']!, _categoryKeyMeta));
    } else if (isInserting) {
      context.missing(_categoryKeyMeta);
    }
    if (data.containsKey('local_category_pk')) {
      context.handle(
          _localCategoryPkMeta,
          localCategoryPk.isAcceptableOrUnknown(
              data['local_category_pk']!, _localCategoryPkMeta));
    } else if (isInserting) {
      context.missing(_localCategoryPkMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {categoryKey};
  @override
  SharedCategoryMapping map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SharedCategoryMapping(
      categoryKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_key'])!,
      localCategoryPk: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}local_category_pk'])!,
    );
  }

  @override
  $SharedCategoryMapTable createAlias(String alias) {
    return $SharedCategoryMapTable(attachedDatabase, alias);
  }
}

class SharedCategoryMapping extends DataClass
    implements Insertable<SharedCategoryMapping> {
  final String categoryKey;
  final String localCategoryPk;
  const SharedCategoryMapping(
      {required this.categoryKey, required this.localCategoryPk});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['category_key'] = Variable<String>(categoryKey);
    map['local_category_pk'] = Variable<String>(localCategoryPk);
    return map;
  }

  SharedCategoryMapCompanion toCompanion(bool nullToAbsent) {
    return SharedCategoryMapCompanion(
      categoryKey: Value(categoryKey),
      localCategoryPk: Value(localCategoryPk),
    );
  }

  factory SharedCategoryMapping.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SharedCategoryMapping(
      categoryKey: serializer.fromJson<String>(json['categoryKey']),
      localCategoryPk: serializer.fromJson<String>(json['localCategoryPk']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'categoryKey': serializer.toJson<String>(categoryKey),
      'localCategoryPk': serializer.toJson<String>(localCategoryPk),
    };
  }

  SharedCategoryMapping copyWith(
          {String? categoryKey, String? localCategoryPk}) =>
      SharedCategoryMapping(
        categoryKey: categoryKey ?? this.categoryKey,
        localCategoryPk: localCategoryPk ?? this.localCategoryPk,
      );
  SharedCategoryMapping copyWithCompanion(SharedCategoryMapCompanion data) {
    return SharedCategoryMapping(
      categoryKey:
          data.categoryKey.present ? data.categoryKey.value : this.categoryKey,
      localCategoryPk: data.localCategoryPk.present
          ? data.localCategoryPk.value
          : this.localCategoryPk,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SharedCategoryMapping(')
          ..write('categoryKey: $categoryKey, ')
          ..write('localCategoryPk: $localCategoryPk')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(categoryKey, localCategoryPk);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SharedCategoryMapping &&
          other.categoryKey == this.categoryKey &&
          other.localCategoryPk == this.localCategoryPk);
}

class SharedCategoryMapCompanion
    extends UpdateCompanion<SharedCategoryMapping> {
  final Value<String> categoryKey;
  final Value<String> localCategoryPk;
  final Value<int> rowid;
  const SharedCategoryMapCompanion({
    this.categoryKey = const Value.absent(),
    this.localCategoryPk = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SharedCategoryMapCompanion.insert({
    required String categoryKey,
    required String localCategoryPk,
    this.rowid = const Value.absent(),
  })  : categoryKey = Value(categoryKey),
        localCategoryPk = Value(localCategoryPk);
  static Insertable<SharedCategoryMapping> custom({
    Expression<String>? categoryKey,
    Expression<String>? localCategoryPk,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (categoryKey != null) 'category_key': categoryKey,
      if (localCategoryPk != null) 'local_category_pk': localCategoryPk,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SharedCategoryMapCompanion copyWith(
      {Value<String>? categoryKey,
      Value<String>? localCategoryPk,
      Value<int>? rowid}) {
    return SharedCategoryMapCompanion(
      categoryKey: categoryKey ?? this.categoryKey,
      localCategoryPk: localCategoryPk ?? this.localCategoryPk,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (categoryKey.present) {
      map['category_key'] = Variable<String>(categoryKey.value);
    }
    if (localCategoryPk.present) {
      map['local_category_pk'] = Variable<String>(localCategoryPk.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SharedCategoryMapCompanion(')
          ..write('categoryKey: $categoryKey, ')
          ..write('localCategoryPk: $localCategoryPk, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SharedLedgerLinksTable extends SharedLedgerLinks
    with TableInfo<$SharedLedgerLinksTable, SharedLedgerLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SharedLedgerLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionPkMeta =
      const VerificationMeta('transactionPk');
  @override
  late final GeneratedColumn<String> transactionPk = GeneratedColumn<String>(
      'transaction_pk', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES transactions (transaction_pk)'));
  static const VerificationMeta _sourceTypeMeta =
      const VerificationMeta('sourceType');
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
      'source_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceIdMeta =
      const VerificationMeta('sourceId');
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
      'source_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _appliedVersionMeta =
      const VerificationMeta('appliedVersion');
  @override
  late final GeneratedColumn<int> appliedVersion = GeneratedColumn<int>(
      'applied_version', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _hiddenByUserMeta =
      const VerificationMeta('hiddenByUser');
  @override
  late final GeneratedColumn<bool> hiddenByUser = GeneratedColumn<bool>(
      'hidden_by_user', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("hidden_by_user" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _originalAmountMeta =
      const VerificationMeta('originalAmount');
  @override
  late final GeneratedColumn<double> originalAmount = GeneratedColumn<double>(
      'original_amount', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        transactionPk,
        sourceType,
        sourceId,
        role,
        appliedVersion,
        hiddenByUser,
        originalAmount
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shared_ledger_links';
  @override
  VerificationContext validateIntegrity(Insertable<SharedLedgerLink> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_pk')) {
      context.handle(
          _transactionPkMeta,
          transactionPk.isAcceptableOrUnknown(
              data['transaction_pk']!, _transactionPkMeta));
    } else if (isInserting) {
      context.missing(_transactionPkMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
          _sourceTypeMeta,
          sourceType.isAcceptableOrUnknown(
              data['source_type']!, _sourceTypeMeta));
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(_sourceIdMeta,
          sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta));
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('applied_version')) {
      context.handle(
          _appliedVersionMeta,
          appliedVersion.isAcceptableOrUnknown(
              data['applied_version']!, _appliedVersionMeta));
    } else if (isInserting) {
      context.missing(_appliedVersionMeta);
    }
    if (data.containsKey('hidden_by_user')) {
      context.handle(
          _hiddenByUserMeta,
          hiddenByUser.isAcceptableOrUnknown(
              data['hidden_by_user']!, _hiddenByUserMeta));
    }
    if (data.containsKey('original_amount')) {
      context.handle(
          _originalAmountMeta,
          originalAmount.isAcceptableOrUnknown(
              data['original_amount']!, _originalAmountMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionPk};
  @override
  SharedLedgerLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SharedLedgerLink(
      transactionPk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transaction_pk'])!,
      sourceType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_type'])!,
      sourceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_id'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      appliedVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}applied_version'])!,
      hiddenByUser: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}hidden_by_user'])!,
      originalAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}original_amount']),
    );
  }

  @override
  $SharedLedgerLinksTable createAlias(String alias) {
    return $SharedLedgerLinksTable(attachedDatabase, alias);
  }
}

class SharedLedgerLink extends DataClass
    implements Insertable<SharedLedgerLink> {
  final String transactionPk;

  /// expense | settlement
  final String sourceType;
  final String sourceId;

  /// share | clearing | settlement | forgiveness_offset | personal_part
  final String role;
  final int appliedVersion;
  final bool hiddenByUser;

  /// A transaction I already had ("Split with group", an SMS draft, §9.6):
  /// its amount before it was linked. It is mine, so it is never deleted:
  /// when the expense is deleted it goes back to this amount (v53).
  final double? originalAmount;
  const SharedLedgerLink(
      {required this.transactionPk,
      required this.sourceType,
      required this.sourceId,
      required this.role,
      required this.appliedVersion,
      required this.hiddenByUser,
      this.originalAmount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_pk'] = Variable<String>(transactionPk);
    map['source_type'] = Variable<String>(sourceType);
    map['source_id'] = Variable<String>(sourceId);
    map['role'] = Variable<String>(role);
    map['applied_version'] = Variable<int>(appliedVersion);
    map['hidden_by_user'] = Variable<bool>(hiddenByUser);
    if (!nullToAbsent || originalAmount != null) {
      map['original_amount'] = Variable<double>(originalAmount);
    }
    return map;
  }

  SharedLedgerLinksCompanion toCompanion(bool nullToAbsent) {
    return SharedLedgerLinksCompanion(
      transactionPk: Value(transactionPk),
      sourceType: Value(sourceType),
      sourceId: Value(sourceId),
      role: Value(role),
      appliedVersion: Value(appliedVersion),
      hiddenByUser: Value(hiddenByUser),
      originalAmount: originalAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(originalAmount),
    );
  }

  factory SharedLedgerLink.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SharedLedgerLink(
      transactionPk: serializer.fromJson<String>(json['transactionPk']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      role: serializer.fromJson<String>(json['role']),
      appliedVersion: serializer.fromJson<int>(json['appliedVersion']),
      hiddenByUser: serializer.fromJson<bool>(json['hiddenByUser']),
      originalAmount: serializer.fromJson<double?>(json['originalAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionPk': serializer.toJson<String>(transactionPk),
      'sourceType': serializer.toJson<String>(sourceType),
      'sourceId': serializer.toJson<String>(sourceId),
      'role': serializer.toJson<String>(role),
      'appliedVersion': serializer.toJson<int>(appliedVersion),
      'hiddenByUser': serializer.toJson<bool>(hiddenByUser),
      'originalAmount': serializer.toJson<double?>(originalAmount),
    };
  }

  SharedLedgerLink copyWith(
          {String? transactionPk,
          String? sourceType,
          String? sourceId,
          String? role,
          int? appliedVersion,
          bool? hiddenByUser,
          Value<double?> originalAmount = const Value.absent()}) =>
      SharedLedgerLink(
        transactionPk: transactionPk ?? this.transactionPk,
        sourceType: sourceType ?? this.sourceType,
        sourceId: sourceId ?? this.sourceId,
        role: role ?? this.role,
        appliedVersion: appliedVersion ?? this.appliedVersion,
        hiddenByUser: hiddenByUser ?? this.hiddenByUser,
        originalAmount:
            originalAmount.present ? originalAmount.value : this.originalAmount,
      );
  SharedLedgerLink copyWithCompanion(SharedLedgerLinksCompanion data) {
    return SharedLedgerLink(
      transactionPk: data.transactionPk.present
          ? data.transactionPk.value
          : this.transactionPk,
      sourceType:
          data.sourceType.present ? data.sourceType.value : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      role: data.role.present ? data.role.value : this.role,
      appliedVersion: data.appliedVersion.present
          ? data.appliedVersion.value
          : this.appliedVersion,
      hiddenByUser: data.hiddenByUser.present
          ? data.hiddenByUser.value
          : this.hiddenByUser,
      originalAmount: data.originalAmount.present
          ? data.originalAmount.value
          : this.originalAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SharedLedgerLink(')
          ..write('transactionPk: $transactionPk, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('role: $role, ')
          ..write('appliedVersion: $appliedVersion, ')
          ..write('hiddenByUser: $hiddenByUser, ')
          ..write('originalAmount: $originalAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(transactionPk, sourceType, sourceId, role,
      appliedVersion, hiddenByUser, originalAmount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SharedLedgerLink &&
          other.transactionPk == this.transactionPk &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.role == this.role &&
          other.appliedVersion == this.appliedVersion &&
          other.hiddenByUser == this.hiddenByUser &&
          other.originalAmount == this.originalAmount);
}

class SharedLedgerLinksCompanion extends UpdateCompanion<SharedLedgerLink> {
  final Value<String> transactionPk;
  final Value<String> sourceType;
  final Value<String> sourceId;
  final Value<String> role;
  final Value<int> appliedVersion;
  final Value<bool> hiddenByUser;
  final Value<double?> originalAmount;
  final Value<int> rowid;
  const SharedLedgerLinksCompanion({
    this.transactionPk = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.role = const Value.absent(),
    this.appliedVersion = const Value.absent(),
    this.hiddenByUser = const Value.absent(),
    this.originalAmount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SharedLedgerLinksCompanion.insert({
    required String transactionPk,
    required String sourceType,
    required String sourceId,
    required String role,
    required int appliedVersion,
    this.hiddenByUser = const Value.absent(),
    this.originalAmount = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : transactionPk = Value(transactionPk),
        sourceType = Value(sourceType),
        sourceId = Value(sourceId),
        role = Value(role),
        appliedVersion = Value(appliedVersion);
  static Insertable<SharedLedgerLink> custom({
    Expression<String>? transactionPk,
    Expression<String>? sourceType,
    Expression<String>? sourceId,
    Expression<String>? role,
    Expression<int>? appliedVersion,
    Expression<bool>? hiddenByUser,
    Expression<double>? originalAmount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (transactionPk != null) 'transaction_pk': transactionPk,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (role != null) 'role': role,
      if (appliedVersion != null) 'applied_version': appliedVersion,
      if (hiddenByUser != null) 'hidden_by_user': hiddenByUser,
      if (originalAmount != null) 'original_amount': originalAmount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SharedLedgerLinksCompanion copyWith(
      {Value<String>? transactionPk,
      Value<String>? sourceType,
      Value<String>? sourceId,
      Value<String>? role,
      Value<int>? appliedVersion,
      Value<bool>? hiddenByUser,
      Value<double?>? originalAmount,
      Value<int>? rowid}) {
    return SharedLedgerLinksCompanion(
      transactionPk: transactionPk ?? this.transactionPk,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      role: role ?? this.role,
      appliedVersion: appliedVersion ?? this.appliedVersion,
      hiddenByUser: hiddenByUser ?? this.hiddenByUser,
      originalAmount: originalAmount ?? this.originalAmount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionPk.present) {
      map['transaction_pk'] = Variable<String>(transactionPk.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (appliedVersion.present) {
      map['applied_version'] = Variable<int>(appliedVersion.value);
    }
    if (hiddenByUser.present) {
      map['hidden_by_user'] = Variable<bool>(hiddenByUser.value);
    }
    if (originalAmount.present) {
      map['original_amount'] = Variable<double>(originalAmount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SharedLedgerLinksCompanion(')
          ..write('transactionPk: $transactionPk, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('role: $role, ')
          ..write('appliedVersion: $appliedVersion, ')
          ..write('hiddenByUser: $hiddenByUser, ')
          ..write('originalAmount: $originalAmount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalExpenseItemsTable extends LocalExpenseItems
    with TableInfo<$LocalExpenseItemsTable, LocalExpenseItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalExpenseItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _expenseIdMeta =
      const VerificationMeta('expenseId');
  @override
  late final GeneratedColumn<String> expenseId = GeneratedColumn<String>(
      'expense_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMinorMeta =
      const VerificationMeta('amountMinor');
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
      'amount_minor', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _categoryFkMeta =
      const VerificationMeta('categoryFk');
  @override
  late final GeneratedColumn<String> categoryFk = GeneratedColumn<String>(
      'category_fk', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('item'));
  static const VerificationMeta _baseAmountMinorMeta =
      const VerificationMeta('baseAmountMinor');
  @override
  late final GeneratedColumn<int> baseAmountMinor = GeneratedColumn<int>(
      'base_amount_minor', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        expenseId,
        name,
        amountMinor,
        categoryFk,
        position,
        kind,
        baseAmountMinor
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_expense_items';
  @override
  VerificationContext validateIntegrity(Insertable<LocalExpenseItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('expense_id')) {
      context.handle(_expenseIdMeta,
          expenseId.isAcceptableOrUnknown(data['expense_id']!, _expenseIdMeta));
    } else if (isInserting) {
      context.missing(_expenseIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
          _amountMinorMeta,
          amountMinor.isAcceptableOrUnknown(
              data['amount_minor']!, _amountMinorMeta));
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('category_fk')) {
      context.handle(
          _categoryFkMeta,
          categoryFk.isAcceptableOrUnknown(
              data['category_fk']!, _categoryFkMeta));
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('base_amount_minor')) {
      context.handle(
          _baseAmountMinorMeta,
          baseAmountMinor.isAcceptableOrUnknown(
              data['base_amount_minor']!, _baseAmountMinorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalExpenseItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalExpenseItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      expenseId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}expense_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      amountMinor: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_minor'])!,
      categoryFk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_fk']),
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      baseAmountMinor: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}base_amount_minor']),
    );
  }

  @override
  $LocalExpenseItemsTable createAlias(String alias) {
    return $LocalExpenseItemsTable(attachedDatabase, alias);
  }
}

class LocalExpenseItem extends DataClass
    implements Insertable<LocalExpenseItem> {
  final String id;
  final String expenseId;
  final String name;

  /// An item: its amount including its share of tax, tip and discount.
  /// An adjustment row: the personal part of that adjustment (signed: a
  /// discount is negative).
  final int amountMinor;
  final String? categoryFk;
  final int position;

  /// v52. 'item', or the adjustment kind (tax, tip, service, discount) for
  /// the personal part of an adjustment line; [id] is then that line's id.
  /// Kept so editing the bill rebuilds exactly what was saved.
  final String kind;

  /// v52. An item's amount as entered, before tax, tip and discount.
  final int? baseAmountMinor;
  const LocalExpenseItem(
      {required this.id,
      required this.expenseId,
      required this.name,
      required this.amountMinor,
      this.categoryFk,
      required this.position,
      required this.kind,
      this.baseAmountMinor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['expense_id'] = Variable<String>(expenseId);
    map['name'] = Variable<String>(name);
    map['amount_minor'] = Variable<int>(amountMinor);
    if (!nullToAbsent || categoryFk != null) {
      map['category_fk'] = Variable<String>(categoryFk);
    }
    map['position'] = Variable<int>(position);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || baseAmountMinor != null) {
      map['base_amount_minor'] = Variable<int>(baseAmountMinor);
    }
    return map;
  }

  LocalExpenseItemsCompanion toCompanion(bool nullToAbsent) {
    return LocalExpenseItemsCompanion(
      id: Value(id),
      expenseId: Value(expenseId),
      name: Value(name),
      amountMinor: Value(amountMinor),
      categoryFk: categoryFk == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryFk),
      position: Value(position),
      kind: Value(kind),
      baseAmountMinor: baseAmountMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(baseAmountMinor),
    );
  }

  factory LocalExpenseItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalExpenseItem(
      id: serializer.fromJson<String>(json['id']),
      expenseId: serializer.fromJson<String>(json['expenseId']),
      name: serializer.fromJson<String>(json['name']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      categoryFk: serializer.fromJson<String?>(json['categoryFk']),
      position: serializer.fromJson<int>(json['position']),
      kind: serializer.fromJson<String>(json['kind']),
      baseAmountMinor: serializer.fromJson<int?>(json['baseAmountMinor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'expenseId': serializer.toJson<String>(expenseId),
      'name': serializer.toJson<String>(name),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'categoryFk': serializer.toJson<String?>(categoryFk),
      'position': serializer.toJson<int>(position),
      'kind': serializer.toJson<String>(kind),
      'baseAmountMinor': serializer.toJson<int?>(baseAmountMinor),
    };
  }

  LocalExpenseItem copyWith(
          {String? id,
          String? expenseId,
          String? name,
          int? amountMinor,
          Value<String?> categoryFk = const Value.absent(),
          int? position,
          String? kind,
          Value<int?> baseAmountMinor = const Value.absent()}) =>
      LocalExpenseItem(
        id: id ?? this.id,
        expenseId: expenseId ?? this.expenseId,
        name: name ?? this.name,
        amountMinor: amountMinor ?? this.amountMinor,
        categoryFk: categoryFk.present ? categoryFk.value : this.categoryFk,
        position: position ?? this.position,
        kind: kind ?? this.kind,
        baseAmountMinor: baseAmountMinor.present
            ? baseAmountMinor.value
            : this.baseAmountMinor,
      );
  LocalExpenseItem copyWithCompanion(LocalExpenseItemsCompanion data) {
    return LocalExpenseItem(
      id: data.id.present ? data.id.value : this.id,
      expenseId: data.expenseId.present ? data.expenseId.value : this.expenseId,
      name: data.name.present ? data.name.value : this.name,
      amountMinor:
          data.amountMinor.present ? data.amountMinor.value : this.amountMinor,
      categoryFk:
          data.categoryFk.present ? data.categoryFk.value : this.categoryFk,
      position: data.position.present ? data.position.value : this.position,
      kind: data.kind.present ? data.kind.value : this.kind,
      baseAmountMinor: data.baseAmountMinor.present
          ? data.baseAmountMinor.value
          : this.baseAmountMinor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalExpenseItem(')
          ..write('id: $id, ')
          ..write('expenseId: $expenseId, ')
          ..write('name: $name, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('categoryFk: $categoryFk, ')
          ..write('position: $position, ')
          ..write('kind: $kind, ')
          ..write('baseAmountMinor: $baseAmountMinor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, expenseId, name, amountMinor, categoryFk,
      position, kind, baseAmountMinor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalExpenseItem &&
          other.id == this.id &&
          other.expenseId == this.expenseId &&
          other.name == this.name &&
          other.amountMinor == this.amountMinor &&
          other.categoryFk == this.categoryFk &&
          other.position == this.position &&
          other.kind == this.kind &&
          other.baseAmountMinor == this.baseAmountMinor);
}

class LocalExpenseItemsCompanion extends UpdateCompanion<LocalExpenseItem> {
  final Value<String> id;
  final Value<String> expenseId;
  final Value<String> name;
  final Value<int> amountMinor;
  final Value<String?> categoryFk;
  final Value<int> position;
  final Value<String> kind;
  final Value<int?> baseAmountMinor;
  final Value<int> rowid;
  const LocalExpenseItemsCompanion({
    this.id = const Value.absent(),
    this.expenseId = const Value.absent(),
    this.name = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.categoryFk = const Value.absent(),
    this.position = const Value.absent(),
    this.kind = const Value.absent(),
    this.baseAmountMinor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalExpenseItemsCompanion.insert({
    required String id,
    required String expenseId,
    required String name,
    required int amountMinor,
    this.categoryFk = const Value.absent(),
    required int position,
    this.kind = const Value.absent(),
    this.baseAmountMinor = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        expenseId = Value(expenseId),
        name = Value(name),
        amountMinor = Value(amountMinor),
        position = Value(position);
  static Insertable<LocalExpenseItem> custom({
    Expression<String>? id,
    Expression<String>? expenseId,
    Expression<String>? name,
    Expression<int>? amountMinor,
    Expression<String>? categoryFk,
    Expression<int>? position,
    Expression<String>? kind,
    Expression<int>? baseAmountMinor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expenseId != null) 'expense_id': expenseId,
      if (name != null) 'name': name,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (categoryFk != null) 'category_fk': categoryFk,
      if (position != null) 'position': position,
      if (kind != null) 'kind': kind,
      if (baseAmountMinor != null) 'base_amount_minor': baseAmountMinor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalExpenseItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? expenseId,
      Value<String>? name,
      Value<int>? amountMinor,
      Value<String?>? categoryFk,
      Value<int>? position,
      Value<String>? kind,
      Value<int?>? baseAmountMinor,
      Value<int>? rowid}) {
    return LocalExpenseItemsCompanion(
      id: id ?? this.id,
      expenseId: expenseId ?? this.expenseId,
      name: name ?? this.name,
      amountMinor: amountMinor ?? this.amountMinor,
      categoryFk: categoryFk ?? this.categoryFk,
      position: position ?? this.position,
      kind: kind ?? this.kind,
      baseAmountMinor: baseAmountMinor ?? this.baseAmountMinor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (expenseId.present) {
      map['expense_id'] = Variable<String>(expenseId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (categoryFk.present) {
      map['category_fk'] = Variable<String>(categoryFk.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (baseAmountMinor.present) {
      map['base_amount_minor'] = Variable<int>(baseAmountMinor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalExpenseItemsCompanion(')
          ..write('id: $id, ')
          ..write('expenseId: $expenseId, ')
          ..write('name: $name, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('categoryFk: $categoryFk, ')
          ..write('position: $position, ')
          ..write('kind: $kind, ')
          ..write('baseAmountMinor: $baseAmountMinor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$FinanceDatabase extends GeneratedDatabase {
  _$FinanceDatabase(QueryExecutor e) : super(e);
  $FinanceDatabaseManager get managers => $FinanceDatabaseManager(this);
  late final $WalletsTable wallets = $WalletsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $ObjectivesTable objectives = $ObjectivesTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $BudgetsTable budgets = $BudgetsTable(this);
  late final $CategoryBudgetLimitsTable categoryBudgetLimits =
      $CategoryBudgetLimitsTable(this);
  late final $AssociatedTitlesTable associatedTitles =
      $AssociatedTitlesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $ScannerTemplatesTable scannerTemplates =
      $ScannerTemplatesTable(this);
  late final $DeleteLogsTable deleteLogs = $DeleteLogsTable(this);
  late final $SmsRulesTable smsRules = $SmsRulesTable(this);
  late final $SmsProcessedTable smsProcessed = $SmsProcessedTable(this);
  late final $GroupsTable groups = $GroupsTable(this);
  late final $GroupMembersTable groupMembers = $GroupMembersTable(this);
  late final $SharedExpensesTable sharedExpenses = $SharedExpensesTable(this);
  late final $SyncLogsTable syncLogs = $SyncLogsTable(this);
  late final $CloudGroupsTable cloudGroups = $CloudGroupsTable(this);
  late final $CloudGroupMembersTable cloudGroupMembers =
      $CloudGroupMembersTable(this);
  late final $CloudExpensesTable cloudExpenses = $CloudExpensesTable(this);
  late final $CloudExpensePayersTable cloudExpensePayers =
      $CloudExpensePayersTable(this);
  late final $CloudExpenseSharesTable cloudExpenseShares =
      $CloudExpenseSharesTable(this);
  late final $CloudExpenseItemsTable cloudExpenseItems =
      $CloudExpenseItemsTable(this);
  late final $CloudSettlementsTable cloudSettlements =
      $CloudSettlementsTable(this);
  late final $CloudActivityTable cloudActivity = $CloudActivityTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final $SharedCategoryMapTable sharedCategoryMap =
      $SharedCategoryMapTable(this);
  late final $SharedLedgerLinksTable sharedLedgerLinks =
      $SharedLedgerLinksTable(this);
  late final $LocalExpenseItemsTable localExpenseItems =
      $LocalExpenseItemsTable(this);
  late final Index cloudGroupMembersGroup = Index('cloud_group_members_group',
      'CREATE INDEX cloud_group_members_group ON cloud_group_members (group_id)');
  late final Index cloudExpensesGroupSpent = Index('cloud_expenses_group_spent',
      'CREATE INDEX cloud_expenses_group_spent ON cloud_expenses (group_id, spent_at)');
  late final Index cloudExpenseSharesMember = Index(
      'cloud_expense_shares_member',
      'CREATE INDEX cloud_expense_shares_member ON cloud_expense_shares (member_id)');
  late final Index cloudExpenseItemsExpense = Index(
      'cloud_expense_items_expense',
      'CREATE INDEX cloud_expense_items_expense ON cloud_expense_items (expense_id)');
  late final Index cloudSettlementsGroup = Index('cloud_settlements_group',
      'CREATE INDEX cloud_settlements_group ON cloud_settlements (group_id)');
  late final Index cloudActivityGroup = Index('cloud_activity_group',
      'CREATE INDEX cloud_activity_group ON cloud_activity (group_id, id)');
  late final Index syncOutboxStatusNext = Index('sync_outbox_status_next',
      'CREATE INDEX sync_outbox_status_next ON sync_outbox (status, next_attempt_at)');
  late final Index sharedLedgerLinksSource = Index('shared_ledger_links_source',
      'CREATE INDEX shared_ledger_links_source ON shared_ledger_links (source_type, source_id)');
  late final Index localExpenseItemsExpense = Index(
      'local_expense_items_expense',
      'CREATE INDEX local_expense_items_expense ON local_expense_items (expense_id)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        wallets,
        categories,
        objectives,
        transactions,
        budgets,
        categoryBudgetLimits,
        associatedTitles,
        appSettings,
        scannerTemplates,
        deleteLogs,
        smsRules,
        smsProcessed,
        groups,
        groupMembers,
        sharedExpenses,
        syncLogs,
        cloudGroups,
        cloudGroupMembers,
        cloudExpenses,
        cloudExpensePayers,
        cloudExpenseShares,
        cloudExpenseItems,
        cloudSettlements,
        cloudActivity,
        syncOutbox,
        syncState,
        sharedCategoryMap,
        sharedLedgerLinks,
        localExpenseItems,
        cloudGroupMembersGroup,
        cloudExpensesGroupSpent,
        cloudExpenseSharesMember,
        cloudExpenseItemsExpense,
        cloudSettlementsGroup,
        cloudActivityGroup,
        syncOutboxStatusNext,
        sharedLedgerLinksSource,
        localExpenseItemsExpense
      ];
}

typedef $$WalletsTableCreateCompanionBuilder = WalletsCompanion Function({
  Value<String> walletPk,
  required String name,
  Value<String?> colour,
  Value<String?> iconName,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  required int order,
  Value<String?> currency,
  Value<String?> currencyFormat,
  Value<int> decimals,
  Value<List<HomePageWidgetDisplay>?> homePageWidgetDisplay,
  Value<int> rowid,
});
typedef $$WalletsTableUpdateCompanionBuilder = WalletsCompanion Function({
  Value<String> walletPk,
  Value<String> name,
  Value<String?> colour,
  Value<String?> iconName,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  Value<int> order,
  Value<String?> currency,
  Value<String?> currencyFormat,
  Value<int> decimals,
  Value<List<HomePageWidgetDisplay>?> homePageWidgetDisplay,
  Value<int> rowid,
});

final class $$WalletsTableReferences extends BaseReferences<_$FinanceDatabase,
    $WalletsTable, TransactionWallet> {
  $$WalletsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ObjectivesTable, List<Objective>>
      _objectivesRefsTable(_$FinanceDatabase db) =>
          MultiTypedResultKey.fromTable(db.objectives,
              aliasName: $_aliasNameGenerator(
                  db.wallets.walletPk, db.objectives.walletFk));

  $$ObjectivesTableProcessedTableManager get objectivesRefs {
    final manager = $$ObjectivesTableTableManager($_db, $_db.objectives)
        .filter((f) => f.walletFk.walletPk($_item.walletPk));

    final cache = $_typedResult.readTableOrNull(_objectivesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$TransactionsTable, List<Transaction>>
      _transactionsRefsTable(_$FinanceDatabase db) =>
          MultiTypedResultKey.fromTable(db.transactions,
              aliasName: $_aliasNameGenerator(
                  db.wallets.walletPk, db.transactions.walletFk));

  $$TransactionsTableProcessedTableManager get transactionsRefs {
    final manager = $$TransactionsTableTableManager($_db, $_db.transactions)
        .filter((f) => f.walletFk.walletPk($_item.walletPk));

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BudgetsTable, List<Budget>> _budgetsRefsTable(
          _$FinanceDatabase db) =>
      MultiTypedResultKey.fromTable(db.budgets,
          aliasName:
              $_aliasNameGenerator(db.wallets.walletPk, db.budgets.walletFk));

  $$BudgetsTableProcessedTableManager get budgetsRefs {
    final manager = $$BudgetsTableTableManager($_db, $_db.budgets)
        .filter((f) => f.walletFk.walletPk($_item.walletPk));

    final cache = $_typedResult.readTableOrNull(_budgetsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CategoryBudgetLimitsTable,
      List<CategoryBudgetLimit>> _categoryBudgetLimitsRefsTable(
          _$FinanceDatabase db) =>
      MultiTypedResultKey.fromTable(db.categoryBudgetLimits,
          aliasName: $_aliasNameGenerator(
              db.wallets.walletPk, db.categoryBudgetLimits.walletFk));

  $$CategoryBudgetLimitsTableProcessedTableManager
      get categoryBudgetLimitsRefs {
    final manager =
        $$CategoryBudgetLimitsTableTableManager($_db, $_db.categoryBudgetLimits)
            .filter((f) => f.walletFk.walletPk($_item.walletPk));

    final cache =
        $_typedResult.readTableOrNull(_categoryBudgetLimitsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ScannerTemplatesTable, List<ScannerTemplate>>
      _scannerTemplatesRefsTable(_$FinanceDatabase db) =>
          MultiTypedResultKey.fromTable(db.scannerTemplates,
              aliasName: $_aliasNameGenerator(
                  db.wallets.walletPk, db.scannerTemplates.walletFk));

  $$ScannerTemplatesTableProcessedTableManager get scannerTemplatesRefs {
    final manager =
        $$ScannerTemplatesTableTableManager($_db, $_db.scannerTemplates)
            .filter((f) => f.walletFk.walletPk($_item.walletPk));

    final cache =
        $_typedResult.readTableOrNull(_scannerTemplatesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$WalletsTableFilterComposer
    extends Composer<_$FinanceDatabase, $WalletsTable> {
  $$WalletsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get walletPk => $composableBuilder(
      column: $table.walletPk, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get colour => $composableBuilder(
      column: $table.colour, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconName => $composableBuilder(
      column: $table.iconName, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currencyFormat => $composableBuilder(
      column: $table.currencyFormat,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get decimals => $composableBuilder(
      column: $table.decimals, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<HomePageWidgetDisplay>?,
          List<HomePageWidgetDisplay>, String>
      get homePageWidgetDisplay => $composableBuilder(
          column: $table.homePageWidgetDisplay,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  Expression<bool> objectivesRefs(
      Expression<bool> Function($$ObjectivesTableFilterComposer f) f) {
    final $$ObjectivesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletPk,
        referencedTable: $db.objectives,
        getReferencedColumn: (t) => t.walletFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ObjectivesTableFilterComposer(
              $db: $db,
              $table: $db.objectives,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> transactionsRefs(
      Expression<bool> Function($$TransactionsTableFilterComposer f) f) {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletPk,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.walletFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableFilterComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> budgetsRefs(
      Expression<bool> Function($$BudgetsTableFilterComposer f) f) {
    final $$BudgetsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletPk,
        referencedTable: $db.budgets,
        getReferencedColumn: (t) => t.walletFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BudgetsTableFilterComposer(
              $db: $db,
              $table: $db.budgets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> categoryBudgetLimitsRefs(
      Expression<bool> Function($$CategoryBudgetLimitsTableFilterComposer f)
          f) {
    final $$CategoryBudgetLimitsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletPk,
        referencedTable: $db.categoryBudgetLimits,
        getReferencedColumn: (t) => t.walletFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoryBudgetLimitsTableFilterComposer(
              $db: $db,
              $table: $db.categoryBudgetLimits,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> scannerTemplatesRefs(
      Expression<bool> Function($$ScannerTemplatesTableFilterComposer f) f) {
    final $$ScannerTemplatesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletPk,
        referencedTable: $db.scannerTemplates,
        getReferencedColumn: (t) => t.walletFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ScannerTemplatesTableFilterComposer(
              $db: $db,
              $table: $db.scannerTemplates,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$WalletsTableOrderingComposer
    extends Composer<_$FinanceDatabase, $WalletsTable> {
  $$WalletsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get walletPk => $composableBuilder(
      column: $table.walletPk, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get colour => $composableBuilder(
      column: $table.colour, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconName => $composableBuilder(
      column: $table.iconName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currencyFormat => $composableBuilder(
      column: $table.currencyFormat,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get decimals => $composableBuilder(
      column: $table.decimals, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get homePageWidgetDisplay => $composableBuilder(
      column: $table.homePageWidgetDisplay,
      builder: (column) => ColumnOrderings(column));
}

class $$WalletsTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $WalletsTable> {
  $$WalletsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get walletPk =>
      $composableBuilder(column: $table.walletPk, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<String> get iconName =>
      $composableBuilder(column: $table.iconName, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => column);

  GeneratedColumn<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified, builder: (column) => column);

  GeneratedColumn<int> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get currencyFormat => $composableBuilder(
      column: $table.currencyFormat, builder: (column) => column);

  GeneratedColumn<int> get decimals =>
      $composableBuilder(column: $table.decimals, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<HomePageWidgetDisplay>?, String>
      get homePageWidgetDisplay => $composableBuilder(
          column: $table.homePageWidgetDisplay, builder: (column) => column);

  Expression<T> objectivesRefs<T extends Object>(
      Expression<T> Function($$ObjectivesTableAnnotationComposer a) f) {
    final $$ObjectivesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletPk,
        referencedTable: $db.objectives,
        getReferencedColumn: (t) => t.walletFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ObjectivesTableAnnotationComposer(
              $db: $db,
              $table: $db.objectives,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> transactionsRefs<T extends Object>(
      Expression<T> Function($$TransactionsTableAnnotationComposer a) f) {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletPk,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.walletFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableAnnotationComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> budgetsRefs<T extends Object>(
      Expression<T> Function($$BudgetsTableAnnotationComposer a) f) {
    final $$BudgetsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletPk,
        referencedTable: $db.budgets,
        getReferencedColumn: (t) => t.walletFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BudgetsTableAnnotationComposer(
              $db: $db,
              $table: $db.budgets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> categoryBudgetLimitsRefs<T extends Object>(
      Expression<T> Function($$CategoryBudgetLimitsTableAnnotationComposer a)
          f) {
    final $$CategoryBudgetLimitsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.walletPk,
            referencedTable: $db.categoryBudgetLimits,
            getReferencedColumn: (t) => t.walletFk,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$CategoryBudgetLimitsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.categoryBudgetLimits,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> scannerTemplatesRefs<T extends Object>(
      Expression<T> Function($$ScannerTemplatesTableAnnotationComposer a) f) {
    final $$ScannerTemplatesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletPk,
        referencedTable: $db.scannerTemplates,
        getReferencedColumn: (t) => t.walletFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ScannerTemplatesTableAnnotationComposer(
              $db: $db,
              $table: $db.scannerTemplates,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$WalletsTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $WalletsTable,
    TransactionWallet,
    $$WalletsTableFilterComposer,
    $$WalletsTableOrderingComposer,
    $$WalletsTableAnnotationComposer,
    $$WalletsTableCreateCompanionBuilder,
    $$WalletsTableUpdateCompanionBuilder,
    (TransactionWallet, $$WalletsTableReferences),
    TransactionWallet,
    PrefetchHooks Function(
        {bool objectivesRefs,
        bool transactionsRefs,
        bool budgetsRefs,
        bool categoryBudgetLimitsRefs,
        bool scannerTemplatesRefs})> {
  $$WalletsTableTableManager(_$FinanceDatabase db, $WalletsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WalletsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WalletsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WalletsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> walletPk = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> colour = const Value.absent(),
            Value<String?> iconName = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<int> order = const Value.absent(),
            Value<String?> currency = const Value.absent(),
            Value<String?> currencyFormat = const Value.absent(),
            Value<int> decimals = const Value.absent(),
            Value<List<HomePageWidgetDisplay>?> homePageWidgetDisplay =
                const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WalletsCompanion(
            walletPk: walletPk,
            name: name,
            colour: colour,
            iconName: iconName,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            order: order,
            currency: currency,
            currencyFormat: currencyFormat,
            decimals: decimals,
            homePageWidgetDisplay: homePageWidgetDisplay,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> walletPk = const Value.absent(),
            required String name,
            Value<String?> colour = const Value.absent(),
            Value<String?> iconName = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            required int order,
            Value<String?> currency = const Value.absent(),
            Value<String?> currencyFormat = const Value.absent(),
            Value<int> decimals = const Value.absent(),
            Value<List<HomePageWidgetDisplay>?> homePageWidgetDisplay =
                const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WalletsCompanion.insert(
            walletPk: walletPk,
            name: name,
            colour: colour,
            iconName: iconName,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            order: order,
            currency: currency,
            currencyFormat: currencyFormat,
            decimals: decimals,
            homePageWidgetDisplay: homePageWidgetDisplay,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$WalletsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {objectivesRefs = false,
              transactionsRefs = false,
              budgetsRefs = false,
              categoryBudgetLimitsRefs = false,
              scannerTemplatesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (objectivesRefs) db.objectives,
                if (transactionsRefs) db.transactions,
                if (budgetsRefs) db.budgets,
                if (categoryBudgetLimitsRefs) db.categoryBudgetLimits,
                if (scannerTemplatesRefs) db.scannerTemplates
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (objectivesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$WalletsTableReferences._objectivesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$WalletsTableReferences(db, table, p0)
                                .objectivesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.walletFk == item.walletPk),
                        typedResults: items),
                  if (transactionsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$WalletsTableReferences._transactionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$WalletsTableReferences(db, table, p0)
                                .transactionsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.walletFk == item.walletPk),
                        typedResults: items),
                  if (budgetsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$WalletsTableReferences._budgetsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$WalletsTableReferences(db, table, p0).budgetsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.walletFk == item.walletPk),
                        typedResults: items),
                  if (categoryBudgetLimitsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$WalletsTableReferences
                            ._categoryBudgetLimitsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$WalletsTableReferences(db, table, p0)
                                .categoryBudgetLimitsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.walletFk == item.walletPk),
                        typedResults: items),
                  if (scannerTemplatesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$WalletsTableReferences
                            ._scannerTemplatesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$WalletsTableReferences(db, table, p0)
                                .scannerTemplatesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.walletFk == item.walletPk),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$WalletsTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $WalletsTable,
    TransactionWallet,
    $$WalletsTableFilterComposer,
    $$WalletsTableOrderingComposer,
    $$WalletsTableAnnotationComposer,
    $$WalletsTableCreateCompanionBuilder,
    $$WalletsTableUpdateCompanionBuilder,
    (TransactionWallet, $$WalletsTableReferences),
    TransactionWallet,
    PrefetchHooks Function(
        {bool objectivesRefs,
        bool transactionsRefs,
        bool budgetsRefs,
        bool categoryBudgetLimitsRefs,
        bool scannerTemplatesRefs})>;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  Value<String> categoryPk,
  required String name,
  Value<String?> colour,
  Value<String?> iconName,
  Value<String?> emojiIconName,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  required int order,
  Value<bool> income,
  Value<MethodAdded?> methodAdded,
  Value<String?> mainCategoryPk,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> categoryPk,
  Value<String> name,
  Value<String?> colour,
  Value<String?> iconName,
  Value<String?> emojiIconName,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  Value<int> order,
  Value<bool> income,
  Value<MethodAdded?> methodAdded,
  Value<String?> mainCategoryPk,
  Value<int> rowid,
});

final class $$CategoriesTableReferences extends BaseReferences<
    _$FinanceDatabase, $CategoriesTable, TransactionCategory> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _mainCategoryPkTable(_$FinanceDatabase db) =>
      db.categories.createAlias($_aliasNameGenerator(
          db.categories.mainCategoryPk, db.categories.categoryPk));

  $$CategoriesTableProcessedTableManager? get mainCategoryPk {
    if ($_item.mainCategoryPk == null) return null;
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.categoryPk($_item.mainCategoryPk!));
    final item = $_typedResult.readTableOrNull(_mainCategoryPkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$CategoryBudgetLimitsTable,
      List<CategoryBudgetLimit>> _categoryBudgetLimitsRefsTable(
          _$FinanceDatabase db) =>
      MultiTypedResultKey.fromTable(db.categoryBudgetLimits,
          aliasName: $_aliasNameGenerator(
              db.categories.categoryPk, db.categoryBudgetLimits.categoryFk));

  $$CategoryBudgetLimitsTableProcessedTableManager
      get categoryBudgetLimitsRefs {
    final manager =
        $$CategoryBudgetLimitsTableTableManager($_db, $_db.categoryBudgetLimits)
            .filter((f) => f.categoryFk.categoryPk($_item.categoryPk));

    final cache =
        $_typedResult.readTableOrNull(_categoryBudgetLimitsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AssociatedTitlesTable,
      List<TransactionAssociatedTitle>> _associatedTitlesRefsTable(
          _$FinanceDatabase db) =>
      MultiTypedResultKey.fromTable(db.associatedTitles,
          aliasName: $_aliasNameGenerator(
              db.categories.categoryPk, db.associatedTitles.categoryFk));

  $$AssociatedTitlesTableProcessedTableManager get associatedTitlesRefs {
    final manager =
        $$AssociatedTitlesTableTableManager($_db, $_db.associatedTitles)
            .filter((f) => f.categoryFk.categoryPk($_item.categoryPk));

    final cache =
        $_typedResult.readTableOrNull(_associatedTitlesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ScannerTemplatesTable, List<ScannerTemplate>>
      _scannerTemplatesRefsTable(_$FinanceDatabase db) =>
          MultiTypedResultKey.fromTable(db.scannerTemplates,
              aliasName: $_aliasNameGenerator(db.categories.categoryPk,
                  db.scannerTemplates.defaultCategoryFk));

  $$ScannerTemplatesTableProcessedTableManager get scannerTemplatesRefs {
    final manager =
        $$ScannerTemplatesTableTableManager($_db, $_db.scannerTemplates)
            .filter((f) => f.defaultCategoryFk.categoryPk($_item.categoryPk));

    final cache =
        $_typedResult.readTableOrNull(_scannerTemplatesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SharedCategoryMapTable,
      List<SharedCategoryMapping>> _sharedCategoryMapRefsTable(
          _$FinanceDatabase db) =>
      MultiTypedResultKey.fromTable(db.sharedCategoryMap,
          aliasName: $_aliasNameGenerator(
              db.categories.categoryPk, db.sharedCategoryMap.localCategoryPk));

  $$SharedCategoryMapTableProcessedTableManager get sharedCategoryMapRefs {
    final manager =
        $$SharedCategoryMapTableTableManager($_db, $_db.sharedCategoryMap)
            .filter((f) => f.localCategoryPk.categoryPk($_item.categoryPk));

    final cache =
        $_typedResult.readTableOrNull(_sharedCategoryMapRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$FinanceDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get categoryPk => $composableBuilder(
      column: $table.categoryPk, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get colour => $composableBuilder(
      column: $table.colour, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconName => $composableBuilder(
      column: $table.iconName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get emojiIconName => $composableBuilder(
      column: $table.emojiIconName, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get income => $composableBuilder(
      column: $table.income, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<MethodAdded?, MethodAdded, int>
      get methodAdded => $composableBuilder(
          column: $table.methodAdded,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  $$CategoriesTableFilterComposer get mainCategoryPk {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.mainCategoryPk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> categoryBudgetLimitsRefs(
      Expression<bool> Function($$CategoryBudgetLimitsTableFilterComposer f)
          f) {
    final $$CategoryBudgetLimitsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryPk,
        referencedTable: $db.categoryBudgetLimits,
        getReferencedColumn: (t) => t.categoryFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoryBudgetLimitsTableFilterComposer(
              $db: $db,
              $table: $db.categoryBudgetLimits,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> associatedTitlesRefs(
      Expression<bool> Function($$AssociatedTitlesTableFilterComposer f) f) {
    final $$AssociatedTitlesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryPk,
        referencedTable: $db.associatedTitles,
        getReferencedColumn: (t) => t.categoryFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AssociatedTitlesTableFilterComposer(
              $db: $db,
              $table: $db.associatedTitles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> scannerTemplatesRefs(
      Expression<bool> Function($$ScannerTemplatesTableFilterComposer f) f) {
    final $$ScannerTemplatesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryPk,
        referencedTable: $db.scannerTemplates,
        getReferencedColumn: (t) => t.defaultCategoryFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ScannerTemplatesTableFilterComposer(
              $db: $db,
              $table: $db.scannerTemplates,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> sharedCategoryMapRefs(
      Expression<bool> Function($$SharedCategoryMapTableFilterComposer f) f) {
    final $$SharedCategoryMapTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryPk,
        referencedTable: $db.sharedCategoryMap,
        getReferencedColumn: (t) => t.localCategoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SharedCategoryMapTableFilterComposer(
              $db: $db,
              $table: $db.sharedCategoryMap,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$FinanceDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get categoryPk => $composableBuilder(
      column: $table.categoryPk, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get colour => $composableBuilder(
      column: $table.colour, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconName => $composableBuilder(
      column: $table.iconName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get emojiIconName => $composableBuilder(
      column: $table.emojiIconName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get income => $composableBuilder(
      column: $table.income, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get methodAdded => $composableBuilder(
      column: $table.methodAdded, builder: (column) => ColumnOrderings(column));

  $$CategoriesTableOrderingComposer get mainCategoryPk {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.mainCategoryPk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get categoryPk => $composableBuilder(
      column: $table.categoryPk, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<String> get iconName =>
      $composableBuilder(column: $table.iconName, builder: (column) => column);

  GeneratedColumn<String> get emojiIconName => $composableBuilder(
      column: $table.emojiIconName, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => column);

  GeneratedColumn<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified, builder: (column) => column);

  GeneratedColumn<int> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);

  GeneratedColumn<bool> get income =>
      $composableBuilder(column: $table.income, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MethodAdded?, int> get methodAdded =>
      $composableBuilder(
          column: $table.methodAdded, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get mainCategoryPk {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.mainCategoryPk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> categoryBudgetLimitsRefs<T extends Object>(
      Expression<T> Function($$CategoryBudgetLimitsTableAnnotationComposer a)
          f) {
    final $$CategoryBudgetLimitsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.categoryPk,
            referencedTable: $db.categoryBudgetLimits,
            getReferencedColumn: (t) => t.categoryFk,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$CategoryBudgetLimitsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.categoryBudgetLimits,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> associatedTitlesRefs<T extends Object>(
      Expression<T> Function($$AssociatedTitlesTableAnnotationComposer a) f) {
    final $$AssociatedTitlesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryPk,
        referencedTable: $db.associatedTitles,
        getReferencedColumn: (t) => t.categoryFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AssociatedTitlesTableAnnotationComposer(
              $db: $db,
              $table: $db.associatedTitles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> scannerTemplatesRefs<T extends Object>(
      Expression<T> Function($$ScannerTemplatesTableAnnotationComposer a) f) {
    final $$ScannerTemplatesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryPk,
        referencedTable: $db.scannerTemplates,
        getReferencedColumn: (t) => t.defaultCategoryFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ScannerTemplatesTableAnnotationComposer(
              $db: $db,
              $table: $db.scannerTemplates,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> sharedCategoryMapRefs<T extends Object>(
      Expression<T> Function($$SharedCategoryMapTableAnnotationComposer a) f) {
    final $$SharedCategoryMapTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.categoryPk,
            referencedTable: $db.sharedCategoryMap,
            getReferencedColumn: (t) => t.localCategoryPk,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$SharedCategoryMapTableAnnotationComposer(
                  $db: $db,
                  $table: $db.sharedCategoryMap,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$CategoriesTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $CategoriesTable,
    TransactionCategory,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (TransactionCategory, $$CategoriesTableReferences),
    TransactionCategory,
    PrefetchHooks Function(
        {bool mainCategoryPk,
        bool categoryBudgetLimitsRefs,
        bool associatedTitlesRefs,
        bool scannerTemplatesRefs,
        bool sharedCategoryMapRefs})> {
  $$CategoriesTableTableManager(_$FinanceDatabase db, $CategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> categoryPk = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> colour = const Value.absent(),
            Value<String?> iconName = const Value.absent(),
            Value<String?> emojiIconName = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<int> order = const Value.absent(),
            Value<bool> income = const Value.absent(),
            Value<MethodAdded?> methodAdded = const Value.absent(),
            Value<String?> mainCategoryPk = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriesCompanion(
            categoryPk: categoryPk,
            name: name,
            colour: colour,
            iconName: iconName,
            emojiIconName: emojiIconName,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            order: order,
            income: income,
            methodAdded: methodAdded,
            mainCategoryPk: mainCategoryPk,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> categoryPk = const Value.absent(),
            required String name,
            Value<String?> colour = const Value.absent(),
            Value<String?> iconName = const Value.absent(),
            Value<String?> emojiIconName = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            required int order,
            Value<bool> income = const Value.absent(),
            Value<MethodAdded?> methodAdded = const Value.absent(),
            Value<String?> mainCategoryPk = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriesCompanion.insert(
            categoryPk: categoryPk,
            name: name,
            colour: colour,
            iconName: iconName,
            emojiIconName: emojiIconName,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            order: order,
            income: income,
            methodAdded: methodAdded,
            mainCategoryPk: mainCategoryPk,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CategoriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {mainCategoryPk = false,
              categoryBudgetLimitsRefs = false,
              associatedTitlesRefs = false,
              scannerTemplatesRefs = false,
              sharedCategoryMapRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (categoryBudgetLimitsRefs) db.categoryBudgetLimits,
                if (associatedTitlesRefs) db.associatedTitles,
                if (scannerTemplatesRefs) db.scannerTemplates,
                if (sharedCategoryMapRefs) db.sharedCategoryMap
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (mainCategoryPk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.mainCategoryPk,
                    referencedTable:
                        $$CategoriesTableReferences._mainCategoryPkTable(db),
                    referencedColumn: $$CategoriesTableReferences
                        ._mainCategoryPkTable(db)
                        .categoryPk,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (categoryBudgetLimitsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$CategoriesTableReferences
                            ._categoryBudgetLimitsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriesTableReferences(db, table, p0)
                                .categoryBudgetLimitsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryFk == item.categoryPk),
                        typedResults: items),
                  if (associatedTitlesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$CategoriesTableReferences
                            ._associatedTitlesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriesTableReferences(db, table, p0)
                                .associatedTitlesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryFk == item.categoryPk),
                        typedResults: items),
                  if (scannerTemplatesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$CategoriesTableReferences
                            ._scannerTemplatesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriesTableReferences(db, table, p0)
                                .scannerTemplatesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems.where(
                                (e) => e.defaultCategoryFk == item.categoryPk),
                        typedResults: items),
                  if (sharedCategoryMapRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$CategoriesTableReferences
                            ._sharedCategoryMapRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriesTableReferences(db, table, p0)
                                .sharedCategoryMapRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems.where(
                                (e) => e.localCategoryPk == item.categoryPk),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CategoriesTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $CategoriesTable,
    TransactionCategory,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (TransactionCategory, $$CategoriesTableReferences),
    TransactionCategory,
    PrefetchHooks Function(
        {bool mainCategoryPk,
        bool categoryBudgetLimitsRefs,
        bool associatedTitlesRefs,
        bool scannerTemplatesRefs,
        bool sharedCategoryMapRefs})>;
typedef $$ObjectivesTableCreateCompanionBuilder = ObjectivesCompanion Function({
  Value<String> objectivePk,
  Value<ObjectiveType> type,
  required String name,
  required double amount,
  required int order,
  Value<String?> colour,
  Value<DateTime> dateCreated,
  Value<DateTime?> endDate,
  Value<DateTime?> dateTimeModified,
  Value<String?> iconName,
  Value<String?> emojiIconName,
  Value<bool> income,
  Value<bool> pinned,
  Value<bool> archived,
  Value<String> walletFk,
  Value<int> rowid,
});
typedef $$ObjectivesTableUpdateCompanionBuilder = ObjectivesCompanion Function({
  Value<String> objectivePk,
  Value<ObjectiveType> type,
  Value<String> name,
  Value<double> amount,
  Value<int> order,
  Value<String?> colour,
  Value<DateTime> dateCreated,
  Value<DateTime?> endDate,
  Value<DateTime?> dateTimeModified,
  Value<String?> iconName,
  Value<String?> emojiIconName,
  Value<bool> income,
  Value<bool> pinned,
  Value<bool> archived,
  Value<String> walletFk,
  Value<int> rowid,
});

final class $$ObjectivesTableReferences
    extends BaseReferences<_$FinanceDatabase, $ObjectivesTable, Objective> {
  $$ObjectivesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WalletsTable _walletFkTable(_$FinanceDatabase db) =>
      db.wallets.createAlias(
          $_aliasNameGenerator(db.objectives.walletFk, db.wallets.walletPk));

  $$WalletsTableProcessedTableManager? get walletFk {
    if ($_item.walletFk == null) return null;
    final manager = $$WalletsTableTableManager($_db, $_db.wallets)
        .filter((f) => f.walletPk($_item.walletFk!));
    final item = $_typedResult.readTableOrNull(_walletFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ObjectivesTableFilterComposer
    extends Composer<_$FinanceDatabase, $ObjectivesTable> {
  $$ObjectivesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get objectivePk => $composableBuilder(
      column: $table.objectivePk, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<ObjectiveType, ObjectiveType, int> get type =>
      $composableBuilder(
          column: $table.type,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get colour => $composableBuilder(
      column: $table.colour, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconName => $composableBuilder(
      column: $table.iconName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get emojiIconName => $composableBuilder(
      column: $table.emojiIconName, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get income => $composableBuilder(
      column: $table.income, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get pinned => $composableBuilder(
      column: $table.pinned, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get archived => $composableBuilder(
      column: $table.archived, builder: (column) => ColumnFilters(column));

  $$WalletsTableFilterComposer get walletFk {
    final $$WalletsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableFilterComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ObjectivesTableOrderingComposer
    extends Composer<_$FinanceDatabase, $ObjectivesTable> {
  $$ObjectivesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get objectivePk => $composableBuilder(
      column: $table.objectivePk, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get colour => $composableBuilder(
      column: $table.colour, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconName => $composableBuilder(
      column: $table.iconName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get emojiIconName => $composableBuilder(
      column: $table.emojiIconName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get income => $composableBuilder(
      column: $table.income, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get pinned => $composableBuilder(
      column: $table.pinned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get archived => $composableBuilder(
      column: $table.archived, builder: (column) => ColumnOrderings(column));

  $$WalletsTableOrderingComposer get walletFk {
    final $$WalletsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableOrderingComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ObjectivesTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $ObjectivesTable> {
  $$ObjectivesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get objectivePk => $composableBuilder(
      column: $table.objectivePk, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ObjectiveType, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);

  GeneratedColumn<String> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified, builder: (column) => column);

  GeneratedColumn<String> get iconName =>
      $composableBuilder(column: $table.iconName, builder: (column) => column);

  GeneratedColumn<String> get emojiIconName => $composableBuilder(
      column: $table.emojiIconName, builder: (column) => column);

  GeneratedColumn<bool> get income =>
      $composableBuilder(column: $table.income, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  $$WalletsTableAnnotationComposer get walletFk {
    final $$WalletsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableAnnotationComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ObjectivesTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $ObjectivesTable,
    Objective,
    $$ObjectivesTableFilterComposer,
    $$ObjectivesTableOrderingComposer,
    $$ObjectivesTableAnnotationComposer,
    $$ObjectivesTableCreateCompanionBuilder,
    $$ObjectivesTableUpdateCompanionBuilder,
    (Objective, $$ObjectivesTableReferences),
    Objective,
    PrefetchHooks Function({bool walletFk})> {
  $$ObjectivesTableTableManager(_$FinanceDatabase db, $ObjectivesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObjectivesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObjectivesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ObjectivesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> objectivePk = const Value.absent(),
            Value<ObjectiveType> type = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<int> order = const Value.absent(),
            Value<String?> colour = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> endDate = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<String?> iconName = const Value.absent(),
            Value<String?> emojiIconName = const Value.absent(),
            Value<bool> income = const Value.absent(),
            Value<bool> pinned = const Value.absent(),
            Value<bool> archived = const Value.absent(),
            Value<String> walletFk = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ObjectivesCompanion(
            objectivePk: objectivePk,
            type: type,
            name: name,
            amount: amount,
            order: order,
            colour: colour,
            dateCreated: dateCreated,
            endDate: endDate,
            dateTimeModified: dateTimeModified,
            iconName: iconName,
            emojiIconName: emojiIconName,
            income: income,
            pinned: pinned,
            archived: archived,
            walletFk: walletFk,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> objectivePk = const Value.absent(),
            Value<ObjectiveType> type = const Value.absent(),
            required String name,
            required double amount,
            required int order,
            Value<String?> colour = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> endDate = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<String?> iconName = const Value.absent(),
            Value<String?> emojiIconName = const Value.absent(),
            Value<bool> income = const Value.absent(),
            Value<bool> pinned = const Value.absent(),
            Value<bool> archived = const Value.absent(),
            Value<String> walletFk = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ObjectivesCompanion.insert(
            objectivePk: objectivePk,
            type: type,
            name: name,
            amount: amount,
            order: order,
            colour: colour,
            dateCreated: dateCreated,
            endDate: endDate,
            dateTimeModified: dateTimeModified,
            iconName: iconName,
            emojiIconName: emojiIconName,
            income: income,
            pinned: pinned,
            archived: archived,
            walletFk: walletFk,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$ObjectivesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({walletFk = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (walletFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.walletFk,
                    referencedTable:
                        $$ObjectivesTableReferences._walletFkTable(db),
                    referencedColumn:
                        $$ObjectivesTableReferences._walletFkTable(db).walletPk,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ObjectivesTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $ObjectivesTable,
    Objective,
    $$ObjectivesTableFilterComposer,
    $$ObjectivesTableOrderingComposer,
    $$ObjectivesTableAnnotationComposer,
    $$ObjectivesTableCreateCompanionBuilder,
    $$ObjectivesTableUpdateCompanionBuilder,
    (Objective, $$ObjectivesTableReferences),
    Objective,
    PrefetchHooks Function({bool walletFk})>;
typedef $$TransactionsTableCreateCompanionBuilder = TransactionsCompanion
    Function({
  Value<String> transactionPk,
  Value<String?> pairedTransactionFk,
  required String name,
  required double amount,
  required String note,
  required String categoryFk,
  Value<String?> subCategoryFk,
  Value<String> walletFk,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  Value<DateTime?> originalDateDue,
  Value<bool> income,
  Value<int?> periodLength,
  Value<BudgetReoccurence?> reoccurrence,
  Value<DateTime?> endDate,
  Value<bool?> upcomingTransactionNotification,
  Value<TransactionSpecialType?> type,
  Value<bool> paid,
  Value<bool?> createdAnotherFutureTransaction,
  Value<bool> skipPaid,
  Value<MethodAdded?> methodAdded,
  Value<String?> transactionOwnerEmail,
  Value<String?> transactionOriginalOwnerEmail,
  Value<String?> sharedKey,
  Value<String?> sharedOldKey,
  Value<SharedStatus?> sharedStatus,
  Value<DateTime?> sharedDateUpdated,
  Value<String?> sharedReferenceBudgetPk,
  Value<String?> objectiveFk,
  Value<String?> objectiveLoanFk,
  Value<List<String>?> budgetFksExclude,
  Value<String?> itemsJson,
  Value<int> rowid,
});
typedef $$TransactionsTableUpdateCompanionBuilder = TransactionsCompanion
    Function({
  Value<String> transactionPk,
  Value<String?> pairedTransactionFk,
  Value<String> name,
  Value<double> amount,
  Value<String> note,
  Value<String> categoryFk,
  Value<String?> subCategoryFk,
  Value<String> walletFk,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  Value<DateTime?> originalDateDue,
  Value<bool> income,
  Value<int?> periodLength,
  Value<BudgetReoccurence?> reoccurrence,
  Value<DateTime?> endDate,
  Value<bool?> upcomingTransactionNotification,
  Value<TransactionSpecialType?> type,
  Value<bool> paid,
  Value<bool?> createdAnotherFutureTransaction,
  Value<bool> skipPaid,
  Value<MethodAdded?> methodAdded,
  Value<String?> transactionOwnerEmail,
  Value<String?> transactionOriginalOwnerEmail,
  Value<String?> sharedKey,
  Value<String?> sharedOldKey,
  Value<SharedStatus?> sharedStatus,
  Value<DateTime?> sharedDateUpdated,
  Value<String?> sharedReferenceBudgetPk,
  Value<String?> objectiveFk,
  Value<String?> objectiveLoanFk,
  Value<List<String>?> budgetFksExclude,
  Value<String?> itemsJson,
  Value<int> rowid,
});

final class $$TransactionsTableReferences
    extends BaseReferences<_$FinanceDatabase, $TransactionsTable, Transaction> {
  $$TransactionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TransactionsTable _pairedTransactionFkTable(_$FinanceDatabase db) =>
      db.transactions.createAlias($_aliasNameGenerator(
          db.transactions.pairedTransactionFk, db.transactions.transactionPk));

  $$TransactionsTableProcessedTableManager? get pairedTransactionFk {
    if ($_item.pairedTransactionFk == null) return null;
    final manager = $$TransactionsTableTableManager($_db, $_db.transactions)
        .filter((f) => f.transactionPk($_item.pairedTransactionFk!));
    final item = $_typedResult.readTableOrNull(_pairedTransactionFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CategoriesTable _categoryFkTable(_$FinanceDatabase db) =>
      db.categories.createAlias($_aliasNameGenerator(
          db.transactions.categoryFk, db.categories.categoryPk));

  $$CategoriesTableProcessedTableManager? get categoryFk {
    if ($_item.categoryFk == null) return null;
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.categoryPk($_item.categoryFk!));
    final item = $_typedResult.readTableOrNull(_categoryFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CategoriesTable _subCategoryFkTable(_$FinanceDatabase db) =>
      db.categories.createAlias($_aliasNameGenerator(
          db.transactions.subCategoryFk, db.categories.categoryPk));

  $$CategoriesTableProcessedTableManager? get subCategoryFk {
    if ($_item.subCategoryFk == null) return null;
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.categoryPk($_item.subCategoryFk!));
    final item = $_typedResult.readTableOrNull(_subCategoryFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $WalletsTable _walletFkTable(_$FinanceDatabase db) =>
      db.wallets.createAlias(
          $_aliasNameGenerator(db.transactions.walletFk, db.wallets.walletPk));

  $$WalletsTableProcessedTableManager? get walletFk {
    if ($_item.walletFk == null) return null;
    final manager = $$WalletsTableTableManager($_db, $_db.wallets)
        .filter((f) => f.walletPk($_item.walletFk!));
    final item = $_typedResult.readTableOrNull(_walletFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ObjectivesTable _objectiveFkTable(_$FinanceDatabase db) =>
      db.objectives.createAlias($_aliasNameGenerator(
          db.transactions.objectiveFk, db.objectives.objectivePk));

  $$ObjectivesTableProcessedTableManager? get objectiveFk {
    if ($_item.objectiveFk == null) return null;
    final manager = $$ObjectivesTableTableManager($_db, $_db.objectives)
        .filter((f) => f.objectivePk($_item.objectiveFk!));
    final item = $_typedResult.readTableOrNull(_objectiveFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ObjectivesTable _objectiveLoanFkTable(_$FinanceDatabase db) =>
      db.objectives.createAlias($_aliasNameGenerator(
          db.transactions.objectiveLoanFk, db.objectives.objectivePk));

  $$ObjectivesTableProcessedTableManager? get objectiveLoanFk {
    if ($_item.objectiveLoanFk == null) return null;
    final manager = $$ObjectivesTableTableManager($_db, $_db.objectives)
        .filter((f) => f.objectivePk($_item.objectiveLoanFk!));
    final item = $_typedResult.readTableOrNull(_objectiveLoanFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$SharedExpensesTable, List<SharedExpense>>
      _sharedExpensesRefsTable(_$FinanceDatabase db) =>
          MultiTypedResultKey.fromTable(db.sharedExpenses,
              aliasName: $_aliasNameGenerator(db.transactions.transactionPk,
                  db.sharedExpenses.transactionId));

  $$SharedExpensesTableProcessedTableManager get sharedExpensesRefs {
    final manager = $$SharedExpensesTableTableManager($_db, $_db.sharedExpenses)
        .filter((f) => f.transactionId.transactionPk($_item.transactionPk));

    final cache = $_typedResult.readTableOrNull(_sharedExpensesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SharedLedgerLinksTable, List<SharedLedgerLink>>
      _sharedLedgerLinksRefsTable(_$FinanceDatabase db) =>
          MultiTypedResultKey.fromTable(db.sharedLedgerLinks,
              aliasName: $_aliasNameGenerator(db.transactions.transactionPk,
                  db.sharedLedgerLinks.transactionPk));

  $$SharedLedgerLinksTableProcessedTableManager get sharedLedgerLinksRefs {
    final manager =
        $$SharedLedgerLinksTableTableManager($_db, $_db.sharedLedgerLinks)
            .filter((f) => f.transactionPk.transactionPk($_item.transactionPk));

    final cache =
        $_typedResult.readTableOrNull(_sharedLedgerLinksRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$TransactionsTableFilterComposer
    extends Composer<_$FinanceDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get transactionPk => $composableBuilder(
      column: $table.transactionPk, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get originalDateDue => $composableBuilder(
      column: $table.originalDateDue,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get income => $composableBuilder(
      column: $table.income, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get periodLength => $composableBuilder(
      column: $table.periodLength, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<BudgetReoccurence?, BudgetReoccurence, int>
      get reoccurrence => $composableBuilder(
          column: $table.reoccurrence,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get upcomingTransactionNotification => $composableBuilder(
      column: $table.upcomingTransactionNotification,
      builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<TransactionSpecialType?,
          TransactionSpecialType, int>
      get type => $composableBuilder(
          column: $table.type,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get paid => $composableBuilder(
      column: $table.paid, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get createdAnotherFutureTransaction => $composableBuilder(
      column: $table.createdAnotherFutureTransaction,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get skipPaid => $composableBuilder(
      column: $table.skipPaid, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<MethodAdded?, MethodAdded, int>
      get methodAdded => $composableBuilder(
          column: $table.methodAdded,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get transactionOwnerEmail => $composableBuilder(
      column: $table.transactionOwnerEmail,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transactionOriginalOwnerEmail => $composableBuilder(
      column: $table.transactionOriginalOwnerEmail,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharedKey => $composableBuilder(
      column: $table.sharedKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharedOldKey => $composableBuilder(
      column: $table.sharedOldKey, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SharedStatus?, SharedStatus, int>
      get sharedStatus => $composableBuilder(
          column: $table.sharedStatus,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get sharedDateUpdated => $composableBuilder(
      column: $table.sharedDateUpdated,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharedReferenceBudgetPk => $composableBuilder(
      column: $table.sharedReferenceBudgetPk,
      builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<String>?, List<String>, String>
      get budgetFksExclude => $composableBuilder(
          column: $table.budgetFksExclude,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get itemsJson => $composableBuilder(
      column: $table.itemsJson, builder: (column) => ColumnFilters(column));

  $$TransactionsTableFilterComposer get pairedTransactionFk {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.pairedTransactionFk,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.transactionPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableFilterComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryFk {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CategoriesTableFilterComposer get subCategoryFk {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.subCategoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$WalletsTableFilterComposer get walletFk {
    final $$WalletsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableFilterComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ObjectivesTableFilterComposer get objectiveFk {
    final $$ObjectivesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.objectiveFk,
        referencedTable: $db.objectives,
        getReferencedColumn: (t) => t.objectivePk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ObjectivesTableFilterComposer(
              $db: $db,
              $table: $db.objectives,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ObjectivesTableFilterComposer get objectiveLoanFk {
    final $$ObjectivesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.objectiveLoanFk,
        referencedTable: $db.objectives,
        getReferencedColumn: (t) => t.objectivePk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ObjectivesTableFilterComposer(
              $db: $db,
              $table: $db.objectives,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> sharedExpensesRefs(
      Expression<bool> Function($$SharedExpensesTableFilterComposer f) f) {
    final $$SharedExpensesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionPk,
        referencedTable: $db.sharedExpenses,
        getReferencedColumn: (t) => t.transactionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SharedExpensesTableFilterComposer(
              $db: $db,
              $table: $db.sharedExpenses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> sharedLedgerLinksRefs(
      Expression<bool> Function($$SharedLedgerLinksTableFilterComposer f) f) {
    final $$SharedLedgerLinksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionPk,
        referencedTable: $db.sharedLedgerLinks,
        getReferencedColumn: (t) => t.transactionPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SharedLedgerLinksTableFilterComposer(
              $db: $db,
              $table: $db.sharedLedgerLinks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$FinanceDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get transactionPk => $composableBuilder(
      column: $table.transactionPk,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get originalDateDue => $composableBuilder(
      column: $table.originalDateDue,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get income => $composableBuilder(
      column: $table.income, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get periodLength => $composableBuilder(
      column: $table.periodLength,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reoccurrence => $composableBuilder(
      column: $table.reoccurrence,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get upcomingTransactionNotification =>
      $composableBuilder(
          column: $table.upcomingTransactionNotification,
          builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get paid => $composableBuilder(
      column: $table.paid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get createdAnotherFutureTransaction =>
      $composableBuilder(
          column: $table.createdAnotherFutureTransaction,
          builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get skipPaid => $composableBuilder(
      column: $table.skipPaid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get methodAdded => $composableBuilder(
      column: $table.methodAdded, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transactionOwnerEmail => $composableBuilder(
      column: $table.transactionOwnerEmail,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transactionOriginalOwnerEmail =>
      $composableBuilder(
          column: $table.transactionOriginalOwnerEmail,
          builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedKey => $composableBuilder(
      column: $table.sharedKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedOldKey => $composableBuilder(
      column: $table.sharedOldKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sharedStatus => $composableBuilder(
      column: $table.sharedStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get sharedDateUpdated => $composableBuilder(
      column: $table.sharedDateUpdated,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedReferenceBudgetPk => $composableBuilder(
      column: $table.sharedReferenceBudgetPk,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get budgetFksExclude => $composableBuilder(
      column: $table.budgetFksExclude,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemsJson => $composableBuilder(
      column: $table.itemsJson, builder: (column) => ColumnOrderings(column));

  $$TransactionsTableOrderingComposer get pairedTransactionFk {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.pairedTransactionFk,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.transactionPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableOrderingComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryFk {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CategoriesTableOrderingComposer get subCategoryFk {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.subCategoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$WalletsTableOrderingComposer get walletFk {
    final $$WalletsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableOrderingComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ObjectivesTableOrderingComposer get objectiveFk {
    final $$ObjectivesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.objectiveFk,
        referencedTable: $db.objectives,
        getReferencedColumn: (t) => t.objectivePk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ObjectivesTableOrderingComposer(
              $db: $db,
              $table: $db.objectives,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ObjectivesTableOrderingComposer get objectiveLoanFk {
    final $$ObjectivesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.objectiveLoanFk,
        referencedTable: $db.objectives,
        getReferencedColumn: (t) => t.objectivePk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ObjectivesTableOrderingComposer(
              $db: $db,
              $table: $db.objectives,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get transactionPk => $composableBuilder(
      column: $table.transactionPk, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => column);

  GeneratedColumn<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified, builder: (column) => column);

  GeneratedColumn<DateTime> get originalDateDue => $composableBuilder(
      column: $table.originalDateDue, builder: (column) => column);

  GeneratedColumn<bool> get income =>
      $composableBuilder(column: $table.income, builder: (column) => column);

  GeneratedColumn<int> get periodLength => $composableBuilder(
      column: $table.periodLength, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BudgetReoccurence?, int> get reoccurrence =>
      $composableBuilder(
          column: $table.reoccurrence, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<bool> get upcomingTransactionNotification =>
      $composableBuilder(
          column: $table.upcomingTransactionNotification,
          builder: (column) => column);

  GeneratedColumnWithTypeConverter<TransactionSpecialType?, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<bool> get paid =>
      $composableBuilder(column: $table.paid, builder: (column) => column);

  GeneratedColumn<bool> get createdAnotherFutureTransaction =>
      $composableBuilder(
          column: $table.createdAnotherFutureTransaction,
          builder: (column) => column);

  GeneratedColumn<bool> get skipPaid =>
      $composableBuilder(column: $table.skipPaid, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MethodAdded?, int> get methodAdded =>
      $composableBuilder(
          column: $table.methodAdded, builder: (column) => column);

  GeneratedColumn<String> get transactionOwnerEmail => $composableBuilder(
      column: $table.transactionOwnerEmail, builder: (column) => column);

  GeneratedColumn<String> get transactionOriginalOwnerEmail =>
      $composableBuilder(
          column: $table.transactionOriginalOwnerEmail,
          builder: (column) => column);

  GeneratedColumn<String> get sharedKey =>
      $composableBuilder(column: $table.sharedKey, builder: (column) => column);

  GeneratedColumn<String> get sharedOldKey => $composableBuilder(
      column: $table.sharedOldKey, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SharedStatus?, int> get sharedStatus =>
      $composableBuilder(
          column: $table.sharedStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get sharedDateUpdated => $composableBuilder(
      column: $table.sharedDateUpdated, builder: (column) => column);

  GeneratedColumn<String> get sharedReferenceBudgetPk => $composableBuilder(
      column: $table.sharedReferenceBudgetPk, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>?, String>
      get budgetFksExclude => $composableBuilder(
          column: $table.budgetFksExclude, builder: (column) => column);

  GeneratedColumn<String> get itemsJson =>
      $composableBuilder(column: $table.itemsJson, builder: (column) => column);

  $$TransactionsTableAnnotationComposer get pairedTransactionFk {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.pairedTransactionFk,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.transactionPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableAnnotationComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryFk {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CategoriesTableAnnotationComposer get subCategoryFk {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.subCategoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$WalletsTableAnnotationComposer get walletFk {
    final $$WalletsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableAnnotationComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ObjectivesTableAnnotationComposer get objectiveFk {
    final $$ObjectivesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.objectiveFk,
        referencedTable: $db.objectives,
        getReferencedColumn: (t) => t.objectivePk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ObjectivesTableAnnotationComposer(
              $db: $db,
              $table: $db.objectives,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ObjectivesTableAnnotationComposer get objectiveLoanFk {
    final $$ObjectivesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.objectiveLoanFk,
        referencedTable: $db.objectives,
        getReferencedColumn: (t) => t.objectivePk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ObjectivesTableAnnotationComposer(
              $db: $db,
              $table: $db.objectives,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> sharedExpensesRefs<T extends Object>(
      Expression<T> Function($$SharedExpensesTableAnnotationComposer a) f) {
    final $$SharedExpensesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionPk,
        referencedTable: $db.sharedExpenses,
        getReferencedColumn: (t) => t.transactionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SharedExpensesTableAnnotationComposer(
              $db: $db,
              $table: $db.sharedExpenses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> sharedLedgerLinksRefs<T extends Object>(
      Expression<T> Function($$SharedLedgerLinksTableAnnotationComposer a) f) {
    final $$SharedLedgerLinksTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.transactionPk,
            referencedTable: $db.sharedLedgerLinks,
            getReferencedColumn: (t) => t.transactionPk,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$SharedLedgerLinksTableAnnotationComposer(
                  $db: $db,
                  $table: $db.sharedLedgerLinks,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$TransactionsTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $TransactionsTable,
    Transaction,
    $$TransactionsTableFilterComposer,
    $$TransactionsTableOrderingComposer,
    $$TransactionsTableAnnotationComposer,
    $$TransactionsTableCreateCompanionBuilder,
    $$TransactionsTableUpdateCompanionBuilder,
    (Transaction, $$TransactionsTableReferences),
    Transaction,
    PrefetchHooks Function(
        {bool pairedTransactionFk,
        bool categoryFk,
        bool subCategoryFk,
        bool walletFk,
        bool objectiveFk,
        bool objectiveLoanFk,
        bool sharedExpensesRefs,
        bool sharedLedgerLinksRefs})> {
  $$TransactionsTableTableManager(
      _$FinanceDatabase db, $TransactionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> transactionPk = const Value.absent(),
            Value<String?> pairedTransactionFk = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<String> categoryFk = const Value.absent(),
            Value<String?> subCategoryFk = const Value.absent(),
            Value<String> walletFk = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<DateTime?> originalDateDue = const Value.absent(),
            Value<bool> income = const Value.absent(),
            Value<int?> periodLength = const Value.absent(),
            Value<BudgetReoccurence?> reoccurrence = const Value.absent(),
            Value<DateTime?> endDate = const Value.absent(),
            Value<bool?> upcomingTransactionNotification = const Value.absent(),
            Value<TransactionSpecialType?> type = const Value.absent(),
            Value<bool> paid = const Value.absent(),
            Value<bool?> createdAnotherFutureTransaction = const Value.absent(),
            Value<bool> skipPaid = const Value.absent(),
            Value<MethodAdded?> methodAdded = const Value.absent(),
            Value<String?> transactionOwnerEmail = const Value.absent(),
            Value<String?> transactionOriginalOwnerEmail = const Value.absent(),
            Value<String?> sharedKey = const Value.absent(),
            Value<String?> sharedOldKey = const Value.absent(),
            Value<SharedStatus?> sharedStatus = const Value.absent(),
            Value<DateTime?> sharedDateUpdated = const Value.absent(),
            Value<String?> sharedReferenceBudgetPk = const Value.absent(),
            Value<String?> objectiveFk = const Value.absent(),
            Value<String?> objectiveLoanFk = const Value.absent(),
            Value<List<String>?> budgetFksExclude = const Value.absent(),
            Value<String?> itemsJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionsCompanion(
            transactionPk: transactionPk,
            pairedTransactionFk: pairedTransactionFk,
            name: name,
            amount: amount,
            note: note,
            categoryFk: categoryFk,
            subCategoryFk: subCategoryFk,
            walletFk: walletFk,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            originalDateDue: originalDateDue,
            income: income,
            periodLength: periodLength,
            reoccurrence: reoccurrence,
            endDate: endDate,
            upcomingTransactionNotification: upcomingTransactionNotification,
            type: type,
            paid: paid,
            createdAnotherFutureTransaction: createdAnotherFutureTransaction,
            skipPaid: skipPaid,
            methodAdded: methodAdded,
            transactionOwnerEmail: transactionOwnerEmail,
            transactionOriginalOwnerEmail: transactionOriginalOwnerEmail,
            sharedKey: sharedKey,
            sharedOldKey: sharedOldKey,
            sharedStatus: sharedStatus,
            sharedDateUpdated: sharedDateUpdated,
            sharedReferenceBudgetPk: sharedReferenceBudgetPk,
            objectiveFk: objectiveFk,
            objectiveLoanFk: objectiveLoanFk,
            budgetFksExclude: budgetFksExclude,
            itemsJson: itemsJson,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> transactionPk = const Value.absent(),
            Value<String?> pairedTransactionFk = const Value.absent(),
            required String name,
            required double amount,
            required String note,
            required String categoryFk,
            Value<String?> subCategoryFk = const Value.absent(),
            Value<String> walletFk = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<DateTime?> originalDateDue = const Value.absent(),
            Value<bool> income = const Value.absent(),
            Value<int?> periodLength = const Value.absent(),
            Value<BudgetReoccurence?> reoccurrence = const Value.absent(),
            Value<DateTime?> endDate = const Value.absent(),
            Value<bool?> upcomingTransactionNotification = const Value.absent(),
            Value<TransactionSpecialType?> type = const Value.absent(),
            Value<bool> paid = const Value.absent(),
            Value<bool?> createdAnotherFutureTransaction = const Value.absent(),
            Value<bool> skipPaid = const Value.absent(),
            Value<MethodAdded?> methodAdded = const Value.absent(),
            Value<String?> transactionOwnerEmail = const Value.absent(),
            Value<String?> transactionOriginalOwnerEmail = const Value.absent(),
            Value<String?> sharedKey = const Value.absent(),
            Value<String?> sharedOldKey = const Value.absent(),
            Value<SharedStatus?> sharedStatus = const Value.absent(),
            Value<DateTime?> sharedDateUpdated = const Value.absent(),
            Value<String?> sharedReferenceBudgetPk = const Value.absent(),
            Value<String?> objectiveFk = const Value.absent(),
            Value<String?> objectiveLoanFk = const Value.absent(),
            Value<List<String>?> budgetFksExclude = const Value.absent(),
            Value<String?> itemsJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionsCompanion.insert(
            transactionPk: transactionPk,
            pairedTransactionFk: pairedTransactionFk,
            name: name,
            amount: amount,
            note: note,
            categoryFk: categoryFk,
            subCategoryFk: subCategoryFk,
            walletFk: walletFk,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            originalDateDue: originalDateDue,
            income: income,
            periodLength: periodLength,
            reoccurrence: reoccurrence,
            endDate: endDate,
            upcomingTransactionNotification: upcomingTransactionNotification,
            type: type,
            paid: paid,
            createdAnotherFutureTransaction: createdAnotherFutureTransaction,
            skipPaid: skipPaid,
            methodAdded: methodAdded,
            transactionOwnerEmail: transactionOwnerEmail,
            transactionOriginalOwnerEmail: transactionOriginalOwnerEmail,
            sharedKey: sharedKey,
            sharedOldKey: sharedOldKey,
            sharedStatus: sharedStatus,
            sharedDateUpdated: sharedDateUpdated,
            sharedReferenceBudgetPk: sharedReferenceBudgetPk,
            objectiveFk: objectiveFk,
            objectiveLoanFk: objectiveLoanFk,
            budgetFksExclude: budgetFksExclude,
            itemsJson: itemsJson,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$TransactionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {pairedTransactionFk = false,
              categoryFk = false,
              subCategoryFk = false,
              walletFk = false,
              objectiveFk = false,
              objectiveLoanFk = false,
              sharedExpensesRefs = false,
              sharedLedgerLinksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sharedExpensesRefs) db.sharedExpenses,
                if (sharedLedgerLinksRefs) db.sharedLedgerLinks
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (pairedTransactionFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.pairedTransactionFk,
                    referencedTable: $$TransactionsTableReferences
                        ._pairedTransactionFkTable(db),
                    referencedColumn: $$TransactionsTableReferences
                        ._pairedTransactionFkTable(db)
                        .transactionPk,
                  ) as T;
                }
                if (categoryFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryFk,
                    referencedTable:
                        $$TransactionsTableReferences._categoryFkTable(db),
                    referencedColumn: $$TransactionsTableReferences
                        ._categoryFkTable(db)
                        .categoryPk,
                  ) as T;
                }
                if (subCategoryFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.subCategoryFk,
                    referencedTable:
                        $$TransactionsTableReferences._subCategoryFkTable(db),
                    referencedColumn: $$TransactionsTableReferences
                        ._subCategoryFkTable(db)
                        .categoryPk,
                  ) as T;
                }
                if (walletFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.walletFk,
                    referencedTable:
                        $$TransactionsTableReferences._walletFkTable(db),
                    referencedColumn: $$TransactionsTableReferences
                        ._walletFkTable(db)
                        .walletPk,
                  ) as T;
                }
                if (objectiveFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.objectiveFk,
                    referencedTable:
                        $$TransactionsTableReferences._objectiveFkTable(db),
                    referencedColumn: $$TransactionsTableReferences
                        ._objectiveFkTable(db)
                        .objectivePk,
                  ) as T;
                }
                if (objectiveLoanFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.objectiveLoanFk,
                    referencedTable:
                        $$TransactionsTableReferences._objectiveLoanFkTable(db),
                    referencedColumn: $$TransactionsTableReferences
                        ._objectiveLoanFkTable(db)
                        .objectivePk,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sharedExpensesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$TransactionsTableReferences
                            ._sharedExpensesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$TransactionsTableReferences(db, table, p0)
                                .sharedExpensesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionId == item.transactionPk),
                        typedResults: items),
                  if (sharedLedgerLinksRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$TransactionsTableReferences
                            ._sharedLedgerLinksRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$TransactionsTableReferences(db, table, p0)
                                .sharedLedgerLinksRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionPk == item.transactionPk),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$TransactionsTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $TransactionsTable,
    Transaction,
    $$TransactionsTableFilterComposer,
    $$TransactionsTableOrderingComposer,
    $$TransactionsTableAnnotationComposer,
    $$TransactionsTableCreateCompanionBuilder,
    $$TransactionsTableUpdateCompanionBuilder,
    (Transaction, $$TransactionsTableReferences),
    Transaction,
    PrefetchHooks Function(
        {bool pairedTransactionFk,
        bool categoryFk,
        bool subCategoryFk,
        bool walletFk,
        bool objectiveFk,
        bool objectiveLoanFk,
        bool sharedExpensesRefs,
        bool sharedLedgerLinksRefs})>;
typedef $$BudgetsTableCreateCompanionBuilder = BudgetsCompanion Function({
  Value<String> budgetPk,
  required String name,
  required double amount,
  Value<String?> colour,
  required DateTime startDate,
  required DateTime endDate,
  Value<List<String>?> walletFks,
  Value<List<String>?> categoryFks,
  Value<List<String>?> categoryFksExclude,
  Value<bool> income,
  Value<bool> archived,
  Value<bool> addedTransactionsOnly,
  required int periodLength,
  Value<BudgetReoccurence?> reoccurrence,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  Value<bool> pinned,
  required int order,
  Value<String> walletFk,
  Value<List<BudgetTransactionFilters>?> budgetTransactionFilters,
  Value<List<String>?> memberTransactionFilters,
  Value<String?> sharedKey,
  Value<SharedOwnerMember?> sharedOwnerMember,
  Value<DateTime?> sharedDateUpdated,
  Value<List<String>?> sharedMembers,
  Value<List<String>?> sharedAllMembersEver,
  Value<bool> isAbsoluteSpendingLimit,
  Value<int> rowid,
});
typedef $$BudgetsTableUpdateCompanionBuilder = BudgetsCompanion Function({
  Value<String> budgetPk,
  Value<String> name,
  Value<double> amount,
  Value<String?> colour,
  Value<DateTime> startDate,
  Value<DateTime> endDate,
  Value<List<String>?> walletFks,
  Value<List<String>?> categoryFks,
  Value<List<String>?> categoryFksExclude,
  Value<bool> income,
  Value<bool> archived,
  Value<bool> addedTransactionsOnly,
  Value<int> periodLength,
  Value<BudgetReoccurence?> reoccurrence,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  Value<bool> pinned,
  Value<int> order,
  Value<String> walletFk,
  Value<List<BudgetTransactionFilters>?> budgetTransactionFilters,
  Value<List<String>?> memberTransactionFilters,
  Value<String?> sharedKey,
  Value<SharedOwnerMember?> sharedOwnerMember,
  Value<DateTime?> sharedDateUpdated,
  Value<List<String>?> sharedMembers,
  Value<List<String>?> sharedAllMembersEver,
  Value<bool> isAbsoluteSpendingLimit,
  Value<int> rowid,
});

final class $$BudgetsTableReferences
    extends BaseReferences<_$FinanceDatabase, $BudgetsTable, Budget> {
  $$BudgetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WalletsTable _walletFkTable(_$FinanceDatabase db) =>
      db.wallets.createAlias(
          $_aliasNameGenerator(db.budgets.walletFk, db.wallets.walletPk));

  $$WalletsTableProcessedTableManager? get walletFk {
    if ($_item.walletFk == null) return null;
    final manager = $$WalletsTableTableManager($_db, $_db.wallets)
        .filter((f) => f.walletPk($_item.walletFk!));
    final item = $_typedResult.readTableOrNull(_walletFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$CategoryBudgetLimitsTable,
      List<CategoryBudgetLimit>> _categoryBudgetLimitsRefsTable(
          _$FinanceDatabase db) =>
      MultiTypedResultKey.fromTable(db.categoryBudgetLimits,
          aliasName: $_aliasNameGenerator(
              db.budgets.budgetPk, db.categoryBudgetLimits.budgetFk));

  $$CategoryBudgetLimitsTableProcessedTableManager
      get categoryBudgetLimitsRefs {
    final manager =
        $$CategoryBudgetLimitsTableTableManager($_db, $_db.categoryBudgetLimits)
            .filter((f) => f.budgetFk.budgetPk($_item.budgetPk));

    final cache =
        $_typedResult.readTableOrNull(_categoryBudgetLimitsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$BudgetsTableFilterComposer
    extends Composer<_$FinanceDatabase, $BudgetsTable> {
  $$BudgetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get budgetPk => $composableBuilder(
      column: $table.budgetPk, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get colour => $composableBuilder(
      column: $table.colour, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<String>?, List<String>, String>
      get walletFks => $composableBuilder(
          column: $table.walletFks,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<List<String>?, List<String>, String>
      get categoryFks => $composableBuilder(
          column: $table.categoryFks,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<List<String>?, List<String>, String>
      get categoryFksExclude => $composableBuilder(
          column: $table.categoryFksExclude,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get income => $composableBuilder(
      column: $table.income, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get archived => $composableBuilder(
      column: $table.archived, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get addedTransactionsOnly => $composableBuilder(
      column: $table.addedTransactionsOnly,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get periodLength => $composableBuilder(
      column: $table.periodLength, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<BudgetReoccurence?, BudgetReoccurence, int>
      get reoccurrence => $composableBuilder(
          column: $table.reoccurrence,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get pinned => $composableBuilder(
      column: $table.pinned, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<BudgetTransactionFilters>?,
          List<BudgetTransactionFilters>, String>
      get budgetTransactionFilters => $composableBuilder(
          column: $table.budgetTransactionFilters,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<List<String>?, List<String>, String>
      get memberTransactionFilters => $composableBuilder(
          column: $table.memberTransactionFilters,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get sharedKey => $composableBuilder(
      column: $table.sharedKey, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SharedOwnerMember?, SharedOwnerMember, int>
      get sharedOwnerMember => $composableBuilder(
          column: $table.sharedOwnerMember,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get sharedDateUpdated => $composableBuilder(
      column: $table.sharedDateUpdated,
      builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<String>?, List<String>, String>
      get sharedMembers => $composableBuilder(
          column: $table.sharedMembers,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<List<String>?, List<String>, String>
      get sharedAllMembersEver => $composableBuilder(
          column: $table.sharedAllMembersEver,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get isAbsoluteSpendingLimit => $composableBuilder(
      column: $table.isAbsoluteSpendingLimit,
      builder: (column) => ColumnFilters(column));

  $$WalletsTableFilterComposer get walletFk {
    final $$WalletsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableFilterComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> categoryBudgetLimitsRefs(
      Expression<bool> Function($$CategoryBudgetLimitsTableFilterComposer f)
          f) {
    final $$CategoryBudgetLimitsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.budgetPk,
        referencedTable: $db.categoryBudgetLimits,
        getReferencedColumn: (t) => t.budgetFk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoryBudgetLimitsTableFilterComposer(
              $db: $db,
              $table: $db.categoryBudgetLimits,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$BudgetsTableOrderingComposer
    extends Composer<_$FinanceDatabase, $BudgetsTable> {
  $$BudgetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get budgetPk => $composableBuilder(
      column: $table.budgetPk, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get colour => $composableBuilder(
      column: $table.colour, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get walletFks => $composableBuilder(
      column: $table.walletFks, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryFks => $composableBuilder(
      column: $table.categoryFks, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryFksExclude => $composableBuilder(
      column: $table.categoryFksExclude,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get income => $composableBuilder(
      column: $table.income, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get archived => $composableBuilder(
      column: $table.archived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get addedTransactionsOnly => $composableBuilder(
      column: $table.addedTransactionsOnly,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get periodLength => $composableBuilder(
      column: $table.periodLength,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reoccurrence => $composableBuilder(
      column: $table.reoccurrence,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get pinned => $composableBuilder(
      column: $table.pinned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get budgetTransactionFilters => $composableBuilder(
      column: $table.budgetTransactionFilters,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get memberTransactionFilters => $composableBuilder(
      column: $table.memberTransactionFilters,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedKey => $composableBuilder(
      column: $table.sharedKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sharedOwnerMember => $composableBuilder(
      column: $table.sharedOwnerMember,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get sharedDateUpdated => $composableBuilder(
      column: $table.sharedDateUpdated,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedMembers => $composableBuilder(
      column: $table.sharedMembers,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedAllMembersEver => $composableBuilder(
      column: $table.sharedAllMembersEver,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isAbsoluteSpendingLimit => $composableBuilder(
      column: $table.isAbsoluteSpendingLimit,
      builder: (column) => ColumnOrderings(column));

  $$WalletsTableOrderingComposer get walletFk {
    final $$WalletsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableOrderingComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BudgetsTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $BudgetsTable> {
  $$BudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get budgetPk =>
      $composableBuilder(column: $table.budgetPk, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>?, String> get walletFks =>
      $composableBuilder(column: $table.walletFks, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>?, String> get categoryFks =>
      $composableBuilder(
          column: $table.categoryFks, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>?, String>
      get categoryFksExclude => $composableBuilder(
          column: $table.categoryFksExclude, builder: (column) => column);

  GeneratedColumn<bool> get income =>
      $composableBuilder(column: $table.income, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<bool> get addedTransactionsOnly => $composableBuilder(
      column: $table.addedTransactionsOnly, builder: (column) => column);

  GeneratedColumn<int> get periodLength => $composableBuilder(
      column: $table.periodLength, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BudgetReoccurence?, int> get reoccurrence =>
      $composableBuilder(
          column: $table.reoccurrence, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => column);

  GeneratedColumn<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<int> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<BudgetTransactionFilters>?, String>
      get budgetTransactionFilters => $composableBuilder(
          column: $table.budgetTransactionFilters, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>?, String>
      get memberTransactionFilters => $composableBuilder(
          column: $table.memberTransactionFilters, builder: (column) => column);

  GeneratedColumn<String> get sharedKey =>
      $composableBuilder(column: $table.sharedKey, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SharedOwnerMember?, int>
      get sharedOwnerMember => $composableBuilder(
          column: $table.sharedOwnerMember, builder: (column) => column);

  GeneratedColumn<DateTime> get sharedDateUpdated => $composableBuilder(
      column: $table.sharedDateUpdated, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>?, String> get sharedMembers =>
      $composableBuilder(
          column: $table.sharedMembers, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>?, String>
      get sharedAllMembersEver => $composableBuilder(
          column: $table.sharedAllMembersEver, builder: (column) => column);

  GeneratedColumn<bool> get isAbsoluteSpendingLimit => $composableBuilder(
      column: $table.isAbsoluteSpendingLimit, builder: (column) => column);

  $$WalletsTableAnnotationComposer get walletFk {
    final $$WalletsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableAnnotationComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> categoryBudgetLimitsRefs<T extends Object>(
      Expression<T> Function($$CategoryBudgetLimitsTableAnnotationComposer a)
          f) {
    final $$CategoryBudgetLimitsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.budgetPk,
            referencedTable: $db.categoryBudgetLimits,
            getReferencedColumn: (t) => t.budgetFk,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$CategoryBudgetLimitsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.categoryBudgetLimits,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$BudgetsTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $BudgetsTable,
    Budget,
    $$BudgetsTableFilterComposer,
    $$BudgetsTableOrderingComposer,
    $$BudgetsTableAnnotationComposer,
    $$BudgetsTableCreateCompanionBuilder,
    $$BudgetsTableUpdateCompanionBuilder,
    (Budget, $$BudgetsTableReferences),
    Budget,
    PrefetchHooks Function({bool walletFk, bool categoryBudgetLimitsRefs})> {
  $$BudgetsTableTableManager(_$FinanceDatabase db, $BudgetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> budgetPk = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String?> colour = const Value.absent(),
            Value<DateTime> startDate = const Value.absent(),
            Value<DateTime> endDate = const Value.absent(),
            Value<List<String>?> walletFks = const Value.absent(),
            Value<List<String>?> categoryFks = const Value.absent(),
            Value<List<String>?> categoryFksExclude = const Value.absent(),
            Value<bool> income = const Value.absent(),
            Value<bool> archived = const Value.absent(),
            Value<bool> addedTransactionsOnly = const Value.absent(),
            Value<int> periodLength = const Value.absent(),
            Value<BudgetReoccurence?> reoccurrence = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<bool> pinned = const Value.absent(),
            Value<int> order = const Value.absent(),
            Value<String> walletFk = const Value.absent(),
            Value<List<BudgetTransactionFilters>?> budgetTransactionFilters =
                const Value.absent(),
            Value<List<String>?> memberTransactionFilters =
                const Value.absent(),
            Value<String?> sharedKey = const Value.absent(),
            Value<SharedOwnerMember?> sharedOwnerMember = const Value.absent(),
            Value<DateTime?> sharedDateUpdated = const Value.absent(),
            Value<List<String>?> sharedMembers = const Value.absent(),
            Value<List<String>?> sharedAllMembersEver = const Value.absent(),
            Value<bool> isAbsoluteSpendingLimit = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BudgetsCompanion(
            budgetPk: budgetPk,
            name: name,
            amount: amount,
            colour: colour,
            startDate: startDate,
            endDate: endDate,
            walletFks: walletFks,
            categoryFks: categoryFks,
            categoryFksExclude: categoryFksExclude,
            income: income,
            archived: archived,
            addedTransactionsOnly: addedTransactionsOnly,
            periodLength: periodLength,
            reoccurrence: reoccurrence,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            pinned: pinned,
            order: order,
            walletFk: walletFk,
            budgetTransactionFilters: budgetTransactionFilters,
            memberTransactionFilters: memberTransactionFilters,
            sharedKey: sharedKey,
            sharedOwnerMember: sharedOwnerMember,
            sharedDateUpdated: sharedDateUpdated,
            sharedMembers: sharedMembers,
            sharedAllMembersEver: sharedAllMembersEver,
            isAbsoluteSpendingLimit: isAbsoluteSpendingLimit,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> budgetPk = const Value.absent(),
            required String name,
            required double amount,
            Value<String?> colour = const Value.absent(),
            required DateTime startDate,
            required DateTime endDate,
            Value<List<String>?> walletFks = const Value.absent(),
            Value<List<String>?> categoryFks = const Value.absent(),
            Value<List<String>?> categoryFksExclude = const Value.absent(),
            Value<bool> income = const Value.absent(),
            Value<bool> archived = const Value.absent(),
            Value<bool> addedTransactionsOnly = const Value.absent(),
            required int periodLength,
            Value<BudgetReoccurence?> reoccurrence = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<bool> pinned = const Value.absent(),
            required int order,
            Value<String> walletFk = const Value.absent(),
            Value<List<BudgetTransactionFilters>?> budgetTransactionFilters =
                const Value.absent(),
            Value<List<String>?> memberTransactionFilters =
                const Value.absent(),
            Value<String?> sharedKey = const Value.absent(),
            Value<SharedOwnerMember?> sharedOwnerMember = const Value.absent(),
            Value<DateTime?> sharedDateUpdated = const Value.absent(),
            Value<List<String>?> sharedMembers = const Value.absent(),
            Value<List<String>?> sharedAllMembersEver = const Value.absent(),
            Value<bool> isAbsoluteSpendingLimit = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BudgetsCompanion.insert(
            budgetPk: budgetPk,
            name: name,
            amount: amount,
            colour: colour,
            startDate: startDate,
            endDate: endDate,
            walletFks: walletFks,
            categoryFks: categoryFks,
            categoryFksExclude: categoryFksExclude,
            income: income,
            archived: archived,
            addedTransactionsOnly: addedTransactionsOnly,
            periodLength: periodLength,
            reoccurrence: reoccurrence,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            pinned: pinned,
            order: order,
            walletFk: walletFk,
            budgetTransactionFilters: budgetTransactionFilters,
            memberTransactionFilters: memberTransactionFilters,
            sharedKey: sharedKey,
            sharedOwnerMember: sharedOwnerMember,
            sharedDateUpdated: sharedDateUpdated,
            sharedMembers: sharedMembers,
            sharedAllMembersEver: sharedAllMembersEver,
            isAbsoluteSpendingLimit: isAbsoluteSpendingLimit,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$BudgetsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {walletFk = false, categoryBudgetLimitsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (categoryBudgetLimitsRefs) db.categoryBudgetLimits
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (walletFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.walletFk,
                    referencedTable:
                        $$BudgetsTableReferences._walletFkTable(db),
                    referencedColumn:
                        $$BudgetsTableReferences._walletFkTable(db).walletPk,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (categoryBudgetLimitsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$BudgetsTableReferences
                            ._categoryBudgetLimitsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BudgetsTableReferences(db, table, p0)
                                .categoryBudgetLimitsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.budgetFk == item.budgetPk),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$BudgetsTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $BudgetsTable,
    Budget,
    $$BudgetsTableFilterComposer,
    $$BudgetsTableOrderingComposer,
    $$BudgetsTableAnnotationComposer,
    $$BudgetsTableCreateCompanionBuilder,
    $$BudgetsTableUpdateCompanionBuilder,
    (Budget, $$BudgetsTableReferences),
    Budget,
    PrefetchHooks Function({bool walletFk, bool categoryBudgetLimitsRefs})>;
typedef $$CategoryBudgetLimitsTableCreateCompanionBuilder
    = CategoryBudgetLimitsCompanion Function({
  Value<String> categoryLimitPk,
  required String categoryFk,
  required String budgetFk,
  required double amount,
  Value<DateTime?> dateTimeModified,
  Value<String> walletFk,
  Value<int> rowid,
});
typedef $$CategoryBudgetLimitsTableUpdateCompanionBuilder
    = CategoryBudgetLimitsCompanion Function({
  Value<String> categoryLimitPk,
  Value<String> categoryFk,
  Value<String> budgetFk,
  Value<double> amount,
  Value<DateTime?> dateTimeModified,
  Value<String> walletFk,
  Value<int> rowid,
});

final class $$CategoryBudgetLimitsTableReferences extends BaseReferences<
    _$FinanceDatabase, $CategoryBudgetLimitsTable, CategoryBudgetLimit> {
  $$CategoryBudgetLimitsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryFkTable(_$FinanceDatabase db) =>
      db.categories.createAlias($_aliasNameGenerator(
          db.categoryBudgetLimits.categoryFk, db.categories.categoryPk));

  $$CategoriesTableProcessedTableManager? get categoryFk {
    if ($_item.categoryFk == null) return null;
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.categoryPk($_item.categoryFk!));
    final item = $_typedResult.readTableOrNull(_categoryFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $BudgetsTable _budgetFkTable(_$FinanceDatabase db) =>
      db.budgets.createAlias($_aliasNameGenerator(
          db.categoryBudgetLimits.budgetFk, db.budgets.budgetPk));

  $$BudgetsTableProcessedTableManager? get budgetFk {
    if ($_item.budgetFk == null) return null;
    final manager = $$BudgetsTableTableManager($_db, $_db.budgets)
        .filter((f) => f.budgetPk($_item.budgetFk!));
    final item = $_typedResult.readTableOrNull(_budgetFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $WalletsTable _walletFkTable(_$FinanceDatabase db) =>
      db.wallets.createAlias($_aliasNameGenerator(
          db.categoryBudgetLimits.walletFk, db.wallets.walletPk));

  $$WalletsTableProcessedTableManager? get walletFk {
    if ($_item.walletFk == null) return null;
    final manager = $$WalletsTableTableManager($_db, $_db.wallets)
        .filter((f) => f.walletPk($_item.walletFk!));
    final item = $_typedResult.readTableOrNull(_walletFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CategoryBudgetLimitsTableFilterComposer
    extends Composer<_$FinanceDatabase, $CategoryBudgetLimitsTable> {
  $$CategoryBudgetLimitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get categoryLimitPk => $composableBuilder(
      column: $table.categoryLimitPk,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnFilters(column));

  $$CategoriesTableFilterComposer get categoryFk {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$BudgetsTableFilterComposer get budgetFk {
    final $$BudgetsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.budgetFk,
        referencedTable: $db.budgets,
        getReferencedColumn: (t) => t.budgetPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BudgetsTableFilterComposer(
              $db: $db,
              $table: $db.budgets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$WalletsTableFilterComposer get walletFk {
    final $$WalletsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableFilterComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CategoryBudgetLimitsTableOrderingComposer
    extends Composer<_$FinanceDatabase, $CategoryBudgetLimitsTable> {
  $$CategoryBudgetLimitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get categoryLimitPk => $composableBuilder(
      column: $table.categoryLimitPk,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnOrderings(column));

  $$CategoriesTableOrderingComposer get categoryFk {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$BudgetsTableOrderingComposer get budgetFk {
    final $$BudgetsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.budgetFk,
        referencedTable: $db.budgets,
        getReferencedColumn: (t) => t.budgetPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BudgetsTableOrderingComposer(
              $db: $db,
              $table: $db.budgets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$WalletsTableOrderingComposer get walletFk {
    final $$WalletsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableOrderingComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CategoryBudgetLimitsTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $CategoryBudgetLimitsTable> {
  $$CategoryBudgetLimitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get categoryLimitPk => $composableBuilder(
      column: $table.categoryLimitPk, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryFk {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$BudgetsTableAnnotationComposer get budgetFk {
    final $$BudgetsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.budgetFk,
        referencedTable: $db.budgets,
        getReferencedColumn: (t) => t.budgetPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BudgetsTableAnnotationComposer(
              $db: $db,
              $table: $db.budgets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$WalletsTableAnnotationComposer get walletFk {
    final $$WalletsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableAnnotationComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CategoryBudgetLimitsTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $CategoryBudgetLimitsTable,
    CategoryBudgetLimit,
    $$CategoryBudgetLimitsTableFilterComposer,
    $$CategoryBudgetLimitsTableOrderingComposer,
    $$CategoryBudgetLimitsTableAnnotationComposer,
    $$CategoryBudgetLimitsTableCreateCompanionBuilder,
    $$CategoryBudgetLimitsTableUpdateCompanionBuilder,
    (CategoryBudgetLimit, $$CategoryBudgetLimitsTableReferences),
    CategoryBudgetLimit,
    PrefetchHooks Function({bool categoryFk, bool budgetFk, bool walletFk})> {
  $$CategoryBudgetLimitsTableTableManager(
      _$FinanceDatabase db, $CategoryBudgetLimitsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryBudgetLimitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryBudgetLimitsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryBudgetLimitsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> categoryLimitPk = const Value.absent(),
            Value<String> categoryFk = const Value.absent(),
            Value<String> budgetFk = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<String> walletFk = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoryBudgetLimitsCompanion(
            categoryLimitPk: categoryLimitPk,
            categoryFk: categoryFk,
            budgetFk: budgetFk,
            amount: amount,
            dateTimeModified: dateTimeModified,
            walletFk: walletFk,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> categoryLimitPk = const Value.absent(),
            required String categoryFk,
            required String budgetFk,
            required double amount,
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<String> walletFk = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoryBudgetLimitsCompanion.insert(
            categoryLimitPk: categoryLimitPk,
            categoryFk: categoryFk,
            budgetFk: budgetFk,
            amount: amount,
            dateTimeModified: dateTimeModified,
            walletFk: walletFk,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CategoryBudgetLimitsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {categoryFk = false, budgetFk = false, walletFk = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (categoryFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryFk,
                    referencedTable: $$CategoryBudgetLimitsTableReferences
                        ._categoryFkTable(db),
                    referencedColumn: $$CategoryBudgetLimitsTableReferences
                        ._categoryFkTable(db)
                        .categoryPk,
                  ) as T;
                }
                if (budgetFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.budgetFk,
                    referencedTable: $$CategoryBudgetLimitsTableReferences
                        ._budgetFkTable(db),
                    referencedColumn: $$CategoryBudgetLimitsTableReferences
                        ._budgetFkTable(db)
                        .budgetPk,
                  ) as T;
                }
                if (walletFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.walletFk,
                    referencedTable: $$CategoryBudgetLimitsTableReferences
                        ._walletFkTable(db),
                    referencedColumn: $$CategoryBudgetLimitsTableReferences
                        ._walletFkTable(db)
                        .walletPk,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$CategoryBudgetLimitsTableProcessedTableManager
    = ProcessedTableManager<
        _$FinanceDatabase,
        $CategoryBudgetLimitsTable,
        CategoryBudgetLimit,
        $$CategoryBudgetLimitsTableFilterComposer,
        $$CategoryBudgetLimitsTableOrderingComposer,
        $$CategoryBudgetLimitsTableAnnotationComposer,
        $$CategoryBudgetLimitsTableCreateCompanionBuilder,
        $$CategoryBudgetLimitsTableUpdateCompanionBuilder,
        (CategoryBudgetLimit, $$CategoryBudgetLimitsTableReferences),
        CategoryBudgetLimit,
        PrefetchHooks Function(
            {bool categoryFk, bool budgetFk, bool walletFk})>;
typedef $$AssociatedTitlesTableCreateCompanionBuilder
    = AssociatedTitlesCompanion Function({
  Value<String> associatedTitlePk,
  required String categoryFk,
  required String title,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  required int order,
  Value<bool> isExactMatch,
  Value<int> rowid,
});
typedef $$AssociatedTitlesTableUpdateCompanionBuilder
    = AssociatedTitlesCompanion Function({
  Value<String> associatedTitlePk,
  Value<String> categoryFk,
  Value<String> title,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  Value<int> order,
  Value<bool> isExactMatch,
  Value<int> rowid,
});

final class $$AssociatedTitlesTableReferences extends BaseReferences<
    _$FinanceDatabase, $AssociatedTitlesTable, TransactionAssociatedTitle> {
  $$AssociatedTitlesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryFkTable(_$FinanceDatabase db) =>
      db.categories.createAlias($_aliasNameGenerator(
          db.associatedTitles.categoryFk, db.categories.categoryPk));

  $$CategoriesTableProcessedTableManager? get categoryFk {
    if ($_item.categoryFk == null) return null;
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.categoryPk($_item.categoryFk!));
    final item = $_typedResult.readTableOrNull(_categoryFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$AssociatedTitlesTableFilterComposer
    extends Composer<_$FinanceDatabase, $AssociatedTitlesTable> {
  $$AssociatedTitlesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get associatedTitlePk => $composableBuilder(
      column: $table.associatedTitlePk,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isExactMatch => $composableBuilder(
      column: $table.isExactMatch, builder: (column) => ColumnFilters(column));

  $$CategoriesTableFilterComposer get categoryFk {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AssociatedTitlesTableOrderingComposer
    extends Composer<_$FinanceDatabase, $AssociatedTitlesTable> {
  $$AssociatedTitlesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get associatedTitlePk => $composableBuilder(
      column: $table.associatedTitlePk,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isExactMatch => $composableBuilder(
      column: $table.isExactMatch,
      builder: (column) => ColumnOrderings(column));

  $$CategoriesTableOrderingComposer get categoryFk {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AssociatedTitlesTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $AssociatedTitlesTable> {
  $$AssociatedTitlesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get associatedTitlePk => $composableBuilder(
      column: $table.associatedTitlePk, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => column);

  GeneratedColumn<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified, builder: (column) => column);

  GeneratedColumn<int> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);

  GeneratedColumn<bool> get isExactMatch => $composableBuilder(
      column: $table.isExactMatch, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryFk {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AssociatedTitlesTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $AssociatedTitlesTable,
    TransactionAssociatedTitle,
    $$AssociatedTitlesTableFilterComposer,
    $$AssociatedTitlesTableOrderingComposer,
    $$AssociatedTitlesTableAnnotationComposer,
    $$AssociatedTitlesTableCreateCompanionBuilder,
    $$AssociatedTitlesTableUpdateCompanionBuilder,
    (TransactionAssociatedTitle, $$AssociatedTitlesTableReferences),
    TransactionAssociatedTitle,
    PrefetchHooks Function({bool categoryFk})> {
  $$AssociatedTitlesTableTableManager(
      _$FinanceDatabase db, $AssociatedTitlesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssociatedTitlesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssociatedTitlesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssociatedTitlesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> associatedTitlePk = const Value.absent(),
            Value<String> categoryFk = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<int> order = const Value.absent(),
            Value<bool> isExactMatch = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AssociatedTitlesCompanion(
            associatedTitlePk: associatedTitlePk,
            categoryFk: categoryFk,
            title: title,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            order: order,
            isExactMatch: isExactMatch,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> associatedTitlePk = const Value.absent(),
            required String categoryFk,
            required String title,
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            required int order,
            Value<bool> isExactMatch = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AssociatedTitlesCompanion.insert(
            associatedTitlePk: associatedTitlePk,
            categoryFk: categoryFk,
            title: title,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            order: order,
            isExactMatch: isExactMatch,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$AssociatedTitlesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({categoryFk = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (categoryFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryFk,
                    referencedTable:
                        $$AssociatedTitlesTableReferences._categoryFkTable(db),
                    referencedColumn: $$AssociatedTitlesTableReferences
                        ._categoryFkTable(db)
                        .categoryPk,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$AssociatedTitlesTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $AssociatedTitlesTable,
    TransactionAssociatedTitle,
    $$AssociatedTitlesTableFilterComposer,
    $$AssociatedTitlesTableOrderingComposer,
    $$AssociatedTitlesTableAnnotationComposer,
    $$AssociatedTitlesTableCreateCompanionBuilder,
    $$AssociatedTitlesTableUpdateCompanionBuilder,
    (TransactionAssociatedTitle, $$AssociatedTitlesTableReferences),
    TransactionAssociatedTitle,
    PrefetchHooks Function({bool categoryFk})>;
typedef $$AppSettingsTableCreateCompanionBuilder = AppSettingsCompanion
    Function({
  Value<int> settingsPk,
  required String settingsJSON,
  Value<DateTime> dateUpdated,
});
typedef $$AppSettingsTableUpdateCompanionBuilder = AppSettingsCompanion
    Function({
  Value<int> settingsPk,
  Value<String> settingsJSON,
  Value<DateTime> dateUpdated,
});

class $$AppSettingsTableFilterComposer
    extends Composer<_$FinanceDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get settingsPk => $composableBuilder(
      column: $table.settingsPk, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get settingsJSON => $composableBuilder(
      column: $table.settingsJSON, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateUpdated => $composableBuilder(
      column: $table.dateUpdated, builder: (column) => ColumnFilters(column));
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$FinanceDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get settingsPk => $composableBuilder(
      column: $table.settingsPk, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get settingsJSON => $composableBuilder(
      column: $table.settingsJSON,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateUpdated => $composableBuilder(
      column: $table.dateUpdated, builder: (column) => ColumnOrderings(column));
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get settingsPk => $composableBuilder(
      column: $table.settingsPk, builder: (column) => column);

  GeneratedColumn<String> get settingsJSON => $composableBuilder(
      column: $table.settingsJSON, builder: (column) => column);

  GeneratedColumn<DateTime> get dateUpdated => $composableBuilder(
      column: $table.dateUpdated, builder: (column) => column);
}

class $$AppSettingsTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $AppSettingsTable,
    AppSetting,
    $$AppSettingsTableFilterComposer,
    $$AppSettingsTableOrderingComposer,
    $$AppSettingsTableAnnotationComposer,
    $$AppSettingsTableCreateCompanionBuilder,
    $$AppSettingsTableUpdateCompanionBuilder,
    (
      AppSetting,
      BaseReferences<_$FinanceDatabase, $AppSettingsTable, AppSetting>
    ),
    AppSetting,
    PrefetchHooks Function()> {
  $$AppSettingsTableTableManager(_$FinanceDatabase db, $AppSettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> settingsPk = const Value.absent(),
            Value<String> settingsJSON = const Value.absent(),
            Value<DateTime> dateUpdated = const Value.absent(),
          }) =>
              AppSettingsCompanion(
            settingsPk: settingsPk,
            settingsJSON: settingsJSON,
            dateUpdated: dateUpdated,
          ),
          createCompanionCallback: ({
            Value<int> settingsPk = const Value.absent(),
            required String settingsJSON,
            Value<DateTime> dateUpdated = const Value.absent(),
          }) =>
              AppSettingsCompanion.insert(
            settingsPk: settingsPk,
            settingsJSON: settingsJSON,
            dateUpdated: dateUpdated,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AppSettingsTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $AppSettingsTable,
    AppSetting,
    $$AppSettingsTableFilterComposer,
    $$AppSettingsTableOrderingComposer,
    $$AppSettingsTableAnnotationComposer,
    $$AppSettingsTableCreateCompanionBuilder,
    $$AppSettingsTableUpdateCompanionBuilder,
    (
      AppSetting,
      BaseReferences<_$FinanceDatabase, $AppSettingsTable, AppSetting>
    ),
    AppSetting,
    PrefetchHooks Function()>;
typedef $$ScannerTemplatesTableCreateCompanionBuilder
    = ScannerTemplatesCompanion Function({
  Value<String> scannerTemplatePk,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  required String templateName,
  required String contains,
  required String titleTransactionBefore,
  required String titleTransactionAfter,
  required String amountTransactionBefore,
  required String amountTransactionAfter,
  required String defaultCategoryFk,
  Value<String> walletFk,
  Value<bool> ignore,
  Value<int> rowid,
});
typedef $$ScannerTemplatesTableUpdateCompanionBuilder
    = ScannerTemplatesCompanion Function({
  Value<String> scannerTemplatePk,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  Value<String> templateName,
  Value<String> contains,
  Value<String> titleTransactionBefore,
  Value<String> titleTransactionAfter,
  Value<String> amountTransactionBefore,
  Value<String> amountTransactionAfter,
  Value<String> defaultCategoryFk,
  Value<String> walletFk,
  Value<bool> ignore,
  Value<int> rowid,
});

final class $$ScannerTemplatesTableReferences extends BaseReferences<
    _$FinanceDatabase, $ScannerTemplatesTable, ScannerTemplate> {
  $$ScannerTemplatesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _defaultCategoryFkTable(_$FinanceDatabase db) =>
      db.categories.createAlias($_aliasNameGenerator(
          db.scannerTemplates.defaultCategoryFk, db.categories.categoryPk));

  $$CategoriesTableProcessedTableManager? get defaultCategoryFk {
    if ($_item.defaultCategoryFk == null) return null;
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.categoryPk($_item.defaultCategoryFk!));
    final item = $_typedResult.readTableOrNull(_defaultCategoryFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $WalletsTable _walletFkTable(_$FinanceDatabase db) =>
      db.wallets.createAlias($_aliasNameGenerator(
          db.scannerTemplates.walletFk, db.wallets.walletPk));

  $$WalletsTableProcessedTableManager? get walletFk {
    if ($_item.walletFk == null) return null;
    final manager = $$WalletsTableTableManager($_db, $_db.wallets)
        .filter((f) => f.walletPk($_item.walletFk!));
    final item = $_typedResult.readTableOrNull(_walletFkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ScannerTemplatesTableFilterComposer
    extends Composer<_$FinanceDatabase, $ScannerTemplatesTable> {
  $$ScannerTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scannerTemplatePk => $composableBuilder(
      column: $table.scannerTemplatePk,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get templateName => $composableBuilder(
      column: $table.templateName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contains => $composableBuilder(
      column: $table.contains, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get titleTransactionBefore => $composableBuilder(
      column: $table.titleTransactionBefore,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get titleTransactionAfter => $composableBuilder(
      column: $table.titleTransactionAfter,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get amountTransactionBefore => $composableBuilder(
      column: $table.amountTransactionBefore,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get amountTransactionAfter => $composableBuilder(
      column: $table.amountTransactionAfter,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get ignore => $composableBuilder(
      column: $table.ignore, builder: (column) => ColumnFilters(column));

  $$CategoriesTableFilterComposer get defaultCategoryFk {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.defaultCategoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$WalletsTableFilterComposer get walletFk {
    final $$WalletsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableFilterComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ScannerTemplatesTableOrderingComposer
    extends Composer<_$FinanceDatabase, $ScannerTemplatesTable> {
  $$ScannerTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scannerTemplatePk => $composableBuilder(
      column: $table.scannerTemplatePk,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get templateName => $composableBuilder(
      column: $table.templateName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contains => $composableBuilder(
      column: $table.contains, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get titleTransactionBefore => $composableBuilder(
      column: $table.titleTransactionBefore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get titleTransactionAfter => $composableBuilder(
      column: $table.titleTransactionAfter,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amountTransactionBefore => $composableBuilder(
      column: $table.amountTransactionBefore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amountTransactionAfter => $composableBuilder(
      column: $table.amountTransactionAfter,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get ignore => $composableBuilder(
      column: $table.ignore, builder: (column) => ColumnOrderings(column));

  $$CategoriesTableOrderingComposer get defaultCategoryFk {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.defaultCategoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$WalletsTableOrderingComposer get walletFk {
    final $$WalletsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableOrderingComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ScannerTemplatesTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $ScannerTemplatesTable> {
  $$ScannerTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scannerTemplatePk => $composableBuilder(
      column: $table.scannerTemplatePk, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => column);

  GeneratedColumn<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified, builder: (column) => column);

  GeneratedColumn<String> get templateName => $composableBuilder(
      column: $table.templateName, builder: (column) => column);

  GeneratedColumn<String> get contains =>
      $composableBuilder(column: $table.contains, builder: (column) => column);

  GeneratedColumn<String> get titleTransactionBefore => $composableBuilder(
      column: $table.titleTransactionBefore, builder: (column) => column);

  GeneratedColumn<String> get titleTransactionAfter => $composableBuilder(
      column: $table.titleTransactionAfter, builder: (column) => column);

  GeneratedColumn<String> get amountTransactionBefore => $composableBuilder(
      column: $table.amountTransactionBefore, builder: (column) => column);

  GeneratedColumn<String> get amountTransactionAfter => $composableBuilder(
      column: $table.amountTransactionAfter, builder: (column) => column);

  GeneratedColumn<bool> get ignore =>
      $composableBuilder(column: $table.ignore, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get defaultCategoryFk {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.defaultCategoryFk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$WalletsTableAnnotationComposer get walletFk {
    final $$WalletsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.walletFk,
        referencedTable: $db.wallets,
        getReferencedColumn: (t) => t.walletPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WalletsTableAnnotationComposer(
              $db: $db,
              $table: $db.wallets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ScannerTemplatesTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $ScannerTemplatesTable,
    ScannerTemplate,
    $$ScannerTemplatesTableFilterComposer,
    $$ScannerTemplatesTableOrderingComposer,
    $$ScannerTemplatesTableAnnotationComposer,
    $$ScannerTemplatesTableCreateCompanionBuilder,
    $$ScannerTemplatesTableUpdateCompanionBuilder,
    (ScannerTemplate, $$ScannerTemplatesTableReferences),
    ScannerTemplate,
    PrefetchHooks Function({bool defaultCategoryFk, bool walletFk})> {
  $$ScannerTemplatesTableTableManager(
      _$FinanceDatabase db, $ScannerTemplatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScannerTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScannerTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScannerTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> scannerTemplatePk = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<String> templateName = const Value.absent(),
            Value<String> contains = const Value.absent(),
            Value<String> titleTransactionBefore = const Value.absent(),
            Value<String> titleTransactionAfter = const Value.absent(),
            Value<String> amountTransactionBefore = const Value.absent(),
            Value<String> amountTransactionAfter = const Value.absent(),
            Value<String> defaultCategoryFk = const Value.absent(),
            Value<String> walletFk = const Value.absent(),
            Value<bool> ignore = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ScannerTemplatesCompanion(
            scannerTemplatePk: scannerTemplatePk,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            templateName: templateName,
            contains: contains,
            titleTransactionBefore: titleTransactionBefore,
            titleTransactionAfter: titleTransactionAfter,
            amountTransactionBefore: amountTransactionBefore,
            amountTransactionAfter: amountTransactionAfter,
            defaultCategoryFk: defaultCategoryFk,
            walletFk: walletFk,
            ignore: ignore,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> scannerTemplatePk = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            required String templateName,
            required String contains,
            required String titleTransactionBefore,
            required String titleTransactionAfter,
            required String amountTransactionBefore,
            required String amountTransactionAfter,
            required String defaultCategoryFk,
            Value<String> walletFk = const Value.absent(),
            Value<bool> ignore = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ScannerTemplatesCompanion.insert(
            scannerTemplatePk: scannerTemplatePk,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            templateName: templateName,
            contains: contains,
            titleTransactionBefore: titleTransactionBefore,
            titleTransactionAfter: titleTransactionAfter,
            amountTransactionBefore: amountTransactionBefore,
            amountTransactionAfter: amountTransactionAfter,
            defaultCategoryFk: defaultCategoryFk,
            walletFk: walletFk,
            ignore: ignore,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$ScannerTemplatesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {defaultCategoryFk = false, walletFk = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (defaultCategoryFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.defaultCategoryFk,
                    referencedTable: $$ScannerTemplatesTableReferences
                        ._defaultCategoryFkTable(db),
                    referencedColumn: $$ScannerTemplatesTableReferences
                        ._defaultCategoryFkTable(db)
                        .categoryPk,
                  ) as T;
                }
                if (walletFk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.walletFk,
                    referencedTable:
                        $$ScannerTemplatesTableReferences._walletFkTable(db),
                    referencedColumn: $$ScannerTemplatesTableReferences
                        ._walletFkTable(db)
                        .walletPk,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ScannerTemplatesTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $ScannerTemplatesTable,
    ScannerTemplate,
    $$ScannerTemplatesTableFilterComposer,
    $$ScannerTemplatesTableOrderingComposer,
    $$ScannerTemplatesTableAnnotationComposer,
    $$ScannerTemplatesTableCreateCompanionBuilder,
    $$ScannerTemplatesTableUpdateCompanionBuilder,
    (ScannerTemplate, $$ScannerTemplatesTableReferences),
    ScannerTemplate,
    PrefetchHooks Function({bool defaultCategoryFk, bool walletFk})>;
typedef $$DeleteLogsTableCreateCompanionBuilder = DeleteLogsCompanion Function({
  Value<String> deleteLogPk,
  required String entryPk,
  required DeleteLogType type,
  Value<DateTime> dateTimeModified,
  Value<int> rowid,
});
typedef $$DeleteLogsTableUpdateCompanionBuilder = DeleteLogsCompanion Function({
  Value<String> deleteLogPk,
  Value<String> entryPk,
  Value<DeleteLogType> type,
  Value<DateTime> dateTimeModified,
  Value<int> rowid,
});

class $$DeleteLogsTableFilterComposer
    extends Composer<_$FinanceDatabase, $DeleteLogsTable> {
  $$DeleteLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get deleteLogPk => $composableBuilder(
      column: $table.deleteLogPk, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entryPk => $composableBuilder(
      column: $table.entryPk, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<DeleteLogType, DeleteLogType, int> get type =>
      $composableBuilder(
          column: $table.type,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnFilters(column));
}

class $$DeleteLogsTableOrderingComposer
    extends Composer<_$FinanceDatabase, $DeleteLogsTable> {
  $$DeleteLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get deleteLogPk => $composableBuilder(
      column: $table.deleteLogPk, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entryPk => $composableBuilder(
      column: $table.entryPk, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnOrderings(column));
}

class $$DeleteLogsTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $DeleteLogsTable> {
  $$DeleteLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get deleteLogPk => $composableBuilder(
      column: $table.deleteLogPk, builder: (column) => column);

  GeneratedColumn<String> get entryPk =>
      $composableBuilder(column: $table.entryPk, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DeleteLogType, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified, builder: (column) => column);
}

class $$DeleteLogsTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $DeleteLogsTable,
    DeleteLog,
    $$DeleteLogsTableFilterComposer,
    $$DeleteLogsTableOrderingComposer,
    $$DeleteLogsTableAnnotationComposer,
    $$DeleteLogsTableCreateCompanionBuilder,
    $$DeleteLogsTableUpdateCompanionBuilder,
    (DeleteLog, BaseReferences<_$FinanceDatabase, $DeleteLogsTable, DeleteLog>),
    DeleteLog,
    PrefetchHooks Function()> {
  $$DeleteLogsTableTableManager(_$FinanceDatabase db, $DeleteLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeleteLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeleteLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeleteLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> deleteLogPk = const Value.absent(),
            Value<String> entryPk = const Value.absent(),
            Value<DeleteLogType> type = const Value.absent(),
            Value<DateTime> dateTimeModified = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DeleteLogsCompanion(
            deleteLogPk: deleteLogPk,
            entryPk: entryPk,
            type: type,
            dateTimeModified: dateTimeModified,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> deleteLogPk = const Value.absent(),
            required String entryPk,
            required DeleteLogType type,
            Value<DateTime> dateTimeModified = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DeleteLogsCompanion.insert(
            deleteLogPk: deleteLogPk,
            entryPk: entryPk,
            type: type,
            dateTimeModified: dateTimeModified,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DeleteLogsTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $DeleteLogsTable,
    DeleteLog,
    $$DeleteLogsTableFilterComposer,
    $$DeleteLogsTableOrderingComposer,
    $$DeleteLogsTableAnnotationComposer,
    $$DeleteLogsTableCreateCompanionBuilder,
    $$DeleteLogsTableUpdateCompanionBuilder,
    (DeleteLog, BaseReferences<_$FinanceDatabase, $DeleteLogsTable, DeleteLog>),
    DeleteLog,
    PrefetchHooks Function()>;
typedef $$SmsRulesTableCreateCompanionBuilder = SmsRulesCompanion Function({
  Value<String> id,
  required String senderName,
  required String regexPattern,
  required String captureMapJson,
  required String transactionType,
  Value<bool> isActive,
  Value<DateTime> dateCreated,
  Value<int> rowid,
});
typedef $$SmsRulesTableUpdateCompanionBuilder = SmsRulesCompanion Function({
  Value<String> id,
  Value<String> senderName,
  Value<String> regexPattern,
  Value<String> captureMapJson,
  Value<String> transactionType,
  Value<bool> isActive,
  Value<DateTime> dateCreated,
  Value<int> rowid,
});

class $$SmsRulesTableFilterComposer
    extends Composer<_$FinanceDatabase, $SmsRulesTable> {
  $$SmsRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get senderName => $composableBuilder(
      column: $table.senderName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get regexPattern => $composableBuilder(
      column: $table.regexPattern, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get captureMapJson => $composableBuilder(
      column: $table.captureMapJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transactionType => $composableBuilder(
      column: $table.transactionType,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnFilters(column));
}

class $$SmsRulesTableOrderingComposer
    extends Composer<_$FinanceDatabase, $SmsRulesTable> {
  $$SmsRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get senderName => $composableBuilder(
      column: $table.senderName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get regexPattern => $composableBuilder(
      column: $table.regexPattern,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get captureMapJson => $composableBuilder(
      column: $table.captureMapJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transactionType => $composableBuilder(
      column: $table.transactionType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnOrderings(column));
}

class $$SmsRulesTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $SmsRulesTable> {
  $$SmsRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get senderName => $composableBuilder(
      column: $table.senderName, builder: (column) => column);

  GeneratedColumn<String> get regexPattern => $composableBuilder(
      column: $table.regexPattern, builder: (column) => column);

  GeneratedColumn<String> get captureMapJson => $composableBuilder(
      column: $table.captureMapJson, builder: (column) => column);

  GeneratedColumn<String> get transactionType => $composableBuilder(
      column: $table.transactionType, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => column);
}

class $$SmsRulesTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $SmsRulesTable,
    SmsRule,
    $$SmsRulesTableFilterComposer,
    $$SmsRulesTableOrderingComposer,
    $$SmsRulesTableAnnotationComposer,
    $$SmsRulesTableCreateCompanionBuilder,
    $$SmsRulesTableUpdateCompanionBuilder,
    (SmsRule, BaseReferences<_$FinanceDatabase, $SmsRulesTable, SmsRule>),
    SmsRule,
    PrefetchHooks Function()> {
  $$SmsRulesTableTableManager(_$FinanceDatabase db, $SmsRulesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SmsRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SmsRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SmsRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> senderName = const Value.absent(),
            Value<String> regexPattern = const Value.absent(),
            Value<String> captureMapJson = const Value.absent(),
            Value<String> transactionType = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SmsRulesCompanion(
            id: id,
            senderName: senderName,
            regexPattern: regexPattern,
            captureMapJson: captureMapJson,
            transactionType: transactionType,
            isActive: isActive,
            dateCreated: dateCreated,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String senderName,
            required String regexPattern,
            required String captureMapJson,
            required String transactionType,
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SmsRulesCompanion.insert(
            id: id,
            senderName: senderName,
            regexPattern: regexPattern,
            captureMapJson: captureMapJson,
            transactionType: transactionType,
            isActive: isActive,
            dateCreated: dateCreated,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SmsRulesTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $SmsRulesTable,
    SmsRule,
    $$SmsRulesTableFilterComposer,
    $$SmsRulesTableOrderingComposer,
    $$SmsRulesTableAnnotationComposer,
    $$SmsRulesTableCreateCompanionBuilder,
    $$SmsRulesTableUpdateCompanionBuilder,
    (SmsRule, BaseReferences<_$FinanceDatabase, $SmsRulesTable, SmsRule>),
    SmsRule,
    PrefetchHooks Function()>;
typedef $$SmsProcessedTableCreateCompanionBuilder = SmsProcessedCompanion
    Function({
  required String key,
  required DateTime smsDate,
  Value<String?> transactionPk,
  Value<DateTime> processedAt,
  Value<int> rowid,
});
typedef $$SmsProcessedTableUpdateCompanionBuilder = SmsProcessedCompanion
    Function({
  Value<String> key,
  Value<DateTime> smsDate,
  Value<String?> transactionPk,
  Value<DateTime> processedAt,
  Value<int> rowid,
});

class $$SmsProcessedTableFilterComposer
    extends Composer<_$FinanceDatabase, $SmsProcessedTable> {
  $$SmsProcessedTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get smsDate => $composableBuilder(
      column: $table.smsDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transactionPk => $composableBuilder(
      column: $table.transactionPk, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get processedAt => $composableBuilder(
      column: $table.processedAt, builder: (column) => ColumnFilters(column));
}

class $$SmsProcessedTableOrderingComposer
    extends Composer<_$FinanceDatabase, $SmsProcessedTable> {
  $$SmsProcessedTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get smsDate => $composableBuilder(
      column: $table.smsDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transactionPk => $composableBuilder(
      column: $table.transactionPk,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get processedAt => $composableBuilder(
      column: $table.processedAt, builder: (column) => ColumnOrderings(column));
}

class $$SmsProcessedTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $SmsProcessedTable> {
  $$SmsProcessedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<DateTime> get smsDate =>
      $composableBuilder(column: $table.smsDate, builder: (column) => column);

  GeneratedColumn<String> get transactionPk => $composableBuilder(
      column: $table.transactionPk, builder: (column) => column);

  GeneratedColumn<DateTime> get processedAt => $composableBuilder(
      column: $table.processedAt, builder: (column) => column);
}

class $$SmsProcessedTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $SmsProcessedTable,
    SmsProcessedRow,
    $$SmsProcessedTableFilterComposer,
    $$SmsProcessedTableOrderingComposer,
    $$SmsProcessedTableAnnotationComposer,
    $$SmsProcessedTableCreateCompanionBuilder,
    $$SmsProcessedTableUpdateCompanionBuilder,
    (
      SmsProcessedRow,
      BaseReferences<_$FinanceDatabase, $SmsProcessedTable, SmsProcessedRow>
    ),
    SmsProcessedRow,
    PrefetchHooks Function()> {
  $$SmsProcessedTableTableManager(
      _$FinanceDatabase db, $SmsProcessedTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SmsProcessedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SmsProcessedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SmsProcessedTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<DateTime> smsDate = const Value.absent(),
            Value<String?> transactionPk = const Value.absent(),
            Value<DateTime> processedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SmsProcessedCompanion(
            key: key,
            smsDate: smsDate,
            transactionPk: transactionPk,
            processedAt: processedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required DateTime smsDate,
            Value<String?> transactionPk = const Value.absent(),
            Value<DateTime> processedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SmsProcessedCompanion.insert(
            key: key,
            smsDate: smsDate,
            transactionPk: transactionPk,
            processedAt: processedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SmsProcessedTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $SmsProcessedTable,
    SmsProcessedRow,
    $$SmsProcessedTableFilterComposer,
    $$SmsProcessedTableOrderingComposer,
    $$SmsProcessedTableAnnotationComposer,
    $$SmsProcessedTableCreateCompanionBuilder,
    $$SmsProcessedTableUpdateCompanionBuilder,
    (
      SmsProcessedRow,
      BaseReferences<_$FinanceDatabase, $SmsProcessedTable, SmsProcessedRow>
    ),
    SmsProcessedRow,
    PrefetchHooks Function()>;
typedef $$GroupsTableCreateCompanionBuilder = GroupsCompanion Function({
  Value<String> id,
  required String name,
  Value<String> groupKey,
  required String colorHex,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  Value<String?> ownerDeviceIdHash,
  Value<DateTime?> disabledAt,
  Value<int> rowid,
});
typedef $$GroupsTableUpdateCompanionBuilder = GroupsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> groupKey,
  Value<String> colorHex,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  Value<String?> ownerDeviceIdHash,
  Value<DateTime?> disabledAt,
  Value<int> rowid,
});

final class $$GroupsTableReferences
    extends BaseReferences<_$FinanceDatabase, $GroupsTable, Group> {
  $$GroupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$GroupMembersTable, List<GroupMember>>
      _groupMembersRefsTable(_$FinanceDatabase db) =>
          MultiTypedResultKey.fromTable(db.groupMembers,
              aliasName:
                  $_aliasNameGenerator(db.groups.id, db.groupMembers.groupId));

  $$GroupMembersTableProcessedTableManager get groupMembersRefs {
    final manager = $$GroupMembersTableTableManager($_db, $_db.groupMembers)
        .filter((f) => f.groupId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_groupMembersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SharedExpensesTable, List<SharedExpense>>
      _sharedExpensesRefsTable(_$FinanceDatabase db) =>
          MultiTypedResultKey.fromTable(db.sharedExpenses,
              aliasName: $_aliasNameGenerator(
                  db.groups.id, db.sharedExpenses.groupId));

  $$SharedExpensesTableProcessedTableManager get sharedExpensesRefs {
    final manager = $$SharedExpensesTableTableManager($_db, $_db.sharedExpenses)
        .filter((f) => f.groupId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_sharedExpensesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SyncLogsTable, List<SyncLog>> _syncLogsRefsTable(
          _$FinanceDatabase db) =>
      MultiTypedResultKey.fromTable(db.syncLogs,
          aliasName: $_aliasNameGenerator(db.groups.id, db.syncLogs.groupId));

  $$SyncLogsTableProcessedTableManager get syncLogsRefs {
    final manager = $$SyncLogsTableTableManager($_db, $_db.syncLogs)
        .filter((f) => f.groupId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_syncLogsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$GroupsTableFilterComposer
    extends Composer<_$FinanceDatabase, $GroupsTable> {
  $$GroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupKey => $composableBuilder(
      column: $table.groupKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get colorHex => $composableBuilder(
      column: $table.colorHex, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerDeviceIdHash => $composableBuilder(
      column: $table.ownerDeviceIdHash,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get disabledAt => $composableBuilder(
      column: $table.disabledAt, builder: (column) => ColumnFilters(column));

  Expression<bool> groupMembersRefs(
      Expression<bool> Function($$GroupMembersTableFilterComposer f) f) {
    final $$GroupMembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.groupMembers,
        getReferencedColumn: (t) => t.groupId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupMembersTableFilterComposer(
              $db: $db,
              $table: $db.groupMembers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> sharedExpensesRefs(
      Expression<bool> Function($$SharedExpensesTableFilterComposer f) f) {
    final $$SharedExpensesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sharedExpenses,
        getReferencedColumn: (t) => t.groupId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SharedExpensesTableFilterComposer(
              $db: $db,
              $table: $db.sharedExpenses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> syncLogsRefs(
      Expression<bool> Function($$SyncLogsTableFilterComposer f) f) {
    final $$SyncLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.syncLogs,
        getReferencedColumn: (t) => t.groupId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SyncLogsTableFilterComposer(
              $db: $db,
              $table: $db.syncLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$GroupsTableOrderingComposer
    extends Composer<_$FinanceDatabase, $GroupsTable> {
  $$GroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupKey => $composableBuilder(
      column: $table.groupKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get colorHex => $composableBuilder(
      column: $table.colorHex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerDeviceIdHash => $composableBuilder(
      column: $table.ownerDeviceIdHash,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get disabledAt => $composableBuilder(
      column: $table.disabledAt, builder: (column) => ColumnOrderings(column));
}

class $$GroupsTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $GroupsTable> {
  $$GroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get groupKey =>
      $composableBuilder(column: $table.groupKey, builder: (column) => column);

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => column);

  GeneratedColumn<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified, builder: (column) => column);

  GeneratedColumn<String> get ownerDeviceIdHash => $composableBuilder(
      column: $table.ownerDeviceIdHash, builder: (column) => column);

  GeneratedColumn<DateTime> get disabledAt => $composableBuilder(
      column: $table.disabledAt, builder: (column) => column);

  Expression<T> groupMembersRefs<T extends Object>(
      Expression<T> Function($$GroupMembersTableAnnotationComposer a) f) {
    final $$GroupMembersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.groupMembers,
        getReferencedColumn: (t) => t.groupId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupMembersTableAnnotationComposer(
              $db: $db,
              $table: $db.groupMembers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> sharedExpensesRefs<T extends Object>(
      Expression<T> Function($$SharedExpensesTableAnnotationComposer a) f) {
    final $$SharedExpensesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sharedExpenses,
        getReferencedColumn: (t) => t.groupId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SharedExpensesTableAnnotationComposer(
              $db: $db,
              $table: $db.sharedExpenses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> syncLogsRefs<T extends Object>(
      Expression<T> Function($$SyncLogsTableAnnotationComposer a) f) {
    final $$SyncLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.syncLogs,
        getReferencedColumn: (t) => t.groupId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SyncLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.syncLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$GroupsTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $GroupsTable,
    Group,
    $$GroupsTableFilterComposer,
    $$GroupsTableOrderingComposer,
    $$GroupsTableAnnotationComposer,
    $$GroupsTableCreateCompanionBuilder,
    $$GroupsTableUpdateCompanionBuilder,
    (Group, $$GroupsTableReferences),
    Group,
    PrefetchHooks Function(
        {bool groupMembersRefs, bool sharedExpensesRefs, bool syncLogsRefs})> {
  $$GroupsTableTableManager(_$FinanceDatabase db, $GroupsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> groupKey = const Value.absent(),
            Value<String> colorHex = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<String?> ownerDeviceIdHash = const Value.absent(),
            Value<DateTime?> disabledAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GroupsCompanion(
            id: id,
            name: name,
            groupKey: groupKey,
            colorHex: colorHex,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            ownerDeviceIdHash: ownerDeviceIdHash,
            disabledAt: disabledAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String name,
            Value<String> groupKey = const Value.absent(),
            required String colorHex,
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<String?> ownerDeviceIdHash = const Value.absent(),
            Value<DateTime?> disabledAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GroupsCompanion.insert(
            id: id,
            name: name,
            groupKey: groupKey,
            colorHex: colorHex,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            ownerDeviceIdHash: ownerDeviceIdHash,
            disabledAt: disabledAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$GroupsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {groupMembersRefs = false,
              sharedExpensesRefs = false,
              syncLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (groupMembersRefs) db.groupMembers,
                if (sharedExpensesRefs) db.sharedExpenses,
                if (syncLogsRefs) db.syncLogs
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (groupMembersRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$GroupsTableReferences._groupMembersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$GroupsTableReferences(db, table, p0)
                                .groupMembersRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.groupId == item.id),
                        typedResults: items),
                  if (sharedExpensesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$GroupsTableReferences
                            ._sharedExpensesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$GroupsTableReferences(db, table, p0)
                                .sharedExpensesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.groupId == item.id),
                        typedResults: items),
                  if (syncLogsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$GroupsTableReferences._syncLogsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$GroupsTableReferences(db, table, p0).syncLogsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.groupId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$GroupsTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $GroupsTable,
    Group,
    $$GroupsTableFilterComposer,
    $$GroupsTableOrderingComposer,
    $$GroupsTableAnnotationComposer,
    $$GroupsTableCreateCompanionBuilder,
    $$GroupsTableUpdateCompanionBuilder,
    (Group, $$GroupsTableReferences),
    Group,
    PrefetchHooks Function(
        {bool groupMembersRefs, bool sharedExpensesRefs, bool syncLogsRefs})>;
typedef $$GroupMembersTableCreateCompanionBuilder = GroupMembersCompanion
    Function({
  Value<String> id,
  required String groupId,
  required String name,
  required String deviceIdHash,
  Value<bool> isCurrentDevice,
  Value<DateTime> dateJoined,
  Value<int> rowid,
});
typedef $$GroupMembersTableUpdateCompanionBuilder = GroupMembersCompanion
    Function({
  Value<String> id,
  Value<String> groupId,
  Value<String> name,
  Value<String> deviceIdHash,
  Value<bool> isCurrentDevice,
  Value<DateTime> dateJoined,
  Value<int> rowid,
});

final class $$GroupMembersTableReferences
    extends BaseReferences<_$FinanceDatabase, $GroupMembersTable, GroupMember> {
  $$GroupMembersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GroupsTable _groupIdTable(_$FinanceDatabase db) => db.groups
      .createAlias($_aliasNameGenerator(db.groupMembers.groupId, db.groups.id));

  $$GroupsTableProcessedTableManager? get groupId {
    if ($_item.groupId == null) return null;
    final manager = $$GroupsTableTableManager($_db, $_db.groups)
        .filter((f) => f.id($_item.groupId!));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$SharedExpensesTable, List<SharedExpense>>
      _sharedExpensesRefsTable(_$FinanceDatabase db) =>
          MultiTypedResultKey.fromTable(db.sharedExpenses,
              aliasName: $_aliasNameGenerator(
                  db.groupMembers.id, db.sharedExpenses.payerId));

  $$SharedExpensesTableProcessedTableManager get sharedExpensesRefs {
    final manager = $$SharedExpensesTableTableManager($_db, $_db.sharedExpenses)
        .filter((f) => f.payerId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_sharedExpensesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$GroupMembersTableFilterComposer
    extends Composer<_$FinanceDatabase, $GroupMembersTable> {
  $$GroupMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceIdHash => $composableBuilder(
      column: $table.deviceIdHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCurrentDevice => $composableBuilder(
      column: $table.isCurrentDevice,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateJoined => $composableBuilder(
      column: $table.dateJoined, builder: (column) => ColumnFilters(column));

  $$GroupsTableFilterComposer get groupId {
    final $$GroupsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.groupId,
        referencedTable: $db.groups,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupsTableFilterComposer(
              $db: $db,
              $table: $db.groups,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> sharedExpensesRefs(
      Expression<bool> Function($$SharedExpensesTableFilterComposer f) f) {
    final $$SharedExpensesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sharedExpenses,
        getReferencedColumn: (t) => t.payerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SharedExpensesTableFilterComposer(
              $db: $db,
              $table: $db.sharedExpenses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$GroupMembersTableOrderingComposer
    extends Composer<_$FinanceDatabase, $GroupMembersTable> {
  $$GroupMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceIdHash => $composableBuilder(
      column: $table.deviceIdHash,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCurrentDevice => $composableBuilder(
      column: $table.isCurrentDevice,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateJoined => $composableBuilder(
      column: $table.dateJoined, builder: (column) => ColumnOrderings(column));

  $$GroupsTableOrderingComposer get groupId {
    final $$GroupsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.groupId,
        referencedTable: $db.groups,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupsTableOrderingComposer(
              $db: $db,
              $table: $db.groups,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$GroupMembersTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $GroupMembersTable> {
  $$GroupMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get deviceIdHash => $composableBuilder(
      column: $table.deviceIdHash, builder: (column) => column);

  GeneratedColumn<bool> get isCurrentDevice => $composableBuilder(
      column: $table.isCurrentDevice, builder: (column) => column);

  GeneratedColumn<DateTime> get dateJoined => $composableBuilder(
      column: $table.dateJoined, builder: (column) => column);

  $$GroupsTableAnnotationComposer get groupId {
    final $$GroupsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.groupId,
        referencedTable: $db.groups,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupsTableAnnotationComposer(
              $db: $db,
              $table: $db.groups,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> sharedExpensesRefs<T extends Object>(
      Expression<T> Function($$SharedExpensesTableAnnotationComposer a) f) {
    final $$SharedExpensesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sharedExpenses,
        getReferencedColumn: (t) => t.payerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SharedExpensesTableAnnotationComposer(
              $db: $db,
              $table: $db.sharedExpenses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$GroupMembersTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $GroupMembersTable,
    GroupMember,
    $$GroupMembersTableFilterComposer,
    $$GroupMembersTableOrderingComposer,
    $$GroupMembersTableAnnotationComposer,
    $$GroupMembersTableCreateCompanionBuilder,
    $$GroupMembersTableUpdateCompanionBuilder,
    (GroupMember, $$GroupMembersTableReferences),
    GroupMember,
    PrefetchHooks Function({bool groupId, bool sharedExpensesRefs})> {
  $$GroupMembersTableTableManager(
      _$FinanceDatabase db, $GroupMembersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GroupMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GroupMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GroupMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> groupId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> deviceIdHash = const Value.absent(),
            Value<bool> isCurrentDevice = const Value.absent(),
            Value<DateTime> dateJoined = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GroupMembersCompanion(
            id: id,
            groupId: groupId,
            name: name,
            deviceIdHash: deviceIdHash,
            isCurrentDevice: isCurrentDevice,
            dateJoined: dateJoined,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String groupId,
            required String name,
            required String deviceIdHash,
            Value<bool> isCurrentDevice = const Value.absent(),
            Value<DateTime> dateJoined = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GroupMembersCompanion.insert(
            id: id,
            groupId: groupId,
            name: name,
            deviceIdHash: deviceIdHash,
            isCurrentDevice: isCurrentDevice,
            dateJoined: dateJoined,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$GroupMembersTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {groupId = false, sharedExpensesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sharedExpensesRefs) db.sharedExpenses
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (groupId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.groupId,
                    referencedTable:
                        $$GroupMembersTableReferences._groupIdTable(db),
                    referencedColumn:
                        $$GroupMembersTableReferences._groupIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sharedExpensesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$GroupMembersTableReferences
                            ._sharedExpensesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$GroupMembersTableReferences(db, table, p0)
                                .sharedExpensesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.payerId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$GroupMembersTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $GroupMembersTable,
    GroupMember,
    $$GroupMembersTableFilterComposer,
    $$GroupMembersTableOrderingComposer,
    $$GroupMembersTableAnnotationComposer,
    $$GroupMembersTableCreateCompanionBuilder,
    $$GroupMembersTableUpdateCompanionBuilder,
    (GroupMember, $$GroupMembersTableReferences),
    GroupMember,
    PrefetchHooks Function({bool groupId, bool sharedExpensesRefs})>;
typedef $$SharedExpensesTableCreateCompanionBuilder = SharedExpensesCompanion
    Function({
  Value<String> id,
  required String groupId,
  required String transactionId,
  required String payerId,
  required String splitsJson,
  required double totalAmount,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  Value<int> rowid,
});
typedef $$SharedExpensesTableUpdateCompanionBuilder = SharedExpensesCompanion
    Function({
  Value<String> id,
  Value<String> groupId,
  Value<String> transactionId,
  Value<String> payerId,
  Value<String> splitsJson,
  Value<double> totalAmount,
  Value<DateTime> dateCreated,
  Value<DateTime?> dateTimeModified,
  Value<int> rowid,
});

final class $$SharedExpensesTableReferences extends BaseReferences<
    _$FinanceDatabase, $SharedExpensesTable, SharedExpense> {
  $$SharedExpensesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $GroupsTable _groupIdTable(_$FinanceDatabase db) =>
      db.groups.createAlias(
          $_aliasNameGenerator(db.sharedExpenses.groupId, db.groups.id));

  $$GroupsTableProcessedTableManager? get groupId {
    if ($_item.groupId == null) return null;
    final manager = $$GroupsTableTableManager($_db, $_db.groups)
        .filter((f) => f.id($_item.groupId!));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $TransactionsTable _transactionIdTable(_$FinanceDatabase db) =>
      db.transactions.createAlias($_aliasNameGenerator(
          db.sharedExpenses.transactionId, db.transactions.transactionPk));

  $$TransactionsTableProcessedTableManager? get transactionId {
    if ($_item.transactionId == null) return null;
    final manager = $$TransactionsTableTableManager($_db, $_db.transactions)
        .filter((f) => f.transactionPk($_item.transactionId!));
    final item = $_typedResult.readTableOrNull(_transactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $GroupMembersTable _payerIdTable(_$FinanceDatabase db) =>
      db.groupMembers.createAlias(
          $_aliasNameGenerator(db.sharedExpenses.payerId, db.groupMembers.id));

  $$GroupMembersTableProcessedTableManager? get payerId {
    if ($_item.payerId == null) return null;
    final manager = $$GroupMembersTableTableManager($_db, $_db.groupMembers)
        .filter((f) => f.id($_item.payerId!));
    final item = $_typedResult.readTableOrNull(_payerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SharedExpensesTableFilterComposer
    extends Composer<_$FinanceDatabase, $SharedExpensesTable> {
  $$SharedExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get splitsJson => $composableBuilder(
      column: $table.splitsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalAmount => $composableBuilder(
      column: $table.totalAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnFilters(column));

  $$GroupsTableFilterComposer get groupId {
    final $$GroupsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.groupId,
        referencedTable: $db.groups,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupsTableFilterComposer(
              $db: $db,
              $table: $db.groups,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TransactionsTableFilterComposer get transactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionId,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.transactionPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableFilterComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$GroupMembersTableFilterComposer get payerId {
    final $$GroupMembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.payerId,
        referencedTable: $db.groupMembers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupMembersTableFilterComposer(
              $db: $db,
              $table: $db.groupMembers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SharedExpensesTableOrderingComposer
    extends Composer<_$FinanceDatabase, $SharedExpensesTable> {
  $$SharedExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get splitsJson => $composableBuilder(
      column: $table.splitsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalAmount => $composableBuilder(
      column: $table.totalAmount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified,
      builder: (column) => ColumnOrderings(column));

  $$GroupsTableOrderingComposer get groupId {
    final $$GroupsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.groupId,
        referencedTable: $db.groups,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupsTableOrderingComposer(
              $db: $db,
              $table: $db.groups,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TransactionsTableOrderingComposer get transactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionId,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.transactionPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableOrderingComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$GroupMembersTableOrderingComposer get payerId {
    final $$GroupMembersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.payerId,
        referencedTable: $db.groupMembers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupMembersTableOrderingComposer(
              $db: $db,
              $table: $db.groupMembers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SharedExpensesTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $SharedExpensesTable> {
  $$SharedExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get splitsJson => $composableBuilder(
      column: $table.splitsJson, builder: (column) => column);

  GeneratedColumn<double> get totalAmount => $composableBuilder(
      column: $table.totalAmount, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated, builder: (column) => column);

  GeneratedColumn<DateTime> get dateTimeModified => $composableBuilder(
      column: $table.dateTimeModified, builder: (column) => column);

  $$GroupsTableAnnotationComposer get groupId {
    final $$GroupsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.groupId,
        referencedTable: $db.groups,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupsTableAnnotationComposer(
              $db: $db,
              $table: $db.groups,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TransactionsTableAnnotationComposer get transactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionId,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.transactionPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableAnnotationComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$GroupMembersTableAnnotationComposer get payerId {
    final $$GroupMembersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.payerId,
        referencedTable: $db.groupMembers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupMembersTableAnnotationComposer(
              $db: $db,
              $table: $db.groupMembers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SharedExpensesTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $SharedExpensesTable,
    SharedExpense,
    $$SharedExpensesTableFilterComposer,
    $$SharedExpensesTableOrderingComposer,
    $$SharedExpensesTableAnnotationComposer,
    $$SharedExpensesTableCreateCompanionBuilder,
    $$SharedExpensesTableUpdateCompanionBuilder,
    (SharedExpense, $$SharedExpensesTableReferences),
    SharedExpense,
    PrefetchHooks Function({bool groupId, bool transactionId, bool payerId})> {
  $$SharedExpensesTableTableManager(
      _$FinanceDatabase db, $SharedExpensesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SharedExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SharedExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SharedExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> groupId = const Value.absent(),
            Value<String> transactionId = const Value.absent(),
            Value<String> payerId = const Value.absent(),
            Value<String> splitsJson = const Value.absent(),
            Value<double> totalAmount = const Value.absent(),
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SharedExpensesCompanion(
            id: id,
            groupId: groupId,
            transactionId: transactionId,
            payerId: payerId,
            splitsJson: splitsJson,
            totalAmount: totalAmount,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String groupId,
            required String transactionId,
            required String payerId,
            required String splitsJson,
            required double totalAmount,
            Value<DateTime> dateCreated = const Value.absent(),
            Value<DateTime?> dateTimeModified = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SharedExpensesCompanion.insert(
            id: id,
            groupId: groupId,
            transactionId: transactionId,
            payerId: payerId,
            splitsJson: splitsJson,
            totalAmount: totalAmount,
            dateCreated: dateCreated,
            dateTimeModified: dateTimeModified,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SharedExpensesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {groupId = false, transactionId = false, payerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (groupId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.groupId,
                    referencedTable:
                        $$SharedExpensesTableReferences._groupIdTable(db),
                    referencedColumn:
                        $$SharedExpensesTableReferences._groupIdTable(db).id,
                  ) as T;
                }
                if (transactionId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.transactionId,
                    referencedTable:
                        $$SharedExpensesTableReferences._transactionIdTable(db),
                    referencedColumn: $$SharedExpensesTableReferences
                        ._transactionIdTable(db)
                        .transactionPk,
                  ) as T;
                }
                if (payerId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.payerId,
                    referencedTable:
                        $$SharedExpensesTableReferences._payerIdTable(db),
                    referencedColumn:
                        $$SharedExpensesTableReferences._payerIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SharedExpensesTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $SharedExpensesTable,
    SharedExpense,
    $$SharedExpensesTableFilterComposer,
    $$SharedExpensesTableOrderingComposer,
    $$SharedExpensesTableAnnotationComposer,
    $$SharedExpensesTableCreateCompanionBuilder,
    $$SharedExpensesTableUpdateCompanionBuilder,
    (SharedExpense, $$SharedExpensesTableReferences),
    SharedExpense,
    PrefetchHooks Function({bool groupId, bool transactionId, bool payerId})>;
typedef $$SyncLogsTableCreateCompanionBuilder = SyncLogsCompanion Function({
  Value<String> id,
  required String groupId,
  required String deviceIdHash,
  required DateTime lastSyncedAt,
  Value<int> rowid,
});
typedef $$SyncLogsTableUpdateCompanionBuilder = SyncLogsCompanion Function({
  Value<String> id,
  Value<String> groupId,
  Value<String> deviceIdHash,
  Value<DateTime> lastSyncedAt,
  Value<int> rowid,
});

final class $$SyncLogsTableReferences
    extends BaseReferences<_$FinanceDatabase, $SyncLogsTable, SyncLog> {
  $$SyncLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GroupsTable _groupIdTable(_$FinanceDatabase db) => db.groups
      .createAlias($_aliasNameGenerator(db.syncLogs.groupId, db.groups.id));

  $$GroupsTableProcessedTableManager? get groupId {
    if ($_item.groupId == null) return null;
    final manager = $$GroupsTableTableManager($_db, $_db.groups)
        .filter((f) => f.id($_item.groupId!));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SyncLogsTableFilterComposer
    extends Composer<_$FinanceDatabase, $SyncLogsTable> {
  $$SyncLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceIdHash => $composableBuilder(
      column: $table.deviceIdHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));

  $$GroupsTableFilterComposer get groupId {
    final $$GroupsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.groupId,
        referencedTable: $db.groups,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupsTableFilterComposer(
              $db: $db,
              $table: $db.groups,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SyncLogsTableOrderingComposer
    extends Composer<_$FinanceDatabase, $SyncLogsTable> {
  $$SyncLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceIdHash => $composableBuilder(
      column: $table.deviceIdHash,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));

  $$GroupsTableOrderingComposer get groupId {
    final $$GroupsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.groupId,
        referencedTable: $db.groups,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupsTableOrderingComposer(
              $db: $db,
              $table: $db.groups,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SyncLogsTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $SyncLogsTable> {
  $$SyncLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceIdHash => $composableBuilder(
      column: $table.deviceIdHash, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);

  $$GroupsTableAnnotationComposer get groupId {
    final $$GroupsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.groupId,
        referencedTable: $db.groups,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GroupsTableAnnotationComposer(
              $db: $db,
              $table: $db.groups,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SyncLogsTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $SyncLogsTable,
    SyncLog,
    $$SyncLogsTableFilterComposer,
    $$SyncLogsTableOrderingComposer,
    $$SyncLogsTableAnnotationComposer,
    $$SyncLogsTableCreateCompanionBuilder,
    $$SyncLogsTableUpdateCompanionBuilder,
    (SyncLog, $$SyncLogsTableReferences),
    SyncLog,
    PrefetchHooks Function({bool groupId})> {
  $$SyncLogsTableTableManager(_$FinanceDatabase db, $SyncLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> groupId = const Value.absent(),
            Value<String> deviceIdHash = const Value.absent(),
            Value<DateTime> lastSyncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncLogsCompanion(
            id: id,
            groupId: groupId,
            deviceIdHash: deviceIdHash,
            lastSyncedAt: lastSyncedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String groupId,
            required String deviceIdHash,
            required DateTime lastSyncedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncLogsCompanion.insert(
            id: id,
            groupId: groupId,
            deviceIdHash: deviceIdHash,
            lastSyncedAt: lastSyncedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$SyncLogsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({groupId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (groupId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.groupId,
                    referencedTable:
                        $$SyncLogsTableReferences._groupIdTable(db),
                    referencedColumn:
                        $$SyncLogsTableReferences._groupIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SyncLogsTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $SyncLogsTable,
    SyncLog,
    $$SyncLogsTableFilterComposer,
    $$SyncLogsTableOrderingComposer,
    $$SyncLogsTableAnnotationComposer,
    $$SyncLogsTableCreateCompanionBuilder,
    $$SyncLogsTableUpdateCompanionBuilder,
    (SyncLog, $$SyncLogsTableReferences),
    SyncLog,
    PrefetchHooks Function({bool groupId})>;
typedef $$CloudGroupsTableCreateCompanionBuilder = CloudGroupsCompanion
    Function({
  required String id,
  required String name,
  Value<String?> colorHex,
  required String currency,
  Value<bool> simplifyDebts,
  Value<bool> membersCanInvite,
  Value<DateTime?> archivedAt,
  required DateTime updatedAt,
  required int version,
  Value<String?> myMemberId,
  required String myStatus,
  required String myRole,
  Value<int> rowid,
});
typedef $$CloudGroupsTableUpdateCompanionBuilder = CloudGroupsCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String?> colorHex,
  Value<String> currency,
  Value<bool> simplifyDebts,
  Value<bool> membersCanInvite,
  Value<DateTime?> archivedAt,
  Value<DateTime> updatedAt,
  Value<int> version,
  Value<String?> myMemberId,
  Value<String> myStatus,
  Value<String> myRole,
  Value<int> rowid,
});

class $$CloudGroupsTableFilterComposer
    extends Composer<_$FinanceDatabase, $CloudGroupsTable> {
  $$CloudGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get colorHex => $composableBuilder(
      column: $table.colorHex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get simplifyDebts => $composableBuilder(
      column: $table.simplifyDebts, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get membersCanInvite => $composableBuilder(
      column: $table.membersCanInvite,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get archivedAt => $composableBuilder(
      column: $table.archivedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get myMemberId => $composableBuilder(
      column: $table.myMemberId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get myStatus => $composableBuilder(
      column: $table.myStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get myRole => $composableBuilder(
      column: $table.myRole, builder: (column) => ColumnFilters(column));
}

class $$CloudGroupsTableOrderingComposer
    extends Composer<_$FinanceDatabase, $CloudGroupsTable> {
  $$CloudGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get colorHex => $composableBuilder(
      column: $table.colorHex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get simplifyDebts => $composableBuilder(
      column: $table.simplifyDebts,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get membersCanInvite => $composableBuilder(
      column: $table.membersCanInvite,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get archivedAt => $composableBuilder(
      column: $table.archivedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get myMemberId => $composableBuilder(
      column: $table.myMemberId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get myStatus => $composableBuilder(
      column: $table.myStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get myRole => $composableBuilder(
      column: $table.myRole, builder: (column) => ColumnOrderings(column));
}

class $$CloudGroupsTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $CloudGroupsTable> {
  $$CloudGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<bool> get simplifyDebts => $composableBuilder(
      column: $table.simplifyDebts, builder: (column) => column);

  GeneratedColumn<bool> get membersCanInvite => $composableBuilder(
      column: $table.membersCanInvite, builder: (column) => column);

  GeneratedColumn<DateTime> get archivedAt => $composableBuilder(
      column: $table.archivedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get myMemberId => $composableBuilder(
      column: $table.myMemberId, builder: (column) => column);

  GeneratedColumn<String> get myStatus =>
      $composableBuilder(column: $table.myStatus, builder: (column) => column);

  GeneratedColumn<String> get myRole =>
      $composableBuilder(column: $table.myRole, builder: (column) => column);
}

class $$CloudGroupsTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $CloudGroupsTable,
    CloudGroup,
    $$CloudGroupsTableFilterComposer,
    $$CloudGroupsTableOrderingComposer,
    $$CloudGroupsTableAnnotationComposer,
    $$CloudGroupsTableCreateCompanionBuilder,
    $$CloudGroupsTableUpdateCompanionBuilder,
    (
      CloudGroup,
      BaseReferences<_$FinanceDatabase, $CloudGroupsTable, CloudGroup>
    ),
    CloudGroup,
    PrefetchHooks Function()> {
  $$CloudGroupsTableTableManager(_$FinanceDatabase db, $CloudGroupsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CloudGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CloudGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CloudGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> colorHex = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<bool> simplifyDebts = const Value.absent(),
            Value<bool> membersCanInvite = const Value.absent(),
            Value<DateTime?> archivedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String?> myMemberId = const Value.absent(),
            Value<String> myStatus = const Value.absent(),
            Value<String> myRole = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudGroupsCompanion(
            id: id,
            name: name,
            colorHex: colorHex,
            currency: currency,
            simplifyDebts: simplifyDebts,
            membersCanInvite: membersCanInvite,
            archivedAt: archivedAt,
            updatedAt: updatedAt,
            version: version,
            myMemberId: myMemberId,
            myStatus: myStatus,
            myRole: myRole,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> colorHex = const Value.absent(),
            required String currency,
            Value<bool> simplifyDebts = const Value.absent(),
            Value<bool> membersCanInvite = const Value.absent(),
            Value<DateTime?> archivedAt = const Value.absent(),
            required DateTime updatedAt,
            required int version,
            Value<String?> myMemberId = const Value.absent(),
            required String myStatus,
            required String myRole,
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudGroupsCompanion.insert(
            id: id,
            name: name,
            colorHex: colorHex,
            currency: currency,
            simplifyDebts: simplifyDebts,
            membersCanInvite: membersCanInvite,
            archivedAt: archivedAt,
            updatedAt: updatedAt,
            version: version,
            myMemberId: myMemberId,
            myStatus: myStatus,
            myRole: myRole,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CloudGroupsTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $CloudGroupsTable,
    CloudGroup,
    $$CloudGroupsTableFilterComposer,
    $$CloudGroupsTableOrderingComposer,
    $$CloudGroupsTableAnnotationComposer,
    $$CloudGroupsTableCreateCompanionBuilder,
    $$CloudGroupsTableUpdateCompanionBuilder,
    (
      CloudGroup,
      BaseReferences<_$FinanceDatabase, $CloudGroupsTable, CloudGroup>
    ),
    CloudGroup,
    PrefetchHooks Function()>;
typedef $$CloudGroupMembersTableCreateCompanionBuilder
    = CloudGroupMembersCompanion Function({
  required String id,
  required String groupId,
  Value<String?> userId,
  required String displayName,
  required String role,
  required String status,
  required int version,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$CloudGroupMembersTableUpdateCompanionBuilder
    = CloudGroupMembersCompanion Function({
  Value<String> id,
  Value<String> groupId,
  Value<String?> userId,
  Value<String> displayName,
  Value<String> role,
  Value<String> status,
  Value<int> version,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$CloudGroupMembersTableFilterComposer
    extends Composer<_$FinanceDatabase, $CloudGroupMembersTable> {
  $$CloudGroupMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$CloudGroupMembersTableOrderingComposer
    extends Composer<_$FinanceDatabase, $CloudGroupMembersTable> {
  $$CloudGroupMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$CloudGroupMembersTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $CloudGroupMembersTable> {
  $$CloudGroupMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CloudGroupMembersTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $CloudGroupMembersTable,
    CloudGroupMember,
    $$CloudGroupMembersTableFilterComposer,
    $$CloudGroupMembersTableOrderingComposer,
    $$CloudGroupMembersTableAnnotationComposer,
    $$CloudGroupMembersTableCreateCompanionBuilder,
    $$CloudGroupMembersTableUpdateCompanionBuilder,
    (
      CloudGroupMember,
      BaseReferences<_$FinanceDatabase, $CloudGroupMembersTable,
          CloudGroupMember>
    ),
    CloudGroupMember,
    PrefetchHooks Function()> {
  $$CloudGroupMembersTableTableManager(
      _$FinanceDatabase db, $CloudGroupMembersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CloudGroupMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CloudGroupMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CloudGroupMembersTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> groupId = const Value.absent(),
            Value<String?> userId = const Value.absent(),
            Value<String> displayName = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudGroupMembersCompanion(
            id: id,
            groupId: groupId,
            userId: userId,
            displayName: displayName,
            role: role,
            status: status,
            version: version,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String groupId,
            Value<String?> userId = const Value.absent(),
            required String displayName,
            required String role,
            required String status,
            required int version,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudGroupMembersCompanion.insert(
            id: id,
            groupId: groupId,
            userId: userId,
            displayName: displayName,
            role: role,
            status: status,
            version: version,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CloudGroupMembersTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $CloudGroupMembersTable,
    CloudGroupMember,
    $$CloudGroupMembersTableFilterComposer,
    $$CloudGroupMembersTableOrderingComposer,
    $$CloudGroupMembersTableAnnotationComposer,
    $$CloudGroupMembersTableCreateCompanionBuilder,
    $$CloudGroupMembersTableUpdateCompanionBuilder,
    (
      CloudGroupMember,
      BaseReferences<_$FinanceDatabase, $CloudGroupMembersTable,
          CloudGroupMember>
    ),
    CloudGroupMember,
    PrefetchHooks Function()>;
typedef $$CloudExpensesTableCreateCompanionBuilder = CloudExpensesCompanion
    Function({
  required String id,
  required String groupId,
  required String title,
  required int amountMinor,
  required String currency,
  required String categoryKey,
  required DateTime spentAt,
  required String splitMethod,
  Value<String?> createdBy,
  Value<DateTime?> deletedAt,
  required DateTime updatedAt,
  required int version,
  Value<String> revisionsJson,
  Value<int> rowid,
});
typedef $$CloudExpensesTableUpdateCompanionBuilder = CloudExpensesCompanion
    Function({
  Value<String> id,
  Value<String> groupId,
  Value<String> title,
  Value<int> amountMinor,
  Value<String> currency,
  Value<String> categoryKey,
  Value<DateTime> spentAt,
  Value<String> splitMethod,
  Value<String?> createdBy,
  Value<DateTime?> deletedAt,
  Value<DateTime> updatedAt,
  Value<int> version,
  Value<String> revisionsJson,
  Value<int> rowid,
});

class $$CloudExpensesTableFilterComposer
    extends Composer<_$FinanceDatabase, $CloudExpensesTable> {
  $$CloudExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountMinor => $composableBuilder(
      column: $table.amountMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryKey => $composableBuilder(
      column: $table.categoryKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get spentAt => $composableBuilder(
      column: $table.spentAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get splitMethod => $composableBuilder(
      column: $table.splitMethod, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get revisionsJson => $composableBuilder(
      column: $table.revisionsJson, builder: (column) => ColumnFilters(column));
}

class $$CloudExpensesTableOrderingComposer
    extends Composer<_$FinanceDatabase, $CloudExpensesTable> {
  $$CloudExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountMinor => $composableBuilder(
      column: $table.amountMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryKey => $composableBuilder(
      column: $table.categoryKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get spentAt => $composableBuilder(
      column: $table.spentAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get splitMethod => $composableBuilder(
      column: $table.splitMethod, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get revisionsJson => $composableBuilder(
      column: $table.revisionsJson,
      builder: (column) => ColumnOrderings(column));
}

class $$CloudExpensesTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $CloudExpensesTable> {
  $$CloudExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
      column: $table.amountMinor, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get categoryKey => $composableBuilder(
      column: $table.categoryKey, builder: (column) => column);

  GeneratedColumn<DateTime> get spentAt =>
      $composableBuilder(column: $table.spentAt, builder: (column) => column);

  GeneratedColumn<String> get splitMethod => $composableBuilder(
      column: $table.splitMethod, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get revisionsJson => $composableBuilder(
      column: $table.revisionsJson, builder: (column) => column);
}

class $$CloudExpensesTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $CloudExpensesTable,
    CloudExpense,
    $$CloudExpensesTableFilterComposer,
    $$CloudExpensesTableOrderingComposer,
    $$CloudExpensesTableAnnotationComposer,
    $$CloudExpensesTableCreateCompanionBuilder,
    $$CloudExpensesTableUpdateCompanionBuilder,
    (
      CloudExpense,
      BaseReferences<_$FinanceDatabase, $CloudExpensesTable, CloudExpense>
    ),
    CloudExpense,
    PrefetchHooks Function()> {
  $$CloudExpensesTableTableManager(
      _$FinanceDatabase db, $CloudExpensesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CloudExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CloudExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CloudExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> groupId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<int> amountMinor = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String> categoryKey = const Value.absent(),
            Value<DateTime> spentAt = const Value.absent(),
            Value<String> splitMethod = const Value.absent(),
            Value<String?> createdBy = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> revisionsJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudExpensesCompanion(
            id: id,
            groupId: groupId,
            title: title,
            amountMinor: amountMinor,
            currency: currency,
            categoryKey: categoryKey,
            spentAt: spentAt,
            splitMethod: splitMethod,
            createdBy: createdBy,
            deletedAt: deletedAt,
            updatedAt: updatedAt,
            version: version,
            revisionsJson: revisionsJson,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String groupId,
            required String title,
            required int amountMinor,
            required String currency,
            required String categoryKey,
            required DateTime spentAt,
            required String splitMethod,
            Value<String?> createdBy = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            required DateTime updatedAt,
            required int version,
            Value<String> revisionsJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudExpensesCompanion.insert(
            id: id,
            groupId: groupId,
            title: title,
            amountMinor: amountMinor,
            currency: currency,
            categoryKey: categoryKey,
            spentAt: spentAt,
            splitMethod: splitMethod,
            createdBy: createdBy,
            deletedAt: deletedAt,
            updatedAt: updatedAt,
            version: version,
            revisionsJson: revisionsJson,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CloudExpensesTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $CloudExpensesTable,
    CloudExpense,
    $$CloudExpensesTableFilterComposer,
    $$CloudExpensesTableOrderingComposer,
    $$CloudExpensesTableAnnotationComposer,
    $$CloudExpensesTableCreateCompanionBuilder,
    $$CloudExpensesTableUpdateCompanionBuilder,
    (
      CloudExpense,
      BaseReferences<_$FinanceDatabase, $CloudExpensesTable, CloudExpense>
    ),
    CloudExpense,
    PrefetchHooks Function()>;
typedef $$CloudExpensePayersTableCreateCompanionBuilder
    = CloudExpensePayersCompanion Function({
  required String expenseId,
  required String memberId,
  required int paidMinor,
  Value<int> rowid,
});
typedef $$CloudExpensePayersTableUpdateCompanionBuilder
    = CloudExpensePayersCompanion Function({
  Value<String> expenseId,
  Value<String> memberId,
  Value<int> paidMinor,
  Value<int> rowid,
});

class $$CloudExpensePayersTableFilterComposer
    extends Composer<_$FinanceDatabase, $CloudExpensePayersTable> {
  $$CloudExpensePayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get expenseId => $composableBuilder(
      column: $table.expenseId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get memberId => $composableBuilder(
      column: $table.memberId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get paidMinor => $composableBuilder(
      column: $table.paidMinor, builder: (column) => ColumnFilters(column));
}

class $$CloudExpensePayersTableOrderingComposer
    extends Composer<_$FinanceDatabase, $CloudExpensePayersTable> {
  $$CloudExpensePayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get expenseId => $composableBuilder(
      column: $table.expenseId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get memberId => $composableBuilder(
      column: $table.memberId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get paidMinor => $composableBuilder(
      column: $table.paidMinor, builder: (column) => ColumnOrderings(column));
}

class $$CloudExpensePayersTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $CloudExpensePayersTable> {
  $$CloudExpensePayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get expenseId =>
      $composableBuilder(column: $table.expenseId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<int> get paidMinor =>
      $composableBuilder(column: $table.paidMinor, builder: (column) => column);
}

class $$CloudExpensePayersTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $CloudExpensePayersTable,
    CloudExpensePayer,
    $$CloudExpensePayersTableFilterComposer,
    $$CloudExpensePayersTableOrderingComposer,
    $$CloudExpensePayersTableAnnotationComposer,
    $$CloudExpensePayersTableCreateCompanionBuilder,
    $$CloudExpensePayersTableUpdateCompanionBuilder,
    (
      CloudExpensePayer,
      BaseReferences<_$FinanceDatabase, $CloudExpensePayersTable,
          CloudExpensePayer>
    ),
    CloudExpensePayer,
    PrefetchHooks Function()> {
  $$CloudExpensePayersTableTableManager(
      _$FinanceDatabase db, $CloudExpensePayersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CloudExpensePayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CloudExpensePayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CloudExpensePayersTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> expenseId = const Value.absent(),
            Value<String> memberId = const Value.absent(),
            Value<int> paidMinor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudExpensePayersCompanion(
            expenseId: expenseId,
            memberId: memberId,
            paidMinor: paidMinor,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String expenseId,
            required String memberId,
            required int paidMinor,
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudExpensePayersCompanion.insert(
            expenseId: expenseId,
            memberId: memberId,
            paidMinor: paidMinor,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CloudExpensePayersTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $CloudExpensePayersTable,
    CloudExpensePayer,
    $$CloudExpensePayersTableFilterComposer,
    $$CloudExpensePayersTableOrderingComposer,
    $$CloudExpensePayersTableAnnotationComposer,
    $$CloudExpensePayersTableCreateCompanionBuilder,
    $$CloudExpensePayersTableUpdateCompanionBuilder,
    (
      CloudExpensePayer,
      BaseReferences<_$FinanceDatabase, $CloudExpensePayersTable,
          CloudExpensePayer>
    ),
    CloudExpensePayer,
    PrefetchHooks Function()>;
typedef $$CloudExpenseSharesTableCreateCompanionBuilder
    = CloudExpenseSharesCompanion Function({
  required String expenseId,
  required String memberId,
  required int owedMinor,
  Value<double?> shareInput,
  Value<int> rowid,
});
typedef $$CloudExpenseSharesTableUpdateCompanionBuilder
    = CloudExpenseSharesCompanion Function({
  Value<String> expenseId,
  Value<String> memberId,
  Value<int> owedMinor,
  Value<double?> shareInput,
  Value<int> rowid,
});

class $$CloudExpenseSharesTableFilterComposer
    extends Composer<_$FinanceDatabase, $CloudExpenseSharesTable> {
  $$CloudExpenseSharesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get expenseId => $composableBuilder(
      column: $table.expenseId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get memberId => $composableBuilder(
      column: $table.memberId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get owedMinor => $composableBuilder(
      column: $table.owedMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get shareInput => $composableBuilder(
      column: $table.shareInput, builder: (column) => ColumnFilters(column));
}

class $$CloudExpenseSharesTableOrderingComposer
    extends Composer<_$FinanceDatabase, $CloudExpenseSharesTable> {
  $$CloudExpenseSharesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get expenseId => $composableBuilder(
      column: $table.expenseId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get memberId => $composableBuilder(
      column: $table.memberId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get owedMinor => $composableBuilder(
      column: $table.owedMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get shareInput => $composableBuilder(
      column: $table.shareInput, builder: (column) => ColumnOrderings(column));
}

class $$CloudExpenseSharesTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $CloudExpenseSharesTable> {
  $$CloudExpenseSharesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get expenseId =>
      $composableBuilder(column: $table.expenseId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<int> get owedMinor =>
      $composableBuilder(column: $table.owedMinor, builder: (column) => column);

  GeneratedColumn<double> get shareInput => $composableBuilder(
      column: $table.shareInput, builder: (column) => column);
}

class $$CloudExpenseSharesTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $CloudExpenseSharesTable,
    CloudExpenseShare,
    $$CloudExpenseSharesTableFilterComposer,
    $$CloudExpenseSharesTableOrderingComposer,
    $$CloudExpenseSharesTableAnnotationComposer,
    $$CloudExpenseSharesTableCreateCompanionBuilder,
    $$CloudExpenseSharesTableUpdateCompanionBuilder,
    (
      CloudExpenseShare,
      BaseReferences<_$FinanceDatabase, $CloudExpenseSharesTable,
          CloudExpenseShare>
    ),
    CloudExpenseShare,
    PrefetchHooks Function()> {
  $$CloudExpenseSharesTableTableManager(
      _$FinanceDatabase db, $CloudExpenseSharesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CloudExpenseSharesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CloudExpenseSharesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CloudExpenseSharesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> expenseId = const Value.absent(),
            Value<String> memberId = const Value.absent(),
            Value<int> owedMinor = const Value.absent(),
            Value<double?> shareInput = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudExpenseSharesCompanion(
            expenseId: expenseId,
            memberId: memberId,
            owedMinor: owedMinor,
            shareInput: shareInput,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String expenseId,
            required String memberId,
            required int owedMinor,
            Value<double?> shareInput = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudExpenseSharesCompanion.insert(
            expenseId: expenseId,
            memberId: memberId,
            owedMinor: owedMinor,
            shareInput: shareInput,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CloudExpenseSharesTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $CloudExpenseSharesTable,
    CloudExpenseShare,
    $$CloudExpenseSharesTableFilterComposer,
    $$CloudExpenseSharesTableOrderingComposer,
    $$CloudExpenseSharesTableAnnotationComposer,
    $$CloudExpenseSharesTableCreateCompanionBuilder,
    $$CloudExpenseSharesTableUpdateCompanionBuilder,
    (
      CloudExpenseShare,
      BaseReferences<_$FinanceDatabase, $CloudExpenseSharesTable,
          CloudExpenseShare>
    ),
    CloudExpenseShare,
    PrefetchHooks Function()>;
typedef $$CloudExpenseItemsTableCreateCompanionBuilder
    = CloudExpenseItemsCompanion Function({
  required String id,
  required String expenseId,
  required int position,
  Value<String> kind,
  Value<String> split,
  required String name,
  required int amountMinor,
  Value<String?> categoryKey,
  required String sharesJson,
  Value<int> rowid,
});
typedef $$CloudExpenseItemsTableUpdateCompanionBuilder
    = CloudExpenseItemsCompanion Function({
  Value<String> id,
  Value<String> expenseId,
  Value<int> position,
  Value<String> kind,
  Value<String> split,
  Value<String> name,
  Value<int> amountMinor,
  Value<String?> categoryKey,
  Value<String> sharesJson,
  Value<int> rowid,
});

class $$CloudExpenseItemsTableFilterComposer
    extends Composer<_$FinanceDatabase, $CloudExpenseItemsTable> {
  $$CloudExpenseItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get expenseId => $composableBuilder(
      column: $table.expenseId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get split => $composableBuilder(
      column: $table.split, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountMinor => $composableBuilder(
      column: $table.amountMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryKey => $composableBuilder(
      column: $table.categoryKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharesJson => $composableBuilder(
      column: $table.sharesJson, builder: (column) => ColumnFilters(column));
}

class $$CloudExpenseItemsTableOrderingComposer
    extends Composer<_$FinanceDatabase, $CloudExpenseItemsTable> {
  $$CloudExpenseItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get expenseId => $composableBuilder(
      column: $table.expenseId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get split => $composableBuilder(
      column: $table.split, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountMinor => $composableBuilder(
      column: $table.amountMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryKey => $composableBuilder(
      column: $table.categoryKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharesJson => $composableBuilder(
      column: $table.sharesJson, builder: (column) => ColumnOrderings(column));
}

class $$CloudExpenseItemsTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $CloudExpenseItemsTable> {
  $$CloudExpenseItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expenseId =>
      $composableBuilder(column: $table.expenseId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get split =>
      $composableBuilder(column: $table.split, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
      column: $table.amountMinor, builder: (column) => column);

  GeneratedColumn<String> get categoryKey => $composableBuilder(
      column: $table.categoryKey, builder: (column) => column);

  GeneratedColumn<String> get sharesJson => $composableBuilder(
      column: $table.sharesJson, builder: (column) => column);
}

class $$CloudExpenseItemsTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $CloudExpenseItemsTable,
    CloudExpenseItem,
    $$CloudExpenseItemsTableFilterComposer,
    $$CloudExpenseItemsTableOrderingComposer,
    $$CloudExpenseItemsTableAnnotationComposer,
    $$CloudExpenseItemsTableCreateCompanionBuilder,
    $$CloudExpenseItemsTableUpdateCompanionBuilder,
    (
      CloudExpenseItem,
      BaseReferences<_$FinanceDatabase, $CloudExpenseItemsTable,
          CloudExpenseItem>
    ),
    CloudExpenseItem,
    PrefetchHooks Function()> {
  $$CloudExpenseItemsTableTableManager(
      _$FinanceDatabase db, $CloudExpenseItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CloudExpenseItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CloudExpenseItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CloudExpenseItemsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> expenseId = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> split = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> amountMinor = const Value.absent(),
            Value<String?> categoryKey = const Value.absent(),
            Value<String> sharesJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudExpenseItemsCompanion(
            id: id,
            expenseId: expenseId,
            position: position,
            kind: kind,
            split: split,
            name: name,
            amountMinor: amountMinor,
            categoryKey: categoryKey,
            sharesJson: sharesJson,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String expenseId,
            required int position,
            Value<String> kind = const Value.absent(),
            Value<String> split = const Value.absent(),
            required String name,
            required int amountMinor,
            Value<String?> categoryKey = const Value.absent(),
            required String sharesJson,
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudExpenseItemsCompanion.insert(
            id: id,
            expenseId: expenseId,
            position: position,
            kind: kind,
            split: split,
            name: name,
            amountMinor: amountMinor,
            categoryKey: categoryKey,
            sharesJson: sharesJson,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CloudExpenseItemsTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $CloudExpenseItemsTable,
    CloudExpenseItem,
    $$CloudExpenseItemsTableFilterComposer,
    $$CloudExpenseItemsTableOrderingComposer,
    $$CloudExpenseItemsTableAnnotationComposer,
    $$CloudExpenseItemsTableCreateCompanionBuilder,
    $$CloudExpenseItemsTableUpdateCompanionBuilder,
    (
      CloudExpenseItem,
      BaseReferences<_$FinanceDatabase, $CloudExpenseItemsTable,
          CloudExpenseItem>
    ),
    CloudExpenseItem,
    PrefetchHooks Function()>;
typedef $$CloudSettlementsTableCreateCompanionBuilder
    = CloudSettlementsCompanion Function({
  required String id,
  required String groupId,
  required String kind,
  required String fromMemberId,
  required String toMemberId,
  required int amountMinor,
  required String currency,
  required DateTime settledAt,
  Value<String?> method,
  Value<String?> createdBy,
  Value<DateTime?> deletedAt,
  required DateTime updatedAt,
  required int version,
  Value<int> rowid,
});
typedef $$CloudSettlementsTableUpdateCompanionBuilder
    = CloudSettlementsCompanion Function({
  Value<String> id,
  Value<String> groupId,
  Value<String> kind,
  Value<String> fromMemberId,
  Value<String> toMemberId,
  Value<int> amountMinor,
  Value<String> currency,
  Value<DateTime> settledAt,
  Value<String?> method,
  Value<String?> createdBy,
  Value<DateTime?> deletedAt,
  Value<DateTime> updatedAt,
  Value<int> version,
  Value<int> rowid,
});

class $$CloudSettlementsTableFilterComposer
    extends Composer<_$FinanceDatabase, $CloudSettlementsTable> {
  $$CloudSettlementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fromMemberId => $composableBuilder(
      column: $table.fromMemberId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get toMemberId => $composableBuilder(
      column: $table.toMemberId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountMinor => $composableBuilder(
      column: $table.amountMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get settledAt => $composableBuilder(
      column: $table.settledAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));
}

class $$CloudSettlementsTableOrderingComposer
    extends Composer<_$FinanceDatabase, $CloudSettlementsTable> {
  $$CloudSettlementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fromMemberId => $composableBuilder(
      column: $table.fromMemberId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get toMemberId => $composableBuilder(
      column: $table.toMemberId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountMinor => $composableBuilder(
      column: $table.amountMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get settledAt => $composableBuilder(
      column: $table.settledAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));
}

class $$CloudSettlementsTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $CloudSettlementsTable> {
  $$CloudSettlementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get fromMemberId => $composableBuilder(
      column: $table.fromMemberId, builder: (column) => column);

  GeneratedColumn<String> get toMemberId => $composableBuilder(
      column: $table.toMemberId, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
      column: $table.amountMinor, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<DateTime> get settledAt =>
      $composableBuilder(column: $table.settledAt, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);
}

class $$CloudSettlementsTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $CloudSettlementsTable,
    CloudSettlement,
    $$CloudSettlementsTableFilterComposer,
    $$CloudSettlementsTableOrderingComposer,
    $$CloudSettlementsTableAnnotationComposer,
    $$CloudSettlementsTableCreateCompanionBuilder,
    $$CloudSettlementsTableUpdateCompanionBuilder,
    (
      CloudSettlement,
      BaseReferences<_$FinanceDatabase, $CloudSettlementsTable, CloudSettlement>
    ),
    CloudSettlement,
    PrefetchHooks Function()> {
  $$CloudSettlementsTableTableManager(
      _$FinanceDatabase db, $CloudSettlementsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CloudSettlementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CloudSettlementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CloudSettlementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> groupId = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> fromMemberId = const Value.absent(),
            Value<String> toMemberId = const Value.absent(),
            Value<int> amountMinor = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<DateTime> settledAt = const Value.absent(),
            Value<String?> method = const Value.absent(),
            Value<String?> createdBy = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudSettlementsCompanion(
            id: id,
            groupId: groupId,
            kind: kind,
            fromMemberId: fromMemberId,
            toMemberId: toMemberId,
            amountMinor: amountMinor,
            currency: currency,
            settledAt: settledAt,
            method: method,
            createdBy: createdBy,
            deletedAt: deletedAt,
            updatedAt: updatedAt,
            version: version,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String groupId,
            required String kind,
            required String fromMemberId,
            required String toMemberId,
            required int amountMinor,
            required String currency,
            required DateTime settledAt,
            Value<String?> method = const Value.absent(),
            Value<String?> createdBy = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            required DateTime updatedAt,
            required int version,
            Value<int> rowid = const Value.absent(),
          }) =>
              CloudSettlementsCompanion.insert(
            id: id,
            groupId: groupId,
            kind: kind,
            fromMemberId: fromMemberId,
            toMemberId: toMemberId,
            amountMinor: amountMinor,
            currency: currency,
            settledAt: settledAt,
            method: method,
            createdBy: createdBy,
            deletedAt: deletedAt,
            updatedAt: updatedAt,
            version: version,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CloudSettlementsTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $CloudSettlementsTable,
    CloudSettlement,
    $$CloudSettlementsTableFilterComposer,
    $$CloudSettlementsTableOrderingComposer,
    $$CloudSettlementsTableAnnotationComposer,
    $$CloudSettlementsTableCreateCompanionBuilder,
    $$CloudSettlementsTableUpdateCompanionBuilder,
    (
      CloudSettlement,
      BaseReferences<_$FinanceDatabase, $CloudSettlementsTable, CloudSettlement>
    ),
    CloudSettlement,
    PrefetchHooks Function()>;
typedef $$CloudActivityTableCreateCompanionBuilder = CloudActivityCompanion
    Function({
  Value<int> id,
  required String groupId,
  Value<String?> actorId,
  required String kind,
  Value<String?> entityId,
  required String summaryJson,
  required DateTime createdAt,
});
typedef $$CloudActivityTableUpdateCompanionBuilder = CloudActivityCompanion
    Function({
  Value<int> id,
  Value<String> groupId,
  Value<String?> actorId,
  Value<String> kind,
  Value<String?> entityId,
  Value<String> summaryJson,
  Value<DateTime> createdAt,
});

class $$CloudActivityTableFilterComposer
    extends Composer<_$FinanceDatabase, $CloudActivityTable> {
  $$CloudActivityTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actorId => $composableBuilder(
      column: $table.actorId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get summaryJson => $composableBuilder(
      column: $table.summaryJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$CloudActivityTableOrderingComposer
    extends Composer<_$FinanceDatabase, $CloudActivityTable> {
  $$CloudActivityTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actorId => $composableBuilder(
      column: $table.actorId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get summaryJson => $composableBuilder(
      column: $table.summaryJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$CloudActivityTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $CloudActivityTable> {
  $$CloudActivityTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get actorId =>
      $composableBuilder(column: $table.actorId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get summaryJson => $composableBuilder(
      column: $table.summaryJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CloudActivityTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $CloudActivityTable,
    CloudActivityEntry,
    $$CloudActivityTableFilterComposer,
    $$CloudActivityTableOrderingComposer,
    $$CloudActivityTableAnnotationComposer,
    $$CloudActivityTableCreateCompanionBuilder,
    $$CloudActivityTableUpdateCompanionBuilder,
    (
      CloudActivityEntry,
      BaseReferences<_$FinanceDatabase, $CloudActivityTable, CloudActivityEntry>
    ),
    CloudActivityEntry,
    PrefetchHooks Function()> {
  $$CloudActivityTableTableManager(
      _$FinanceDatabase db, $CloudActivityTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CloudActivityTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CloudActivityTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CloudActivityTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> groupId = const Value.absent(),
            Value<String?> actorId = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String?> entityId = const Value.absent(),
            Value<String> summaryJson = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              CloudActivityCompanion(
            id: id,
            groupId: groupId,
            actorId: actorId,
            kind: kind,
            entityId: entityId,
            summaryJson: summaryJson,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String groupId,
            Value<String?> actorId = const Value.absent(),
            required String kind,
            Value<String?> entityId = const Value.absent(),
            required String summaryJson,
            required DateTime createdAt,
          }) =>
              CloudActivityCompanion.insert(
            id: id,
            groupId: groupId,
            actorId: actorId,
            kind: kind,
            entityId: entityId,
            summaryJson: summaryJson,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CloudActivityTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $CloudActivityTable,
    CloudActivityEntry,
    $$CloudActivityTableFilterComposer,
    $$CloudActivityTableOrderingComposer,
    $$CloudActivityTableAnnotationComposer,
    $$CloudActivityTableCreateCompanionBuilder,
    $$CloudActivityTableUpdateCompanionBuilder,
    (
      CloudActivityEntry,
      BaseReferences<_$FinanceDatabase, $CloudActivityTable, CloudActivityEntry>
    ),
    CloudActivityEntry,
    PrefetchHooks Function()>;
typedef $$SyncOutboxTableCreateCompanionBuilder = SyncOutboxCompanion Function({
  required String id,
  required String op,
  required String entityId,
  Value<String?> groupId,
  required String payloadJson,
  Value<int?> baseVersion,
  Value<String> status,
  Value<int> attempts,
  Value<DateTime?> nextAttemptAt,
  Value<String?> lastError,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$SyncOutboxTableUpdateCompanionBuilder = SyncOutboxCompanion Function({
  Value<String> id,
  Value<String> op,
  Value<String> entityId,
  Value<String?> groupId,
  Value<String> payloadJson,
  Value<int?> baseVersion,
  Value<String> status,
  Value<int> attempts,
  Value<DateTime?> nextAttemptAt,
  Value<String?> lastError,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$SyncOutboxTableFilterComposer
    extends Composer<_$FinanceDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get op => $composableBuilder(
      column: $table.op, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get baseVersion => $composableBuilder(
      column: $table.baseVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
      column: $table.nextAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$FinanceDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get op => $composableBuilder(
      column: $table.op, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get baseVersion => $composableBuilder(
      column: $table.baseVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
      column: $table.nextAttemptAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<int> get baseVersion => $composableBuilder(
      column: $table.baseVersion, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
      column: $table.nextAttemptAt, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncOutboxTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $SyncOutboxTable,
    OutboxEntry,
    $$SyncOutboxTableFilterComposer,
    $$SyncOutboxTableOrderingComposer,
    $$SyncOutboxTableAnnotationComposer,
    $$SyncOutboxTableCreateCompanionBuilder,
    $$SyncOutboxTableUpdateCompanionBuilder,
    (
      OutboxEntry,
      BaseReferences<_$FinanceDatabase, $SyncOutboxTable, OutboxEntry>
    ),
    OutboxEntry,
    PrefetchHooks Function()> {
  $$SyncOutboxTableTableManager(_$FinanceDatabase db, $SyncOutboxTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> op = const Value.absent(),
            Value<String> entityId = const Value.absent(),
            Value<String?> groupId = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<int?> baseVersion = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<DateTime?> nextAttemptAt = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncOutboxCompanion(
            id: id,
            op: op,
            entityId: entityId,
            groupId: groupId,
            payloadJson: payloadJson,
            baseVersion: baseVersion,
            status: status,
            attempts: attempts,
            nextAttemptAt: nextAttemptAt,
            lastError: lastError,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String op,
            required String entityId,
            Value<String?> groupId = const Value.absent(),
            required String payloadJson,
            Value<int?> baseVersion = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<DateTime?> nextAttemptAt = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncOutboxCompanion.insert(
            id: id,
            op: op,
            entityId: entityId,
            groupId: groupId,
            payloadJson: payloadJson,
            baseVersion: baseVersion,
            status: status,
            attempts: attempts,
            nextAttemptAt: nextAttemptAt,
            lastError: lastError,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncOutboxTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $SyncOutboxTable,
    OutboxEntry,
    $$SyncOutboxTableFilterComposer,
    $$SyncOutboxTableOrderingComposer,
    $$SyncOutboxTableAnnotationComposer,
    $$SyncOutboxTableCreateCompanionBuilder,
    $$SyncOutboxTableUpdateCompanionBuilder,
    (
      OutboxEntry,
      BaseReferences<_$FinanceDatabase, $SyncOutboxTable, OutboxEntry>
    ),
    OutboxEntry,
    PrefetchHooks Function()>;
typedef $$SyncStateTableCreateCompanionBuilder = SyncStateCompanion Function({
  Value<int> id,
  Value<String?> ownerUserId,
  Value<DateTime?> pullCursor,
  Value<int> lastActivityId,
});
typedef $$SyncStateTableUpdateCompanionBuilder = SyncStateCompanion Function({
  Value<int> id,
  Value<String?> ownerUserId,
  Value<DateTime?> pullCursor,
  Value<int> lastActivityId,
});

class $$SyncStateTableFilterComposer
    extends Composer<_$FinanceDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerUserId => $composableBuilder(
      column: $table.ownerUserId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get pullCursor => $composableBuilder(
      column: $table.pullCursor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastActivityId => $composableBuilder(
      column: $table.lastActivityId,
      builder: (column) => ColumnFilters(column));
}

class $$SyncStateTableOrderingComposer
    extends Composer<_$FinanceDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
      column: $table.ownerUserId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get pullCursor => $composableBuilder(
      column: $table.pullCursor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastActivityId => $composableBuilder(
      column: $table.lastActivityId,
      builder: (column) => ColumnOrderings(column));
}

class $$SyncStateTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
      column: $table.ownerUserId, builder: (column) => column);

  GeneratedColumn<DateTime> get pullCursor => $composableBuilder(
      column: $table.pullCursor, builder: (column) => column);

  GeneratedColumn<int> get lastActivityId => $composableBuilder(
      column: $table.lastActivityId, builder: (column) => column);
}

class $$SyncStateTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $SyncStateTable,
    SyncStateRow,
    $$SyncStateTableFilterComposer,
    $$SyncStateTableOrderingComposer,
    $$SyncStateTableAnnotationComposer,
    $$SyncStateTableCreateCompanionBuilder,
    $$SyncStateTableUpdateCompanionBuilder,
    (
      SyncStateRow,
      BaseReferences<_$FinanceDatabase, $SyncStateTable, SyncStateRow>
    ),
    SyncStateRow,
    PrefetchHooks Function()> {
  $$SyncStateTableTableManager(_$FinanceDatabase db, $SyncStateTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> ownerUserId = const Value.absent(),
            Value<DateTime?> pullCursor = const Value.absent(),
            Value<int> lastActivityId = const Value.absent(),
          }) =>
              SyncStateCompanion(
            id: id,
            ownerUserId: ownerUserId,
            pullCursor: pullCursor,
            lastActivityId: lastActivityId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> ownerUserId = const Value.absent(),
            Value<DateTime?> pullCursor = const Value.absent(),
            Value<int> lastActivityId = const Value.absent(),
          }) =>
              SyncStateCompanion.insert(
            id: id,
            ownerUserId: ownerUserId,
            pullCursor: pullCursor,
            lastActivityId: lastActivityId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncStateTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $SyncStateTable,
    SyncStateRow,
    $$SyncStateTableFilterComposer,
    $$SyncStateTableOrderingComposer,
    $$SyncStateTableAnnotationComposer,
    $$SyncStateTableCreateCompanionBuilder,
    $$SyncStateTableUpdateCompanionBuilder,
    (
      SyncStateRow,
      BaseReferences<_$FinanceDatabase, $SyncStateTable, SyncStateRow>
    ),
    SyncStateRow,
    PrefetchHooks Function()>;
typedef $$SharedCategoryMapTableCreateCompanionBuilder
    = SharedCategoryMapCompanion Function({
  required String categoryKey,
  required String localCategoryPk,
  Value<int> rowid,
});
typedef $$SharedCategoryMapTableUpdateCompanionBuilder
    = SharedCategoryMapCompanion Function({
  Value<String> categoryKey,
  Value<String> localCategoryPk,
  Value<int> rowid,
});

final class $$SharedCategoryMapTableReferences extends BaseReferences<
    _$FinanceDatabase, $SharedCategoryMapTable, SharedCategoryMapping> {
  $$SharedCategoryMapTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _localCategoryPkTable(_$FinanceDatabase db) =>
      db.categories.createAlias($_aliasNameGenerator(
          db.sharedCategoryMap.localCategoryPk, db.categories.categoryPk));

  $$CategoriesTableProcessedTableManager? get localCategoryPk {
    if ($_item.localCategoryPk == null) return null;
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.categoryPk($_item.localCategoryPk!));
    final item = $_typedResult.readTableOrNull(_localCategoryPkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SharedCategoryMapTableFilterComposer
    extends Composer<_$FinanceDatabase, $SharedCategoryMapTable> {
  $$SharedCategoryMapTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get categoryKey => $composableBuilder(
      column: $table.categoryKey, builder: (column) => ColumnFilters(column));

  $$CategoriesTableFilterComposer get localCategoryPk {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.localCategoryPk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SharedCategoryMapTableOrderingComposer
    extends Composer<_$FinanceDatabase, $SharedCategoryMapTable> {
  $$SharedCategoryMapTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get categoryKey => $composableBuilder(
      column: $table.categoryKey, builder: (column) => ColumnOrderings(column));

  $$CategoriesTableOrderingComposer get localCategoryPk {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.localCategoryPk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SharedCategoryMapTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $SharedCategoryMapTable> {
  $$SharedCategoryMapTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get categoryKey => $composableBuilder(
      column: $table.categoryKey, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get localCategoryPk {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.localCategoryPk,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.categoryPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SharedCategoryMapTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $SharedCategoryMapTable,
    SharedCategoryMapping,
    $$SharedCategoryMapTableFilterComposer,
    $$SharedCategoryMapTableOrderingComposer,
    $$SharedCategoryMapTableAnnotationComposer,
    $$SharedCategoryMapTableCreateCompanionBuilder,
    $$SharedCategoryMapTableUpdateCompanionBuilder,
    (SharedCategoryMapping, $$SharedCategoryMapTableReferences),
    SharedCategoryMapping,
    PrefetchHooks Function({bool localCategoryPk})> {
  $$SharedCategoryMapTableTableManager(
      _$FinanceDatabase db, $SharedCategoryMapTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SharedCategoryMapTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SharedCategoryMapTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SharedCategoryMapTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> categoryKey = const Value.absent(),
            Value<String> localCategoryPk = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SharedCategoryMapCompanion(
            categoryKey: categoryKey,
            localCategoryPk: localCategoryPk,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String categoryKey,
            required String localCategoryPk,
            Value<int> rowid = const Value.absent(),
          }) =>
              SharedCategoryMapCompanion.insert(
            categoryKey: categoryKey,
            localCategoryPk: localCategoryPk,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SharedCategoryMapTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({localCategoryPk = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (localCategoryPk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.localCategoryPk,
                    referencedTable: $$SharedCategoryMapTableReferences
                        ._localCategoryPkTable(db),
                    referencedColumn: $$SharedCategoryMapTableReferences
                        ._localCategoryPkTable(db)
                        .categoryPk,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SharedCategoryMapTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $SharedCategoryMapTable,
    SharedCategoryMapping,
    $$SharedCategoryMapTableFilterComposer,
    $$SharedCategoryMapTableOrderingComposer,
    $$SharedCategoryMapTableAnnotationComposer,
    $$SharedCategoryMapTableCreateCompanionBuilder,
    $$SharedCategoryMapTableUpdateCompanionBuilder,
    (SharedCategoryMapping, $$SharedCategoryMapTableReferences),
    SharedCategoryMapping,
    PrefetchHooks Function({bool localCategoryPk})>;
typedef $$SharedLedgerLinksTableCreateCompanionBuilder
    = SharedLedgerLinksCompanion Function({
  required String transactionPk,
  required String sourceType,
  required String sourceId,
  required String role,
  required int appliedVersion,
  Value<bool> hiddenByUser,
  Value<double?> originalAmount,
  Value<int> rowid,
});
typedef $$SharedLedgerLinksTableUpdateCompanionBuilder
    = SharedLedgerLinksCompanion Function({
  Value<String> transactionPk,
  Value<String> sourceType,
  Value<String> sourceId,
  Value<String> role,
  Value<int> appliedVersion,
  Value<bool> hiddenByUser,
  Value<double?> originalAmount,
  Value<int> rowid,
});

final class $$SharedLedgerLinksTableReferences extends BaseReferences<
    _$FinanceDatabase, $SharedLedgerLinksTable, SharedLedgerLink> {
  $$SharedLedgerLinksTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $TransactionsTable _transactionPkTable(_$FinanceDatabase db) =>
      db.transactions.createAlias($_aliasNameGenerator(
          db.sharedLedgerLinks.transactionPk, db.transactions.transactionPk));

  $$TransactionsTableProcessedTableManager? get transactionPk {
    if ($_item.transactionPk == null) return null;
    final manager = $$TransactionsTableTableManager($_db, $_db.transactions)
        .filter((f) => f.transactionPk($_item.transactionPk!));
    final item = $_typedResult.readTableOrNull(_transactionPkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SharedLedgerLinksTableFilterComposer
    extends Composer<_$FinanceDatabase, $SharedLedgerLinksTable> {
  $$SharedLedgerLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceType => $composableBuilder(
      column: $table.sourceType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get appliedVersion => $composableBuilder(
      column: $table.appliedVersion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hiddenByUser => $composableBuilder(
      column: $table.hiddenByUser, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get originalAmount => $composableBuilder(
      column: $table.originalAmount,
      builder: (column) => ColumnFilters(column));

  $$TransactionsTableFilterComposer get transactionPk {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionPk,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.transactionPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableFilterComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SharedLedgerLinksTableOrderingComposer
    extends Composer<_$FinanceDatabase, $SharedLedgerLinksTable> {
  $$SharedLedgerLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceType => $composableBuilder(
      column: $table.sourceType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get appliedVersion => $composableBuilder(
      column: $table.appliedVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hiddenByUser => $composableBuilder(
      column: $table.hiddenByUser,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get originalAmount => $composableBuilder(
      column: $table.originalAmount,
      builder: (column) => ColumnOrderings(column));

  $$TransactionsTableOrderingComposer get transactionPk {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionPk,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.transactionPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableOrderingComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SharedLedgerLinksTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $SharedLedgerLinksTable> {
  $$SharedLedgerLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceType => $composableBuilder(
      column: $table.sourceType, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<int> get appliedVersion => $composableBuilder(
      column: $table.appliedVersion, builder: (column) => column);

  GeneratedColumn<bool> get hiddenByUser => $composableBuilder(
      column: $table.hiddenByUser, builder: (column) => column);

  GeneratedColumn<double> get originalAmount => $composableBuilder(
      column: $table.originalAmount, builder: (column) => column);

  $$TransactionsTableAnnotationComposer get transactionPk {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionPk,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.transactionPk,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableAnnotationComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SharedLedgerLinksTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $SharedLedgerLinksTable,
    SharedLedgerLink,
    $$SharedLedgerLinksTableFilterComposer,
    $$SharedLedgerLinksTableOrderingComposer,
    $$SharedLedgerLinksTableAnnotationComposer,
    $$SharedLedgerLinksTableCreateCompanionBuilder,
    $$SharedLedgerLinksTableUpdateCompanionBuilder,
    (SharedLedgerLink, $$SharedLedgerLinksTableReferences),
    SharedLedgerLink,
    PrefetchHooks Function({bool transactionPk})> {
  $$SharedLedgerLinksTableTableManager(
      _$FinanceDatabase db, $SharedLedgerLinksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SharedLedgerLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SharedLedgerLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SharedLedgerLinksTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> transactionPk = const Value.absent(),
            Value<String> sourceType = const Value.absent(),
            Value<String> sourceId = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<int> appliedVersion = const Value.absent(),
            Value<bool> hiddenByUser = const Value.absent(),
            Value<double?> originalAmount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SharedLedgerLinksCompanion(
            transactionPk: transactionPk,
            sourceType: sourceType,
            sourceId: sourceId,
            role: role,
            appliedVersion: appliedVersion,
            hiddenByUser: hiddenByUser,
            originalAmount: originalAmount,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String transactionPk,
            required String sourceType,
            required String sourceId,
            required String role,
            required int appliedVersion,
            Value<bool> hiddenByUser = const Value.absent(),
            Value<double?> originalAmount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SharedLedgerLinksCompanion.insert(
            transactionPk: transactionPk,
            sourceType: sourceType,
            sourceId: sourceId,
            role: role,
            appliedVersion: appliedVersion,
            hiddenByUser: hiddenByUser,
            originalAmount: originalAmount,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SharedLedgerLinksTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({transactionPk = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (transactionPk) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.transactionPk,
                    referencedTable: $$SharedLedgerLinksTableReferences
                        ._transactionPkTable(db),
                    referencedColumn: $$SharedLedgerLinksTableReferences
                        ._transactionPkTable(db)
                        .transactionPk,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SharedLedgerLinksTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $SharedLedgerLinksTable,
    SharedLedgerLink,
    $$SharedLedgerLinksTableFilterComposer,
    $$SharedLedgerLinksTableOrderingComposer,
    $$SharedLedgerLinksTableAnnotationComposer,
    $$SharedLedgerLinksTableCreateCompanionBuilder,
    $$SharedLedgerLinksTableUpdateCompanionBuilder,
    (SharedLedgerLink, $$SharedLedgerLinksTableReferences),
    SharedLedgerLink,
    PrefetchHooks Function({bool transactionPk})>;
typedef $$LocalExpenseItemsTableCreateCompanionBuilder
    = LocalExpenseItemsCompanion Function({
  required String id,
  required String expenseId,
  required String name,
  required int amountMinor,
  Value<String?> categoryFk,
  required int position,
  Value<String> kind,
  Value<int?> baseAmountMinor,
  Value<int> rowid,
});
typedef $$LocalExpenseItemsTableUpdateCompanionBuilder
    = LocalExpenseItemsCompanion Function({
  Value<String> id,
  Value<String> expenseId,
  Value<String> name,
  Value<int> amountMinor,
  Value<String?> categoryFk,
  Value<int> position,
  Value<String> kind,
  Value<int?> baseAmountMinor,
  Value<int> rowid,
});

class $$LocalExpenseItemsTableFilterComposer
    extends Composer<_$FinanceDatabase, $LocalExpenseItemsTable> {
  $$LocalExpenseItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get expenseId => $composableBuilder(
      column: $table.expenseId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountMinor => $composableBuilder(
      column: $table.amountMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryFk => $composableBuilder(
      column: $table.categoryFk, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get baseAmountMinor => $composableBuilder(
      column: $table.baseAmountMinor,
      builder: (column) => ColumnFilters(column));
}

class $$LocalExpenseItemsTableOrderingComposer
    extends Composer<_$FinanceDatabase, $LocalExpenseItemsTable> {
  $$LocalExpenseItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get expenseId => $composableBuilder(
      column: $table.expenseId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountMinor => $composableBuilder(
      column: $table.amountMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryFk => $composableBuilder(
      column: $table.categoryFk, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get baseAmountMinor => $composableBuilder(
      column: $table.baseAmountMinor,
      builder: (column) => ColumnOrderings(column));
}

class $$LocalExpenseItemsTableAnnotationComposer
    extends Composer<_$FinanceDatabase, $LocalExpenseItemsTable> {
  $$LocalExpenseItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expenseId =>
      $composableBuilder(column: $table.expenseId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
      column: $table.amountMinor, builder: (column) => column);

  GeneratedColumn<String> get categoryFk => $composableBuilder(
      column: $table.categoryFk, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get baseAmountMinor => $composableBuilder(
      column: $table.baseAmountMinor, builder: (column) => column);
}

class $$LocalExpenseItemsTableTableManager extends RootTableManager<
    _$FinanceDatabase,
    $LocalExpenseItemsTable,
    LocalExpenseItem,
    $$LocalExpenseItemsTableFilterComposer,
    $$LocalExpenseItemsTableOrderingComposer,
    $$LocalExpenseItemsTableAnnotationComposer,
    $$LocalExpenseItemsTableCreateCompanionBuilder,
    $$LocalExpenseItemsTableUpdateCompanionBuilder,
    (
      LocalExpenseItem,
      BaseReferences<_$FinanceDatabase, $LocalExpenseItemsTable,
          LocalExpenseItem>
    ),
    LocalExpenseItem,
    PrefetchHooks Function()> {
  $$LocalExpenseItemsTableTableManager(
      _$FinanceDatabase db, $LocalExpenseItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalExpenseItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalExpenseItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalExpenseItemsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> expenseId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> amountMinor = const Value.absent(),
            Value<String?> categoryFk = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<int?> baseAmountMinor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalExpenseItemsCompanion(
            id: id,
            expenseId: expenseId,
            name: name,
            amountMinor: amountMinor,
            categoryFk: categoryFk,
            position: position,
            kind: kind,
            baseAmountMinor: baseAmountMinor,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String expenseId,
            required String name,
            required int amountMinor,
            Value<String?> categoryFk = const Value.absent(),
            required int position,
            Value<String> kind = const Value.absent(),
            Value<int?> baseAmountMinor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalExpenseItemsCompanion.insert(
            id: id,
            expenseId: expenseId,
            name: name,
            amountMinor: amountMinor,
            categoryFk: categoryFk,
            position: position,
            kind: kind,
            baseAmountMinor: baseAmountMinor,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalExpenseItemsTableProcessedTableManager = ProcessedTableManager<
    _$FinanceDatabase,
    $LocalExpenseItemsTable,
    LocalExpenseItem,
    $$LocalExpenseItemsTableFilterComposer,
    $$LocalExpenseItemsTableOrderingComposer,
    $$LocalExpenseItemsTableAnnotationComposer,
    $$LocalExpenseItemsTableCreateCompanionBuilder,
    $$LocalExpenseItemsTableUpdateCompanionBuilder,
    (
      LocalExpenseItem,
      BaseReferences<_$FinanceDatabase, $LocalExpenseItemsTable,
          LocalExpenseItem>
    ),
    LocalExpenseItem,
    PrefetchHooks Function()>;

class $FinanceDatabaseManager {
  final _$FinanceDatabase _db;
  $FinanceDatabaseManager(this._db);
  $$WalletsTableTableManager get wallets =>
      $$WalletsTableTableManager(_db, _db.wallets);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$ObjectivesTableTableManager get objectives =>
      $$ObjectivesTableTableManager(_db, _db.objectives);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$BudgetsTableTableManager get budgets =>
      $$BudgetsTableTableManager(_db, _db.budgets);
  $$CategoryBudgetLimitsTableTableManager get categoryBudgetLimits =>
      $$CategoryBudgetLimitsTableTableManager(_db, _db.categoryBudgetLimits);
  $$AssociatedTitlesTableTableManager get associatedTitles =>
      $$AssociatedTitlesTableTableManager(_db, _db.associatedTitles);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$ScannerTemplatesTableTableManager get scannerTemplates =>
      $$ScannerTemplatesTableTableManager(_db, _db.scannerTemplates);
  $$DeleteLogsTableTableManager get deleteLogs =>
      $$DeleteLogsTableTableManager(_db, _db.deleteLogs);
  $$SmsRulesTableTableManager get smsRules =>
      $$SmsRulesTableTableManager(_db, _db.smsRules);
  $$SmsProcessedTableTableManager get smsProcessed =>
      $$SmsProcessedTableTableManager(_db, _db.smsProcessed);
  $$GroupsTableTableManager get groups =>
      $$GroupsTableTableManager(_db, _db.groups);
  $$GroupMembersTableTableManager get groupMembers =>
      $$GroupMembersTableTableManager(_db, _db.groupMembers);
  $$SharedExpensesTableTableManager get sharedExpenses =>
      $$SharedExpensesTableTableManager(_db, _db.sharedExpenses);
  $$SyncLogsTableTableManager get syncLogs =>
      $$SyncLogsTableTableManager(_db, _db.syncLogs);
  $$CloudGroupsTableTableManager get cloudGroups =>
      $$CloudGroupsTableTableManager(_db, _db.cloudGroups);
  $$CloudGroupMembersTableTableManager get cloudGroupMembers =>
      $$CloudGroupMembersTableTableManager(_db, _db.cloudGroupMembers);
  $$CloudExpensesTableTableManager get cloudExpenses =>
      $$CloudExpensesTableTableManager(_db, _db.cloudExpenses);
  $$CloudExpensePayersTableTableManager get cloudExpensePayers =>
      $$CloudExpensePayersTableTableManager(_db, _db.cloudExpensePayers);
  $$CloudExpenseSharesTableTableManager get cloudExpenseShares =>
      $$CloudExpenseSharesTableTableManager(_db, _db.cloudExpenseShares);
  $$CloudExpenseItemsTableTableManager get cloudExpenseItems =>
      $$CloudExpenseItemsTableTableManager(_db, _db.cloudExpenseItems);
  $$CloudSettlementsTableTableManager get cloudSettlements =>
      $$CloudSettlementsTableTableManager(_db, _db.cloudSettlements);
  $$CloudActivityTableTableManager get cloudActivity =>
      $$CloudActivityTableTableManager(_db, _db.cloudActivity);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$SyncStateTableTableManager get syncState =>
      $$SyncStateTableTableManager(_db, _db.syncState);
  $$SharedCategoryMapTableTableManager get sharedCategoryMap =>
      $$SharedCategoryMapTableTableManager(_db, _db.sharedCategoryMap);
  $$SharedLedgerLinksTableTableManager get sharedLedgerLinks =>
      $$SharedLedgerLinksTableTableManager(_db, _db.sharedLedgerLinks);
  $$LocalExpenseItemsTableTableManager get localExpenseItems =>
      $$LocalExpenseItemsTableTableManager(_db, _db.localExpenseItems);
}
