// Reads `components.schemas` of docs/openapi.yaml, builds an example body from each schema and
// compares a model with its schema.
//
// The yaml package is only a transitive dependency of the app, and importing it from a test
// trips depend_on_referenced_packages, so this is a small line-based reader of the exact layout
// drf-spectacular writes: a schema at 4 spaces, its `properties` / `required` / `enum` at 6, a
// property at 8 and the property's keys at 10.

import 'dart:convert';
import 'dart:io';

/// One property of a schema.
class SchemaProperty {
  SchemaProperty(this.name);

  final String name;
  String? type;
  String? format;
  bool nullable = false;
  bool hasDefault = false;

  /// `$ref`, or the first schema of `allOf` / `oneOf`.
  String? ref;
  String? itemsRef;
  String? itemsType;

  /// `additionalProperties`: `integer`, or `any` for `{}`.
  String? mapValues;
}

/// One schema of `components.schemas`.
class Schema {
  Schema(this.name);

  final String name;
  final Map<String, SchemaProperty> properties = {};
  final Set<String> required = {};

  /// The values of an enum schema; null for an object schema.
  List<String>? enumValues;

  bool get isEnum => enumValues != null;
}

/// The schemas of an OpenAPI document.
class SchemaDoc {
  SchemaDoc(this.schemas);

  /// Parses the text of docs/openapi.yaml.
  factory SchemaDoc.parse(String text) {
    final lines = const LineSplitter().convert(text);
    final start = lines.indexOf('  schemas:');
    if (start < 0) {
      throw const FormatException('components.schemas not found');
    }
    final schemas = <String, Schema>{};
    Schema? schema;
    String? section;
    SchemaProperty? prop;
    String? propKey;

    final schemaLine = RegExp(r'^    (\w+):$');
    final sectionLine = RegExp(r'^      (\w+):');
    final propLine = RegExp(r'^        (\w+):$');
    final propKeyLine = RegExp(r'^          (\w+):(.*)$');
    final refLine = RegExp(
      r"^          (- )?\$ref: '#/components/schemas/(\w+)'",
    );
    final nestedRefLine = RegExp(
      r"^            \$ref: '#/components/schemas/(\w+)'",
    );
    final nestedTypeLine = RegExp(r'^            type: (\w+)');
    final listItem = RegExp(r'^      - (\w+)$');

    for (final line in lines.skip(start + 1)) {
      if (!line.startsWith('    ') && line.trim().isNotEmpty) break;
      var m = schemaLine.firstMatch(line);
      if (m != null) {
        schema = schemas[m.group(1)!] = Schema(m.group(1)!);
        section = null;
        prop = null;
        continue;
      }
      if (schema == null) continue;
      m = sectionLine.firstMatch(line);
      if (m != null) {
        section = m.group(1);
        prop = null;
        if (section == 'enum') schema.enumValues = [];
        continue;
      }
      switch (section) {
        case 'properties':
          m = propLine.firstMatch(line);
          if (m != null) {
            prop = schema.properties[m.group(1)!] = SchemaProperty(m.group(1)!);
            propKey = null;
            continue;
          }
          if (prop == null) continue;
          m = refLine.firstMatch(line);
          if (m != null) {
            prop.ref ??= m.group(2);
            continue;
          }
          m = propKeyLine.firstMatch(line);
          if (m != null) {
            propKey = m.group(1);
            final value = m.group(2)!.trim();
            switch (propKey) {
              case 'type':
                prop.type = value;
              case 'format':
                prop.format = value;
              case 'nullable':
                prop.nullable = value == 'true';
              case 'default':
                prop.hasDefault = true;
              case 'additionalProperties':
                if (value == '{}') prop.mapValues = 'any';
            }
            continue;
          }
          m = nestedRefLine.firstMatch(line);
          if (m != null && propKey == 'items') {
            prop.itemsRef = m.group(1);
            continue;
          }
          m = nestedTypeLine.firstMatch(line);
          if (m != null && propKey == 'items') prop.itemsType = m.group(1);
          if (m != null && propKey == 'additionalProperties') {
            prop.mapValues = m.group(1);
          }
        case 'required':
          m = listItem.firstMatch(line);
          if (m != null) schema.required.add(m.group(1)!);
        case 'enum':
          m = listItem.firstMatch(line);
          if (m != null && m.group(1) != 'null') {
            schema.enumValues!.add(m.group(1)!);
          }
      }
    }
    return SchemaDoc(schemas);
  }

