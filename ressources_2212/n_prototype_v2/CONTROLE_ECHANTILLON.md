# Contrôle indépendant d'un échantillon de `faits_v2.tsv` (prototype N, versions du domaine public)

Rôle : contrôleur indépendant (fidélité d'annotation), 22/12/2026. Je n'ai modifié aucun fichier existant. Lecture seule de
`faits_v2.tsv`, `../SCHEMA.md`, `NOTES.md`, `DIVERGENCES_v2.tsv`, des sources `ovide_domaine_public/SOURCES/`
(`*_lat_magnus1914`, `*_en_riley1851`, `*_fr_nisard1850scan`), des sources bibliques `etudes_s9/E3/SOURCES/` et des fichiers
bruts de Riley (`ovide_domaine_public/brut/pg*.txt`, pour retrouver les mots suppléés). Pas de réseau.

Détail par fait : `CONTROLE_ECHANTILLON.tsv` (240 lignes : id, strate, jugement, motif).

## 1. Tirage

- Population : `faits_v2.tsv`, sha256 `3a67caa4…8044`, 4 473 faits.
- Strates : `lat_magnus1914` (968), `en_riley1851` (973), `ovide_fr_nisard1850scan` (967), bible (`lsg1910` et `kjv1769`
  réunis, 1 565). 60 faits par strate.
- Sur-représentation : dans chaque strate, 20 `accomplissement`, 20 `role` et 20 faits des autres sortes (evenement,
  participant, ordre, lieu, temps, objet). Chacune des deux sortes visées pèse ainsi un tiers de la strate, contre 25 % et
  31 % dans la population d'Ovide, 21 % et 29 % dans la Bible.
- Procédure (Python 3.13, `random.Random('n_v2_2212')`) : strates dans l'ordre lat, en, fr, bible ; dans chacune, sous-strates
  dans l'ordre accomplissement, role, autre, chacune triée par id, puis `rng.sample(sous_strate, 20)`. Le tirage relancé
  redonne la même liste (sha256 de la liste : `94a42842…354a`).

```python
rng = random.Random('n_v2_2212')
for strate in (lat, en, fr, bible):
    for sous in (accomplissement, role, autre):          # chaque liste triée par id
        echantillon += rng.sample(sous, 20)
```

## 2. Critères

- **fidele** : les mots cités, lus dans leur phrase du passage de la version, portent le terme. La référence désigne le bon
  endroit. Les conventions écrites dans `../NOTES.md` s'appliquent : identité par anaphore ou par le contexte du passage,
  ouï-dire codé `accompli`, `paene` et les irréels codés `non_accompli`.
- **partiel** : le fait est vrai dans le passage, mais les mots cités ne le portent pas, ou la référence pointe ailleurs,
  ou le terme est moins précis que le texte.
- **infidele** : le passage ne dit pas le fait, ou il dit le contraire.

Le jugement est porté contre la source, pas contre les autres versions. J'ai lu chaque fait avec ±250 caractères de
contexte et, pour les rôles, les ordres et les accomplissements, avec la déclaration de l'événement concerné.

## 3. Résultats

| strate | fidèles | taux | IC Wilson 95 % | partiels | infidèles |
|---|---|---|---|---|---|
| lat_magnus1914 | 59/60 | 98,3 % | [91,1 ; 99,7] | 1 | 0 |
| en_riley1851 | 60/60 | 100 % | [94,0 ; 100] | 0 | 0 |
| ovide_fr_nisard1850scan | 60/60 | 100 % | [94,0 ; 100] | 0 | 0 |
| bible | 58/60 | 96,7 % | [88,6 ; 99,1] | 2 | 0 |
| **total** | **237/240** | **98,8 %** | **[96,4 ; 99,6]** | 3 | 0 |

Par sorte (les quatre strates réunies) :

| sous-strate | fidèles | IC Wilson 95 % |
|---|---|---|
| accomplissement | 80/80 | [95,4 ; 100] |
| role | 77/80 | [89,5 ; 98,7] |
| autres sortes | 80/80 | [95,4 ; 100] |

Les trois écarts sont tous des rôles. Si l'on remet chaque sous-strate à son poids dans la population, on estime 98,4 % de
fidèles en latin, 97,1 % dans la Bible et 98,7 % sur l'ensemble des 4 473 faits. Ces estimations pondérées reposent sur
1 et 2 écarts : elles sont très imprécises.

**Aucun accomplissement présumé du nom de l'épisode** n'apparaît dans les 80 accomplissements tirés. Les futurs sont codés
`annonce`. Les négations, les `paene` et les irréels sont codés `non_accompli`, et les morts seulement suggérées
`indetermine` (94N32 e32, 94P21 e55).

**Références.** Un contrôle mécanique a été repassé sur les 240 références : vers de Magnus, paragraphe de Riley,
« phrase P.S » de Nisard d'après la règle de découpage de `NOTES.md`, verset biblique. Il ne trouve qu'un écart, celui du
fait n° 202 ci-dessous. Cinq citations bibliques de l'échantillon figurent deux fois dans leur passage. Quatre d'entre
elles renvoient à un parallèle du même événement (Mt et Mc) : ce n'est pas une erreur.

## 4. Comparaison avec le contrôle de la v1

v1 : 236/240 fidèles, 98,3 % [95,8 ; 99,4]. v2 : 237/240, 98,8 % [96,4 ; 99,6]. Les intervalles se recouvrent presque
entièrement : **aucune différence n'est mesurable**, ni dans un sens ni dans l'autre. Deux réserves s'opposent à une
comparaison plus fine :
- les plans de tirage diffèrent : la v2 sur-représente les rôles et les accomplissements, et le seul point faible observé est
  dans les rôles (77/80) ;
- en v1, les écarts étaient de vrais contresens (ordre du discours pris pour celui des événements, fusion de deux évangiles,
  accompli tiré d'un futur). En v2, l'échantillon ne contient aucun infidèle, mais **un infidèle est connu hors
  échantillon** (§ 6) : le taux d'infidèles n'est pas nul.

## 5. Les écarts de l'échantillon (aucun infidèle)

| n° | id | jugement | motif |
|---|---|---|---|
| 26 | N97CC6-lat_magnus1914-057 | partiel | `role(e16, agent, argus)` : la citation « Centum luminibus cinctum caput Argus habebat » décrit la tête d'Argus. La garde est portée par « servandam tradidit Argo » ou « cetera servabant » (sujet : les yeux), pas par les mots cités. |
| 202 | N73D6-kjv1769-100 | partiel | `role(e23, destinataire, pilate)` est vrai en Jn 19:38 (Joseph « besought Pilate »). La référence donne **Jn 19:31**, où « besought Pilate » est la demande des Juifs de briser les jambes. C'est le défaut de la règle « première occurrence » annoncé par `NOTES.md` (la version `lsg1910` du même fait porte bien Jn 19:38). |
| 220 | N73D6-kjv1769-095 | partiel | `role(e22, agent, soldiers)` pour « one of the soldiers … pierced his side » : le coup est attribué au groupe. Le même codage existe en `lsg1910` (fait 095, hors échantillon). |

Contre-exemple exécutable pour le n° 202 :
```
grep -n "besought Pilate" /home/user/donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep01_73D6_kjv1769.txt   # JHN 19:31 et JHN 19:38
grep -P "N73D6-kjv1769-100\t" faits_v2.tsv | cut -f4,6                                                         # Jn 19:31  role(e23, destinataire, pilate)
```
Une recherche mécanique sur les 163 citations bibliques répétées compare la référence d'un rôle ou d'un accomplissement
avec celle de son événement. Elle ne trouve pas d'autre cas de ce genre : les trois autres alertes sont des parallèles
synoptiques. Cette recherche ne couvre pas les ordres ni les participants.

## 6. Les deux points signalés

**92C421 e17, `role(e17, agent, venus)` en français (N92C421-ovide_fr_nisard1850scan-061) : non conforme, infidèle.**
La citation « Ah ! cruels destins ! non, tout ne sera pas soumis à vos lois, dit-elle » dit que Vénus parle. La phrase de
l'événement, « son sang produira une fleur délicate », a pour sujet « son sang » : aucun mot ne fait de Vénus l'agent du
changement. Le latin (« cruor in florem mutabitur ») et l'anglais (« thy blood shall be changed ») sont au passif et
n'écrivent aucun agent. Le geste de Vénus est déjà codé par e18 (`sprinkle_nectar`, agent `venus`). Lire Vénus comme
agent de e17, c'est inférer qu'elle cause ce qu'elle annonce : la règle de N l'interdit.
Contre-exemple : `grep -P "N92C421-(lat|en).*\trole\(e17" faits_v2.tsv` renvoie 0 ligne. La phrase source de e17 ne
contient ni « Vénus » ni « elle ». **Recommandation : retirer le fait**, comme le propose `NOTES.md`.

**94N32 e33, `role(e33, agent, jason)` en anglais (N94N32-en_riley1851-121) : à décider.** Il s'agit d'une dépendance
nommée : le statut des mots suppléés par le traducteur.
- Constat. Dans l'édition, « Jason » est un mot suppléé, imprimé en italique en 1851 et entre accolades dans
  `brut/pg26073.txt` (« {Jason} himself »). Le fichier source a retiré les accolades. Riley se contredit aussi lui-même :
  la phrase précédente donne le coup final à « the giver of the wound », c'est-à-dire « the son of Œneus ». En latin,
  « ipse » reprend « vulneris auctor ».
- Avec les règles écrites aujourd'hui (une version est son texte imprimé, et une variante de version donne un fait
  propre), le fait est **fidèle au texte de la version** et doit exister. La divergence est déjà notée « majeure » dans
  `DIVERGENCES_v2.tsv`.
- Mais aucun texte ne dit si un mot suppléé « porte » un fait. Le cas n'est pas isolé : **169 des 910 citations de Riley**
  retrouvées dans les fichiers bruts contiennent un mot entre accolades (63 citations n'ont pas pu être alignées).
  Certaines tirent leur participant du mot suppléé : `participant(nestor)` et `role(e21, agent, nestor)` (« the Pylian
  {Nestor} »), `role(e4, agent, perseus)` (« {Perseus} binds »), `role(e3, patient, diana)` (« the Titanian {Goddess} »).
- Options : (A) garder ces faits comme faits de la version et marquer qu'ils reposent sur un mot suppléé (colonne,
  convention ou fichier annexe), en rétablissant la marque dans la source ; (B) n'écrire aucun fait dont le seul appui est
  un mot suppléé : on garderait ici un agent non nommé (« he »), Nestor deviendrait « the Pylian » ; (C) garder le statu
  quo. Je recommande A. Sans le marquage, N ne distingue plus ce qu'Ovide dit de ce que le traducteur ajoute, et cette
  distinction est le propos des versions explicites.

## 7. Observations hors échantillon (non comptées)

- `N73C13-kjv1769-046`, `evenement(e10, bury)` : la citation « came and took up » (Mc 6:29) ne porte pas l'ensevelissement.
  La référence (Mc) diffère aussi de celle du rôle et de l'accomplissement (Mt 14:12, « and buried it »). Je le juge
  partiel.
- `N92C421-ovide_fr_nisard1850scan-053`, `accomplissement(e14, accompli)` : doute déjà signalé par l'annotateur. L'appui
  direct de la mort est « Adonis, glacé, qui nage dans les flots de son sang ». Même remarque pour l'anglais : « the
  representation of thy death » (cité par le n° 103 de l'échantillon, jugé fidèle pour la seule déclaration de
  l'événement).

## 8. Limites et doutes

- Un seul contrôleur, qui n'a pas travaillé à l'aveugle : j'avais le terme sous les yeux en lisant la source.
- J'ai appliqué les conventions d'identité de `../NOTES.md` sans les remettre en cause : « Nonacrian Nymph » = Atalante,
  « the God » = Jupiter, « vos » des parents = Céphée, « crooked weapon » = `sword`, « Dictyna » = Diane. Si ces identités
  deviennent des hypothèses (question de schéma déjà ouverte dans `NOTES.md`), une dizaine de faits de l'échantillon
  passent à `partiel`.
- Le latin est annoté par transfert depuis l'ancienne annotation, et le français n'a pas été relu fait par fait. Les
  erreurs reconduites sont donc corrélées entre l'ancienne version et la nouvelle, et l'échantillon de 60 par strate les
  détecte mal : 0 écart sur 60 laisse jusqu'à 6 % d'écarts possibles (borne de Wilson).
- Les estimations par sous-strate reposent sur 20 faits.

## 9. Recommandations

1. Retirer `N92C421-ovide_fr_nisard1850scan-061` (agent `venus` de e17).
2. Corriger la référence de `N73D6-kjv1769-100` en Jn 19:38. Recontrôler à la main les 163 citations bibliques répétées,
   ordres et participants compris (la recherche mécanique ne couvre que les rôles et les accomplissements rattachés à un
   événement).
3. Faire décider le statut des mots suppléés de Riley (§ 6, options A, B, C). En attendant, rétablir dans une copie de la
   source, ou dans un fichier annexe, la marque des mots suppléés de `pg26073.txt` (1 816 accolades ouvrantes sur 1 613 lignes), et de leurs homologues dans
   `pg21765.txt` et `pg28621.txt`. Sans elle, la question ne peut plus être instruite.
4. Pour « un des soldats » (73D6 e22, lsg et kjv), écrire un participant individuel (`'one of the soldiers'`) plutôt que le
   groupe.
5. Fixer une règle pour la citation d'un rôle : elle doit contenir le participant et le prédicat, ou leur lien syntaxique
   (cas d'Argus, n° 26).
