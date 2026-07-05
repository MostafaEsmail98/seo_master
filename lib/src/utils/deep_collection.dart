bool deepEquals(Object? a, Object? b) {
  if (identical(a, b)) {
    return true;
  }

  if (a is List<dynamic> && b is List<dynamic>) {
    return _listEquals(a, b);
  }

  if (a is Map<dynamic, dynamic> && b is Map<dynamic, dynamic>) {
    return _mapEquals(a, b);
  }

  return a == b;
}

int deepHash(Object? value) {
  if (value is List<dynamic>) {
    return Object.hashAll(value.map(deepHash));
  }

  if (value is Map<dynamic, dynamic>) {
    final entries = value.entries.toList()
      ..sort((a, b) => a.key.toString().compareTo(b.key.toString()));

    return Object.hashAll(
      entries.map(
        (entry) => Object.hash(deepHash(entry.key), deepHash(entry.value)),
      ),
    );
  }

  return value.hashCode;
}

List<T> immutableList<T>(List<T> value) {
  return List<T>.unmodifiable(value.map((item) => _immutableValue(item) as T));
}

Map<K, V> immutableMap<K, V>(Map<K, V> value) {
  return Map<K, V>.unmodifiable(
    value.map((key, item) => MapEntry<K, V>(key, _immutableValue(item) as V)),
  );
}

bool _listEquals(List<dynamic> first, List<dynamic> second) {
  if (first.length != second.length) {
    return false;
  }

  for (var index = 0; index < first.length; index += 1) {
    if (!deepEquals(first[index], second[index])) {
      return false;
    }
  }

  return true;
}

bool _mapEquals(Map<dynamic, dynamic> first, Map<dynamic, dynamic> second) {
  if (first.length != second.length) {
    return false;
  }

  for (final entry in first.entries) {
    if (!second.containsKey(entry.key) ||
        !deepEquals(second[entry.key], entry.value)) {
      return false;
    }
  }

  return true;
}

Object? _immutableValue(Object? value) {
  if (value is List<dynamic>) {
    return List<dynamic>.unmodifiable(value.map(_immutableValue));
  }

  if (value is Map<String, dynamic>) {
    return Map<String, dynamic>.unmodifiable(
      value.map(
        (key, item) => MapEntry<String, dynamic>(key, _immutableValue(item)),
      ),
    );
  }

  if (value is Map<dynamic, dynamic>) {
    return Map<dynamic, dynamic>.unmodifiable(
      value.map(
        (key, item) => MapEntry<dynamic, dynamic>(key, _immutableValue(item)),
      ),
    );
  }

  return value;
}
