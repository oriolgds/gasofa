void main() {
  String value = "0,850 €";
  String s = value.toString().replaceAll('€', '').trim();
  s = s.replaceAll(',', '.');
  print('Parsed: ${double.tryParse(s)}');
}
