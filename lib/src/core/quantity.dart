/// Picks the word form for a number of minutes, hours or ingredients.
String quantity(int count, String one, String few, String many) {
  final lastTwoDigits = count % 100;
  final lastDigit = count % 10;

  // Numbers ending in 11 to 14 always take the plural form.
  if (lastTwoDigits >= 11 && lastTwoDigits <= 14) {
    return '$count $many';
  }
  if (lastDigit == 1) {
    return '$count $one';
  }
  if (lastDigit >= 2 && lastDigit <= 4) {
    return '$count $few';
  }
  return '$count $many';
}
