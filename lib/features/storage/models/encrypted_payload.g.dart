// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'encrypted_payload.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetEncryptedPayloadCollection on Isar {
  IsarCollection<EncryptedPayload> get encryptedPayloads => this.collection();
}

const EncryptedPayloadSchema = CollectionSchema(
  name: r'EncryptedPayload',
  id: -3910840347366430494,
  properties: {
    r'deviceId': PropertySchema(
      id: 0,
      name: r'deviceId',
      type: IsarType.string,
    ),
    r'deviceName': PropertySchema(
      id: 1,
      name: r'deviceName',
      type: IsarType.string,
    ),
    r'expectedByteLength': PropertySchema(
      id: 2,
      name: r'expectedByteLength',
      type: IsarType.long,
    ),
    r'firmwareChecksum': PropertySchema(
      id: 3,
      name: r'firmwareChecksum',
      type: IsarType.string,
    ),
    r'hardwareAcknowledged': PropertySchema(
      id: 4,
      name: r'hardwareAcknowledged',
      type: IsarType.bool,
    ),
    r'lastUploadError': PropertySchema(
      id: 5,
      name: r'lastUploadError',
      type: IsarType.string,
    ),
    r'rawBytes': PropertySchema(
      id: 6,
      name: r'rawBytes',
      type: IsarType.longList,
    ),
    r'receivedAt': PropertySchema(
      id: 7,
      name: r'receivedAt',
      type: IsarType.dateTime,
    ),
    r'uploadAttempts': PropertySchema(
      id: 8,
      name: r'uploadAttempts',
      type: IsarType.long,
    ),
    r'uploadStatus': PropertySchema(
      id: 9,
      name: r'uploadStatus',
      type: IsarType.byte,
      enumMap: _EncryptedPayloaduploadStatusEnumValueMap,
    ),
    r'uploadedAt': PropertySchema(
      id: 10,
      name: r'uploadedAt',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _encryptedPayloadEstimateSize,
  serialize: _encryptedPayloadSerialize,
  deserialize: _encryptedPayloadDeserialize,
  deserializeProp: _encryptedPayloadDeserializeProp,
  idName: r'id',
  indexes: {
    r'receivedAt': IndexSchema(
      id: -6277795886715409418,
      name: r'receivedAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'receivedAt',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'uploadStatus': IndexSchema(
      id: 250638233784921386,
      name: r'uploadStatus',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'uploadStatus',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _encryptedPayloadGetId,
  getLinks: _encryptedPayloadGetLinks,
  attach: _encryptedPayloadAttach,
  version: '3.1.0+1',
);

int _encryptedPayloadEstimateSize(
  EncryptedPayload object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.deviceId.length * 3;
  {
    final value = object.deviceName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.firmwareChecksum;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.lastUploadError;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.rawBytes.length * 8;
  return bytesCount;
}

void _encryptedPayloadSerialize(
  EncryptedPayload object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.deviceId);
  writer.writeString(offsets[1], object.deviceName);
  writer.writeLong(offsets[2], object.expectedByteLength);
  writer.writeString(offsets[3], object.firmwareChecksum);
  writer.writeBool(offsets[4], object.hardwareAcknowledged);
  writer.writeString(offsets[5], object.lastUploadError);
  writer.writeLongList(offsets[6], object.rawBytes);
  writer.writeDateTime(offsets[7], object.receivedAt);
  writer.writeLong(offsets[8], object.uploadAttempts);
  writer.writeByte(offsets[9], object.uploadStatus.index);
  writer.writeDateTime(offsets[10], object.uploadedAt);
}

EncryptedPayload _encryptedPayloadDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = EncryptedPayload();
  object.deviceId = reader.readString(offsets[0]);
  object.deviceName = reader.readStringOrNull(offsets[1]);
  object.expectedByteLength = reader.readLongOrNull(offsets[2]);
  object.firmwareChecksum = reader.readStringOrNull(offsets[3]);
  object.hardwareAcknowledged = reader.readBool(offsets[4]);
  object.id = id;
  object.lastUploadError = reader.readStringOrNull(offsets[5]);
  object.rawBytes = reader.readLongList(offsets[6]) ?? [];
  object.receivedAt = reader.readDateTime(offsets[7]);
  object.uploadAttempts = reader.readLong(offsets[8]);
  object.uploadStatus = _EncryptedPayloaduploadStatusValueEnumMap[
          reader.readByteOrNull(offsets[9])] ??
      UploadStatus.pending;
  object.uploadedAt = reader.readDateTimeOrNull(offsets[10]);
  return object;
}

P _encryptedPayloadDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readBool(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readLongList(offset) ?? []) as P;
    case 7:
      return (reader.readDateTime(offset)) as P;
    case 8:
      return (reader.readLong(offset)) as P;
    case 9:
      return (_EncryptedPayloaduploadStatusValueEnumMap[
              reader.readByteOrNull(offset)] ??
          UploadStatus.pending) as P;
    case 10:
      return (reader.readDateTimeOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _EncryptedPayloaduploadStatusEnumValueMap = {
  'pending': 0,
  'uploading': 1,
  'uploaded': 2,
  'failed': 3,
};
const _EncryptedPayloaduploadStatusValueEnumMap = {
  0: UploadStatus.pending,
  1: UploadStatus.uploading,
  2: UploadStatus.uploaded,
  3: UploadStatus.failed,
};

Id _encryptedPayloadGetId(EncryptedPayload object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _encryptedPayloadGetLinks(EncryptedPayload object) {
  return [];
}

void _encryptedPayloadAttach(
    IsarCollection<dynamic> col, Id id, EncryptedPayload object) {
  object.id = id;
}

extension EncryptedPayloadQueryWhereSort
    on QueryBuilder<EncryptedPayload, EncryptedPayload, QWhere> {
  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhere>
      anyReceivedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'receivedAt'),
      );
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhere>
      anyUploadStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'uploadStatus'),
      );
    });
  }
}

