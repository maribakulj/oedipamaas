# Notes de rédaction du guide SEL v0.1 (rôle researcher, 23/12/2026 ; ne pas remettre aux annotateurs)

## Sources des exemples

Textes : `/home/user/donnees/campagnes_1912/c5_ablations/etats/textes/textes.json` (SHA-256 `0c325fc58ab7a8f3bce791872969c3a840f09a27a395df6e6004675b34e4ee18`), population P-comp (fiches de développement ; `docs/mesures/ECART_HARNAIS_COMMANDE_E11.md` en cite un texte sous ce nom). Identifiant = champ `k` et branche. Les triplets contrastés montrent des textes composés pour le développement ; leur mode de rédaction n'est pas vérifié.

| exemple | k | branche | mot |
|---|---|---|---|
| 1 | 12 | positif | marbre |
| 2 | 6 | positif | marché |
| 3 | 123 | indetermine | market |
| 4 | 133 | indetermine | horn |
| 5 | 73 | indetermine | black, habit |
| 6 | 115 | indetermine | stands |
| 7 | 122, 141 | positif, indetermine | ville, lost |
| 8 | 78 | positif | chef |
| 9 | 197 | indetermine | dress |
| 10 | 200 | positif | lanterne |
| 11 | 51 | indetermine | mantelet |

- **Gloses** : WordNet 3.0, `/home/user/donnees/WordNet-3.0/dict` (`data.noun`, `data.adj`, `data.verb`) ; licence `/home/user/donnees/WordNet-3.0/LICENSE` (licence WordNet 3.0, Princeton, notice à reproduire). Les fragments anglais des puces ont été retrouvés dans ces fichiers. La mention finale du guide n'est qu'une attribution courte : la notice complète doit accompagner toute diffusion.
- **Listes de sens** : composées à la main, abrégées ; ce ne sont pas des sorties de l'outil de candidats. Pour « chef », la liste omet délibérément le sens « tête » (qu'une feuille réelle pourrait proposer par le Wiktionnaire). La ligne « lanterns » (AAT) est supposée ; son libellé n'a pas été vérifié. La ligne sans glose ni mot (exemple 11) correspond à un cas que `scripts/pilote_tirer.py` peut produire ; sa présence dans le pilote n'est pas vérifiée.
- **Exemple 9 (X)** : erreur réelle, reproduite avec UDPipe 1.4 et le modèle EWT 2.5 du projet, mêmes options que `scripts/pilote_textes.py` (`--tokenize --tokenizer=ranges --tag`) : « dress » est étiqueté NOUN dans ce texte.

## Choix faits par le rédacteur (à ratifier ; rien de tout cela n'est dans le protocole)

