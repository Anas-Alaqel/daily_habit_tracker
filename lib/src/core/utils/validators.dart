class Validators {
  // Email validation
  static String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'البريد الإلكتروني مطلوب';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'أدخل بريد إلكتروني صحيح';
    }

    return null;
  }

  // Password validation
  static String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'كلمة المرور مطلوبة';
    }

    if (value.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }

    return null;
  }

  // Name validation
  static String? nameValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'الاسم مطلوب';
    }

    if (value.length < 2) {
      return 'الاسم يجب أن يكون حرفين على الأقل';
    }

    return null;
  }

  // Required field validation
  static String? requiredValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'هذا الحقل مطلوب';
    }

    return null;
  }

  // Number validation
  static String? numberValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'هذا الحقل مطلوب';
    }

    final number = int.tryParse(value);
    if (number == null) {
      return 'أدخل رقماً صحيحاً';
    }

    if (number <= 0) {
      return 'أدخل رقماً موجباً';
    }

    return null;
  }

  // Phone number validation
  static String? phoneValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'رقم الهاتف مطلوب';
    }

    final phoneRegex = RegExp(r'^[0-9]{10,15}$');

    if (!phoneRegex.hasMatch(value)) {
      return 'أدخل رقم هاتف صحيح';
    }

    return null;
  }

  // URL validation
  static String? urlValidator(String? value) {
    if (value == null || value.isEmpty) {
      return null; // URL is optional
    }

    final urlRegex = RegExp(
      r'^(https?:\/\/)?([\da-z\.-]+)\.([a-z\.]{2,6})([\/\w \.-]*)*\/?$',
    );

    if (!urlRegex.hasMatch(value)) {
      return 'أدخل رابط صحيح';
    }

    return null;
  }

  // Date validation
  static String? dateValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'التاريخ مطلوب';
    }

    try {
      DateTime.parse(value);
      return null;
    } catch (e) {
      return 'أدخل تاريخاً صحيحاً';
    }
  }

  // Time validation
  static String? timeValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'الوقت مطلوب';
    }

    final timeRegex = RegExp(r'^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$');

    if (!timeRegex.hasMatch(value)) {
      return 'أدخل وقتاً صحيحاً (HH:MM)';
    }

    return null;
  }

  // Range validation
  static String? rangeValidator({
    required String? value,
    required int min,
    required int max,
  }) {
    if (value == null || value.isEmpty) {
      return 'هذا الحقل مطلوب';
    }

    final number = int.tryParse(value);
    if (number == null) {
      return 'أدخل رقماً صحيحاً';
    }

    if (number < min || number > max) {
      return 'أدخل رقماً بين $min و $max';
    }

    return null;
  }

  // Length validation
  static String? lengthValidator({
    required String? value,
    required int min,
    required int max,
  }) {
    if (value == null || value.isEmpty) {
      return 'هذا الحقل مطلوب';
    }

    if (value.length < min) {
      return 'يجب أن يكون $min أحرف على الأقل';
    }

    if (value.length > max) {
      return 'يجب أن يكون $max أحرف على الأكثر';
    }

    return null;
  }

  // Match validation (for password confirmation)
  static String? matchValidator({
    required String? value,
    required String compareValue,
    required String errorMessage,
  }) {
    if (value == null || value.isEmpty) {
      return 'هذا الحقل مطلوب';
    }

    if (value != compareValue) {
      return errorMessage;
    }

    return null;
  }

  // Validate habit title
  static String? habitTitleValidator(String? value) {
    return lengthValidator(
      value: value,
      min: 3,
      max: 50,
    );
  }

  // Validate habit description
  static String? habitDescriptionValidator(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Description is optional
    }

    return lengthValidator(
      value: value,
      min: 0,
      max: 200,
    );
  }

  // Validate target days
  static String? targetDaysValidator(String? value) {
    return rangeValidator(
      value: value,
      min: 7,
      max: 365,
    );
  }

  // Combined validator for multiple validators
  static String? combinedValidator(String? value, List<Function> validators) {
    for (final validator in validators) {
      final error = validator(value);
      if (error != null) {
        return error;
      }
    }
    return null;
  }
}
