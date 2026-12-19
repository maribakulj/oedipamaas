# Échantillon de descriptions réelles d'œuvres (campagne B), 19/12/2026

Rôle : researcher. Objet : recalculer la fréquence des noms propres de la campagne B sur de la prose réelle (notices et
cartels), et non sur le banc de développement écrit par des agents. Rien n'a été commité ni poussé ; le moteur n'a pas
été lancé ; aucune réponse du moteur n'a servi à choisir le tirage.

## 1. Ce qui est livré

| Fichier | Contenu |
|---|---|
| `textes_fr.jsonl` | 2 000 textes, Joconde (POP), 267 musées, 1 200 « longs » et 800 « courts » |
| `textes_en.jsonl` | 2 000 textes, 1 000 Art Institute of Chicago, 1 000 Cleveland Museum of Art |
| `manifeste.json` | sources, licences vérifiées (URL, date, extraits), requêtes, graine, effectifs, empreintes SHA-256, empreintes des scripts |
| `exclusion_qualification.txt` | 4 000 identifiants source (`joconde:…`, `cma:…`, `aic:…`), un par ligne, à ne pas tirer pour la qualification |
| `intermediaires/tirage.json` | comptes détaillés de chaque filtre et de chaque tirage |
| `../outils_corpus/` | `recolte_cleveland.py`, `recolte_aic.py`, `construire_corpus.py`, `manifeste.py`, `verifier_corpus.py`, `commun.py`, `licences_verifiees.json`, `commandes.sh` |

Ressources brutes (dossiers neufs, avec MANIFESTE) : `/home/user/donnees/ressources/joconde_pop_20261219/` (joconde.csv,
1 260 833 876 octets, SHA-256 `03affbb3…8da3b`, ETag `87bd83cf…`), `cleveland_oa_20261219/` (68 826 enregistrements),
`aic_api_20261219/` (13 873 enregistrements ayant un champ `description`).

Champs de chaque ligne : `id, source, institution, langue, texte, url, licence` (demandés), plus `titre, description,
precisions, strate, domaine_filtrage, balisage_retire, cle_institution` (et `share_license_status` pour Cleveland).

## 2. Méthode (reproductible)

