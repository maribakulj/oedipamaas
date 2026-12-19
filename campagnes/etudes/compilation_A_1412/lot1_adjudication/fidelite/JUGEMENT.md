# Fidélité de la compilation, lot 1 : jugement de comparaison (Q_s contre Φ)

Rôle : semantic-auditor, en juge de comparaison (PROTOCOLE_BANC § 7). Ce rôle n'est ni celui d'annotateur ni celui
d'arbitre de ces unités. Le jugement est fait sans le statut, sans le composant et sans la clé. Le détail par unité est
dans `jugements.tsv` (même dossier), le brouillon dans `/home/user/scratch/semantic-auditor_lot1_juge/`.

## 1. Entrées et méthode

**Entrées** (lecture seule, empreintes sha256) :
- `entree_juge.tsv` : 7496d08b36765b984f975802354525aa5a6d32bccdac49e92d889963794db52a, 52 unités ;
- Φ adjugées : `adjugees/L001…L049.json` (9 unités), avec `alternatives_sensibilite.json` (b051c2b6…) ;
- Φ en accord : `E/fiches.json` (7e93803e…) et `F/fiches.json` (edcd53bb…), 43 unités.
  **Aucune divergence de Φ entre E et F.** La comparaison mécanique, élément par élément, aux identifiants près, rend 43
  identités.
- Les références : PROTOCOLE_BANC § 7 (9f329ad1…), TYPOLOGIE (83205161…), GUIDE_ANNOTATION v2.1 (37b1fc51…), NOYAU § 3 et
  § 8.

**Méthode.**
- Les 28 unités verbales (Q_s = `evenement(v, P)`) sont contrôlées mécaniquement. Le prédicat est identique à celui de
  Φ, et Q_n = Q_s.
- Pour les 24 autres, on emploie le comparateur du noyau (`inclusion.pl`), avec le K d'essai des tests : aucun K Iconclass,
  et les types se comparent à l'identité. Il est rejoué sur deux versions avec des résultats identiques :
  - le socle de `claude/a-lot1-recuperation` (1baea1f, noyau 0.4, par `adaptation_04`) ;
  - le socle de e641452 (noyau 0.3).
- Chaque ligne reçoit trois comparaisons (`comparaisons.pl`, `comparaisons_lot1.out`) :
  - Q_s contre la q_ref de Φ telle qu'elle est écrite (option stricte) ;
  - Q_s contre Φ_H, c'est-à-dire Φ réécrite dans le vocabulaire du moteur selon H1 à H6 (§ 3). La réécriture part de Φ,
    jamais de Q_s ;
  - la même comparaison, après retrait de `distincts` des deux côtés (H7).
- Les lectures `non_representable` (L021, L044, L045, L048) sont jugées à la main. Les graphes canoniques G0 de Q_s sont
  exécutés (`g0.pl`, `g0.out`).

## 2. Comptes par rel

La colonne `rel` de `jugements.tsv` donne le verdict sous les hypothèses de correspondance H1 à H7 et sous le jugement
J1. Ces hypothèses ne sont **pas tranchées** ici. Le tableau donne les comptes sous chaque option.

| option | equivalente | renforcee | affaiblie | deformee | Q_s ⋢ Φ (affaiblie + deformee) |
|---|---|---|---|---|---|
| **A : H1 à H7 et J1 acceptées (colonne `rel`)** | **43** | **4** | **1** | **4** | **5** |
| B : stricte, H1 à H7 rejetées | 30 | 2 | 0 | 20 | 20 |
| H2b, génitif sous-déterminé (le reste comme en A) | 32 | 2 | 12 | 6 | 18 |
| H3b, « contre/against » sous-déterminé | 39 | 4 | 5 | 4 | 9 |
| H4 rejetée | 41 | 4 | 0 | 7 | 7 |
| H5 rejetée | 41 | 4 | 1 | 6 | 7 |
| H6 rejetée | 42 | 4 | 1 | 5 | 6 |
| H7 rejetée | 39 | 7 | 1 | 5 | 6 |
| J1 rejeté | 43 | 2 | 1 | 6 | 7 |

Toutes les lignes sont sans note `renforcee`. **Sous toute option, au moins 9 lignes ne sont pas `equivalente`** : les
cinq lignes non sûres de l'option A, plus L028, L049, L044 et L045.