extension EncryptedPayloadQueryWhere
    on QueryBuilder<EncryptedPayload, EncryptedPayload, QWhereClause> {
  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause>
      receivedAtEqualTo(DateTime receivedAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'receivedAt',
        value: [receivedAt],
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause>
      receivedAtNotEqualTo(DateTime receivedAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'receivedAt',
              lower: [],
              upper: [receivedAt],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'receivedAt',
              lower: [receivedAt],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'receivedAt',
              lower: [receivedAt],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'receivedAt',
              lower: [],
              upper: [receivedAt],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause>
      receivedAtGreaterThan(
    DateTime receivedAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'receivedAt',
        lower: [receivedAt],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause>
      receivedAtLessThan(
    DateTime receivedAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'receivedAt',
        lower: [],
        upper: [receivedAt],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause>
      receivedAtBetween(
    DateTime lowerReceivedAt,
    DateTime upperReceivedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'receivedAt',
        lower: [lowerReceivedAt],
        includeLower: includeLower,
        upper: [upperReceivedAt],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause>
      uploadStatusEqualTo(UploadStatus uploadStatus) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'uploadStatus',
        value: [uploadStatus],
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause>
      uploadStatusNotEqualTo(UploadStatus uploadStatus) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uploadStatus',
              lower: [],
              upper: [uploadStatus],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uploadStatus',
              lower: [uploadStatus],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uploadStatus',
              lower: [uploadStatus],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uploadStatus',
              lower: [],
              upper: [uploadStatus],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause>
      uploadStatusGreaterThan(
    UploadStatus uploadStatus, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'uploadStatus',
        lower: [uploadStatus],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause>
      uploadStatusLessThan(
    UploadStatus uploadStatus, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'uploadStatus',
        lower: [],
        upper: [uploadStatus],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterWhereClause>
      uploadStatusBetween(
    UploadStatus lowerUploadStatus,
    UploadStatus upperUploadStatus, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'uploadStatus',
        lower: [lowerUploadStatus],
        includeLower: includeLower,
        upper: [upperUploadStatus],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension EncryptedPayloadQueryFilter
    on QueryBuilder<EncryptedPayload, EncryptedPayload, QFilterCondition> {
  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'deviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'deviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'deviceId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'deviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'deviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'deviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'deviceId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'deviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'deviceName',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'deviceName',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceNameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deviceName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceNameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'deviceName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceNameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'deviceName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceNameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'deviceName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'deviceName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'deviceName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'deviceName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'deviceName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deviceName',
        value: '',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      deviceNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'deviceName',
        value: '',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      expectedByteLengthIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'expectedByteLength',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      expectedByteLengthIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'expectedByteLength',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      expectedByteLengthEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'expectedByteLength',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      expectedByteLengthGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'expectedByteLength',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      expectedByteLengthLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'expectedByteLength',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      expectedByteLengthBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'expectedByteLength',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      firmwareChecksumIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'firmwareChecksum',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      firmwareChecksumIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'firmwareChecksum',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      firmwareChecksumEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'firmwareChecksum',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      firmwareChecksumGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'firmwareChecksum',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      firmwareChecksumLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'firmwareChecksum',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      firmwareChecksumBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'firmwareChecksum',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      firmwareChecksumStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'firmwareChecksum',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      firmwareChecksumEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'firmwareChecksum',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      firmwareChecksumContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'firmwareChecksum',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      firmwareChecksumMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'firmwareChecksum',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      firmwareChecksumIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'firmwareChecksum',
        value: '',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      firmwareChecksumIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'firmwareChecksum',
        value: '',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      hardwareAcknowledgedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hardwareAcknowledged',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      lastUploadErrorIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastUploadError',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      lastUploadErrorIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastUploadError',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      lastUploadErrorEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastUploadError',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      lastUploadErrorGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastUploadError',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      lastUploadErrorLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastUploadError',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      lastUploadErrorBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastUploadError',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      lastUploadErrorStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'lastUploadError',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      lastUploadErrorEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'lastUploadError',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      lastUploadErrorContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'lastUploadError',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      lastUploadErrorMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'lastUploadError',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      lastUploadErrorIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastUploadError',
        value: '',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      lastUploadErrorIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'lastUploadError',
        value: '',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      rawBytesElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'rawBytes',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      rawBytesElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'rawBytes',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      rawBytesElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'rawBytes',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      rawBytesElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'rawBytes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      rawBytesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rawBytes',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      rawBytesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rawBytes',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      rawBytesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rawBytes',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      rawBytesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rawBytes',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      rawBytesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rawBytes',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      rawBytesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rawBytes',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      receivedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'receivedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      receivedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'receivedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      receivedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'receivedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      receivedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'receivedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadAttemptsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'uploadAttempts',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadAttemptsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'uploadAttempts',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadAttemptsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'uploadAttempts',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadAttemptsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'uploadAttempts',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadStatusEqualTo(UploadStatus value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'uploadStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadStatusGreaterThan(
    UploadStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'uploadStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadStatusLessThan(
    UploadStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'uploadStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadStatusBetween(
    UploadStatus lower,
    UploadStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'uploadStatus',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'uploadedAt',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'uploadedAt',
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadedAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'uploadedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'uploadedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'uploadedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterFilterCondition>
      uploadedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'uploadedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension EncryptedPayloadQueryObject
    on QueryBuilder<EncryptedPayload, EncryptedPayload, QFilterCondition> {}

extension EncryptedPayloadQueryLinks
    on QueryBuilder<EncryptedPayload, EncryptedPayload, QFilterCondition> {}

extension EncryptedPayloadQuerySortBy
    on QueryBuilder<EncryptedPayload, EncryptedPayload, QSortBy> {
  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByDeviceName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceName', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByDeviceNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceName', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByExpectedByteLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expectedByteLength', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByExpectedByteLengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expectedByteLength', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByFirmwareChecksum() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'firmwareChecksum', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByFirmwareChecksumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'firmwareChecksum', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByHardwareAcknowledged() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hardwareAcknowledged', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByHardwareAcknowledgedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hardwareAcknowledged', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByLastUploadError() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastUploadError', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByLastUploadErrorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastUploadError', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByReceivedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'receivedAt', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByReceivedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'receivedAt', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByUploadAttempts() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadAttempts', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByUploadAttemptsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadAttempts', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByUploadStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadStatus', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByUploadStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadStatus', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByUploadedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadedAt', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      sortByUploadedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadedAt', Sort.desc);
    });
  }
}

extension EncryptedPayloadQuerySortThenBy
    on QueryBuilder<EncryptedPayload, EncryptedPayload, QSortThenBy> {
  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByDeviceName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceName', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByDeviceNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceName', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByExpectedByteLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expectedByteLength', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByExpectedByteLengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expectedByteLength', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByFirmwareChecksum() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'firmwareChecksum', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByFirmwareChecksumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'firmwareChecksum', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByHardwareAcknowledged() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hardwareAcknowledged', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByHardwareAcknowledgedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hardwareAcknowledged', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByLastUploadError() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastUploadError', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByLastUploadErrorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastUploadError', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByReceivedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'receivedAt', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByReceivedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'receivedAt', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByUploadAttempts() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadAttempts', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByUploadAttemptsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadAttempts', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByUploadStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadStatus', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByUploadStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadStatus', Sort.desc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByUploadedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadedAt', Sort.asc);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QAfterSortBy>
      thenByUploadedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadedAt', Sort.desc);
    });
  }
}

extension EncryptedPayloadQueryWhereDistinct
    on QueryBuilder<EncryptedPayload, EncryptedPayload, QDistinct> {
  QueryBuilder<EncryptedPayload, EncryptedPayload, QDistinct>
      distinctByDeviceId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deviceId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QDistinct>
      distinctByDeviceName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deviceName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QDistinct>
      distinctByExpectedByteLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'expectedByteLength');
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QDistinct>
      distinctByFirmwareChecksum({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'firmwareChecksum',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QDistinct>
      distinctByHardwareAcknowledged() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hardwareAcknowledged');
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QDistinct>
      distinctByLastUploadError({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastUploadError',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QDistinct>
      distinctByRawBytes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rawBytes');
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QDistinct>
      distinctByReceivedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'receivedAt');
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QDistinct>
      distinctByUploadAttempts() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'uploadAttempts');
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QDistinct>
      distinctByUploadStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'uploadStatus');
    });
  }

  QueryBuilder<EncryptedPayload, EncryptedPayload, QDistinct>
      distinctByUploadedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'uploadedAt');
    });
  }
}