1. **Récolte** : Joconde = export POP complet en flux (curl) ; Cleveland = `GET /api/artworks/?limit=1000&skip=N` ;
   AIC = `/api/v1/artworks/search` avec `exists description`, filtre de type et bissection de l'intervalle d'identifiants
   (l'API refuse toute page au-delà de 1 000 résultats, 403 constaté : on reste sous cette limite). User-Agent générique.
2. **Population** (`construire_corpus.py`) : Joconde, champ Domaine contenant peinture, dessin, estampe, sculpture, arts
   graphiques, arts décoratifs, céramique, beaux-arts, textile, art contemporain ou vitrail (le Domaine ne sert qu'au
   filtrage) ; Cleveland et AIC, types de peinture, dessin, estampe, sculpture, miniature, céramique, textile, métal,
   verre, émail, laque, ivoire, mobilier, manuscrit, mosaïque (listes dans le script). Photographie, monnaies, armes,
   livres, bijoux, archéologie sont hors population.
3. **Texte** = titre + description (+ précisions sur le sujet pour Joconde), champs repris tels quels, séparés par un
   saut de ligne. Exclus du texte : `Sujet_Represente` (Garnier), `Domaine`, `Genre`, `Onomastique`, tout code. **Aucun
   filtre sur les noms propres.** Seuls filtres : titre non vide ; description ou précisions non vide (une notice réduite
   au titre n'est pas une description : 369 056 notices Joconde de la population écartées pour cela) ; texte non dupliqué
   (15 doublons FR, 173 EN écartés).
4. **Aucun texte modifié**, sauf pour Cleveland et AIC : le balisage HTML est retiré (`<br>`, `</p>`… deviennent un saut
   de ligne, les autres balises disparaissent, les entités sont décodées, l'espace insécable devient une espace). Le champ
   `balisage_retire` le dit. Tous les textes AIC et 5 569 textes Cleveland (avant tirage) portaient du balisage. Le texte brut
   reste dans les dossiers de ressources.
5. **Strates de longueur**, comme `outils/ressources/corpus.py` : longue = description d'au moins 15 mots ; courte =
   moins, ou absente avec précisions (262 textes FR). Cible 60 % / 40 %. Plafonds : 60 notices par musée (clé
   `Code_Museofile`, car « musée des beaux-arts » désigne des dizaines de musées) ; 1 000 par institution en anglais.
6. **Graine** 20261219, `random.Random("20261219:fr")` et `("20261219:en")`, pools triés par identifiant avant mélange.
   Un rejeu à partir des mêmes ressources brutes donne les mêmes SHA-256 (vérifié : textes_fr `ded5d88b…`, textes_en
   `c3089d86…`, exclusion `d714cfc9…`).
7. `verifier_corpus.py` : relit les ressources brutes et contrôle chaque texte, les effectifs, les plafonds, l'absence du
   tirage3, la cohérence de l'exclusion et des empreintes. Résultat : fr=2000, en=2000, 0 erreur.

## 3. Licences (texte lui-même, pas seulement les métadonnées) : détail et preuves dans `manifeste.json`

| Source | Licence du texte | Preuve principale (consultée le 19/12/2026) |
|---|---|---|
| Joconde (POP) | Licence Ouverte v2.0 (Etalab 2.0) ; attribution et intégrité | pop.culture.gouv.fr/conditions-generales-utilisation § 5.3 (« les données descriptives des notices constituent des données d'information publique […] librement réutilisables ») et pied de page « licence etalab-2.0 » ; pop.culture.gouv.fr/donnees-ouvertes ; jeu data.gouv.fr 5b448216a3a729752eb11d6f : `license: lov2` |
| Cleveland | CC0 1.0, pour tout le jeu quel que soit `share_license_status` | openaccess-api.clevelandart.org : « waived all copyright […] to this dataset using Creative Commons Zero » ; « While all data in the dataset is released with a CC0 designation, only artworks with the CC0 share_license_status will additionally provide access to CC0 images » |
| AIC | CC BY 4.0 pour `description` ; le reste CC0 | api.artic.edu/docs/ et champ `info.license_text` de la réponse : « The description field in this response is licensed under a Creative Commons Attribution 4.0 Generic License (CC-By) » |

Ce que dit la source, et ce que j'en conclus. La source dit que ces jeux sont sous ces licences ; j'en conclus que les
textes retenus sont archivables avec attribution. **Réserves, à trancher par l'orchestrateur ou la propriétaire avant tout
archivage public des textes Joconde :**
- POP écrit aussi que les informations textuelles sont « pour partie soumises, expressément ou supposément, au droit
  d'auteur », tout en présentant le téléchargement open data comme information publique. Risque résiduel : une description
  citant un texte tiers protégé. Je ne l'ai pas mesuré.
- data.gouv.fr est coupé pour curl par le proxy de l'environnement : la lecture de la licence du jeu (`lov2`) a été faite
  par l'outil WebFetch (un modèle de lecture), pas par curl. La date `last_update` renvoyée (2026-12-16T03:01:56Z) coïncide
  avec le `Last-Modified` du fichier téléchargé, ce qui la corrobore. Le texte de la licence (github.com/etalab/licence-ouverte)
  n'a pas été relu : github.com est injoignable.
- Cleveland : la page de l'API déclare « version 4 of the API through 2026-12-16 and is no longer updated », l'API répondait
  encore le 19/12.
- AIC : CC BY 4.0 impose l'attribution (« Art Institute of Chicago », URL de l'œuvre, fournie dans `url`) et la mention des
  modifications (le retrait du balisage, signalé par `balisage_retire`).

## 4. Exclusions et séparation développement / qualification

- **Joconde** : les identifiants d'`entree.jsonl`, `entree_desc.jsonl`, `tirage.jsonl` et du corpus de
  `mesure_ressources_lexicales` ne sont pas sur cette machine (seul le manifeste, sans identifiants, est sur la branche de
  données). J'ai donc écarté **par construction** toute notice dont `sha256(Reference)[:8] < 0,03 × 2^32`, c'est-à-dire le
  « tirage3 » de 3 % (règle reproduite : 25 759 notices avec titre dans l'export du 16/12, contre 25 679 dans le tirage3
  de l'export du 24/11, soit +0,3 % ; 9 203 notices de la population avec description écartées), dont `joconde.py` tire aussi `tirage.jsonl` à 0,5 %. **Non
  vérifié** : que `entree.jsonl` et `entree_desc.jsonl` soient bien des sous-ensembles de ce tirage. Si l'orchestrateur a
  ces fichiers, `construire_corpus.py --exclure FICHIER_IDS` les prend et le tirage se refait.
- **Cleveland, AIC** : aucune liste d'identifiants déjà passés dans une mesure n'est disponible. Les bancs V2 (41 Cleveland,
  27 Chicago, 42 Joconde) et banc-refonte (30 textes) en contiennent, mais leurs identifiants ne sont pas dans les fichiers
  que j'ai lus ; je n'ai ouvert aucune référence ni le jeu indépendant. Recouvrement attendu par hasard : environ 3 textes
  Cleveland et 3 textes AIC (41 × 1 000 / 12 913 et 27 × 1 000 / 8 967), soit moins de 0,5 % ; non écarté.
- **Partie « test » de la moisson J0** (RKD, Wikidata) : non utilisée.
- **Liste pour la qualification** : `exclusion_qualification.txt` (4 000 identifiants). Pour Joconde, un futur jeu de
  qualification peut aussi se limiter au même tirage de hachage, mais ce n'est pas une exclusion de ma part.
- Aucun doute de séparation n'est apparu : aucun fichier interdit n'a été ouvert, aucune requête externe ne mentionne le
  projet ni la propriétaire.

## 5. Limites et biais connus (ils comptent pour l'interprétation de la fréquence)

1. **Poids des strates fixés, pas proportionnels.** FR : 60 % de longs alors que le vivier compte 105 758 longs pour
   189 794 courts ; plafond de 60 par musée (le Louvre pèse 58 792 + 42 535 notices dans le vivier, 60 dans l'échantillon).
   Une fréquence estimée sur l'échantillon doit être repondérée par strate et par musée (comptes dans `tirage.json`) si on
   veut parler du fonds Joconde ; telle quelle, elle décrit l'échantillon.
2. **Écriture catalographique (FR).** Les textes sont des notices de catalogage de musées : titres parfois en capitales
   (27 sur 2 000) ou factices (« Henri IV (titre factice) »), formules télégraphiques, matière et technique mêlées à
   l'image, historique de l'œuvre plus que description visuelle (« La nature de la substance utilisée… »), renvois à des
   personnes réelles (donateurs, artistes) qui ne sont pas des figures représentées. La médiane est de 32 mots, le
   maximum de 844. 262 textes ne sont que titre + précisions sur le sujet. La fréquence des noms propres mesurée ici est
   donc celle de la prose de catalogue, et inclut des noms qui ne désignent pas ce qui est figuré.
3. **Écriture de cartel (EN).** Prose savante et rédigée de musées américains, médiane 83 à 102 mots : plus riche en noms
   (artistes, mécènes, lieux, mythes) que les descriptions de catalogue. Seulement deux institutions, toutes deux
   américaines et de premier plan. La strate « courte » existe à peine (94 textes dans le vivier, 89 tirés) : 1 911 des
   2 000 textes anglais sont longs. Seuls ont une description les objets que le musée a choisi de commenter (Cleveland :
   22 036 enregistrements sur 68 826 ; AIC : 13 873 sur 133 668), donc un biais vers les œuvres majeures. Les 31 678 notices
   de la population sans description sont hors échantillon.
4. **Langue** : non vérifiée texte par texte (pas de détecteur de langue) ; Joconde contient quelques descriptions mixtes
   ou dans d'autres langues, non comptées.
5. **Séparateur** : titre, description et précisions sont séparés par un saut de ligne, sans ponctuation ajoutée ; un
   segmenteur de phrases devra traiter le titre comme une unité. `corpus.py` joignait avec « . » (ce qui modifie le
   texte) ; je ne l'ai pas fait.
6. **Représentativité du filtre de population** : le filtre Joconde par Domaine prend aussi des notices de « beaux-arts »
   ou d'« arts décoratifs » sans image figurative (objets nus). Le filtre ne regarde pas le contenu, volontairement.
7. **Instabilité des sources** : Joconde est mise à jour chaque mercredi, les API évoluent. Les empreintes des fichiers
   bruts identifient l'état utilisé ; un rejeu à une autre date ne redonnera pas les mêmes octets. Cleveland : 68 826
   enregistrements récoltés pour 68 828 annoncés (deux manquants, vraisemblablement un décalage de pagination pendant les
   12 minutes de récolte) ; AIC : 13 873 pour 13 875 annoncés avec le même mécanisme possible.
8. **Dédoublonnage** : seuls les textes strictement identiques sont retirés ; des quasi-doublons (séries de dessins
   décrits presque à l'identique) subsistent.

## 6. Pour recalculer les priorités

- Joindre les identifiants à `exclusion_qualification.txt` et à l'origine de la mesure ; ne pas mélanger FR et EN dans une
  seule fréquence (écritures différentes).
- Rapporter la fréquence par strate et par source, avec intervalle de confiance, avant toute moyenne.
- Distinguer, dans le décompte des noms, ceux qui désignent une figure ou un sujet et ceux qui désignent un auteur, un
  donateur ou un lieu de conservation : l'échantillon ne le fait pas et ne doit pas le faire (aucun filtre).

Régénération complète : `outils_corpus/commandes.sh` (dossiers de ressources neufs, lancé hors du dossier de données).
