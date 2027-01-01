# Onzième étape (clôture des extraits, § 12.1) : classes d'écart, figées avant toute production depuis l'arbre de référence

*Numérotation d'origine. Depuis l'ajout de FCR par main (dixième étape), cette étape est la douzième du LISEZMOI ; les rangs cités ici se décalent d'un.*

Figées APRÈS avoir observé la sortie de la tête de la branche sur la base des extraits clos (écart vu : un code retiré et
l'empreinte de l'index), et AVANT toute production depuis l'arbre de référence.

Seul changement de l'étape : `tests/donnees_ci/wordnet/prolog/wn_s.pl` gagne 564 lignes (le mot 1 de 564 synsets nominaux de
WOLF), sans ligne retirée ni modifiée.

Écarts autorisés entre les références précédentes et les nouvelles, et aucun autre :

1. `versions.base` : l'empreinte `requetes sha256:…` de l'index, dans les lignes de sortie et dans les manifestes.
2. `sortie_reference_descriptions_ci.jsonl.gz`, document `en-03` : le retrait du code `46E223` (« parcel, packet » : le mot
   `parcel` entre dans le WordNet de la CI sans `packet`, la définition devient `partielle` et de type scène).
3. `manifeste_reference_descriptions_ci.json` : les seuls comptes qui découlent de ce retrait.

Aucun code ajouté ou déplacé ; aucun statut, aucune preuve, aucune hypothèse d'un code gardé ne change ; récapitulatifs
identiques ; `avec_fautes` et le mode texte ne changent que par la classe 1.
