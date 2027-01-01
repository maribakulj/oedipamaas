# Classes des écarts autorisés, lot « mots de genre et degré » (PR 185 ; écrites avant la production des sorties de référence, 01/01/2027)

Lot : (a) seuls les mots de genre sont des prédicats sur l'œuvre (`docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 14) ; (b) le degré d'un
adjectif ou d'un adverbe (DEG, FCR v0.9 ; § 13.1). Diff : `lot.diff` (quatre fichiers moteur).

Ce qui avait été vu avant d'écrire ces classes, à déclarer : sur la branche avant la fusion de `main`, les références d'alors avaient passé la
chaîne de la CI sur le code complet avec DEG (index identique à celui de l'étape « mots de genre »). Aucune sortie de l'arbre « après » de cette
étape, ni du code fusionné, n'a été produite ni comparée avant. Les classes sont tirées des spécifications, non d'une comparaison.

Index de la base de la CI (`requetes_index.pl`) :

A. Lignes de type `genre`, et leurs sœurs (classes de l'ancienne douzième étape, inchangées) :
1. la suffisante : un sous-ensemble des atomes de l'ancienne disjonction (G1), ou `aucune` ;
2. quand la suffisante est `aucune` : statut `non_prise_en_charge`, raisons `[genre_sans_mot_de_genre]`, nécessaire `aucune`, famille (G2) ;
3. la famille, qui suit la forme de la suffisante ;
4. des raisons de voisinage C8 (`collision_de_soeurs`) ajoutées entre sœurs aux suffisantes devenues identiques, et le passage `compilee` ->
   `partielle` qui en découle ;
5. des mots ajoutés à `complement_non_represente`, ou la raison ajoutée.

B. Lignes dont la partie 1 du libellé a une occurrence `ADJ` ou `ADV` avec `Degree=Cmp` ou `Sup` de forme différente du lemme (DEG) : la raison
`complement_non_represente` ajoutée, ou des mots ajoutés à celle-ci, et le passage `compilee` -> `partielle` qui en découle. Ni suffisante, ni
nécessaire, ni type, ni famille, ni autre raison.

Dans les deux cas, aucune ligne ne gagne `compilee`. Aucune autre ligne ne change. `definitions_index.pl` : seul B (statut et raison).
`libelles_lus.pl` : identique.

Sorties : `versions.base` (l'empreinte de l'index) ; pour un code dont la ligne relève de A ou de B : un retrait (A seulement), un statut qui ne
peut que baisser, et les raisons de compilation (et leur recopie dans les raisons de non-établissement) ci-dessus. Aucun code ajouté ni déplacé ;
aucune preuve ni hypothèse nouvelle ; les récapitulatifs et les comptes des manifestes ne changent que par ce qui découle exactement des retraits.
