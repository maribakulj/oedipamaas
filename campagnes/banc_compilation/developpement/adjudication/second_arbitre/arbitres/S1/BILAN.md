# Bilan du second arbitre S1 (second temps)

Rôle : second arbitre S1. Guide d'adjudication v2.1, § 4 à § 6, restreint aux points tirés. Règles appliquées : R-1 à R-49 (journal figé, sha256 a21ba68d…bd23) et O-1 à O-19. Aucune règle créée.

- Lectures premières : premiere/u001.json à u041.json et difficultes_premiere.md, inchangés. `sha256sum -c SCELLE_PREMIERE.sha256` passe sur toutes les lignes, et le sceau garde son empreinte 915bf0a4…15af.
- Décisions : decisions/u001.json à u041.json, au schéma decision-arbitre/2.
  - Elles ont été validées avec python3 -I, jsonschema, Draft 2020-12 : 0 erreur.
  - Chaque point de points.md est décidé une fois et une seule, avec `point`, `valeur_X` et `valeur_Y` recopiés à l'identique et dans le même ordre (contrôle mécanique).
  - Ce contrôle a été éprouvé par 7 contre-tests, tous rejetés : point manquant, point en double, valeur altérée, ordre inversé, classement incohérent, `erreur_de` indu, règle hors journal.
- Outils (brouillon) : /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/second_S1/construire.py et donnees_decisions.py.

## 1. Comptes (49 points, 41 unités)

**Par classement :**

| classement | total | avec le texte du guide seul | avec une règle du journal |
|---|---|---|---|
| erreur_annotation | 20 | 8 | 12 |
| erreur_des_deux | 23 | 12 | 11 |
| desaccord_de_forme | 6 | 5 | 1 |
| intrinseque | 0 | | |
| lecture_ajoutee | 0 | | |

Sur les 6 `desaccord_de_forme`, un seul est un vrai désaccord de forme (u030, second point). Les 5 autres sont des accords confirmés ou maintenus, rangés là faute de mieux (voir le § 4, point 1). Ce sont u013, u016, u033 (2 points) et u035.

**Par retenue :**

| retenue | points |
|---|---|
| premiere | 18 |
| X | 16 |
| Y | 10 |
| nouvelle | 5 |
| les_deux | 0 |

**Erreurs d'annotation par fiche :**
- 10 imputées à Y : u001 (point 2, l1.phi), u002, u003 (×2), u015, u025, u036, u039, u040, u041.
- 10 imputées à X : u001 (point 1, constructions), u012, u022, u024, u027, u029, u030 (point 1), u032 (×2), u034.

Le relevé exact par point est dans les décisions.

**Accords tirés (X et Y de même valeur) : 22 points.**
- **Rouverts parce que l'unité est venue par O-4 : 7 points.**
  - Unités : u004 (constructions), u007 (×2), u018, u020, u026, u037.
  - u002, u018 et u033 sont aussi des unités O-4 : X et Y y sont tous deux « indéterminé » à R-F1.
- **Rouverts parce qu'ils contredisent un texte explicite du guide (O-9) : 10 points.**

| unité | texte contredit |
|---|---|
| u005 | 2.1, 2.2 |
| u006 | 5.6, le passif |
| u009 | § 10, q_ref bien formé |
| u010 | 4.3, 5.12 |
| u014 | 5.3, l'origine |
| u021 | 5.2 |
| u023 | 5.3, groupe nommé par la notation |
| u028 | 5.3, l'origine |
| u031 | 3.10 |
| u038 | 5.2 |

- **Confirmés : 2 points.** u016 et u033 (c1.fonctions).
- **Maintenus sans réouverture : 3 points.**
  - u013 : par O-10, contre R-23.
  - u033 (l1.representabilite) : confirmé.
  - u035 : par O-10, contre R-25.

**Points de rôle, comptés à part (O-15) : 3.**

| unité | rôles en désaccord | décision | appui |
|---|---|---|---|
| u006 | agent / instrument | agent | 5.6, passif |
| u015 | patient / theme | patient | R-7 |
| u040 | patient / destinataire | patient | 5.6, passif |

**Points de sorte, écrits `l1.phi` avec la mention « point de sorte » (O-8) :** u008, u012, u025, u030 (premier point), u032 (second point), u036. Le point u035 porte aussi sur une sorte, mais en accord.

## 2. Lecture première et décision (premiere_differe)

La décision diffère de ma lecture première sur 8 points (8 unités sur 41).
- **u002, marquage:e5.** La décision est `difference`. Le « ~ Y » de l'unité (en) n'est porté ni par le parent ni par la sœur ; ma lecture première s'était fiée aux libellés français, qui coïncident.
- **u008, l1.phi.** La sorte de « exile » est individu (R-25). L'accord des fiches sur le référent « exile » n'est pas rouvert ; ma lecture première n'en faisait pas un référent.
- **u009, l1.representabilite.** La décision est representable_equivalente, avec un q_ref corrigé. Ma lecture première appliquait R-34, qui donnait un theme ; l'accord sur Φ est antérieur à R-34 (O-10).
- **u013, l1.phi.** L'accord (« etc. » hors de Φ) est maintenu par O-10. Ma lecture première appliquait R-23.
- **u017, u021, u038, l1.phi.** « male saint », « female saint » et « female ruler » deviennent chacun un seul type composé : lex:male_saint, lex:female_saint, lex:female_ruler. C'est le 5.2, puisque l'autre langue dit « saint », « sainte », « souveraine ». Ma lecture première décomposait, comme les deux fiches.
- **u039, l1.phi.** La décision ajoute distincts entre richesse et jeunesse, puisque « entre … et … » exclut un référent unique. Ma lecture première l'omettait.