1. Ligne M : valeurs `oui` (= M), `non`, `X` dans `etiquette_A_P_N_I`. La consigne imprimée sur la feuille dit « écrire oui ou non » et ignore X.
2. X : les lignes de sens restent vides.
3. M = oui exclut tout A ; des P contenant le bon sens donnent « non » ; un sens voisin est jugé suffisant ou non par l'annotateur, avec le repère « voisin » (la frontière D1/D2 reste ouverte) ; si l'on ne peut pas savoir, « non » et « M indécidable ».
4. Plusieurs A : test « les deux sens peuvent-ils être vrais en même temps ? ».
5. Sens général englobant : A ; autre aspect : P. Sens spécifique : A, P ou N selon que le texte dit, tait ou contredit le trait distinctif.
6. Règles pour le figuré, les matières et objets, les expressions figées, la posture (localisation d'un être dont la posture est dite : P) et les couleurs.
7. Aucune recherche extérieure ; connaissances générales permises.
8. En français, le sens à glose WordNet se juge sur la glose et les mots, non sur les définitions du Wiktionnaire (conséquence du § 5.2).
9. Repères facultatifs de commentaire : « voisin », « figuré », « P/I ».

## Constats sur la feuille, à traiter par qui la produit

- La consigne de la ligne M ne mentionne pas X (choix 1).
- La mention des concepts AAT contient « pas de glose dans K » : le nom du système est visible par l'annotateur (§ 5.1 : aucun statut de K).
- Un candidat ouvert hors WordNet, AAT et DBnary n'a ni glose, ni lemme, ni définition : il ne peut recevoir que I, compté comme non-A (§ 5.7). Fréquence à mesurer sur le pilote.

## Périmètre et contrôles

- Lu : protocole (§§ 1 à 12), étude § 4.3, en-tête et 3 lignes de `pilote/etape3_tirage_E11_50/feuilles/pilote_fr.tsv`, code de `scripts/pilote_tirer.py`, `pilote_textes.py` et `gloses.py` (début). Aucun exemple ni règle ne reprend un texte du pilote.
- Ouvert, sans usage dans le guide : `c5_ablations/reference.json` (autorisé par le contrat ; jugements par identifiant, sans texte) et le champ `notation` de `textes.json`. Aucun fichier interdit, rien de P-réel, pas de `cle/`.
- Longueur : 4 pages A4 (rendu d'essai LibreOffice, 10 pt, marges de 2 cm) ; à 11 ou 12 pt, le guide dépasse 4 pages.
- Le guide n'a été essayé par aucun annotateur et n'a pas reçu de revue indépendante.

## Ratification par l'orchestration (23/12)

Les règles marquées « à ratifier » sont adoptées **pour le pilote seulement**. Le pilote sert à les éprouver ; une
version 0.2 du guide suivra, et rien n'est figé. Deux écarts de la feuille sont relevés et gardés pour le pilote : la
mention de « K » dans la ligne AAT, et l'absence de glose pour les candidats ouverts hors WordNet, AAT et DBnary. Le
premier sera corrigé dans pilote_tirer.py avant le jeu principal ; la fréquence du second sera mesurée sur le pilote.

## 0.1 → 0.2 (rôle researcher, 23/12/2026)

Entrées : guide 0.1, les présentes notes, `pilote/arbitrage_E11_50/remarques_guide.md` (seul fichier de l'arbitrage lu), décisions D1 à D5 de l'orchestration (provisoires). « Arb. n » désigne la remarque n de l'arbitre. Le guide 0.1 n'est pas modifié. La 0.2 n'est pas figée.

| règle | formulation 0.1 (résumé ou citation) | formulation 0.2 | source |
|---|---|---|---|
| Autre aspect (§ 2.2) | Sous « Sens trop général » : un sens qui décrit « un autre aspect (le lieu au lieu de la posture) » est P. | Paragraphe propre, testé comme « Plusieurs A » : N, sauf si la glose est vraie de la chose même que le mot désigne ; alors P (autre angle). | D1 ; arb. 1 |
| Matières et objets | Règle isolée. | Même texte, rattachée à « Autre aspect ou autre chose ». | D1 |
| Définitions de P et N (§ 2) | P : non tranché, ou compatible sans être appelé. N : exclu ou sans rapport. | P : non tranché, supposition, ou autre aspect de la chose même. N : ajoute « désigne autre chose » et « domaine non évoqué ». | D1, D2 (mise en cohérence) |
| Ordre de travail, point 3 | I, puis N (contredit, sans rapport), puis A, sinon P. | Suite ordonnée de tests qui fixe la priorité : I ; autre chose N ; domaine N ; supposition ou hésitation P ; chose même ou englobante A, autre aspect P. | D1, D2 ; l'ordre est un choix du rédacteur |
| Sens non examiné | Aucune règle. | Chaque ligne se juge ; aucune étiquette, pas même N, sans examen ; aucun remplissage par défaut, même par script ; ligne non examinée laissée vide et signalée (§ 2.1). Un outil peut reporter des étiquettes décidées, pas en choisir (§ 4). | D5 ; signalement et § 4 : choix du rédacteur |
| Sens trop général | « Un sens plus large qui englobe ce que le texte appelle, et reste vrai, est A. » « Englober » non défini. | Trois questions : sorte de ; conditions de la glose toutes vraies ; même catégorie. Condition tue : sens spécifique ; fausse ou catégorie différente : « Autre aspect ». « Une glose plus vague n'est pas pour autant plus générale. » | D3 ; arb. 3 ; le découpage en trois questions est du rédacteur |
| Sens spécifique / domaine | Trait distinctif : A si dit, P si tu, N si contredit. | Inchangé pour un trait. Domaine ou situation d'emploi non évoqués : N. Simple étiquette de domaine sur le même concept : ne suffit pas pour N. | D2 ; arb. 2 |
| Sens exclusifs, texte muet | « les deux sont P » | P à tous, même si l'un paraît courant ; un sens déjà N au titre du domaine n'entre pas dans l'hésitation. | arb. 4 ; la réserve sur le domaine vient de D2 |
| Seuil A / P | P s'il faut une supposition. | Ajout : une inférence probable qu'il faut formuler pour qu'elle tienne reste une supposition (P). | arb. 5 |
| Libellé à qualificatif | Aucune règle (exemple 10 seul). | Le qualificatif fait partie de la description ; I seulement si une lecture plausible convient et une autre non ; toutes exclues : N ; toutes admises : juger comme d'habitude. | arb. 6 ; dernier cas ajouté par le rédacteur |
| Posture et localisation | Localisation P pour un être dont la posture est dite ; question ouverte 3. | P maintenu (« vrai de lui, mais autre aspect ») ; la question ouverte est retirée. « Posture » est une catégorie distincte du lieu pour « englober ». | D1 ; arb. 1 |
| Ligne M, voisin suffisant | « mettez-lui A » | Ajout : « suffire » ne dispense d'aucune règle du § 2.2. | cohérence avec D1, choix du rédacteur |
| Questions ouvertes (§ 6) | Sept. | Retirée : posture. Ajoutées : M quand il ne reste que des P ; même chose ou entité liée, trait ou domaine. P ou I réduite à la glose très vague. | D1, D2, arb. 6 |
| Exemples (§ 5) | 1 à 11. | 1, 2, 4, 6, 7 : raisons ajustées ; ajout de 12 (englober, autre catégorie) et 13 (domaine). | D1 à D4 |
| En-tête | « destinée au pilote et à un sous-ensemble à part » | « révisée après le pilote » ; règles provisoires. | contrat |

### Exemples ajoutés

Même source que les autres (`textes.json`, même SHA-256, contrôlé ce jour) : exemple 12, k = 49, branche indetermine, « ring » ; exemple 13, k = 1, branche indetermine, « background ». Gloses vérifiées dans `data.noun` de WordNet 3.0. Listes composées et abrégées à la main. Les exemples d'illustration des remarques de l'arbitre, qui peuvent venir du pilote, ne sont pas repris.

### Limites

- Les étiquettes finales de la phase 2 de l'arbitrage appliquent déjà les propositions de l'arbitre (dépendances D1 et D2 de son fichier) : un accord mesuré sur ces mêmes occurrences ne validerait pas la 0.2. Il faut un sous-ensemble neuf.
- La 0.2 n'a été essayée par aucun annotateur et n'a pas reçu de revue indépendante.
- Les feuilles du pilote n'ont pas été ouvertes : l'absence de recouvrement avec les exemples repose sur leur provenance (développement), non sur un contrôle.
- Longueur : 5 pages A4 à 10 pt, marges de 2 cm (rendu pandoc puis LibreOffice) ; 6 pages à 11 pt.
- Non tranché et à décider : la réponse à la ligne M quand il ne reste que des P hors hésitation du texte (§ 6, question 2) ; D1 et D2 rendent ce cas plus visible.
- Le constat sur la consigne de la feuille (ligne M, X non cité) reste dans le guide ; sa correction dans l'outil n'a pas été vérifiée.

## 0.2 → 1.0 (rôle researcher, 23/12/2026)

Entrées : guide 0.2, les présentes notes, `pilote/arbitrage_E11_51_80/propositions_gel.md` (seul fichier de cet arbitrage lu), consignes de l'orchestration. « Prop. » : proposition de l'arbitre, ratifiée le 23/12 ((a) et (e) engagent un principe, ratification explicite). « Réd. » : choix du rédacteur, non ratifié à part. Le guide 0.2 n'est pas modifié.

| objet | ancienne formulation (0.2) | nouvelle formulation (1.0) | source |
|---|---|---|---|
| En-tête | « Version d'essai […]. Ses règles sont provisoires ; elle n'est jamais essayée sur le jeu lui-même. » | Version figée le 23/12/2026 ; limite déclarée sur (a) à (f) ; règles repérées par leur lettre. | orchestration ; repérage : réd. |
| Plafond (§ 1) | Aucune mention. | Aucune occurrence tirée n'a plus de 60 sens candidats ; au-delà, non tirée, comptée et rapportée par strate. | orchestration (protocole § 4.4, option L1) |
| (a) Ligne M, que des P (§ 3) | § 6, question 2 : « M quand il ne reste que des P […] : “oui” ou “non” ? » | Texte de la prop. (a), sous le titre « Quand il ne reste que des P » ; question 2 retirée. | prop. (a) ; titre : réd., pour que la règle ne déplace pas « M indécidable » (cas avec des I) |
| (b) Englober (§ 2.2) | « Une glose plus vague n'est pas pour autant plus générale. » (conservé) | Ajout du texte de la prop. (b) : gloses abstraites, figurées, parenthèse de porteur. Renvoi ajouté à « Autre aspect ou autre chose » (P ou N). | prop. (b) ; renvoi : réd., conforme aux effets annoncés (un cas donne P, un autre N) |
| (c) Sens exclusifs (§ 2.2) | « Si non, et que le texte ne tranche pas, donnez P à tous ces sens, même si l'un vous paraît le sens courant. Un sens déjà N au titre du domaine […] n'entre pas dans cette hésitation. » | Texte de la prop. (c) ; réserve sur le domaine conservée. | prop. (c) ; réserve : règle 0.2 |
| (d) Participes et composés (§ 3) | X : lemme ou catégorie faux, nom propre, autre langue, morceau de mot ; § 6, question 6 (participes) ouverte. | Ajout du texte de la prop. (d) ; question 6 retirée. | prop. (d) |
| Expressions figées (§ 2.2) | Exemples : « nature morte », « eau-forte », « pierre noire ». | « eau-forte » retiré ; « Un composé à trait d'union relève de (d), § 3. » | conséquence de (d), qui en fait un X : réd. |
| (e) Représentation et motif (§ 2.2) | Seulement : « une balance tenue par un personnage reste une balance » (conservé). | Ajout du texte de la prop. (e). | prop. (e) |
| (f) Consigne de la ligne M (§ 4) | « La consigne imprimée sur cette ligne ne cite que “oui” et “non” : X s'y écrit aussi. » | « […] comme le rappelle la consigne imprimée sur cette ligne. » | prop. (f) ; orchestration : la feuille porte oui, non ou X |
| Questions ouvertes (§ 6) | Huit ; « les règles des §§ 2 et 3 sont elles aussi provisoires ». | Six ; mention du caractère provisoire retirée. | (a), (d) ; gel |

Les textes des propositions (a) à (f) ont été comparés par script au guide : ils y figurent mot pour mot.

Constats antérieurs sur la feuille : la consigne de la ligne M cite désormais X et la mention de « K » a disparu, **selon l'orchestration** ; ni la feuille ni l'outil n'ont été rouverts par le rédacteur.

### Limites et points à surveiller (hors guide)

- La règle (c) contient un exemple (« la partie avant d'une pièce et l'espace devant elle ») et la règle (b) une parenthèse citée en anglais : leur origine peut être le pilote ou l'épreuve. Ils sont gardés parce que les textes sont ratifiés tels quels. Les exemples du § 5 restent ceux de la 0.2, tirés du développement.
- (a) et (c) : (c) dit « M vaut non » quand le texte ne tranche pas ; si le texte appelait un sens général absent et que seuls deux sens plus spécifiques exclusifs figuraient, (a) conduirait à « oui ». La lecture retenue est que (c) suppose le sens appelé parmi les sens hésités ; elle n'est pas écrite dans le guide.
- (a) ne nomme pas le cas d'un P unique dû à une inférence à formuler (ni autre aspect, ni trait tu au sens strict).
- Les exemples 1 à 13 n'ont pas été modifiés ; ils ont été relus contre (a) à (f) par le seul rédacteur, sans contradiction trouvée. Aucun n'illustre (b), (d) ou (e) directement.
- La 1.0 n'a été essayée par aucun annotateur et n'a pas reçu de revue indépendante.
- Longueur : 6 pages A4 à 10 pt, marges de 2 cm (rendu pandoc puis LibreOffice) ; 7 pages à 11 pt.
