part of '../typed_json_getters.dart';

/// Extension providing type-safe getters for `Map<String, dynamic>`
extension TypedJsonGettersExtension on Map<String, dynamic> {
  /// Retrieves a value of type [T] for the given [key].
  ///
  /// - **Returns**: The value associated with [key] converted to type [T].
  /// - **Default Value**: If [key] is not found or conversion fails, returns [defaultValue].
  T get<T>(String key, {required T defaultValue}) {
    final value = _extractValue(key);
    if (value == null) {
      return defaultValue;
    }
    final converted = _convertValue<T>(value);
    return converted ?? defaultValue;
  }

  /// Retrieves a nullable value of type [T] for the given [key].
  ///
  /// - **Returns**: The value associated with [key] converted to type [T].
  /// - **Null Handling**: If [key] is not found or conversion fails, returns `null`.
  T? getNullable<T>(String key) {
    final value = _extractValue(key);
    if (value == null) {
      return null;
    }
    return _convertValue<T>(value);
  }

  /// Retrieves a list of type [E] for the given [key].
  ///
  /// - **Returns**: A `List<E>` containing all items converted to type [E].
  /// - **Default Value**: If [key] is not found or any item cannot be converted to type [E], returns [defaultValue].
  List<E> getList<E>(String key, {required List<E> defaultValue}) {
    final value = _extractValue(key);
    if (value == null || value is! List) {
      return defaultValue;
    }
    final result = <E>[];
    for (var item in value) {
      final converted = _convertValue<E>(item);
      if (converted == null) {
        // If any item fails, return defaultValue
        return defaultValue;
      }
      result.add(converted);
    }
    return result;
  }

  /// Retrieves a nullable list of type [E] for the given [key].
  ///
  /// - **Returns**: A `List<E>` containing all items converted to type [E].
  /// - **Null Handling**: If [key] is not found or any item cannot be converted to type [E], returns `null`.
  List<E>? getNullableList<E>(String key) {
    final value = _extractValue(key);
    if (value == null || value is! List) {
      return null;
    }
    final result = <E>[];
    for (var item in value) {
      final converted = _convertValue<E>(item);
      if (converted == null) {
        // If any item fails, return null
        return null;
      }
      result.add(converted);
    }
    return result;
  }

  /// Retrieves a map of type [K, V] for the given [key].
  ///
  /// - **Returns**: A `Map<K, V>` with all keys and values converted to types [K] and [V].
  /// - **Default Value**: If [key] is not found or any key/value cannot be converted to type [K], [V], returns [defaultValue].
  Map<K, V> getMap<K, V>(String key, {required Map<K, V> defaultValue}) {
    final value = _extractValue(key);
    if (value == null || value is! Map) {
      return defaultValue;
    }
    final result = <K, V>{};
    for (var entry in value.entries) {
      final keyConverted = _convertValue<K>(entry.key);
      final valueConverted = _convertValue<V>(entry.value);

      if (keyConverted == null) {
        return defaultValue;
      }

      // If conversion resulted in null, we must check if that's valid.
      // It is INVALID if:
      // 1. The original value was NOT null (meaning conversion failed), OR
      // 2. The original value WAS null, but type V is not nullable (e.g., int).
      if (valueConverted == null && (entry.value != null || null is! V)) {
        return defaultValue;
      }

      // Safe cast because we verified nullability above
      result[keyConverted] = valueConverted as V;
    }
    return result;
  }

  /// Retrieves a nullable map of type [K, V] for the given [key].
  ///
  /// - **Returns**: A `Map<K, V>` with all keys and values converted to types [K] and [V].
  /// - **Null Handling**: If [key] is not found or any key/value cannot be converted to type [K], [V], returns `null`.
  Map<K, V>? getNullableMap<K, V>(String key) {
    final value = _extractValue(key);
    if (value == null || value is! Map) {
      return null;
    }
    final result = <K, V>{};
    for (var entry in value.entries) {
      final keyConverted = _convertValue<K>(entry.key);
      final valueConverted = _convertValue<V>(entry.value);

      if (keyConverted == null) {
        return null;
      }

      // Validation logic same as getMap
      if (valueConverted == null && (entry.value != null || null is! V)) {
        return null;
      }

      result[keyConverted] = valueConverted as V;
    }
    return result;
  }

  /// Whether [key] is found and its value is not `null`, whatever its type.
  ///
  /// Tells a missing value from one that a typed getter could not convert:
  /// `getWholeNumber('amount') == null && hasValue('amount')` is a malformed
  /// amount.
  bool hasValue(String key) => _extractValue(key) != null;

  /// Retrieves the value for the given [key] only when it is a [String].
  ///
  /// - **Returns**: The string as it is.
  /// - **Null Handling**: `null` when [key] is not found or the value is not a
  ///   string. Unlike `getNullable<String>`, which writes any value as text, a
  ///   number or a map is `null`.
  String? getStrictString(String key) {
    final value = _extractValue(key);
    return value is String ? value : null;
  }

