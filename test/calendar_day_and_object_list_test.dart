import 'package:typed_json_getters/typed_json_getters.dart';
import 'package:test/test.dart';

Matcher _formatError(String message) => throwsA(
      isA<FormatException>().having((e) => e.message, 'message', message),
    );

void main() {
  group('getCalendarDay', () {
    final json = <String, dynamic>{
      'day': '2026-12-31',
      'midnight': '2026-10-26T00:00:00+01:00',
      'utc': '2026-10-25T23:00:00Z',
      'padded': ' 2026-03-01',
      'impossible': '2026-02-31',
      'month13': '2026-13-01',
      'longer': '2026-12-310',
      'text': 'tomorrow',
      'empty': '',
      'number': 20261231,
      'map': {'day': '2026-12-31'},
      'null': null,
      'Reward': {'NextExpiry': '2027-01-15'},
    };

    test('reads the day written at the start of the text', () {
      expect(json.getCalendarDay('day'), DateTime(2026, 12, 31));
      expect(json.getCalendarDay('padded'), DateTime(2026, 3, 1));
      expect(json.getCalendarDay('Reward.NextExpiry'), DateTime(2027, 1, 15));
    });

    test('keeps the written day of a date with time and offset', () {
      final midnight = json.getCalendarDay('midnight')!;
      expect(midnight, DateTime(2026, 10, 26));
      expect(midnight.isUtc, isFalse);
      expect(json.getCalendarDay('utc'), DateTime(2026, 10, 25));
    });

    test('is null for an impossible day or a text that is not a day', () {
      expect(json.getCalendarDay('impossible'), isNull);
      expect(json.getCalendarDay('month13'), isNull);
      expect(json.getCalendarDay('longer'), isNull);
      expect(json.getCalendarDay('text'), isNull);
      expect(json.getCalendarDay('empty'), isNull);
    });

    test('is null for a missing key or a value that is not a string', () {
      expect(json.getCalendarDay('missing'), isNull);
      expect(json.getCalendarDay('null'), isNull);
      expect(json.getCalendarDay('number'), isNull);
      expect(json.getCalendarDay('map'), isNull);
    });
  });

  group('getRequiredCalendarDay', () {
    final json = <String, dynamic>{
      'day': '2026-12-31',
      'impossible': '2026-02-31',
      'number': 20261231,
      'Totem': {'Day': '2026-10-26T00:00:00+01:00'},
    };

    test('reads a day as getCalendarDay does', () {
      expect(json.getRequiredCalendarDay('day'), DateTime(2026, 12, 31));
      expect(json.getRequiredCalendarDay('Totem.Day'), DateTime(2026, 10, 26));
    });

    test('throws where getCalendarDay is null', () {
      expect(
        () => json.getRequiredCalendarDay('missing'),
        _formatError('missing is not a calendar day'),
      );
      expect(
        () => json.getRequiredCalendarDay('impossible'),
        _formatError('impossible is not a calendar day'),
      );
      expect(
        () => json.getRequiredCalendarDay('number'),
        _formatError('number is not a calendar day'),
      );
      expect(
        () => json.getRequiredCalendarDay('Totem.Name'),
        _formatError('Totem.Name is not a calendar day'),
      );
    });
  });

  group('getRequiredObjectList', () {
    final json = <String, dynamic>{
      'rows': [
        {'id': 1},
        {'id': 2},
      ],
      'empty': <dynamic>[],
      'mixed': [
        {'id': 1},
        'two',
      ],
      'withNull': [
        {'id': 1},
        null,
      ],
      'object': <String, dynamic>{},
      'text': 'rows',
      'null': null,
      'data': {
        'movements': [
          {'id': 3},
        ],
      },
    };

    test('reads the objects of the list in order', () {
      expect(json.getRequiredObjectList('rows'), [
        {'id': 1},
        {'id': 2},
      ]);
      expect(json.getRequiredObjectList('data.movements'), [
        {'id': 3},
      ]);
    });

    test('reads an empty list as empty', () {
      expect(json.getRequiredObjectList('empty'), isEmpty);
    });

    test('throws when the key is missing or null', () {
      expect(
        () => json.getRequiredObjectList('missing'),
        _formatError('missing is not a list of objects'),
      );
      expect(
        () => json.getRequiredObjectList('null'),
        _formatError('null is not a list of objects'),
      );
      expect(
        () => json.getRequiredObjectList('data.rules'),
        _formatError('data.rules is not a list of objects'),
      );
    });

    test('throws when the value is not a list', () {
      expect(
        () => json.getRequiredObjectList('object'),
        _formatError('object is not a list of objects'),
      );
      expect(
        () => json.getRequiredObjectList('text'),
        _formatError('text is not a list of objects'),
      );
    });

    test('throws when an entry is not an object', () {
      expect(
        () => json.getRequiredObjectList('mixed'),
        _formatError('mixed is not a list of objects'),
      );
      expect(
        () => json.getRequiredObjectList('withNull'),
        _formatError('withNull is not a list of objects'),
      );
    });
  });
}