  /// Reads docs/openapi.yaml; `flutter test` runs in mobile/.
  factory SchemaDoc.load() =>
      SchemaDoc.parse(File('../docs/openapi.yaml').readAsStringSync());

  final Map<String, Schema> schemas;

  Schema operator [](String name) {
    final schema = schemas[name];
    if (schema == null) throw ArgumentError('No schema $name in openapi.yaml');
    return schema;
  }

  /// A response body built from the schema: every property present, none null.
  Map<String, dynamic> example(String name) {
    final schema = this[name];
    return {for (final p in schema.properties.values) p.name: _value(p)};
  }

  Object? _value(SchemaProperty p) {
    if (p.ref != null) return _ref(p.ref!);
    switch (p.type) {
      case 'integer':
        return 1;
      case 'boolean':
        return true;
      case 'string':
        return _string(p.format);
      case 'array':
        if (p.itemsRef != null) return [_ref(p.itemsRef!)];
        return [p.itemsType == 'integer' ? 1 : _string(null)];
      case 'object':
        return p.mapValues == 'integer' ? {'busy': 1} : {'field': 'value'};
    }
    throw StateError('Property ${p.name}: unsupported type ${p.type}');
  }

  Object? _ref(String name) {
    final schema = this[name];
    if (schema.isEnum) return schema.enumValues!.first;
    return example(name);
  }

  static String _string(String? format) => switch (format) {
    'date-time' => '2026-12-10T08:30:00.000Z',
    'date' => '2026-12-10',
    'time' => '08:30:00',
    'decimal' => '12.50',
    'uri' => 'https://example.test/api/v1/items/?page=2',
    _ => 'text',
  };
}

/// How the tests reach one model: its schema, `fromJson` and `toJson`.
class ModelSpec<T> {
  const ModelSpec(this.schema, this.fromJson, this.toJson);

  final String schema;
  final T Function(Map<String, dynamic> json) fromJson;
  final Map<String, dynamic> Function(T model) toJson;

  /// `toJson` normalised through a JSON string, as it goes on the wire.
  Map<String, dynamic> wire(Map<String, dynamic> json) =>
      jsonDecode(jsonEncode(toJson(fromJson(json)))) as Map<String, dynamic>;

  bool _accepts(Map<String, dynamic> json) {
    try {
      fromJson(json);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// The differences between the model and its schema; empty when they match.
  ///
  /// - every schema property is a key of the model, and every key of the model is a property;
  /// - the model rejects null exactly for the properties that are required and not nullable;
  /// - the model accepts a body without each property that is not required.
  List<String> drift(SchemaDoc doc) {
    final s = doc[schema];
    final problems = <String>[];
    final example = doc.example(schema);
    final Map<String, dynamic> json;
    try {
      json = wire(example);
    } catch (e) {
      return ['$schema: the model cannot read the schema example ($e)'];
    }
    for (final name in s.properties.keys) {
      if (!json.containsKey(name)) {
        problems.add('$schema.$name: in the schema, missing from the model');
      }
    }
    for (final name in json.keys) {
      if (!s.properties.containsKey(name)) {
        problems.add('$schema.$name: in the model, missing from the schema');
      }
    }
    for (final p in s.properties.values) {
      if (!json.containsKey(p.name)) continue;
      final mustBeSet = s.required.contains(p.name) && !p.nullable;
      final acceptsNull = _accepts({...example, p.name: null});
      if (mustBeSet && acceptsNull) {
        problems.add(
          '$schema.${p.name}: required and not nullable, but the model accepts null',
        );
      }
      if (!mustBeSet && !acceptsNull) {
        problems.add(
          '$schema.${p.name}: the model requires it, but the schema has it '
          '${p.nullable ? 'nullable' : 'optional'}',
        );
      }
      if (!s.required.contains(p.name) &&
          !_accepts({...example}..remove(p.name))) {
        problems.add(
          '$schema.${p.name}: optional in the schema, but the model requires it',
        );
      }
    }
    return problems;
  }
}

/// An enum of the schema and the wire values of its Dart enum (without `unknown`).
class EnumSpec {
  const EnumSpec(this.schema, this.values);

  final String schema;
  final List<String> values;

  List<String> drift(SchemaDoc doc) {
    final expected = doc[schema].enumValues;
    if (expected == null) return ['$schema: not an enum in the schema'];
    final missing = expected.where((v) => !values.contains(v));
    final extra = values.where((v) => !expected.contains(v));
    return [
      for (final v in missing)
        '$schema: "$v" in the schema, missing from the enum',
      for (final v in extra)
        '$schema: "$v" in the enum, missing from the schema',
    ];
  }
}