  /// Retrieves a decimal number for the given [key].
  ///
  /// - **Returns**: A number, or a numeric string with blanks around ignored
  ///   and a comma decimal accepted (`"12,5"` is `12.5`), as a [double].
  /// - **Null Handling**: `null` for anything else.
  double? getDecimal(String key) => _decimalOrNull(_extractValue(key));

  /// Retrieves the decimal numbers of the list under [key].
  ///
  /// - **Returns**: The entries read as in [getDecimal], in order; the other
  ///   entries are skipped.
  /// - **Default Value**: Empty when [key] is not found or is not a list.
  List<double> getDecimalList(String key) {
    final value = _extractValue(key);
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (_decimalOrNull(item) case final double number) number,
    ];
  }

  /// Retrieves a whole number for the given [key], never cut.
  ///
  /// - **Returns**: An `int`, a finite `double` with no fraction (`42.0`) or a
  ///   string holding an integer (`"42"`, blanks around ignored).
  /// - **Null Handling**: `null` for anything else, a fraction included
  ///   (`42.5`, `"42.5"`): unlike `getNullable<int>`, which truncates it.
  int? getWholeNumber(String key) => _wholeOrNull(_extractValue(key));

  /// Retrieves the whole numbers of the list under [key].
  ///
  /// - **Returns**: The entries read as in [getWholeNumber], in order; the
  ///   other entries are dropped, never cut.
  /// - **Default Value**: Empty when [key] is not found or is not a list.
  List<int> getWholeNumberList(String key) {
    final value = _extractValue(key);
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (_wholeOrNull(item) case final int whole) whole,
    ];
  }

  /// Retrieves a boolean for the given [key] from its unambiguous encodings.
  ///
  /// - **Returns**: `true`/`false`, `1`/`0`, `"1"`/`"0"` or `"true"`/`"false"`
  ///   (any case, blanks around ignored).
  /// - **Null Handling**: `null` for anything else (`2`, `"yes"`), never a
  ///   default.
  bool? getFlag(String key) {
    final value = _extractValue(key);
    if (value is bool) return value;
    if (value is num) {
      if (value == 1) return true;
      if (value == 0) return false;
      return null;
    }
    if (value is String) {
      return switch (value.trim().toLowerCase()) {
        '1' || 'true' => true,
        '0' || 'false' => false,
        _ => null,
      };
    }
    return null;
  }

  /// Retrieves the objects of the list under [key], in order.
  ///
  /// - **Default Value**: Empty when [key] is not found or is `null`.
  /// - **Errors**: A value that is not a list throws [FormatException], and so
  ///   does an entry that is not a `Map<String, dynamic>`; with
  ///   [skipNonObjects] those entries are skipped. With [lenient] a value
  ///   that is not a list is empty and the entries that are not objects are
  ///   skipped.
  List<Map<String, dynamic>> getObjectList(
    String key, {
    bool lenient = false,
    bool skipNonObjects = false,
  }) {
    final value = _extractValue(key);
    if (value == null) return const [];
    if (value is! List) {
      if (lenient) return const [];
      throw FormatException('$key is not a list (${value.runtimeType})');
    }
    return [
      for (final item in value)
        if (item is Map<String, dynamic>)
          item
        else if (!lenient && !skipNonObjects)
          throw FormatException('$key holds a ${item.runtimeType}'),
    ];
  }

  /// Retrieves a whole number for the given [key], read as in
  /// [getWholeNumber].
  ///
  /// - **Errors**: [FormatException] (`<key> is not a whole number`) when
  ///   [getWholeNumber] would return `null`.
  int getRequiredWholeNumber(String key) =>
      getWholeNumber(key) ??
      (throw FormatException('$key is not a whole number'));

  /// Retrieves the value for the given [key] when it is a [String], read as
  /// in [getStrictString].
  ///
  /// - **Errors**: [FormatException] (`<key> is not a string`) when
  ///   [getStrictString] would return `null`.
  String getRequiredString(String key) =>
      getStrictString(key) ?? (throw FormatException('$key is not a string'));

  /// Retrieves a boolean for the given [key], read as in [getFlag].
  ///
  /// - **Errors**: [FormatException] (`<key> is not a flag`) when [getFlag]
  ///   would return `null`.
  bool getRequiredFlag(String key) =>
      getFlag(key) ?? (throw FormatException('$key is not a flag'));

  /// Retrieves the object under [key].
  ///
  /// - **Returns**: A new `Map<String, dynamic>`; keys that are not strings
  ///   are written as text, as in `getNullableMap<String, dynamic>`.
  /// - **Errors**: [FormatException] (`<key> is not an object`) when [key] is
  ///   not found or its value is not a map.
  Map<String, dynamic> getRequiredObject(String key) =>
      getNullableMap<String, dynamic>(key) ??
      (throw FormatException('$key is not an object'));

  /// Retrieves a date for the given [key], parsed with [DateTime.tryParse].
  ///
  /// - **Returns**: The date only when the value is a [String]; the time zone
  ///   of the text is kept, so the caller chooses `.toLocal()`.
  /// - **Null Handling**: `null` for a text that is not a date and for any
  ///   other value: a number is never a date (`20261124` is `null`).
  DateTime? getDateTime(String key) {
    final value = _extractValue(key);
    return value is String ? DateTime.tryParse(value) : null;
  }

  /// Retrieves a date for the given [key], read as in [getDateTime].
  ///
  /// - **Errors**: [FormatException] (`<key> is not a date`) when
  ///   [getDateTime] would return `null`.
  DateTime getRequiredDateTime(String key) =>
      getDateTime(key) ?? (throw FormatException('$key is not a date'));

  /// Retrieves the calendar day written at the start of the text under
  /// [key], as `yyyy-MM-dd`.
  ///
  /// - **Returns**: A local `DateTime(year, month, day)` of the day as
  ///   written. A time or an offset after the day is ignored, never
  ///   converted: `2026-10-26T00:00:00+01:00` is 26 October on every device.
  ///   Leading whitespace is ignored.
  /// - **Null Handling**: `null` for a day that does not exist (`2026-02-31`
  ///   would roll over to March), for a text that does not start with a day
  ///   and for any value that is not a [String].
  DateTime? getCalendarDay(String key) {
    final value = _extractValue(key);
    if (value is! String) return null;
    final match = _calendarDayPattern.firstMatch(value.trimLeft());
    if (match == null) return null;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  /// Retrieves a calendar day for the given [key], read as in
  /// [getCalendarDay].
  ///
  /// - **Errors**: [FormatException] (`<key> is not a calendar day`) when
  ///   [getCalendarDay] would return `null`.
  DateTime getRequiredCalendarDay(String key) =>
      getCalendarDay(key) ??
      (throw FormatException('$key is not a calendar day'));

  /// Retrieves the objects of the list under [key], in order: the required
  /// version of [getObjectList].
  ///
  /// - **Returns**: The entries of the list; an empty list only when the
  ///   value is an empty list.
  /// - **Errors**: [FormatException] (`<key> is not a list of objects`) when
  ///   [key] is not found or is `null`, when its value is not a list, or when
  ///   an entry is not a `Map<String, dynamic>`. No entry is ever skipped.
  List<Map<String, dynamic>> getRequiredObjectList(String key) {
    final value = _extractValue(key);
    if (value is List && value.every((item) => item is Map<String, dynamic>)) {
      return value.cast<Map<String, dynamic>>().toList();
    }
    throw FormatException('$key is not a list of objects');
  }

  static final _calendarDayPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})(?!\d)');

  /// Extracts the value for the given [key], supporting nested keys using dot notation.
  dynamic _extractValue(String key) {
    final parts = key.split('.');
    dynamic value = this;
    for (final part in parts) {
      if (value is Map && value.containsKey(part)) {
        value = value[part];
      } else {
        return null;
      }
    }
    return value;
  }

  /// Converts [value] to type [T]. Returns null if conversion is not possible.
  static T? _convertValue<T>(dynamic value) {
    if (value == null) {
      return null;
    }

    if (T == bool) {
      return _convertToBool(value) as T?;
    } else if (T == String) {
      return _convertToString(value) as T?;
    } else if (T == int) {
      return _convertToInt(value) as T?;
    } else if (T == double) {
      return _convertToDouble(value) as T?;
    } else if (T == num) {
      return _convertToNum(value) as T?;
    } else if (T == List || T == Map) {
      try {
        return value as T;
      } catch (e) {
        return null;
      }
    } else {
      try {
        return value as T;
      } catch (e) {
        return null;
      }
    }
  }

  static bool? _convertToBool(dynamic value) {
    if (value is bool) {
      return value;
    } else if (value is String) {
      final lowerValue = value.toLowerCase();
      if (lowerValue == 'true') return true;
      if (lowerValue == 'false') return false;
    }
    return null;
  }

  static String? _convertToString(dynamic value) {
    if (value is String) {
      return value;
    } else if (value != null) {
      return value.toString();
    }
    return null;
  }

  static int? _convertToInt(dynamic value) {
    if (value is int) {
      return value;
    } else if (value is num) {
      return value.toInt();
    } else if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }

  static double? _convertToDouble(dynamic value) {
    if (value is double) {
      return value;
    } else if (value is num) {
      return value.toDouble();
    } else if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  static double? _decimalOrNull(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is! String) return null;
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  static int? _wholeOrNull(dynamic value) {
    if (value is int) return value;
    if (value is double) {
      return value.isFinite && value == value.truncateToDouble()
          ? value.toInt()
          : null;
    }
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  static num? _convertToNum(dynamic value) {
    if (value is num) {
      return value;
    } else if (value is String) {
      return num.tryParse(value);
    }
    return null;
  }
}
