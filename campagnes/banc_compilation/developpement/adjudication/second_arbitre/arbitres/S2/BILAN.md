# Bilan du second arbitre S2 (second temps)

Il y a 41 unités (u042 à u082) et 43 points : u047 et u068 ont deux points chacune. Seuls les points listés dans `paquets/<u>/points.md` ont été décidés. Les décisions sont dans `decisions/<u>.json`.

Contrôles faits avant la remise :
- les 41 fichiers passent `decision_arbitre.schema.json` (Draft 2020-12, `python3 -I`, jsonschema) ;
- chaque point de points.md est décidé une fois et une seule, dans le même ordre. `point`, `valeur_X` et `valeur_Y` sont recopiés depuis le fichier par un programme ;
- `premiere.empreinte` est lue dans SCELLE_PREMIERE.sha256 ;
- `sha256sum -c SCELLE_PREMIERE.sha256` donne toujours 41 OK. Ni `premiere/` ni `difficultes_premiere.md` n'ont été modifiés.

Aucune règle n'a été créée : `regles_creees` est vide partout. Aucune fiche adjugée n'a été écrite. Le champ `fiche_adjugee` (« adjugees/<u>.json ») n'est rempli que parce que le schéma l'exige, et le dossier `adjugees/` reste vide, puisque l'adjudication se limite aux points tirés.

## Comptes

| classement | points | dont texte seul | dont avec règle |
|---|---|---|---|
| erreur_annotation | 24 (erreur de X : 9 ; erreur de Y : 15) | 11 | 13 |
| erreur_des_deux | 14 | 7 | 7 |
| desaccord_de_forme | 5 | 4 | 1 |
| intrinseque | 0 | | |
| lecture_ajoutee | 0 | | |

La ventilation suit O-11 : la colonne « avec règle » compte les points dont le champ `regles` n'est pas vide.

| retenue | points |
|---|---|
| X | 19 |
| Y | 10 |
| premiere | 13 |
| nouvelle | 1 (u057) |
| les_deux | 0 |

### Accords et désaccords

**Accords rouverts (O-9), comptés à part.** 11 points ont des valeurs de X et de Y identiques ou de même contenu : u042, u047 (point 2), u050, u052, u060, u064, u068 (point 2), u076, u077, u079, u082.
- 8 accords sont rouverts parce qu'ils contredisent un texte explicite du guide v2.1. Tous sont classés `erreur_des_deux` :

  | unité | texte contredit |
  |---|---|
  | u042 | 4.3 : une catégorie ne s'écrit jamais par `meme` |
  | u047, point 2 | 5.8 : agent et patient d'un verbe non réfléchi |
  | u050 | 5.13 : sorte concept dans l'aspect |
  | u052 | 5.8 et 7.1 : `distincts` entre deux figures seulement |
  | u060 | 7.3 : la personnification relève de L9 |
  | u064 | 3.1 et 5.2 : ne pas décomposer un terme d'union |
  | u079 | 5.1 et 8.2 : « etc. » omis, enfants non couverts |
  | u082 | 3.1 et 5.2 |

