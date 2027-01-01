# L'hypothèse de même sens (protocole 1.11)

Version 1.2, 1/1/2027. 1.1 : le validateur contrôle aussi `mot` ; la version écrite est dite. 1.2, après revue : la phrase nomme la
définition tirée du libellé, pas le libellé ; `forme` d'une relation ; A1 à A3 précisées. Choix de l'orchestrateur, modifiable. Présentation seulement : aucun statut, preuve, hypothèse du noyau, catégorie,
usage, exploitabilité ni ordre des codes ne change. Rien n'est activé en production.

## 1. Le fait
Quand un appui repose sur une **identité de forme** (même langue, même mot dans l'atome de la requête et dans l'assertion du texte ;
`type_appui: "mot_egal"`), la preuve établit que le texte affirme quelque chose que ce mot désigne, et que la définition tirée du libellé
emploie ce mot. Le libellé y est pris à un sens quelconque (`NOYAU_0_4.md`, § 3.1 et 3.2). Elle **n'établit pas** que le mot a le même sens des deux
côtés : « une vague de froid » appuie 25H2311 (vague).

**Ce n'est pas l'hypothèse d'inventaire.** `sens_inventorie(O, W)` dit que la liste des sens de W serait complète. Elle peut être vraie et les
deux emplois différer : un mot à deux sens, tous deux connus. L'inventaire ne donne l'égalité de sens que si le mot n'a qu'un sens.

## 2. Ce que la sortie écrit
La commande écrit le protocole 1.11. Chaque preuve porte `meme_sens_suppose`, obligatoire en 1.11 : une liste, un élément par témoin `mot_egal`, dans l'ordre de `temoins` ;
vide sans un tel témoin. Un élément (schéma fermé) :

```
{"mot": "vague", "langue": "fr",
 "texte":   {"referent": "e_1_2", "champ": "texte", "debut": 4, "fin": 9, "forme": "vague"},
 "libelle": {"notation": "25H2311", "atome": "type(v(e_1_1),vague)"},
 "enonce":  "supposé, non prouvé : « vague » (fr) a le même sens dans le texte et dans la définition tirée du libellé de 25H2311 ; distinct de l'hypothèse d'inventaire"}
```

- **M1.** Le critère est l'identité de forme, rien d'autre : ni le mode de K, ni la langue, ni le nombre de sens connus, ni la catégorie du mot (nom,
  propriété, événement, relation, genre), ni le verdict du vérificateur. Un mot à un seul sens connu porte aussi l'élément.
- **M2.** `mot` est le mot de l'atome de la requête ; `langue`, celle de la requête (égale à celle du texte).
- **M3.** `texte` reprend le témoin : `referent`, `champ`, `debut`, `fin`, et `forme` = son `mot`. Les quatre derniers sont nuls ensemble quand le
  témoin n'a pas de passage. Pour une relation, le témoin 1.9 donne le passage du complément : `mot` « de », `forme` « vigne ».
- **M4.** `libelle` dit la notation et l'atome de sa définition compilée dans cette langue. **Limites** : pour un code à clé, la
  définition peut porter un mot que la phrase du libellé n'a pas (« rayon » pour 49L12(R), « lettre romaine R ») : la phrase nomme donc la définition ; la définition compilée ne garde pas la
  position du mot dans la phrase du libellé ; elle n'est pas écrite plutôt que devinée.
- **M5.** `enonce` est la phrase ci-dessus, avec le mot, la langue et la notation.
- **M6.** Les preuves de `diagnostic.preuves_avant_interruption` portent le même champ.
- **M7.** Les autres appuis n'ont pas d'élément : chemin de sens et couverture vers un autre mot, désignation, alias, égalité, contrainte. Le silence du
  libellé sur son propre sens existe aussi pour les deux premiers ; ce champ ne le traite pas.
- **M8.** `meme_sens_suppose` n'entre ni dans `hypotheses` ni dans `raisons_non_etablissement` : ces champs décident des statuts et des catégories.
  Un lecteur qui publie ou présente un code lit les deux.

## 3. Le validateur
En 1.11 : le champ est obligatoire, de schéma fermé ; autant d'éléments que de témoins `mot_egal`, dans le même ordre, chacun égal à son témoin
sur `referent`, `champ`, `debut`, `fin`, `forme` et `atome` ; `langue` égale à `versions.langues.requete` ; `mot` égal au mot
de `libelle.atome` (un atome illisible est refusé) ; `libelle.notation` égale à la notation du code (ou
de l'entrée du diagnostic) ; `enonce` recalculé. Dans les versions 1.0 à 1.10, restées valides, le champ est refusé. La fusion des deux passes garde
le champ de chaque preuve.

## 4. Le mode `attestees_seules` ne sert jamais seul
Ce mode retire des connaissances, et cela peut faire apparaître un code. « Un chien est couché… Aucun chien n'est représenté. » : 34B11 est refusé en
`complet`, parce que les sens de « chien » y relient la négation, et proposé en `attestees_seules`.

- **A1.** Un usage d'une sortie `attestees_seules` exige à côté le calcul `complet`, sur le même texte, la même base, le même code du moteur, le
  même K (seul son mode change) et les mêmes options.
- **A2.** Un code n'est proposé que si le calcul `complet` le rend aussi avec `usage.classe` autre que `hors_usage`. Absent, `non_certifie`,
  `contradictoire` ou rejeté là, il n'est pas proposé.
- **A2 bis.** Le statut et les hypothèses de `attestees_seules` peuvent être plus favorables que ceux de `complet`. Ceux de `complet` sont
  présentés ; l'écart entre les deux peut être signalé, jamais substitué. Une autre présentation relèverait de la publication (A4).
- **A3.** Si le calcul `complet` est incomplet pour ce document ou ce code, la condition A2 n'est pas vérifiée : le code n'est pas proposé.
- **A4.** Ces règles sont une exigence d'usage. Aucun composant ne combine aujourd'hui les deux calculs, et la production reste en `complet`.
  Elles prolongent Q-A2 (a) du registre ; elles ne décident pas de la publication (PUB-31, option C), qui revient à la propriétaire.

## 5. Cas d'acceptation
| texte | code | attendu |
|---|---|---|
| « Une vague de froid s'abat sur la ville. » | 25H2311, fr | élément présent, sens différents |
| « A wave of the hand greets the crowd. » | 25H2311, en | élément présent, sens différents |
| « Une vague se brise sur la plage. » | 25H2311, fr | élément présent, même sens : la sortie ne distingue pas, elle dit l'hypothèse |
| un texte prouvé par un autre mot (inclusion, chemin) | tout code | pas d'élément pour ce témoin |

Dans les deux modes de K. Hors `protocole`, `meme_sens_suppose` et ce que la version entraîne, la sortie est identique à celle de la 1.10.
