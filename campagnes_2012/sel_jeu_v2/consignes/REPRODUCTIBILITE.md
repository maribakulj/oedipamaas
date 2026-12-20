# Reproductibilité : archive `sel_jeu_v2`

Archive publique de la sélection du jeu SEL (réservoirs, pilote, candidats de K, exclusions). Vérifiée par
`outils/archives/verifier_campagne.pl` ; l'empreinte du manifeste `CAMPAGNE.json` est donnée dans le message du commit qui l'archive.

## Source et régénération
- Source : copie de lecture seule du dossier sel_jeu de la campagne ; aucune source modifiée.
- Description : `campagnes_2012/descriptions/sel_jeu_v2.pl` ; classement : `campagnes_2012/descriptions/classement_sel_jeu_v2.tsv`.
- Régénération : `swipl outils/archives/archiver_campagne.pl -- campagnes_2012/descriptions/sel_jeu_v2.pl RACINE campagnes_2012/sel_jeu_v2`,
  RACINE étant une copie de la source incluant les fichiers privés ; puis `swipl outils/archives/verifier_campagne.pl -- campagnes_2012/sel_jeu_v2`.
- Moteur (outil des candidats) : commit e98a5be5 (branche claude/sel-candidats-k). K et noyau : commit 853b607a (décrit dans l'objet,
  l'archiveur n'accepte qu'un commit de moteur). Protocole : `campagnes_2012/protocoles/PROTOCOLE_SEL.md` (commit b0ec0b37).

## Ce qui est publié
- 354 fichiers publics : documents, scripts, manifestes et rapports, corpus anglais sous licence publique
  (Art Institute of Chicago ; Cleveland Museum of Art ; Smithsonian, par enregistrement), dumps bruts correspondants.
- 42 fichiers privés : textes et réservoirs français (Joconde, Palissy, Mérimée, Cooper Hewitt : licence non vérifiée pour ces
  textes), candidats et exclusions (pilote de K), paquet de qualification (cloisonnement qualification, manifestes et empreintes publics).
  Chacun figure dans `exclus` et dans les manifestes `EMPREINTES_PRIVEES_<rôle>.tsv`. Archive privée :
  `/mnt/project-files/archives_2012/sel_jeu_privee.tar.xz` (SHA-256 5413940f2ce7b28ccf1de06efeda357e58cdc20d008a4e38bd50abfb066b1e9f), membre `sel_jeu/<chemin>`.
- Rôles sans objet : `annotations` et `adjudications` (aucune annotation ni adjudication dans cette campagne).
- Ressource : K (`k_iconclass_0_4_aat202612`), empreinte 3a6e52b3…, reconstruction privée.

## Écarts et points ouverts
- Licence de K : la consigne retient une licence composite dont AAT en ODC-By ; le manifeste de K (`k/iconclass_04_aat202612/manifeste.pl`)
  indique CC0 1.0 pour AAT. Écart à trancher par la propriétaire ; l'archive reprend la licence de la consigne.
- Licence des contenus originaux de `campagnes_2012/` : non décidée (voir le § de cah_v2) ; déclarée « non_decidee ».
- Liste d'empreintes interdites du § 5 non fournie : contrôle de cloisonnement par chemin seul.
- Écart de taille : artic-api-data.tar.bz2 (125 Mo, fichier unique) n'est pas publié : l'archiveur refuse une archive de plus de 90 Mo
  et un fichier seul ne se découpe pas. Il figure dans exclus avec son empreinte et son URL publique ; autoriser une archive dédiée est une décision de la propriétaire.
- Les documents du projet sont dans le rôle `consignes`, faute de rôle dédié dans l'archiveur.
