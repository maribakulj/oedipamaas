# Relecture indépendante des passages d'Ovide (domaine public), 22/12/2026

## Résultat

| Ensemble | Volume | Relevés | Jugement |
|---|---|---|---|
| Latin, Magnus 1914 | 8 fichiers, 813 vers, 49 pages lues en image | 2 (ponctuation) ; 0 sens ; 0 graphie ; 0 vers manquant, en trop ou mal numéroté | utilisable après corrections |
| Anglais, Riley | 8 fichiers | 0 altération, 0 débordement, 0 manque | utilisable tel quel |
| Marque Project Gutenberg | 16 fichiers de `SOURCES/` | 0 mention | conforme |

## Relevés latins (`RELEVES_LAT.tsv`)

- I, 583 : virgule absente après « abest ».
- II, 433 : point final absent après « prodit » (signe petit et évidé sur l'image `mag_105.jpg`, visible à l'agrandissement).

Ces deux corrections changent l'empreinte de deux fichiers : `SOURCES.tsv` et `MANIFESTE.json` seront à régénérer.
I, 583 figure dans `scripts/corrections_lat.tsv` sans la virgule : la corriger à cet endroit aussi.

## Bornes anglaises (premier et dernier événement comparés au latin)

| Épisode | Vers | Début | Fin |
|---|---|---|---|
| 94N32 | VIII, 270-444 | Calydon implore l'aide : juste | Toxée tué : juste (Althée, 445, exclue) |
| 92C421 | X, 519-559 et 708-739 | fuite du temps, naissance d'Adonis : juste ; coupure après les baisers (559) | reprise à l'envol de Vénus, fin à la fleur emportée par le vent : juste |
| 97CC6 | I, 583-667 | absence d'Inachus : juste | Argus au sommet : juste (668 exclu) |
| 97C1 | III, 138-252 | petit-fils de Cadmus : juste | colère de Diane assouvie : juste (Sémélé exclue) |
| 92B423 | IV, 171-189 | le Soleil voit l'adultère : juste (170 exclu) | la fable la plus connue du ciel : juste |
| 96A1821 | XIV, 623-771 | Pomone : juste | blessure réciproque : juste (772 exclu) |
| 92C35211 | II, 401-495 | Jupiter inspecte les murailles : juste | peur des loups : juste (Arcas, 496, exclu) |
| 94P21 | IV, 663-764 | Éole enferme les vents : juste | banquet des Céphènes : juste (765 exclu) |

## Méthode

- Latin : lecture en image de toute la zone des vers, comparée à la transcription ; agrandissement des points douteux.
- Contrôle complémentaire : différence automatique avec l'OCR brut d'Internet Archive (bruit d'OCR, sauf la virgule de I, 583).
- Contrôle complémentaire : vignettes des 377 fins de vers transcrites sans ponctuation (seul écart : II, 433).
- Numérotation : suite continue dans chaque segment, manchettes de dizaine et de cinq vues sur les pages.
- Anglais : chaque paragraphe retrouvé une seule fois, à l'identique, dans le fichier Gutenberg, après retrait des notes,
  appels de notes, accolades et soulignés d'italique et réduction des blancs. Les seuls intervalles entre paragraphes sont
  des explications et titres de fables, et les vers X, 560-707 (Atalante), hors du passage.
- Empreintes SHA-256 des 16 fichiers conformes à `SOURCES.tsv`. Aucun fichier source modifié, rien écrit dans `brut/`.

## Limites

- La collation a été faite en ayant la transcription sous les yeux, en une passe, par un seul relecteur : une faute
  d'une lettre ou un signe médian commun à l'OCR et à la transcription peut avoir échappé.
- Non contrôlés : italique (VIII, 286 est en italique à l'impression, crochets conservés), alinéas, apparat.
- Anglais : fidélité vérifiée envers le fichier Gutenberg, pas envers l'édition imprimée. Le calage est jugé sur le sens.
- Non contrôlés, hors contrat : licences, `VARIANTES_LAT.tsv`, `CONTROLES.tsv`, `VOLUMES.tsv`.

## Français

Relecture de la retranscription Nisard 1850 (8 fichiers `*_fr_nisard1850scan.txt`), collationnée sur les images.

### Résultat

| Point | Constat |
|---|---|
| Mots | aucun mot faux, aucune ligne manquante ou en trop relevés |
| Graphie | 1 écart : « emblèmes » transcrit, « emblêmes » imprimé (ép. 14, p. 434) |
| Bornes | ép. 16 : le dernier paragraphe traduit III, 253-255, hors des vers 138-252 annoncés (hérité de la transcription remplacée) |
| Ponctuation | 0 erreur ; une virgule abîmée (ép. 13, p. 384) non consignée dans les corrections |
| « à la tête » (ép. 20, p. 321) | confirmé : « la » ; « à ta tête » (Wikisource) est faux |
| « envoya », « Arcas » (ép. 13) | confirmés ; « envoie » et « Arras » sont faux |
| « et » (ép. 18, p. 502) | absent de l'impression : « elle rit de son amour, elle joint » |
| 31 débuts de la p. 323 | 25 lisibles en partie, 6 plausibles (lettre entièrement cachée), 0 douteux |

Relevés dans `RELEVES_FR.tsv`, restitutions dans `RESTITUTIONS_P323.tsv`.

Jugement : utilisable après correction d'« emblêmes » et décision sur la borne de l'ép. 16. La correction change
l'empreinte du fichier de l'ép. 14 (`SOURCES.tsv`, `MANIFESTE.json`, `scripts/corrections_fr.tsv` à reprendre).

### Autres remarques

- Ép. 13 : le passage commence avec la phrase « La Renommée… », qui couvre aussi les vers antérieurs à VIII, 270
  (phrase entière, non sécable).
- `LICENCES.md` dit que le tirage de 1876 « est coupé au même endroit » : sur `goog1876_354.jpg`, il est coupé plus
  profondément (« s tiges » pour « cus. Ces tiges ») ; il n'aide à aucune des 31 restitutions.

### Méthode et limites

- Lecture en image par vignettes, transcription sous les yeux, une passe, un seul relecteur ; `VARIANTES_FR.tsv` lu
  avant la collation (lecture non aveugle).
- Contrôles mécaniques : différences avec la transcription Wikisource remplacée (toutes présentes dans
  `VARIANTES_FR.tsv`) ; différences d'accents et de ponctuation avec l'OCR brut, partielles (l'alignement ne couvre pas
  tout le texte et l'OCR n'a pas signalé « emblêmes »). D'autres écarts d'un accent ou d'un signe peuvent subsister.
- Indécidable à l'image : l'accent de « pièges » (ép. 19, p. 279), presque effacé ; « piéges » n'est pas exclu.
- Non contrôlés de façon systématique : alinéas, italique, apostrophes et espacements.
- Aucun fichier source modifié, rien écrit ni exécuté dans `brut/`.
