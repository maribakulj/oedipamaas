# Le langage d'assertions, version 1 (provisoire)

Contrat central de la V1 (cahier des charges, § 5) : ce que la lecture d'un texte produit et ce que le raisonnement
consomme. Indépendant d'Iconclass. Les noms sont **provisoires** (décision D6, `DECISIONS.md`) jusqu'à la fin du J1.

## Forme

Les assertions d'un document sont une **liste de termes Prolog**, passée en argument : jamais de faits dynamiques
partagés (principe 5 : isolation par document). Le module `oedipamaas/socle/assertions.pl` les valide.

Chaque assertion a un **identifiant** (un atome) ; ses qualificatifs (polarité, modalité, portée, énonciateur) s'y
rattachent. Les identifiants d'assertion sont : `E` d'une entité, `V` d'un événement, `A` d'un nom, d'une propriété ou
d'une relation. Tous sont uniques dans le document.

## Termes

| Terme | Sens |
|---|---|
| `texte(T)` | le texte source (une chaîne) ; les positions s'y rapportent |
| `doc(Langue, Genre)` | `Langue` : `fr`, `en` ; `Genre` : `titre`, `cartel`, `notice`, `description`, `savant`, `inconnu` |
| `passage(P, Debut, Fin)` | un passage : positions en caractères, `0 ≤ Debut < Fin ≤ longueur(T)` |
| `entite(E, Tete, P)` | un référent (figure, animal, objet, lieu, inscription…) ; `Tete` : le lemme de sa tête (`lion`, `saint`) |
| `nom(A, E, Nom, P)` | un nom propre donné au référent `E` (`'Jérôme'`, `'Goliath'`) |
| `propriete(A, E, Prop, P)` | une propriété du référent `E` (`couronne`, `agenouille`, `rouge`) |
| `nombre(E, N)` | le nombre du référent quand il est dit (entier ≥ 1) |
| `evenement(V, Predicat, P)` | une action ou une situation (`tuer`, `tenir`, `prier`) |
| `role(V, Role, E)` | le rôle de `E` dans `V` : `agent`, `patient`, `theme`, `instrument`, `destinataire`, `lieu`, `destination`, `source`, `accompagnement`, `beneficiaire`, `sujet` (les cinq derniers : diathèse des compléments, SPEC P3 v0.3, D-R1) ; actif et passif ramenés aux mêmes rôles |
| `complement(V, L, E)` | `E` est relié à l'événement `V` par la préposition `L`, que le lecteur ne range sous aucun rôle : `L` est un atome non vide, le lemme en minuscules (avec ses mots figés, joints par `_` : `because_of`), les contractions françaises ramenées à la préposition (`au`, `aux` → `à` ; `du`, `des` → `de`). Ni identifiant d'assertion, ni passage, ni qualificatif : il a l'état de son événement (docs/NOYAU.md, § 1) |
| `relation(A, E1, Rel, E2, P)` | relation orientée : `E1` est le sujet, `E2` l'objet (`tient`, `regarde`, `a_cote_de`, `sur`) |
| `polarite(A, Pol)` | `pos` (affirmé) ou `neg` (nié) |
| `modalite(A, Mod)` | `affirme`, `probable`, `possible`, `traditionnel` (« traditionnellement identifié »), `ancien` (« autrefois attribué »), `anterieur` (événement dit antérieur au moment figuré par la grammaire du texte : participe composé, plus-que-parfait, subordonnée d'antériorité ; ni affirmé au moment figuré, ni nié ; voir « L'antériorité » ci-dessous), `non_affirme` (mentionné sans être affirmé : l'objet d'un verbe nié, « il ne regarde pas le livre »), `titre` (dit seulement par le titre de l'œuvre : un indice, jamais une preuve) |
| `portee(A, Por)` | `represente` (ce que l'image montre), `oeuvre` (l'objet : technique, état, support), `autre_oeuvre`, `source` (un texte, un récit), `histoire` (provenance, attribution), `non_ancre` (le texte ne rattache pas l'énoncé à l'image : biographie, style, commentaire ; défaut hors des descriptions visuelles, REFONTE F1) |
| `enonciateur(A, Qui)` | `auteur` (l'auteur du texte) ou `cite(X)` (une autorité citée) |
| `alternative(G, [A1, A2, …])` | hypothèses mutuellement exclusives (au moins deux) |
| `coref(E1, E2)` | deux entités désignent le même référent |
| `distinct(E1, E2)` | le texte dit que deux entités désignent deux référents différents (« un autre homme », « l'un… l'autre ») ; sans elle, deux entités non coréférentes ont une identité inconnue (docs/NOYAU.md, § 1) |
| `incompris(P, Raison)` | passage non interprété ; `Raison` : un atome (`analyse_incertaine`, `hors_couverture`…) |
| `saillance(E, principal)` | le référent `E` est donné par le texte pour le sujet de l'image : complément d'un pont (« depicts X », « Portrait de X »), ou dans la première phrase figurée de la description (ancrage version 2, `mondes.pl`) ; les autres référents figurés sont des composants |

Sur le chemin du noyau (chantier R, `docs/CHANTIER_R.md`, §§ 4.1 et 4.2 ; protocole 1.5), deux mécanismes posent ces portées sans changer la forme des assertions :
l'**ancrage requis** (D0-b : pour les genres `cartel`, `notice`, `savant`, et `inconnu` en mode strict, une assertion garde `represente` seulement si le texte la
rattache à l'image, ancrage v2 de `mondes.pl`) et le **récit rapporté** (D-r : les assertions de la portée syntaxique d'un marqueur de la liste M,
`oedipamaas/socle/marqueurs_recit.pl`, prennent `portee(A, source)` et `enonciateur(A, cite(X))`, `cite(recit_non_nomme)` sans source nommée). Une assertion de portée
`source` n'appuie rien : `satisfaction:qualifie/5` n'accepte que `represente` (et `oeuvre` pour une œuvre).

Chaque identifiant d'assertion porte **exactement un** terme de chaque qualificatif : la lecture les écrit toujours,
il n'y a pas de valeur par défaut (une valeur implicite serait une décision cachée).

## Prémisse admissible

Une assertion `A` peut fonder un code **établi** si et seulement si :

- `polarite(A, pos)`, `modalite(A, affirme)`, `portee(A, represente)`, `enonciateur(A, auteur)` ;
- `A` n'appartient à aucune `alternative` ;
- pour un nom, une propriété ou une relation : chaque entité qu'elle concerne est elle-même admissible.

Une assertion `polarite(A, neg)` de portée `represente` peut **contredire** un candidat. Une **absence de mention** ne
contredit jamais rien. Les autres assertions ne servent qu'aux candidats.

## L'antériorité (`modalite anterieur`)

Décision de l'orchestrateur du 07/12 (règle R-ANT ; diagnostic : `LISEZMOI.md` et `DECISION_R_ANT.md` du dossier
`diagnostic_co022` des bancs de phase 1). Le lecteur (`interpretation.pl`, `modalise/5`, tous les genres, avec ou sans
`OEDIPAMAAS_REFONTE`) écrit `modalite(V, anterieur)` pour un événement dont le verbe T est un participe passé actif sous
une marque explicite (`having`, `had` ; `ayant`, l'infinitif passé « avoir dansé », `avait`, `eut`), un participe présent
sous « had been » (plus-que-parfait progressif, où « been » n'est pas un passif), ou le verbe d'une subordonnée introduite
par `after` / `après`, passif parfait compris (« after the nail had been drawn by N »), sauf un présent fini : lui-même
(« After X draws …, Y lowers … » reste présent) ou par un auxiliaire fini au présent autre que `have` / `avoir`
(« after she is dancing », « after the nail is drawn », « après que le clou est retiré »). Un verbe conjoint (`conj`) qui
n'a ni auxiliaire propre ni sujet propre, de même forme verbale et de même temps que sa tête, partage la marque de sa tête
(« having danced and sung », « après avoir dansé et chanté », « After N drew the nail and lowered the body ») ; un conjoint
qui a son sujet ou son auxiliaire est lu pour lui-même. Le parfait présent actif hors subordonnée `after`/`après`
(`has danced`, `a dansé`), tout passif parfait hors de ces subordonnées (`has been V-ed`, `a été V-é`, `ayant été V-é`),
« être » + participe, le participe présent, le présent et le futur ne sont pas marqués.

- Invariant : R-ANT ne crée aucun appui. Elle retire du moment figuré les appuis, positifs comme négatifs, des événements
  que le texte dit antérieurs, car le noyau ne compte un événement que si sa modalité est `affirme` (sans aucune
  modification du noyau). Le statut peut donc passer de `contradictoire` à un autre statut : « The woman, not having
  danced, dances » est `etablie` (ne pas avoir dansé avant ne contredit pas danser au moment figuré) ; « After the woman
  danced, she does not dance and she sings » est `ecartee` (la négation est celle du texte au moment figuré, non celle de
  la règle). L'ancien `contradictoire` confondait deux moments.
- Elle ne produit aucune négation : la polarité est celle du texte, aucune assertion négative n'est ajoutée ; sur un texte
  sans négation, le statut visé est `inconnue`, jamais `ecartee`.
- Elle ne se transmet pas aux dépendants du verbe (`modalite_jeton/3` ne la connaît pas ; advcl, obj, obl, xcomp, ccomp) ;
  la coordination ci-dessus n'est pas un héritage ; une modalité déjà autre qu'`affirme` (`possible`, `ancien`,
  `non_affirme`…) est conservée ; les entités et les noms gardent leurs qualificatifs ; un autre événement de même lemme,
  non marqué, reste présent. Une portée `histoire` posée par `mondes.pl` est conservée, les deux coexistent.
- Décidé (E7, option B) : le compilateur de requêtes (`requetes_iconclass.pl`, `raison/5`) écrit la raison
  `construction_modale(M)` pour toute modalité autre qu'`affirme` d'un libellé ; une définition dont un verbe est lui-même
  antérieur (« after having slain the dog ») est donc lue comme modale, sans exception pour `anterieur`. Son statut effectif
  est `non_prise_en_charge` (`requetes_iconclass.pl`, `statut`), et `codage` ne retient que les définitions `compilee` ou
  `partielle` : elle ne sert pas, ce qui est du côté sûr. Une condition `evenement` simple ne dit pas l'antériorité du
  libellé ; la perte de couverture est assumée, et la cible reste `ancrage/2`, qui rendra ces définitions exprimables.
- Valeur remplaçable plus tard, sans perte, par `ancrage(V, accompli)`.

## Validation

`assertions:valider(+Faits, -Erreurs)` rend la liste des erreurs (vide si tout va bien) :

- un seul `texte/1` et un seul `doc/2`, aux valeurs permises ;
- passages dans les bornes du texte, identifiants uniques ;
- toute référence (passage, entité, événement, assertion) existe (pour `complement(V, L, E)` : `E` est une entité,
  `V` un événement, `L` un atome non vide) ;
- chaque assertion a exactement un terme de chaque qualificatif, aux valeurs permises ;
- rôles et valeurs dans leurs domaines ; alternatives d'au moins deux assertions ; `coref` entre entités ;
- la strate des lectures Λ (ci-dessous) : sa forme est celle de `lectures:modele/2` (erreur `lectures(Forme)`), puis
  `lambda1(Site)` (dimension autre que `relation`), `lambda2(Site, Valeur)`, `lambda3(Fait)` et
  `lambda3(Site, Role)` (un fait et un seul par valeur `role(R)`), `lambda4(Site)` (deux compléments sur un site),
  `lambda5(…)` (exclusion de plusieurs sites, site ouvert sous condition), `complement_absent(Fait)` et
  `aucune_lecture_admissible(Site)`.

## La strate des lectures Λ (noyau 0.5)

Des termes de `lectures.pl`, qui ne portent en 0.5 que des faits `role_de_complement(V, L, E, R)` : dans cette lecture,
le participant E du complément (V, L, E) a le rôle R.

| Terme | Sens |
|---|---|
| `choix(S, relation, Valeurs)` | un site ; `S = site(Passage, Phrase, Rang)`, Rang le jeton « case » du complément ; `Valeurs` : des `role(R)` et éventuellement `bot` |
| `fait_en([S = role(R)], role_de_complement(V, L, E, R))` | un fait sous une valeur du site |
| `fait_en([], role_de_complement(V, L, E, R))` | un fait décidé sans choix |
| `exclu([S = role(R)], justif(Principe, Source, Provenance))` | aucune lecture admissible ne satisfait ce contexte |
| `prefere(C, J)`, `exclusion_non_attestee(C, J)` | un indice : aucun domaine n'en change |

La sémantique est celle de docs/NOYAU.md (§ 1, § 1.1, § 4.1). Le lecteur ne produit aucun Λ à ce jour (la diathèse
n'est pas écrite).

Une liste d'assertions invalide n'entre pas dans le raisonnement : le document reçoit une erreur structurée.
