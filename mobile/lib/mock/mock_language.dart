/// Langue des textes renvoyés par le faux serveur, comme la vraie API qui
/// répond dans la langue de l'en-tête Accept-Language : fr (défaut) ou en.
/// Seuls quelques textes ont une version anglaise (captures des stores).
String mockLanguage = 'fr';

/// Texte simulé dans la langue courante du faux serveur.
String mockText(String fr, String en) => mockLanguage == 'en' ? en : fr;
