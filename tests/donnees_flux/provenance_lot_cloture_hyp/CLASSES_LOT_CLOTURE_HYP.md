# Douzième étape (clôture hyperonymique, § 12.1) : classes d'écart, figées avant toute production depuis l'arbre de référence

*Numérotation d'origine. Depuis l'ajout de FCR par main (dixième étape), cette étape est la treizième du LISEZMOI ; les rangs cités ici se décalent d'un.*

Figées APRÈS avoir observé la sortie de la tête de la branche sur la base des extraits clos (écart vu : deux codes dont les
raisons de compilation changent et l'empreinte de l'index), et AVANT toute production depuis l'arbre de référence.

Seul changement de l'étape, par rapport à la onzième : `tests/donnees_ci/wordnet/prolog/wn_s.pl` gagne 470 lignes (mot 1 des
synsets des chaînes) et `wn_hyp.pl` 1 049 lignes, sans ligne retirée ni modifiée.

Écarts autorisés entre les références de la onzième étape et les nouvelles, et aucun autre :

1. `versions.base` : l'empreinte `requetes sha256:…` de l'index, dans les lignes de sortie et dans les manifestes.
2. `sortie_reference_descriptions_ci.jsonl.gz`, document `en-02`, codes `11P342` et `11P3612` : `compilation.raisons`
   (`coordination_non_resolue` et `non_couvert('etc.')` remplacées par `non_couvert(assembly)` : le mot `assembly` entre dans
   le WordNet de la CI par la chaîne de `chamber`) et la recopie de ces raisons dans `raisons_non_etablissement`.

Aucun code ajouté, retiré ou déplacé ; aucun statut, aucune preuve, aucune hypothèse ne change ; récapitulatifs identiques ;
`avec_fautes` et le mode texte ne changent que par la classe 1.

Par rapport à la référence de `7c108d5b` (dixième étape), s'ajoute le seul écart déjà déclaré à la onzième : le retrait de
`46E223` en `en-03` (et le compte `codes.conditionnel` du manifeste).
