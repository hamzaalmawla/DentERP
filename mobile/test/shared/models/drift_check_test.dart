// The drift check: the models of lib/shared/models against docs/openapi.yaml.
// It fails when a schema or a model gains, loses or changes the nullability of a field, when an
// enum gains or loses a value, and when a new schema has no model.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/shared/models/models.dart';

import 'model_registry.dart';
import 'openapi_schema.dart';

void main() {
  // A Windows checkout may have CRLF line ends; the edits below use LF.
  final text = File('../docs/openapi.yaml')
      .readAsStringSync()
      .replaceAll('\r\n', '\n');
  final doc = SchemaDoc.parse(text);

  test('the reader finds the schemas of openapi.yaml', () {
    expect(doc.schemas, hasLength(greaterThan(100)));
    final item = doc['ApprovalItem'];
    expect(item.required, containsAll(<String>['id', 'student_id', 'case_id']));
    expect(item.properties['case_id']!.nullable, isTrue);
    expect(item.properties['type']!.ref, 'ApprovalItemTypeEnum');
    expect(doc['Media'].properties['owner']!.ref, 'Owner');
    expect(doc['Media'].properties['owner']!.nullable, isTrue);
    expect(doc['Profile'].properties['active_role']!.ref, 'RoleEnum');
    expect(doc['ClinicNow'].properties['counts']!.mapValues, 'integer');
    expect(doc['RoleEnum'].enumValues, contains('technician'));
    expect(doc['NullEnum'].enumValues, isEmpty);
  });

  test('every schema has a model, an enum or a reason', () {
    final mapped = {
      for (final s in modelSpecs) s.schema,
      for (final s in enumSpecs) s.schema,
      ...unmappedSchemas.keys,
    };
    expect(doc.schemas.keys.toSet().difference(mapped), isEmpty);
    expect(mapped.difference(doc.schemas.keys.toSet()), isEmpty);
  });

  group('models match their schemas', () {
    for (final spec in modelSpecs) {
      test(spec.schema, () => expect(spec.drift(doc), isEmpty));
    }
  });

  group('enums match their schemas', () {
    for (final spec in enumSpecs) {
      test(spec.schema, () => expect(spec.drift(doc), isEmpty));
    }
  });

  group('the check fails on drift', () {
    final approvalItem = modelSpecs.firstWhere(
      (s) => s.schema == 'ApprovalItem',
    );

    /// [text] with the lines of [schema] changed by [edit].
    SchemaDoc changed(String schema, String Function(String block) edit) {
      final start = text.indexOf('\n    $schema:\n');
      final end = text.indexOf(RegExp(r'\n    \w+:\n'), start + 1);
      return SchemaDoc.parse(
        text.replaceRange(start, end, edit(text.substring(start, end))),
      );
    }

    test('a required field removed from the schema', () {
      final doc2 = changed(
        'ApprovalItem',
        (b) => b.replaceFirst('\n      - student_id', ''),
      );
      expect(doc2['ApprovalItem'].required, isNot(contains('student_id')));
      expect(
        approvalItem.drift(doc2),
        contains(contains('ApprovalItem.student_id: the model requires it')),
      );
    });

    test('a required field removed from the schema altogether', () {
      final doc2 = changed(
        'ApprovalItem',
        (b) => b
            .replaceFirst('\n        student_id:\n          type: integer', '')
            .replaceFirst('\n      - student_id', ''),
      );
      expect(doc2['ApprovalItem'].properties, isNot(contains('student_id')));
      expect(approvalItem.drift(doc2), isNotEmpty);
    });

    test('a required field removed from the model', () {
      final withoutStudent = ModelSpec<ApprovalItem>(
        'ApprovalItem',
        ApprovalItem.fromJson,
        (m) => m.toJson()..remove('student_id'),
      );
      expect(
        withoutStudent.drift(doc),
        contains(
          'ApprovalItem.student_id: in the schema, missing from the model',
        ),
      );
    });

    test('a field that becomes nullable in the schema', () {
      final doc2 = changed(
        'ApprovalItem',
        (b) => b.replaceFirst(
          '        student_id:\n          type: integer',
          '        student_id:\n          type: integer\n          nullable: true',
        ),
      );
      expect(approvalItem.drift(doc2), isNotEmpty);
    });

    test('a new required field in the schema', () {
      final doc2 = changed(
        'ApprovalItem',
        (b) => b.replaceFirst(
          '      required:\n',
          '        chair_id:\n          type: integer\n      required:\n      - chair_id\n',
        ),
      );
      expect(
        approvalItem.drift(doc2),
        contains(
          'ApprovalItem.chair_id: in the schema, missing from the model',
        ),
      );
    });

    test('a field whose type changes', () {
      final doc2 = changed(
        'ApprovalItem',
        (b) => b.replaceFirst(
          '        student_id:\n          type: integer',
          '        student_id:\n          type: string',
        ),
      );
      expect(approvalItem.drift(doc2), isNotEmpty);
    });

    test('an enum value added to the schema', () {
      final doc2 = changed(
        'RoleEnum',
        (b) => b.replaceFirst(
          '      - technician\n',
          '      - technician\n      - nurse\n',
        ),
      );
      final roles = enumSpecs.firstWhere((s) => s.schema == 'RoleEnum');
      expect(roles.drift(doc2), [
        'RoleEnum: "nurse" in the schema, missing from the enum',
      ]);
    });
  });
}
