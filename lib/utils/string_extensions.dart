extension StringExtensions on String {
  /// String'i title case yapar (her kelimenin ilk harfi büyük)
  String toTitleCase() {
    if (isEmpty) return this;

    return split(' ')
        .map((word) => word.isNotEmpty
            ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
            : '')
        .join(' ');
  }

  /// String'in ilk harfini büyük yapar
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  /// Email validasyonu
  bool get isValidEmail {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  }

  /// Telefon numarası validasyonu (Türkiye)
  bool get isValidTurkishPhone {
    // +90 ile başlayan veya 0 ile başlayan Türk telefon numaraları
    String cleaned = replaceAll(RegExp(r'[^\d]'), '');

    if (cleaned.startsWith('90') && cleaned.length == 12) {
      return true;
    }
    if (cleaned.startsWith('0') && cleaned.length == 11) {
      return true;
    }
    return false;
  }

  /// Sadece rakam içeriyor mu kontrol eder
  bool get isNumeric {
    return RegExp(r'^[0-9]+$').hasMatch(this);
  }

  /// Sayısal değer içeriyor mu kontrol eder (ondalıklı sayı dahil)
  bool get isNumericValue {
    return double.tryParse(this) != null;
  }

  /// String'i double'a çevirir, hata durumunda defaultValue döner
  double toDoubleOrDefault([double defaultValue = 0.0]) {
    return double.tryParse(this) ?? defaultValue;
  }

  /// String'i int'e çevirir, hata durumunda defaultValue döner
  int toIntOrDefault([int defaultValue = 0]) {
    return int.tryParse(this) ?? defaultValue;
  }

  /// Boş veya sadece whitespace karakterlerden oluşuyor mu
  bool get isBlankOrEmpty {
    return trim().isEmpty;
  }

  /// Türkçe karakterleri İngilizce karşılıklarına çevirir
  String get removeTurkishChars {
    const turkishChars = 'ÇĞIıÖŞÜçğıöşü';
    const englishChars = 'CGIiOSUcgiosu';

    String result = this;
    for (int i = 0; i < turkishChars.length; i++) {
      result = result.replaceAll(turkishChars[i], englishChars[i]);
    }
    return result;
  }

  /// Sadece harf içeriyor mu kontrol eder
  bool get isAlphabetic {
    return RegExp(r'^[a-zA-ZçğıöşüÇĞIİÖŞÜ]+$').hasMatch(this);
  }

  /// Güçlü şifre kontrolü
  bool get isStrongPassword {
    // En az 8 karakter, büyük harf, küçük harf, rakam ve özel karakter
    if (length < 8) return false;

    bool hasUppercase = RegExp(r'[A-Z]').hasMatch(this);
    bool hasLowercase = RegExp(r'[a-z]').hasMatch(this);
    bool hasDigits = RegExp(r'[0-9]').hasMatch(this);
    bool hasSpecialCharacters =
        RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(this);

    return hasUppercase && hasLowercase && hasDigits && hasSpecialCharacters;
  }

  /// URL formatında mı kontrol eder
  bool get isValidUrl {
    return RegExp(r'^(http|https):\/\/[^ "]+$').hasMatch(this);
  }

  /// Dosya uzantısını döner
  String get fileExtension {
    int lastDot = lastIndexOf('.');
    if (lastDot == -1) return '';
    return substring(lastDot + 1).toLowerCase();
  }

  /// Dosya adını uzantısız döner
  String get fileNameWithoutExtension {
    int lastDot = lastIndexOf('.');
    int lastSlash = lastIndexOf('/');

    int start = lastSlash != -1 ? lastSlash + 1 : 0;
    int end = lastDot != -1 ? lastDot : length;

    return substring(start, end);
  }

  /// Metni belirli uzunlukta keser ve sonuna ... ekler
  String truncate(int maxLength, {String suffix = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}$suffix';
  }

  /// String'i kebab-case yapar (kelime-kelime)
  String toKebabCase() {
    return replaceAll(RegExp(r'\s+'), '-').toLowerCase();
  }

  /// String'i camelCase yapar (kelimeKelime)
  String toCamelCase() {
    if (isEmpty) return this;

    List<String> words = split(RegExp(r'\s+'));
    String result = words.first.toLowerCase();

    for (int i = 1; i < words.length; i++) {
      result += words[i].capitalize();
    }

    return result;
  }

  /// Metindeki HTML etiketlerini temizler
  String get removeHtmlTags {
    return replaceAll(RegExp(r'<[^>]*>'), '');
  }

  /// Metindeki fazla boşlukları temizler
  String get cleanWhitespace {
    return replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Yiyecek adlarını temizler ve standardize eder
  String get standardizeFoodName {
    return toLowerCase()
        .removeTurkishChars
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .cleanWhitespace
        .trim();
  }

  /// Renkli debug output için
  String colorize(int colorCode) {
    return '\x1B[${colorCode}m$this\x1B[0m';
  }

  /// Kırmızı renk
  String get red => colorize(31);

  /// Yeşil renk
  String get green => colorize(32);

  /// Sarı renk
  String get yellow => colorize(33);

  /// Mavi renk
  String get blue => colorize(34);
}