extension EncryptedPayloadQueryProperty
    on QueryBuilder<EncryptedPayload, EncryptedPayload, QQueryProperty> {
  QueryBuilder<EncryptedPayload, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<EncryptedPayload, String, QQueryOperations> deviceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deviceId');
    });
  }

  QueryBuilder<EncryptedPayload, String?, QQueryOperations>
      deviceNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deviceName');
    });
  }

  QueryBuilder<EncryptedPayload, int?, QQueryOperations>
      expectedByteLengthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'expectedByteLength');
    });
  }

  QueryBuilder<EncryptedPayload, String?, QQueryOperations>
      firmwareChecksumProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'firmwareChecksum');
    });
  }

  QueryBuilder<EncryptedPayload, bool, QQueryOperations>
      hardwareAcknowledgedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hardwareAcknowledged');
    });
  }

  QueryBuilder<EncryptedPayload, String?, QQueryOperations>
      lastUploadErrorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastUploadError');
    });
  }

  QueryBuilder<EncryptedPayload, List<int>, QQueryOperations>
      rawBytesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rawBytes');
    });
  }

  QueryBuilder<EncryptedPayload, DateTime, QQueryOperations>
      receivedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'receivedAt');
    });
  }

  QueryBuilder<EncryptedPayload, int, QQueryOperations>
      uploadAttemptsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'uploadAttempts');
    });
  }

  QueryBuilder<EncryptedPayload, UploadStatus, QQueryOperations>
      uploadStatusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'uploadStatus');
    });
  }

  QueryBuilder<EncryptedPayload, DateTime?, QQueryOperations>
      uploadedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'uploadedAt');
    });
  }
}