## 3. Les lignes non `equivalente` (option A)

| id | rel | pertes | ce que Q_s perd ou ajoute | preuve |
|---|---|---|---|---|
| L021 fr | deformee | P11, P7, P9 | Q_s perd « avant » et la désignation du récit (L2) ; « de » est lu comme une apposition : `meme(traversée, JOURDAIN)` | G0 exécuté (un référent qui est à la fois une traversée et nommé JOURDAIN) ; en pratique presque insatisfiable |
| L036 en | affaiblie | P5 | le lien « their journey » (les Israélites agents du voyage) est perdu | comparateur sous H+H7 : `contient` ; contre-exemple : le graphe canonique de Q_s (un voyage dont l'agent n'est pas dit) |
| L046 fr | deformee | P5, P9 | « la ruse des Gabaonites » est lu comme une apposition (`meme`) ; le rôle d'agent est perdu | comparateur : incomparables sous toutes les options |
| L047 en | deformee | P9, P5 | « against » est rattaché aux Israélites, non à la guerre ; la guerre n'a plus de lien aux Madianites | comparateur : incomparables sous toutes les options (la version française L024 rattache bien « contre » à la guerre) |
| L048 en | deformee | P11, P7 | Q_s perd « before » ; elle est établie par la scène même de la traversée du Jourdain, hors du passage désigné | G0 exécuté : `evenement(cross)`, patient JORDAN, `etablie` |
| L028 fr, L049 en | renforcee | P9 (effet R) | `meme(voyage, séjour)` est ajouté : le séjour est identifié au voyage | comparateur sous H : `incluse` |
| L044 en, L045 fr | renforcee (à la main, J1) | P11 par analogie (hors liste) | le thème L1 « au sujet de » devient un référent figuré « story/histoire » ; le rappel est perdu | jugement à la main, confiance moyenne |

**Défaut de comptage F-28** (une ligne `renforcee` sans la note), à signaler à part :
- L028 et L049, établis par le comparateur ;
- L044 et L045, sous J1.

## 4. Les hypothèses de vocabulaire et leur effet (dépendances nommées, non tranchées)

