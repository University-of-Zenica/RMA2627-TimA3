final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Email je obavezan.';
  if (!_emailPattern.hasMatch(email)) return 'Unesite ispravan format emaila.';
  return null;
}

String? validateLoginPassword(String? value) {
  if (value == null || value.isEmpty) return 'Lozinka je obavezna.';
  return null;
}

String? validateSignupPassword(String? value) {
  if (value == null || value.isEmpty) return 'Lozinka je obavezna.';
  if (value.length < 6) return 'Lozinka mora imati najmanje 6 karaktera.';
  return null;
}

String? validateConfirmPassword(String? value, String password) {
  if (value == null || value.isEmpty) return 'Potvrdite lozinku.';
  if (value != password) return 'Lozinke se ne podudaraju.';
  return null;
}

String? validateDisplayName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Ime i prezime je obavezno.';
  if (name.length < 2) return 'Unesite ime i prezime.';
  return null;
}
