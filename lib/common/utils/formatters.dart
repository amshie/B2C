// Konvertiert arabische Ziffern (٠١٢٣٤٥٦٧٨٩) zu lateinischen 0-9
String normalizeArabicDigits(String input) {
  const arabic = ['\u0660','\u0661','\u0662','\u0663','\u0664','\u0665','\u0666','\u0667','\u0668','\u0669'];
  for (var i = 0; i < arabic.length; i++) {
    input = input.replaceAll(arabic[i], i.toString());
  }
  return input;
}
