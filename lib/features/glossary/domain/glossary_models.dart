// Terme de glossaire (traductions déjà résolues).

class GlossaryTerm {
  const GlossaryTerm({
    required this.term,
    required this.shortDefinition,
    this.concreteExample,
  });

  final String term;
  final String shortDefinition;
  final String? concreteExample;
}
