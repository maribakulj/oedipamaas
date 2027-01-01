# Classes des écarts autorisés, lot « mots de genre » (écrites avant la production des sorties de référence, 01/01/2027)

Lot : seuls les mots de genre sont des prédicats sur l'œuvre (`docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 14 ; `lot_genre.diff`).
Avant d'écrire ces classes, la sortie du code complet de la branche avait été comparée aux références en place, pour savoir si elles devaient être
refaites (le test en flux échouait) : seule `versions.base` différait. Les classes sont tirées de la spécification, non de cette comparaison.

Index de la base de la CI (`requetes_index.pl`) : seules des lignes de type `genre` changent, et seulement par :
1. la suffisante : un sous-ensemble des atomes de l'ancienne disjonction (G1), ou `aucune` ;
2. quand la suffisante est `aucune` : statut `non_prise_en_charge`, raisons `[genre_sans_mot_de_genre]`, nécessaire `aucune`, famille (G2) ;
3. la famille, qui suit la forme de la suffisante ;
4. des raisons de voisinage C8 (`collision_de_soeurs`) ajoutées entre sœurs aux suffisantes devenues identiques, et le passage `compilee` ->
   `partielle` qui en découle ;
5. des mots ajoutés à `complement_non_represente`, ou la raison ajoutée.
La nécessaire ne change pas hors de 2. Aucune ligne ne gagne `compilee`. Aucune ligne d'un autre type ne change.

Sorties : `versions.base` (l'empreinte de l'index) ; pour un code dont la ligne est de type `genre` : un retrait, un statut qui ne peut que baisser, et
les raisons de compilation (et leur recopie dans les raisons de non-établissement) des classes 2, 4 et 5. Aucun code ajouté ni déplacé ; aucune preuve ni
hypothèse nouvelle ; les récapitulatifs et les comptes des manifestes ne changent que par ce qui découle exactement des retraits.
