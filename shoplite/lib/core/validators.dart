String? validateUsername(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Нэвтрэх нэрээ оруулна уу';
  if (v.length < 3) return 'Хамгийн багадаа 3 тэмдэгт';
  return null;
}

String? validatePassword(String? value) {
  final v = value ?? '';
  if (v.isEmpty) return 'Нууц үгээ оруулна уу';
  if (v.length < 6) return 'Хамгийн багадаа 6 тэмдэгт';
  return null;
}

String? validateName(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Нэрээ оруулна уу';
  if (v.length < 2) return 'Хамгийн багадаа 2 тэмдэгт';
  return null;
}

String? validatePhone(String? value) {
  final v = value?.replaceAll(' ', '') ?? '';
  if (v.isEmpty) return 'Утасны дугаараа оруулна уу';
  if (!RegExp(r'^[6-9]\d{7}$').hasMatch(v)) return 'Утасны дугаар 8 оронтой байна';
  return null;
}

String? validateAddress(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Хаягаа оруулна уу';
  if (v.length < 10) return 'Хаягаа дэлгэрэнгүй бичнэ үү';
  return null;
}

String? validateEmail(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'И-мэйлээ оруулна уу';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) return 'И-мэйл буруу байна';
  return null;
}
