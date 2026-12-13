DateTime dateTimeFromMap(Object? value) =>
    DateTime.tryParse(value?.toString() ?? '') ??
    DateTime.fromMillisecondsSinceEpoch(0);

String? nullableStringFromMap(Object? value) => value?.toString();

double doubleFromMap(Object? value, [double fallback = 0]) =>
    value is num
        ? value.toDouble()
        : double.tryParse(value?.toString() ?? '') ?? fallback;

int intFromMap(Object? value, [int fallback = 0]) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? fallback;
