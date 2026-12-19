# Archive publique du chantier R : connaissances narratives implicites

Étude R (connaissances narratives implicites), archive de la partie **développement** du banc (partition v1.1 :
30 groupes de développement ; 38 groupes scellés ne figurent pas dans cette archive).

## Contenu

- rapports `.md` (PLAN, SYNTHÈSE, protocole, rapports par ressource et par phase) ;
- scripts `.py` et `.pl` ;
- banc : cas, annotations et références filtrés sur le développement ;
- étalon gelé et adjugé (développement seulement), mesures agrégées, comparaison ;
- typologie des écarts (textes remplacés) et architectures R4.

Les fichiers `*_developpement.jsonl` et `*_developpement.tsv` sont des versions filtrées ; `EXCLUSIONS.tsv` liste les
fichiers exclus (chemin source, empreinte, motif) ; `MANIFESTE.json` donne taille, empreinte, provenance et
transformation de chaque fichier ; `CONTROLE_ARCHIVE.txt` donne les contrôles.

## Deux règles

1. **Rien de la partie scellée.** Les enregistrements dont un identifiant (cas, groupe, id de ligne) est scellé sont
   retirés. Dans les textes, chaque identifiant scellé est remplacé par « [groupe scellé] » (fichiers caviardés, nombre
   de remplacements au manifeste). Les motifs de décision sur des cas scellés sont exclus.
2. **Aucun texte tiers.** Les extraits de textes sources sont remplacés par leur empreinte SHA-256 et leur longueur,
   les autres métadonnées d'extrait (langue, localisation, édition, url, licence, traitement) sont conservées. Les champs
   qui reprennent 12 mots d'un extrait sont remplacés de même. Les sorties de moteur contenant des dérivés de WordNet ou
   de WOLF, et les textes d'entrée, sont exclus.

Limite connue : la liste des sujets scellés peut se déduire par complément (étude des ressources R1-B, liste des sujets de développement). Ne sont publiés ni les cas scellés, ni leurs descriptions, annotations, références, étalons, sorties de moteur ou extraits. Contrôle complémentaire du coordinateur : recherche des identifiants scellés insensible à la casse et aux séparateurs (0 occurrence) ; une clé de groupe scellé restante dans `banc/CONTROLE*.txt` et `banc/SCHEMA.md` a été caviardée ; les éditions citées seulement par des cas scellés ont été retirées de `banc/SOURCES.md`.

Les fichiers `cles_SCELLEES.jsonl` gardent leur nom d'origine : ce sont des clés de désaveuglement déjà utilisées.

## Statut

Accord entre agents, **non validé humainement**. La licence des contenus originaux de l'archive n'est pas décidée
(voir `NOTICES.md` à la racine du dépôt de données).

## Ajout du 19/12 : `R5_D0/`

Mesure X0-titre du lot D0, partie titre (F-37, PR maribakulj/oedipamaas#62), archivée selon les mêmes règles. Le dossier a
son propre `README.md`, ses exclusions hachées (`EXCLUSIONS.tsv`) et son `MANIFESTE.sha256`. Ses lignes sont aussi
ajoutées à `etudes_1812/MANIFESTE.sha256`. Il ajoute les outils d'exécution r3-1 de R3 (`R5_D0/outil/r3-1/`), absents
jusqu'ici de cette archive.