## 3. Contre-exemple exécuté (u009)

Le q_ref commun aux deux fiches contient `['AQUILIUS M'.', …]`.
- SWI-Prolog le refuse : `term_string/2` renvoie `syntax_error(end_of_file_in_quoted)`. L'analyseur du brouillon le refuse aussi.
- La forme échappée `'AQUILIUS M\'.'` s'analyse. `'AQUILIUS M''.'` s'analyse aussi.

## 4. Critères manquants (aucune règle écrite ; décisions prises sur le texte du guide)

1. **Pas de classement pour un accord confirmé ou maintenu.** decision-arbitre/2 n'en a pas : `erreur_des_deux` impose premiere ou nouvelle, `desaccord_de_forme` impose X ou Y, `intrinseque` impose les_deux. J'ai écrit retenue X, `desaccord_de_forme` et `erreur_de` vide, avec « accord confirmé » ou « accord maintenu » dans le motif. Ces 5 points ne sont pas des désaccords de forme, et les comptes doivent les sortir de cette rubrique.
2. **L'échappement d'une apostrophe dans une clé de q_ref (7.1).** Le guide ne le dit pas. J'ai pris la convention ISO Prolog (`\'`) dans u009.
3. **Le test « un mot ou plusieurs ? » du 5.2 face aux noms dont l'autre langue marque le genre** (« female saint » / « sainte »). La lettre du 5.2 donne un type composé, et j'ai suivi la lettre. La pratique contraire est générale : les deux fiches de u017, u021, u038, u023, et ma propre lecture première. C'est un point pour la v2.2.
4. **La sorte des référents nommés dans l'aspect d'un theme.** C'est le cas de « ~ God speaks to Job » (u035).
   - Le 5.13 donne individu à une figure nommée et concept à « l'aspect d'un thème », sans les départager.
   - Seule R-25, née après l'annotation, tranche pour concept : l'accord est donc maintenu (O-10).
   - Dans u036, en désaccord, R-25 s'applique : « body » est concept.
5. **La lecture de « implique » au § 6 (dépendance ouverte).** Elle touche u001 (point 2), u002 et u018. Ces points sont tranchés sur la lettre : le parent ou la sœur contient le terme, ou ne contient pas le « ~ Y ». Le cas ouvert, celui d'un parent qui borne une suite d'épisodes, n'est pas en jeu.
6. **Distincts entre deux options qui ne sont pas des figures** (« choix entre richesse et jeunesse », u039). Le 5.8 ne vise que des figures. La décision repose sur le libellé : « entre … et … », lu comme un point de rattachement (8.1).
7. **Les sujets d'un sujet_oeuvre quand le sujet a un complément** (« saisons de l'année », u030). J'ai tranché sur l'exemple du 4.1 (« landscapes in the temperate zone »), et rangé la question en désaccord de forme.
8. **L'étendue d'un D1 dont le second terme répète la préposition** (« d'église (ou de chapelle) », u001). Le 2.2 ne parle que des déterminants et des adjectifs. Le doute est dit dans le motif.

## 5. Pour la réannotation v2.2 (O-10, accords non rouverts) et autres signalements

- **Accords non rouverts, à lister pour la réannotation :**
  - u009 : Φ en événement, alors que R-34 donne un theme.
  - u013 : « etc. » hors de Φ, contre R-23.
  - u035 : sorte individu dans l'aspect, contre R-25.
  - u008 : le référent « exile » ; l'écriture de « in exile » reste une question v2.2, voisine de R-46.
- **u033, hors du point tiré.** C'est une unité O-4. Le D13 que demande R-26 manque aux deux fiches. La sorte concept du porteur de l'union n'est pas marquée au sens de R-25 ; ma lecture première écrit un événement. Je n'ai pas adjugé ces deux questions.
- **Les fiches adjugées ne sont pas écrites.**
  - La consigne ne les demande pas, mais le schéma impose `fiche_adjugee`. Ce champ cite `adjugees/<u>.json`, et le dossier adjugees/ est vide.
  - Les chemins des fiches X et Y (`paquets/<u>/fiche_X.json`) sont relatifs à second_arbitre/ ; celui de la lecture première l'est à arbitres/S1/.
- **Escalade : aucune.** Les dépendances nommées (O-15, « implique » au § 6, la sorte dans l'aspect) sont signalées ci-dessus. Aucune n'a été tranchée par une règle nouvelle.
