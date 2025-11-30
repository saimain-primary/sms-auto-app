List tryToParseList(dynamic data) {
  if (data is List) {
    return data;
  } else {
    return [];
  }
}

double tryToParseDouble(dynamic data) {
  try {
    return num.parse(data).toDouble();
  } on FormatException {
    return 0;
  }
}
