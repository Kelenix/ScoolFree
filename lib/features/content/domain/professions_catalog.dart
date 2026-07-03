import 'package:flutter/material.dart';

/// Métadonnées d'affichage d'un métier (nom, icône). Les 8 métiers de l'INTAKE
/// (Phase 4) ; leur **disponibilité réelle** dépend du contenu importé en base.
class ProfessionMeta {
  const ProfessionMeta({
    required this.slug,
    required this.name,
    required this.icon,
  });

  final String slug;
  final String name;
  final IconData icon;
}

const List<ProfessionMeta> kProfessionsCatalog = [
  ProfessionMeta(
      slug: 'developpeur-web-front-end',
      name: 'Développeur Web Front-End',
      icon: Icons.web_rounded),
  ProfessionMeta(
      slug: 'developpeur-backend',
      name: 'Développeur Backend',
      icon: Icons.dns_rounded),
  ProfessionMeta(
      slug: 'data-analyst', name: 'Data Analyst', icon: Icons.query_stats_rounded),
  ProfessionMeta(
      slug: 'cybersecurite', name: 'Cybersécurité', icon: Icons.shield_rounded),
  ProfessionMeta(
      slug: 'developpeur-mobile',
      name: 'Développeur Mobile',
      icon: Icons.phone_iphone_rounded),
  ProfessionMeta(
      slug: 'designer-ui-ux', name: 'Designer UI/UX', icon: Icons.brush_rounded),
  ProfessionMeta(
      slug: 'devops-cloud', name: 'DevOps & Cloud', icon: Icons.cloud_rounded),
  ProfessionMeta(
      slug: 'chef-projet-it',
      name: 'Chef de Projet IT',
      icon: Icons.groups_rounded),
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
