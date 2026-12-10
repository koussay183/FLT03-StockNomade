import 'package:intl/intl.dart';

/// Fonctions utilitaires d'affichage (montants, quantités, dates).

/// Le dinar tunisien se divise en 1000 millimes -> 3 décimales.
final NumberFormat _money = NumberFormat('#,##0.000', 'fr_FR');

/// 12.5 -> "12,500 DT"
String formatMoney(double value) => '${_money.format(value)} DT';

/// 3.0 -> "3" ; 2.5 -> "2,5" (pas de décimales inutiles pour les quantités).
String formatQty(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return NumberFormat('0.###', 'fr_FR').format(value);
}

/// "10/12/2026 à 14:35"
String formatDateTime(DateTime date) => DateFormat("dd/MM/yyyy 'à' HH:mm", 'fr_FR').format(date);

/// "10/12/2026"
String formatDate(DateTime date) => DateFormat('dd/MM/yyyy', 'fr_FR').format(date);

/// "jeu." (jour abrégé, utilisé sous le graphique du tableau de bord)
String formatWeekday(DateTime date) => DateFormat('E', 'fr_FR').format(date);

/// Début de la journée (00:00) : sert à calculer les statistiques "aujourd'hui".
DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

/// Convertit un texte saisi ("12,5" ou "12.5") en nombre. Retourne null si invalide.
double? parseNumber(String? text) {
  if (text == null) return null;
  return double.tryParse(text.trim().replaceAll(',', '.'));
}
