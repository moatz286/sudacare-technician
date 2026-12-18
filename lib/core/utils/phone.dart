/// Canonical phone format for the registry: digits only, 9–15 long — the
/// backend hashes the exact string, so `0912…`, `+249 912…` and `249912…`
/// must all collapse to one value or the same person ends up with several
/// "different" phones (and signup, which accepts any string, can create an
/// account whose phone the OTP endpoints then reject).
///
/// Sudan is the home market: a local `09…` number or a bare 9-digit one gets
/// the 249 country code. Other international numbers are kept as typed.
/// Returns null when the input can't be a phone number.
String? normalizePhone(String input) {
  var digits = input.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('00')) digits = digits.substring(2);

  if (digits.startsWith('249')) {
    // already international Sudan
  } else if (digits.startsWith('0')) {
    digits = '249${digits.substring(1)}';
  } else if (digits.length == 9) {
    digits = '249$digits';
  }

  if (!RegExp(r'^\d{9,15}$').hasMatch(digits)) return null;
  if (digits.startsWith('249') && digits.length != 12) return null;
  return digits;
}