- 3 accords sont maintenus : u068 (point 2), u076, u077. Aucun texte explicite n'est contredit. Le schéma n'a pas de valeur de classement pour un accord maintenu sans erreur : ces 3 points sont rangés en `desaccord_de_forme`, retenue X, `erreur_de` vide, et le motif le dit. Pour isoler les vrais désaccords de forme, il faut les retirer : il en reste 2 (u048, u058).
- L'accord de u077 (un D1 sur les noms cités par Ripa) est contraire à R-15. Il n'est pas rouvert (O-9 ; O-10 si la règle est postérieure à l'annotation) et va sur la liste de réannotation de la v2.2.

**Désaccords proprement dits.** Il y en a 32 :
- 24 `erreur_annotation` ;
- 6 `erreur_des_deux` : u044, u047 (point 1), u055, u056, u057, u071 ;
- 2 `desaccord_de_forme`.

**Points de rôle patient/theme (O-15).** u043 (R-7, objet direct) est à compter à part.

**Points de sorte (O-8).** u045, u050, u054, u059, u065, u066, u073, u078. Ils sont écrits `l1.phi`, et la mention « point de sorte » figure dans la décision ou le motif.

## Points où la décision diffère de la lecture première (`premiere_differe`)

6 unités sur 41, soit 6 points sur 43 :
- **u049** : le type lex:héros sur Hercule (5.13). La lecture première mettait « le héros » dans un contenu non figuré, par une extension de R-41 à « vouloir ».
- **u057** : il faut ajouter les `distincts` entre chaque sainte et le taureau (5.8), que la lecture première omettait.
- **u058** : « sur pied de guerre » est une propriété de l'armée, d'après l'autre langue (« ready for battle »). La lecture première y voyait une locution verbale.
- **u067** : D13 `tete_elidee` et 3.12, soit un type en conjonction de termes composés. La lecture première avait un D1 `autre` et une décomposition. La lecture reste la même.
- **u077** : l'accord est maintenu par O-9. La lecture première suivait R-15.
- **u081** : une union de termes composés sur un événement (5.2, 5.6). La lecture première avait une disjonction de groupes décomposés.

Pour les 37 autres points, la décision retient la lecture première, ou une fiche qui lui est conforme sur le point.

## Critères manquants

Faute de critère, les décisions ont été prises sur le texte du guide. Aucune règle nouvelle n'a été écrite, puisque le journal est figé.

1. **T1 (un enfant qu'aucune lecture fidèle ne couvre) et T3 (la sorte d'un complément de domaine).** Ces deux difficultés de la lecture première ne sont l'objet d'aucun point tiré.
   - Dans les unités qu'elles touchent (u055, u056, u062, u063, u067), les points ont été décidés sans elles : sur le marquage, la structure du theme ou la forme du type.
   - Elles restent ouvertes pour la v2.2.
2. **Déplacement causé (u047, point 1).** « porter X à Y » : R-3 et le 3.6 relient le but à « la figure ». Ils ne disent pas si c'est l'agent ou le transporté.
   - J'ai pris l'agent : le 3.6 dit que la figure est l'agent du verbe, et l'âme n'est pas une figure au sens du 2.1.
   - La relation partant du transporté est une écriture défendable.
3. **Locution adverbiale ou adjectivale (u058, « sur pied de guerre »).**
   - Le 5.2 ne règle que la locution verbale et le groupe nominal ; R-35, que la locution prépositionnelle.
   - J'ai décidé par l'autre langue, qui rend la locution par un attribut de l'armée, et j'ai classé le point en désaccord de forme.
4. **Conjonction de termes composés (u067).**
   - Le 5.2 n'autorise les types composés sans source que dans une union.
   - Le 3.12 veut un seul élément `type` en conjonction.
   - J'ai étendu au cas de la conjonction le modèle 45C14 (D13 restitué, termes composés).
5. **Limite autre ou L5 pour un lien de moyen entre deux événements (u051).** R-31 donne la limite `autre`. X a écrit L5 avec la bonne classe. La décision retient X et signale l'écart de limite.
6. **R-41 appliqué à « vouloir » par l'autre langue (« attempted to »), dans u049.** La lecture première étendait la règle, le journal ne le fait pas. La décision s'en tient au point posé.
7. **R-13 appliqué à « forbid » + nom d'action (u055).** Le complément est infinitif dans l'autre langue (« interdit d'enterrer »). L'extension est à confirmer.
8. **Implication par le sens ou par le lemme (§ 6, u062).** « seasons of the year » du parent implique « year divided into seasons » par le sens, pas par le lemme de la relation. J'ai retenu l'implication par le sens.
9. **Sorte d'une durée (u078, « day and night »).** Le 5.13 ne la traite pas. J'ai retenu `individu`, puisque la notion ne figure ni dans un aspect ni dans une parole.
10. **Classement d'un accord maintenu.** Le schéma n'a pas de valeur pour ce cas (voir plus haut). C'est un point de schéma pour la v2.2.
11. **Sens d'O-3 (marquage large de `type`).** Aucun point tiré ne l'a mis en jeu.
