# Règles proposées : lot 07 (arbitre A7), vague 3

Ces règles sont nées pendant le second temps du lot 07. Elles sont écrites au format du § 5 de GUIDE_ADJUDICATION.md.
Le journal `journal_regles_dev.md` (R-1 à R-27) est figé pendant la vague (O-12) : ces règles ne s'y ajoutent pas ici.

Selon O-13, les décisions les citent dans le motif (« règle A7-k ») et non dans le champ `regles`. Les comptes O-11 les
rangent parmi les décisions « avec règle ». Toutes sont à l'état `proposee`.

## A7-1

- **Énoncé.**
  - Le cas visé : l'aspect d'un libellé de gabarit (après le tiret d'une notation à nom) formé sur « life » ou « vie ».
    Exemples : « early life, prime youth », « première période de la vie, petite enfance ».
  - Cet aspect est un mot de rubrique du 4.9. Il donne un `theme`, dont X est le sujet et l'aspect le concept ; limite L1.
  - Il n'est pas un nom d'état ou d'action : pas d'événement dont X serait le patient.
  - Il ne déclenche donc pas de D2, même quand X est un couple.
- **Paragraphe complété.** GUIDE_ANNOTATION § 4.9 (liste des mots de rubrique : « life-story, … vie ») et § 2.1 (D2).
- **Motif.**
  - La liste du 4.9 cite « vie » et « life-story », mais ne dit pas si un aspect formé sur ce mot en relève.
  - L'aspect « première période de la vie » a pour tête « période », et « petite enfance » peut se lire comme un nom
    d'état.
  - Les fiches divergeaient : un événement subi (avec un D2 pour un couple), ou un theme.
  - L'autre langue montre le mot de rubrique (« life » / « vie »). La notation couvre des images de l'enfance du
    personnage, non une action qu'il subit.
- **Date et unité d'origine.** 15/12/2026 ; 95B(HERO & LEANDER)1 (en), feuille 52c090bd.
- **Unités où elle est appliquée.** 95B(HERO & LEANDER)1 (en) ; 12H13(VISHNU)1 (fr), feuille 7d99d003.
- **État.** `proposee`.

## A7-2

- **Énoncé.**
  - Le cas visé : une locution prépositionnelle (« en route vers », « on his way to »).
  - Elle est le mot d'une seule `relation`, qui garde tous ses mots : `lex:en_route_vers`.
  - On ne réduit pas le lemme à la dernière préposition (`lex:vers`). On ne fait pas non plus une propriété à part
    (`lex:en_route`) et une relation.
  - R-3 s'applique avec la locution pour préposition : la relation va de la figure vers le lieu.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.2 (« un participe et sa préposition, ensemble » : `lex:doté_de` ; « une
  locution verbale garde ses mots ») et § 5.7 ; R-3.
- **Motif.**
  - Le 5.2 garde ensemble les mots d'une locution verbale et d'un participe suivi de sa préposition. Il ne dit rien
    d'une locution prépositionnelle.
  - Les deux fiches donnaient les mêmes `mots` (« en route vers »), mais deux lemmes différents (`lex:vers`,
    `lex:en_route_vers`).
  - Garder la locution entière ne choisit rien et ne perd aucun mot du libellé (5.1).
- **Date et unité d'origine.** 15/12/2026 ; 94A11 (fr), feuille 631fcd61.
- **Unités où elle est appliquée.** 94A11 (fr).
- **État.** `proposee`.

## A7-3

- **Énoncé.**
  - Le cas visé : un « with » ou un « avec » régi par un verbe ou un participe, qui n'est donc pas un D3 (2.1, 3.6).
    Exemple : « Cura making man with a clod of earth ».
  - Il introduit un participant de l'événement, le moyen ou la matière : le rôle `instrument` (5.6).
  - Il ne s'écrit pas par la relation `lex:with` de la figure vers l'objet, qui est l'écriture du D3.
- **Paragraphe complété.** GUIDE_ANNOTATION § 3.6 (« non régi par un verbe » ; « Dans Φ » du D3) et § 5.6 (rôles).
- **Motif.**
  - Le 2.1 et le 3.6 excluent du D3 le « with » régi par un verbe, sans dire comment l'écrire dans Φ.
  - Les fiches écrivaient soit un rôle `instrument`, soit la relation du D3. Cette relation fait de l'objet un compagnon
    de la figure, alors qu'elle est réservée au cas que le guide vient d'exclure.
  - L'autre langue montrait la matière (« façonne l'homme d'une motte de terre »).
- **Date et unité d'origine.** 15/12/2026 ; 91E12 (en), feuille b93d67c1.
- **Unités où elle est appliquée.** 91E12 (en).
- **Réserve.** Dans 26C6 (feuille 4df475d9), « blowing with rounded cheeks », X et Y s'accordent sur la relation
  `lex:with`. L'accord est antérieur à la règle : il n'a pas été rouvert (O-9, O-10).
- **État.** `proposee`.
