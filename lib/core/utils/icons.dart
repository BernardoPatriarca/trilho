// Ícones e cores das categorias (o banco guarda o nome do ícone Material e a
// cor em hex).
import 'package:material_ui/material_ui.dart';

const categoryIcons = <String, IconData>{
  'work': Icons.work_outline,
  'school': Icons.school_outlined,
  'home': Icons.home_outlined,
  'person': Icons.person_outline,
  'favorite': Icons.favorite_outline,
  'payments': Icons.payments_outlined,
  'shopping_cart': Icons.shopping_cart_outlined,
  'fitness_center': Icons.fitness_center,
  'restaurant': Icons.restaurant,
  'local_hospital': Icons.local_hospital_outlined,
  'pets': Icons.pets,
  'directions_car': Icons.directions_car_outlined,
  'flight': Icons.flight_outlined,
  'family_restroom': Icons.family_restroom,
  'celebration': Icons.celebration_outlined,
  'book': Icons.menu_book_outlined,
  'code': Icons.code,
  'brush': Icons.brush_outlined,
  'music_note': Icons.music_note_outlined,
  'sports_soccer': Icons.sports_soccer,
  'build': Icons.build_outlined,
  'cleaning_services': Icons.cleaning_services_outlined,
  'local_laundry_service': Icons.local_laundry_service_outlined,
  'spa': Icons.spa_outlined,
  'church': Icons.church_outlined,
  'volunteer_activism': Icons.volunteer_activism_outlined,
  'phone': Icons.phone_outlined,
  'mail': Icons.mail_outline,
  'event': Icons.event_outlined,
  'star': Icons.star_outline,
  'lightbulb': Icons.lightbulb_outline,
  'savings': Icons.savings_outlined,
};

IconData categoryIcon(String? name) => categoryIcons[name] ?? Icons.label_outline;

/// Paleta para escolher a cor da categoria (a mesma de
/// `PaletaTrilho.categorias`; legível nos dois temas).
const categoryPalette = [
  '#7FD89B',
  '#8DB4F0',
  '#F2B65A',
  '#E79AC0',
  '#B7A3EE',
  '#6FCBD1',
  '#E8906B',
  '#C9D36A',
  '#B4A18A',
  '#9AA59E',
];

Color hexColor(String? hex, [Color fallback = const Color(0xFF9AA59E)]) {
  if (hex == null) return fallback;
  final h = hex.replaceFirst('#', '');
  final v = int.tryParse(h.length == 6 ? 'FF$h' : h, radix: 16);
  return v == null ? fallback : Color(v);
}
