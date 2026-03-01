class Validators {
  Validators._();

  static String? required(String? v, [String field = 'This field']) =>
      (v == null || v.trim().isEmpty) ? '$field is required' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    // Removed the backslash before the final $
    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$').hasMatch(v.trim())) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Minimum 6 characters';
    return null;
  }

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Phone is required';
    // Removed the backslash before the final $
    if (!RegExp(r'^\+?[\d\s\-]{7,15}$').hasMatch(v.trim())) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String? name(String? v) {
    if (v == null || v.trim().isEmpty) return 'Name is required';
    if (v.trim().length < 2) return 'Name too short';
    return null;
  }

  static String? number(String? v, [String field = 'This field']) {
    if (v == null || v.trim().isEmpty)
      return '$field is required'; // Removed backslash
    if (double.tryParse(v.trim()) == null) return 'Enter a valid number';
    return null;
  }
}