- **H1. Nom d'action.** Le moteur écrit `type(X, N)` (un référent) ; Φ écrit `evenement(X, N)` (guide § 5.6).
  - Elle touche 16 lignes : L001, L004, L006, L012, L015, L024, L025, L028, L029, L031, L036, L039, L042, L046, L047, L049.
  - Rejetée, toutes ces lignes deviennent `deformee`, sans atome commun.
  - Sans H1, la q_ref de Φ est en outre **mal formée** dans le langage du noyau pour L028, L029, L031, L036 et L049
    (`deux_sortes` : une `propriete` ou une `relation` sur une variable d'événement, vérifié par `requetes:bien_formee`).
- **H2. Génitif d'un nom d'action ≡ rôle.** Le génitif est `relation(E, de|of|'s, X)` ; le rôle est celui que § 5.6
  donne au complément (agent, ou patient pour « fall/chute of Jericho »).
  - Elle touche 15 lignes : L001, L004, L006, L012, L015, L024, L025, L028, L029, L031, L036, L039, L042, L047, L049.
  - Option (a), l'équivalence : c'est la colonne `rel`.
  - Option (b), le génitif est sous-déterminé (le rôle implique le génitif, pas l'inverse). Ces lignes deviennent
    `affaiblie` (P5) ; L028 et L049 deviennent `deformee`.
  - Option (c), des vocabulaires disjoints : `deformee`.
- **H3. « contre », « against » ≡ rôle patient.** Elle touche L001, L004, L006 et L024. Rejetée : `affaiblie` (P5).
- **H4. Un lieu ou un but dit de l'événement ≡ dit de son agent.** Φ attache « to Rome », « at Shittim » et « through the
  desert » à la figure (guide 3.6) ; le moteur les attache au nom d'action.
  - Elle touche L015, L025 et L036.
  - Rejetée : `deformee` (P9).
- **H5. Type composé ≡ décomposition.** `table_de_la_loi` ≡ `table` ∧ `relation(de)` ∧ `loi`. Elle touche L037 et L051.
  Rejetée : `deformee` (un écart lexical, sans perte de la liste).
- **H6. Nom de groupe ≡ type.** `nom(X, ['ISRAELITES'])` ≡ `type(X, israélite)`. Elle touche L024. Rejetée : `deformee`
  (P15).
- **H7. `distincts` neutre** entre deux référents de désignations incompatibles : deux noms propres, ou un nom et un
  groupe sous H6.
  - Q_s l'ajoute en L001, L015, L025, L036, L028 et L049. Q_s l'omet en L024.
  - Rejetée :
    - L001, L015 et L025 deviennent `renforcee` ;
    - L024 devient `affaiblie` (P3) ;
    - L036 devient `deformee`.
- **J1** (un jugement à la main, pas une correspondance de vocabulaire). Un référent figuré « story/histoire » relié à
  Balaam figuré établit-il le thème « histoire de Balaam » ? Accepté : `renforcee`. Rejeté : `deformee`.

**Les hypothèses décisives** pour le passage à `equivalente` :
- H1 (16 lignes) et H2 (15 lignes) ;
- puis H3, H4, H5, H6 et H7 (de 1 à 6 lignes chacune).

Aucune ne change le verdict des cinq lignes non sûres (L021, L036, L046, L047, L048). L036 change de classe selon H4 ou
H7, sans devenir sûre.

## 5. Sensibilité aux lectures alternatives (`alternatives_sensibilite.json`)

| id | alternative | verdict sous l'alternative |
|---|---|---|
| L001 | thème ou partie du récit, Ézéchiel non exigé (L1/L2) | renforcee, à la main (Q_s exige Ézéchiel figuré) |
| L026 | domaine de la mesure (L1) | renforcee, à la main |
| L028, L049 | partie du récit, Paul non exigé (L2) | renforcee, à la main (déjà renforcee) |
| L036 | voyage en source_texte (R-31, L2) | renforcee, à la main : la perte P5 porte sur la partie non figurée. **Le verdict de L036 dépend de R-31.** |
| L044, L045 | « Balaam seul » | renforcee (comparateur : `incluse`) |
| L044, L045 | possession littérale | equivalente sous H7 ; affaiblie (P3) sans H7, car `distincts(story, Balaam)` manque (comparateur : `contient`) |
| L002, L038 | aucune | — |

## 6. Constats hors du mandat strict, pour l'orchestrateur (rien n'est modifié)

1. **La représentabilité de Φ dépend de H1.** Cinq q_ref annotées `representable_equivalente` (L028, L029, L031, L036,
   L049) sont mal formées dans le langage du noyau. La convention de Φ, avec une `propriete` ou une `relation` sur un
   événement (guide § 5.6, R-3), n'est représentable que si un nom d'action est un référent.
2. **Des détecteurs muets sur ces lignes `compilee`.**
   - C10 (`possessif_non_lie`) ne voit pas L036. Le voyage possédé est lié par `during` et `through`, non au possesseur.
   - C9 (`divergence_des_langues`) ne voit pas trois paires dont un côté est `deformee` :
     - L042/L046 (`relation` contre `meme`) ;
     - L047/L024 (le rattachement de « against » et de « contre ») ;
     - L048/L021 (`evenement` et `role` contre `meme`).
3. **La sûreté de la nécessaire (A7)** est en jeu, hors de la mesure demandée. Q_n exige ce que Φ n'exige pas :
   - en L048, JORDAN ;
   - en L021, la traversée et le Jourdain ;
   - en L044 et L045, la « story/histoire » figurée.
   Une négation de ces éléments dans un texte réfuterait à tort la notation.

## 7. À décider (escalade)

H1 à H7 et J1 sont des dépendances nommées. Ce jugement ne les tranche pas. H1 et H2 opposent la convention du guide (un
événement et des rôles) à celle du moteur (un référent et un génitif). Elles décident à elles seules le classement de
16 lignes. Les verdicts non conformes, en revanche, ne dépendent d'aucune option :
- L021, L046, L047 et L048 sont `deformee` ;
- L036 n'est sûre sous aucune option de vocabulaire. Elle le devient seulement sous la lecture alternative R-31 ;
- L028 et L049 ne sont jamais `equivalente`.
