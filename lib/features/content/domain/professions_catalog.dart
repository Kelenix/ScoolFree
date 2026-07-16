import 'package:flutter/material.dart';

/// Métadonnées d'affichage d'un métier (nom, icône, couleur d'accent). Les
/// 8 métiers de l'INTAKE (Phase 4) ; leur **disponibilité réelle** dépend du
/// contenu importé en base.
class ProfessionMeta {
  const ProfessionMeta({
    required this.slug,
    required this.name,
    required this.icon,
    required this.color,
  });

  final String slug;
  final String name;
  final IconData icon;

  /// Couleur d'accent du métier (en-tête d'accueil, icônes du catalogue).
  final Color color;
}

const List<ProfessionMeta> kProfessionsCatalog = [
  ProfessionMeta(
      slug: 'developpeur-web-front-end',
      name: 'Développeur Web Front-End',
      icon: Icons.web_rounded,
      color: Color(0xFF1CB0F6)),
  ProfessionMeta(
      slug: 'developpeur-backend',
      name: 'Développeur Backend',
      icon: Icons.dns_rounded,
      color: Color(0xFF5E5CE6)),
  ProfessionMeta(
      slug: 'data-analyst',
      name: 'Data Analyst',
      icon: Icons.query_stats_rounded,
      color: Color(0xFFFF9600)),
  ProfessionMeta(
      slug: 'cybersecurite',
      name: 'Cybersécurité',
      icon: Icons.shield_rounded,
      color: Color(0xFFE05260)),
  ProfessionMeta(
      slug: 'developpeur-mobile',
      name: 'Développeur Mobile',
      icon: Icons.phone_iphone_rounded,
      color: Color(0xFF58CC02)),
  ProfessionMeta(
      slug: 'designer-ui-ux',
      name: 'Designer UI/UX',
      icon: Icons.brush_rounded,
      color: Color(0xFFCE82FF)),
  ProfessionMeta(
      slug: 'devops-cloud',
      name: 'DevOps & Cloud',
      icon: Icons.cloud_rounded,
      color: Color(0xFF00B8A9)),
  ProfessionMeta(
      slug: 'chef-projet-it',
      name: 'Chef de Projet IT',
      icon: Icons.groups_rounded,
      color: Color(0xFFDFA400)),
];

ProfessionMeta? professionMeta(String slug) {
  for (final p in kProfessionsCatalog) {
    if (p.slug == slug) return p;
  }
  return null;
}

/// Nom lisible d'un métier depuis son slug (repli : le slug).
String professionDisplayName(String slug) => professionMeta(slug)?.name ?? slug;

IconData professionIcon(String slug) =>
    professionMeta(slug)?.icon ?? Icons.school_rounded;

/// Couleur d'accent d'un métier (repli : vert de marque).
Color professionColor(String slug) =>
    professionMeta(slug)?.color ?? const Color(0xFF58CC02);
