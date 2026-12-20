# Corpus de mesure de notices réelles (fr, en) : protocole

Rôle : python-engineer. Date d'extraction : 2026-12-20. Ce corpus **n'est pas un banc de référence** : aucune annotation
de code. Il sert à mesurer le lot D0-b (ancrage requis des genres notice / cartel / savant) sur des textes réels. Le
moteur n'a pas été lancé. Aucun fichier interdit (§ 3 de `docs/ORGANISATION_AGENTS.md`) n'a été ouvert.

Langage du script : Python, par justification écrite (extraction de données externes, hors moteur ;
`docs/ARCHITECTURE_LANGAGES.md` § 5). Requêtes avec `User-Agent: corpus-mesure/1.0`, sans information personnelle.

## 1. Sources et licences

| langue | source | accès | licence | pages vérifiées le 2026-12-20 |
|---|---|---|---|---|
| en | Cleveland Museum of Art, Open Access | API `https://openaccess-api.clevelandart.org/api/artworks/` ; seules les œuvres `share_license_status == "CC0"` | CC0 1.0 (le musée renonce à ses droits sur les données ; texte du dépôt : « waived all copyright and related or neighboring rights to this dataset using Creative Commons Zero ») | `https://www.clevelandart.org/open-access` ; `https://openaccess-api.clevelandart.org/` |
| fr | base Joconde, POP (ministère de la Culture) | API de recherche publique de POP, `https://api.pop.culture.gouv.fr/search/simple` (celle du site), notice par notice | Licence Ouverte 2.0 / Etalab-2.0 : le pied de page de chaque notice porte « Sauf mention explicite de propriété intellectuelle détenue par des tiers, les contenus de ce site sont proposés sous licence etalab-2.0 » ; la page des données ouvertes dit que les informations publiques de POP, dont Joconde, sont réutilisables librement (avec la mention de l'origine et du lieu de conservation) | `https://pop.culture.gouv.fr/donnees-ouvertes` ; une notice (`https://pop.culture.gouv.fr/notice/joconde/05120005058`) ; lien vers `https://github.com/etalab/licence-ouverte/blob/master/LO.md` |

**Réserves sur la licence française (à lire avant tout archivage public).**
- L'export ouvert officiel (`data.culture.gouv.fr`, devenu `culture.data.gouv.fr`) et `data.gouv.fr` ne sont **pas joignables**
  depuis cet environnement (connexion coupée par le proxy). La page « données ouvertes » de POP renvoie vers cet
  export. Je n'ai donc pas pu lire la page du jeu Joconde sur data.gouv ni son champ licence. J'ai utilisé l'API de
  diffusion de POP, qui sert les mêmes notices ; la licence est celle déclarée par POP (ci-dessus).
- POP précise que des informations « soumises au droit d'auteur » qui ne sont pas dans l'export ne sont pas
  librement réutilisables. Les champs utilisés (DESC, HIST) font partie des champs de la base Joconde ouverte, mais je n'ai
  pas pu le confirmer sur l'export lui-même. Une notice peut citer un texte de tiers : j'exclus mécaniquement les textes à
  marqueur bibliographique (R-EXCL), ce qui réduit le risque sans l'éliminer.
- Les images ne sont pas utilisées (leurs droits sont distincts : « utilisation soumise à autorisation »).
- Obligation de la licence : mentionner l'origine et le lieu de conservation, la référence, l'auteur et le titre. Le
  corpus donne l'identifiant et l'URL de la notice (donc l'origine) ; le lieu de conservation, l'auteur et le titre se lisent à
  cette URL. Avant tout archivage public, ajouter ces mentions ou ne publier que les empreintes.
- Intégrité : la licence interdit les coupes qui altèrent le sens. Aucun texte n'est tronqué : un texte trop long est exclu.

## 2. Graine et règles (écrites dans `recuperer.py` avant le tirage)

Graine : `chantier_r_2012_notices_v1` ; un générateur par langue, `random.Random("<graine>/<langue>")`.

- **Œuvres figuratives.** en : types Cleveland `Painting`, `Drawing`, `Print`, `Sculpture`. fr : facette `ed_domaine` dans
  {peinture, dessin, estampe, sculpture}, et champ REPR (sujet représenté) non vide et sans « abstrai » (REPR sert
  uniquement à ce filtre ; il n'est jamais un texte du corpus).
- **Texte (R-TEXTE).** en : `description`. fr : `DESC`, suivi de `HIST` (historique) quand il est non vide
  (`champ_source` = `DESC+HIST`). Balises HTML retirées, entités décodées, espaces réduits, césures conditionnelles
  supprimées, caractères de contrôle C1 décodés en cp1252. Rien d'autre n'est retouché (les séparateurs « # » de Joconde restent).
- **Exclusions (R-EXCL).** Texte vide ; longueur < 80 ou > 1 200 caractères ; marqueur bibliographique (`p. n`, `pp.`,
  `in :`, `ibid`, `op. cit`) ; texte identique (même empreinte) à un texte déjà tiré.
- **Marqueurs (R-STRATE).** M = verbe ou marqueur de monstration (représente, figure, montre, on voit, assis, au premier
  plan, à gauche, vêtu, shows, depicts, seated, in the foreground, etc.) ; H = marqueur d'histoire, de récit ou d'artiste
  (année à quatre chiffres, siècle, commandé, offert, légende, Évangile, mythe, peintre, atelier, exposé, etc.). Les listes
  exactes sont les expressions `RE_M` et `RE_H` de `recuperer.py`.
- **Strates et genre proposé au moteur.**
  - en : `description` : **mixte** si M et H, **notice** sinon. **cartel : vide** au tirage initial (voir § 4) ; substitut
    ajouté le 2026-12-20 (voir § 6).
  - fr : **cartel (substitut)** = HIST vide, longueur ≤ 300, M dans DESC ; sinon **mixte** si M dans DESC et (H dans le texte ou
    HIST non vide) ; sinon **notice**.
  - Genre : cartel → `cartel` ; notice → `notice` ; mixte → `notice`.
- **Quotas.** 40 textes par strate et par langue, 10 par type d'œuvre dans la mesure du possible ; si un type est
  épuisé, le reste est tiré sans contrainte de type (en : aussitôt la première passe finie ; fr : après 3 000 pas de tirage).
- **Tirage.** en : tout le jeu CC0 des quatre types est récupéré (19 112 œuvres, 6 088 avec description), les candidats
  sont mélangés par la graine et pris dans l'ordre. fr : tirage par rejet. À chaque pas, un domaine (uniforme sur les 4),
  une cellule région du domaine (proportionnelle à son effectif atteignable) et un rang uniforme dans la cellule ; une requête
  d'une notice ; classement ; acceptation si le quota est libre. 3 196 pas, 3 265 requêtes réseau (cellules comprises).

## 3. Comptes

| langue | strate | genre moteur | textes | par type (peinture/dessin/estampe/sculpture) | longueur min / médiane / max |
|---|---|---|---|---|---|
| en | cartel (substitut, ajout du 2026-12-20, § 6) | cartel | 40 | 13 / 7 / 10 / 10 | 100 / 256 / 296 |
| en | notice | notice | 40 | 10 / 10 / 10 / 10 | 112 / 468 / 891 |
| en | mixte | notice | 40 | 10 / 10 / 10 / 10 | 359 / 690 / 1 128 |
| fr | cartel (substitut) | cartel | 40 | 10 / 8 / 10 / 12 | 80 / 130 / 300 |
| fr | notice | notice | 40 | 10 / 10 / 10 / 10 | 80 / 222 / 1 145 |
| fr | mixte | notice | 40 | 13 / 5 / 11 / 11 | 162 / 466 / 1 178 |

Total : 240 textes (120 en, 120 fr), 240 empreintes distinctes (les 200 textes du tirage initial sont inchangés). Détail : `comptes.json`. Le jeu en compte 5 922 candidats
(3 789 notice, 2 133 mixte) ; le substitut du cartel en compte 220 (§ 6). Le rejeu hors ligne (`recuperer.py SORTIE CACHE`) redonne des fichiers identiques octet pour octet.

## 4. Limites (toutes déclarées)

1. **Strate en/cartel vide au tirage initial (comblée par un substitut, § 6).** Le contrat nomme le champ `wall_description`. Il n'existe plus : l'API Cleveland l'a fondu dans
   `description` à la version 3.1.1 du 2023-10-13 (page `https://openaccess-api.clevelandart.org/`, historique des versions) ;
   les 19 112 œuvres récupérées n'en portent aucun. Les autres textes d'accompagnement du musée sont `did_you_know`,
   `early_education_description` (jeunes enfants) et `artlens_description` (application) : leur registre n'est pas celui d'un cartel
   et je n'en ai pas choisi. À titre indicatif, 793 `description` ont ≤ 300 caractères, dont 220 avec un marqueur M. Voir l'escalade du rapport.
2. **La strate fr/cartel est un substitut** : Joconde n'a pas de champ de cartel. Ce sont de courtes descriptions d'image
   de notice (champ `proxy_cartel` = true), non de vrais cartels. Les autres champs Joconde ne conviennent pas (SREP et REPR sont des
   termes d'indexation ; COMM est administratif).
3. **« Notice » et « mixte » sont des classements mécaniques par expressions régulières** (M, H), non des jugements : des
   erreurs de classement existent. Les textes « notice » en en peuvent n'avoir aucun marqueur M (texte purement historique), ce
   qui est voulu. Les textes `DESC+HIST` sont la concaténation de deux champs.
4. **« Figuratif » est approché** par le type d'œuvre (en) et par REPR non vide et non abstrait (fr). Des œuvres non figuratives
   ou décoratives peuvent subsister (Cleveland : aucun filtre de sujet).
5. **Joconde, tirage non uniforme.** L'API limite la fenêtre à 10 000 résultats par requête : par domaine, seules les
   cellules région sont atteignables, soit 85 535 sur 92 846 (peinture), 101 166 sur 321 351 (dessin), 73 378 sur 147 958
   (estampe), 48 317 sur 51 506 (sculpture). Les régions listées couvrent 99,9 % des totaux de domaine. L'ordre dans une cellule est l'ordre
   d'index de l'API : il n'est pas garanti stable si POP réindexe (le cache le fige). Les musées qui ont beaucoup de notices avec DESC
   sont sur-représentés. 1 432 des 3 196 pas sont tombés sur une notice sans DESC.
6. **Textes courts et longs bornés** : exclusion de > 1 200 caractères, donc les notices savantes longues manquent ; les textes mixtes
   fr sont rares (HIST et DESC ensemble ≤ 1 200 et M), d'où le tirage par rejet.
7. **Données personnelles.** Les textes d'œuvres peuvent citer des personnes (artistes, modèles, donateurs). Les champs de rédacteur
   et courriel de POP (HISTORIQUE, CONTACT) ne sont ni lus ni conservés.
8. **Empreintes.** `EMPREINTES.tsv` : sha256 de `" ".join(texte.lower().split())`, pour exclure ces textes d'un futur jeu. Un texte
   proche mais non identique n'est pas détecté.

## 5. Fichiers

- `corpus.jsonl` : id (`en-notice-001`...), langue, strate, genre, texte, source, id_oeuvre, url, licence,
  date_extraction, + champ_source, type_oeuvre, proxy_cartel.
- `entree_moteur_en_cartel.jsonl` (40, substitut, § 6), `entree_moteur_en_notice.jsonl` (80), `entree_moteur_fr_cartel.jsonl` (40),
  `entree_moteur_fr_notice.jsonl` (80) :
  `{id, texte, langue, genre}` (`docs/INTEGRATION_NOYAU.md` § 3).
- `EMPREINTES.tsv`, `comptes.json` (comptes, rejets, couverture), `recuperer.py`, `cache/` (réponses brutes : pool Cleveland et
  requêtes POP, pour le rejeu hors ligne).

Rejouer : `python3 -I recuperer.py <SORTIE> [<CACHE>]`.

## 6. Ajout daté du 2026-12-20 : substitut du cartel anglais

Décision de l'orchestrateur (option b), même substitut que pour le français. Le tirage initial (strates en/notice, en/mixte,
fr/\*) **ne change pas** : les 200 lignes de `corpus.jsonl` et leurs empreintes sont identiques, vérifié champ par champ ; seules
s'ajoutent 40 lignes `en-cartel-001` à `en-cartel-040`.

Règle (écrite dans `recuperer.py`, constante `CARTEL_EN_MAX` et fonctions `candidats_cartel_proxy_en`, `tirer_en_cartel_proxy`) :
- candidats : textes de `description` Cleveland (CC0, quatre types d'œuvre), non exclus par R-EXCL (longueur de 80 à 1 200, pas de
  marqueur bibliographique), de **300 caractères ou moins** et avec un **marqueur de monstration** M (`RE_M["en"]`). 220 candidats ;
- un texte déjà tiré en en/notice ou en/mixte est écarté (même empreinte), donc aucun texte n'est dans deux strates ;
- tirage : 40 textes, 10 par type d'œuvre dans la mesure du possible, puis complément sans contrainte de type, avec la même
  graine (`chantier_r_2012_notices_v1`) et un flux distinct, `random.Random("chantier_r_2012_notices_v1/en/cartel_proxy")`,
  consommé après les tirages notice et mixte ; le flux `.../en` n'est pas touché ;
- genre proposé au moteur : `cartel` ; `proxy_cartel` = true ; `champ_source` = `description`.

Résultat : 40 textes (Painting 13, Drawing 7, Print 10, Sculpture 10 ; longueur 100 / 256 / 296). Le type Drawing est épuisé à 7 :
les 7 seuls dessins à description courte avec M, hors textes déjà tirés ; le reste est tiré sans contrainte de type (13 peintures).
Comme en français, ce sont de courtes descriptions d'image, **non de vrais cartels** (le champ `wall_description` n'existe plus) ; elles
restent des descriptions de notice, plus courtes, avec un registre de monstration. Les résultats sur cette strate se lisent avec cette
réserve.

Deux corrections de reproductibilité, sans effet sur le contenu : `date_extraction` est figée à `2026-12-20` dans le script (elle
suivait la date du jour) ; `comptes.json` donne `requetes_pop_distinctes` (3 265, nombre de requêtes POP du cache) au lieu de
`requetes_reseau` (qui valait 0 au rejeu hors ligne). Rejeu hors ligne vérifié : deux exécutions de `recuperer.py` sur le cache
donnent des sorties identiques octet pour octet.

## 7. Archivage : le corpus reste privé

Décision de l'orchestrateur : l'attribution Joconde est incomplète (lieu de conservation, auteur et titre ne sont pas dans le corpus ;
§ 1). Le corpus **reste privé**. Seuls sont archivés publiquement : `EMPREINTES.tsv`, `PROTOCOLE.md`, `recuperer.py` et
`comptes.json`. Ne sont pas archivés : `corpus.jsonl`, les `entree_moteur_*.jsonl` et `cache/`. Les empreintes suffisent à exclure ces
textes d'un futur jeu ; quiconque rejoue le script reconstruit les textes depuis les sources.
