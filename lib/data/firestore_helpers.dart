/// Utilitaires de lecture tolérante pour les documents Firestore :
/// un champ absent ou mal typé prend une valeur par défaut.
library;

String lireTexte(Map<String, dynamic> m, String cle, [String defaut = '']) {
  final Object? v = m[cle];
  return v is String ? v : defaut;
}

bool lireBooleen(Map<String, dynamic> m, String cle, bool defaut) {
  final Object? v = m[cle];
  return v is bool ? v : defaut;
}

int lireEntier(Map<String, dynamic> m, String cle, [int defaut = 0]) {
  final Object? v = m[cle];
  return v is num ? v.toInt() : defaut;
}

double lireReel(Map<String, dynamic> m, String cle, [double defaut = 0]) {
  final Object? v = m[cle];
  return v is num ? v.toDouble() : defaut;
}

List<String> lireListeTexte(Map<String, dynamic> m, String cle) {
  final Object? v = m[cle];
  if (v is! List) return const <String>[];
  return v.whereType<String>().toList();
}
