# Vérification des références de `R4_architectures/PROPOSITIONS.md` (et de `R1B_ressources/ETUDE.md` pour celles qui reviennent)

Rôle : chercheur. Date de la vérification : 18/12/2026. Lecture seule sur le chantier. Requêtes extérieures : titres, auteurs
et énoncés seulement. Téléchargements de contrôle dans `/home/user/scratch/researcher_recits_references/` (extraits
Crossref, PDF CIDOC, extraits FrameNet, textes `pdftotext` sous `txt/`).

Légende : **exact** = référence et énoncé confirmés par une source primaire ou un registre ; **exact, réserve** = exact, avec
une précision à ajouter ; **inexact** ; **introuvable** ; **non vérifié** = je n'ai pas pu confirmer (jamais présumé exact).
Ce que dit la source, ce que j'en conclus et ce qui reste incertain sont séparés dans les commentaires.

## 1. Tableau

| # | Référence citée (où) | Référence exacte (vérifiée) | Énoncé attribué | Verdict | Commentaire |
|---|---|---|---|---|---|
| 1 | « Lifschitz et Turner, *Splitting a logic program*, ICLP 1994 » (PROPOSITIONS § 2.3, § 11 ; « de mémoire, non revérifiée ») | V. Lifschitz, H. Turner, « Splitting a Logic Program », in P. Van Hentenryck (éd.), *Proceedings of the 11th International Conference on Logic Programming* (ICLP'94, Santa Margherita Ligure, Italie, juin 1994), MIT Press, 1994, p. 23-37, ISBN 0-262-72022-1. Pas de DOI. Fiche BibTeX : https://bibtex.github.io/ICLP-1994-LifschitzT.html ; pages et éditeur confirmés par la bibliographie de Ben-Eliyahu-Zohary, arXiv:2109.08284 (réf. [14]) et par celle de arXiv:cs/0404051 | Si S (corps des règles de tête dans U inclus dans U, négation comprise), U est un ensemble de découpage ; « pour un programme stratifié, le modèle restreint à U est le modèle de la seule partie basse » ; donc `fig` et `sortie_fig` sont fonction de (D_fig, K) | **Référence exacte. Énoncé : exact pour la définition, exact sous réserve pour la conclusion, non applicable tel quel à Prolog/SLDNF** | Voir § 2. Le texte original n'est pas accessible ici : définitions et énoncé vérifiés dans deux articles qui les reprennent mot pour mot. |
| 2 | Non-interférence « NI » (§ 2.2) | Non citée dans PROPOSITIONS. Origine du terme : J. A. Goguen, J. Meseguer, « Security Policies and Security Models », *Proc. 1982 IEEE Symposium on Security and Privacy*, 1982, DOI 10.1109/SP.1982.10014 (titre, année, lieu confirmés par Crossref ; pages 11-20 de mémoire, Crossref donne « 11-11 »). Suite : « Unwinding and Inference Control », 1984, DOI 10.1109/SP.1984.10019. | NI définie par l'étude elle-même (égalité des sorties de figure quand on purge titre, sujet, N, T) | **Pas de référence à vérifier** ; définition propre | Rapprochement possible, pas nécessaire. La forme (invariance d'une sortie « basse » quand on retire les entrées « hautes ») est celle de Goguen-Meseguer pour des systèmes déterministes ; l'étude ne l'affirme pas. À citer si l'on veut un appui de nom, avec la restriction : le modèle de G-M est une machine à états, non un programme logique. |
| 3 | « Base de Belnap » (§ 0, § 1, § 2.3 ; `LANGAGE_REFERENCE`) | N. D. Belnap, « A Useful Four-Valued Logic », in J. M. Dunn, G. Epstein (éd.), *Modern Uses of Multiple-Valued Logic*, Reidel, 1977, p. 5-37, DOI 10.1007/978-94-010-1161-7_2 (Crossref) | Aucune citation dans PROPOSITIONS | non citée ; DOI ajouté pour mémoire | Le « plus petit point fixe d'une clôture monotone » (§ 2.3) est l'affirmation de l'étude sur son noyau, pas un énoncé de Belnap. |
| 4 | FrameNet 1.7, cadres `Attempt` et `Thwarting`, « CC BY 3.0 » (§ 6.5) | FrameNet Release 1.7 (C. F. Baker et al., ICSI, Berkeley, nov. 2016 ; copie locale `framenet_v17.zip`, 1 221 fichiers de cadres confirmés par `README.txt`). Cadres lus dans `frame/Attempt.xml` et `frame/Thwarting.xml`. Référence de fond : C. F. Baker, C. J. Fillmore, J. B. Lowe, « The Berkeley FrameNet Project », COLING-ACL 1998, DOI 10.3115/980845.980860 (Crossref) | Les cadres `Attempt` et `Thwarting` existent et portent le vocabulaire de la tentative et de l'empêchement | **exact, réserve** | `Attempt` : « An Agent attempts to achieve a Goal. The Outcome may also be mentioned explicitly. » (hérite de `Intentionally_act`). `Thwarting` : « a Preventing_cause interferes with the ability of a Protagonist to complete an intended Action » et, en toutes lettres, « it is necessary that the Protagonist is unable to successfully complete the Action » : `Thwarting` **implique** la non-accomplissement, `Attempt` ne l'implique pas (l'issue est facultative). Utile pour D3 (accomplissement). **Licence** : les notes de version 1.7 (`docs/GeneralReleaseNotes1.7.pdf`) disent « a Creative Commons Attribution-Only license », avec **obligation de citer FrameNet, son URL et une publication récente**. Le numéro « 3.0 Unported » ne vient que de `index.xml` de nltk_data (tiers) ; la version de la licence n'est pas confirmée par FrameNet. La note de nltk pour FrameNet **1.5** est différente (« non-commercial »), donc la licence a changé selon les versions : ne pas généraliser. À consigner dans le MANIFESTE : la mention d'attribution est obligatoire, pas seulement « sûre ». |
| 5 | Iconclass : commit `0595358b`, « licence L1, CC0 ou ODbL » ; libellés `71C131`, `71C13131`, `71C1314` ; notations `11I62`, `73D68`, `41D2651`, `92I7118` (§ 4, § 6, § 3) | Iconclass, dépôt de données `iconclass/data`, commit `0595358b0e6e1635f254124ca37db49091102614` (MANIFESTE local, 28/11/2026). Citation demandée par le dépôt : H. van de Waal, *Iconclass, an iconographic classification system*, complété et édité par L. D. Couprie, E. Tholen, G. Vellekoop, Amsterdam, 1972-1985 ; édition en ligne E. Posthumus, J. P. J. Brandhorst, 2024. https://iconclass.org/ | `71C131` = « le sacrifice d'Isaac (Genèse 22) » ; `71C13131` partie de `71C131` (la main de Dieu retient la main d'Abraham) ; `71C1314` = bélier sacrifié « instead of Isaac » | **exact** | Libellés relus dans `txt/en` et `txt/fr` : `71C131` « the sacrifice of Isaac (Genesis 22) » / « le sacrifice d'Isaac (Genèse 22) » ; `71C1312` « preparations for the sacrifice, e.g. Abraham binding Isaac » ; `71C1313` « Abraham picks up the knife to kill Isaac » ; `71C13131` « when Abraham has his hand raised to kill Isaac, God or the hand of God restrains Abraham's hand » ; `71C1314` « a ram caught in a thicket is sacrificed instead of Isaac ». `11I62` « male persons from the Old Testament (not in biblical context) » : la notation `11I62(ISAAC)` est donc bien une forme à nom `(...)` ; l'étude dit qu'elle « n'existe pas dans l'inventaire » (affirmation sur l'index du projet, que je n'ai pas contrôlée). `73D68`, `41D2651` (broderie), `92I7118` (attributs de Méduse) existent. **Licence** : le fichier `LICENSE` du dépôt est CC0 1.0 (confirmé en ligne) ; la page https://iconclass.org/help/license dit « made available under the Open Database License » (base) et « Database Contents License » (contenus) et ne mentionne pas CC0. Le litige L1 est réel et non tranché. |
| 6 | Wikidata : CC0, `P1256`, filtre `P31` (§ 4.5) | Wikidata, « Licensing » : « All structured data (i.e. the main, Property, Lexeme, and EntitySchema namespaces) is released into the public domain » (CC0) ; autres espaces de noms CC BY-SA 4.0. `P1256` = « Iconclass notation » : « Iconclass code that corresponds with an artistic theme or concept. For artworks, use P1257 (depicts Iconclass notation) ». | Les extraits SPARQL sont sous CC0 ; `P1256` donne les alias d'éléments « thème artistique »/« Bible story » | **exact** | Contrôle : `Q5007906` (« Binding of Isaac ») porte `P1256 = 71C1312` (phase « préparatifs », pas l'ombrelle `71C131`), `P5986 = 901000268`, trois valeurs de `P31` : cohérent avec ETUDE § 1. Réserve : CC0 couvre les données structurées, pas les pages de discussion/descriptions hors de ces espaces ; extraits à figer par `lastrevid` (déjà prévu). |
| 7 | Perseus, Ovide latin, « L5, BY-SA » (§ 6.5) | Perseus Digital Library, `PerseusDL/canonical-latinLit`, README : « Unless otherwise indicated, all contents of this repository are licensed under a Creative Commons Attribution-ShareAlike 4.0 International License » ; « You must offer Perseus any modifications you make » | CC BY-SA 4.0 | **exact, réserve** | La contrainte supplémentaire (« offrir à Perseus toute modification ») n'est pas dans PROPOSITIONS ni dans le tableau L5 d'ETUDE ; ETUDE signale « varying copyright status ». À reporter dans la décision LIC.Q*. |
| 8 | Theographic, « L8, BY-SA, non téléchargé » | R. Rouse, *Theographic Bible Metadata*, https://viz.bible/bible-data/ : « CC BY-SA 4.0 » ; 450 événements, 3 067 personnes et groupes, 1 274 lieux | CC BY-SA | **exact** | Confirmé (la mention « CC BY 4.0 » d'un résumé de moteur de recherche, relevée par ETUDE, est bien erronée). |
| 9 | Fordham, Légende dorée, « L6, non commercial » | Fordham University, Internet Medieval Source Book, *The Golden Legend (Caxton/Ellis, Temple Classics 1900)* : « Unless otherwise indicated the specific electronic form of the document is copyright » ; « Permission is granted for electronic copying, distribution in print form for educational purposes and personal use » ; « No permission is granted for commercial use ». © P. Halsall, sept. 2000. URL actuelle : https://sourcebooks.fordham.edu/basis/goldenlegend/GL-vol1-goldenlegend.asp (l'URL d'ETUDE `…web.fordham.edu/halsall/…` redirige, 301) | usage non commercial | **exact** | L'URL de la bibliographie d'ETUDE est périmée (redirection 301), le contenu est inchangé. |
| 10 | LSG 1910, KJV, Douay-Rheims, Coran Rodwell (§ 6.1, § 6.5) | LSG 1910 : eBible, « This Bible is in the Public Domain » ; KJV Cambridge Paragraph : eBible la dit domaine public, avec lettres patentes au Royaume-Uni (« Cambridge University Press, Oxford University Press, and Collins have the exclusive right to print » ; sans effet hors RU) ; Douay-Rheims : Project Gutenberg #1581, « Public domain in the USA » (MANIFESTE local, **non revérifié par moi**) ; Coran : Project Gutenberg #2800, trad. J. M. Rodwell, intr. G. Margoliouth (en-tête du fichier local), domaine public selon la source | LSG PD ; KJV « L4, Royaume-Uni » ; D-R « PD aux États-Unis, L7 » ; Rodwell « licence à vérifier » | **exact** (LSG, KJV), **non vérifié** (D-R, Rodwell au-delà de l'annonce de la source) | La mention « à vérifier » pour Rodwell est prudente et juste : l'annonce Gutenberg vaut pour les États-Unis ; l'en-tête du fichier précise qu'il faut vérifier la loi locale. |
| 11 | Getty IA exclue (L2), diaporama non distribuable (L9) | Reprise d'ETUDE (pages Getty lues le 17/12/2026) | — | **non revérifié** | Hors périmètre de cette vérification (pages non rouvertes) ; ETUDE marque ses propres sources `[vérifié : lu]`. |
| 12 | Gn 22,9 ; 22,10 ; 22,12-13 ; « au v. 19 » (§ 2.4 CM5, § 6.1) | LSG 1910, KJV (copies locales) | Gn 22,9 : Isaac lié ; 22,10 : Abraham prend le couteau ; 22,12-13 : l'ange interdit le geste, un bélier est offert « à la place » de son fils ; 22,19 : retour vers les serviteurs | **exact** (de mémoire du texte, concordant avec les libellés Iconclass 71C1312/1313/131x/1314) | Je n'ai pas relu les versets dans les fichiers locaux ; vérification par recoupement avec Iconclass seulement. À marquer « non relu » si l'on veut une citation stricte. |
| 13 | (ETUDE) CIDOC CRM 7.1.3 : `P67`, `P129`, `P62`, `P138` ; « 7.1.3 officielle ISO, 7.2.4 à 7.4 Draft » ; CC BY 4.0 | CIDOC CRM SIG, *Definition of the CIDOC Conceptual Reference Model, version 7.1.3*, février 2024, CC BY 4.0 ; https://cidoc-crm.org/sites/default/files/cidoc_crm_version_7.1.3.pdf (PDF de 234 p. relu) | `P129 is about` et `P138 represents` sont sous-propriétés de `P67 refers to` ; `P129` = sujet principal ; `P62`/`P138` = figuration | **exact** | Texte du PDF : `P129` domaine E89, portée E1, « Subproperty of P67 » ; « it describes the primary subject or subjects of an instance of E89 Propositional Object ». `P62` (E24 → E1) : « intentionally shows, through its optical qualities or form, a representation of the entity depicted » ; raccourci du chemin `P65 shows visual item` / E36 / `P138` ; `P62.1 mode of depiction`. `P138` (E36 → E1), sous-propriété de `P67`, `P138.1 mode of representation`. Page des versions : 7.1.3 = « Official (ISO Correspondence) », 7.2.4 (fév. 2024) à 7.4 (août 2026) = Draft. Réserve : ETUDE écrit que `P62` « reste extensionnel » ; le CRM ne le dit pas, c'est l'analyse d'ETUDE (la note exclut les inscriptions et tout encodage d'information, ce qui va dans son sens). Non cité dans PROPOSITIONS. |
| 14 | (ETUDE) NOnt | C. Meghini, V. Bartalesi, D. Metilli, « Representing narratives in digital libraries: The narrative ontology », *Semantic Web* 12(2), 2021, p. 241-264, DOI 10.3233/SW-200421 | Chaque récit est une base de connaissances séparée | **exact** (référence ; le citation de la thèse n'a pas été rouverte) | Crossref : volume 12, p. 241-264, publié en ligne le 26/01/2021 ; le numéro 2 n'est pas porté par Crossref. Non cité dans PROPOSITIONS. |
| 15 | (ETUDE) Kowalski et Sergot (1986) | R. Kowalski, M. Sergot, « A logic-based calculus of events », *New Generation Computing* 4(1), 1986, p. 67-95, DOI 10.1007/BF03037383 | « Le calcul des événements, abductif, … » ; négation par l'échec = clôture | **exact** pour la référence ; **inexact** pour « abductif » | Crossref lève la réserve d'ETUDE (« volume et pages non vérifiés ») : vol. 4, n° 1, p. 67-95. Le calcul de 1986 est un programme de Horn avec négation par l'échec (déductif) ; l'usage abductif est postérieur (Eshghi 1988 ; Shanahan 1989, références que je n'ai pas vérifiées). |
| 16 | (ETUDE) Drammar, SEM, Gelfond/Lifschitz | Lombardo, Damiano, Pizzo, ISWC 2018, LNCS, p. 103-118, DOI 10.1007/978-3-030-00668-6_7 ; van Hage, Malaisé, Segers, Hollink, Schreiber, *J. Web Semantics* 9(2), 2011, p. 128-136, DOI 10.1016/j.websem.2011.03.003 | — | **exact** (Crossref : titres, auteurs, pages, année) | SEM : Crossref donne volume 9, p. 128-136, 2011 ; le numéro 2 n'a pas été contrôlé. |

Références citées par l'étude **sans** source nommée dans PROPOSITIONS (pas de verdict possible) : « F3 », « précision 0,008 / 0,031 / 0 »,
« rappel 0,485/0,897 », « 87 % de faux » : chiffres internes (`docs/mesures/F3.md`, `DESAVEUGLEMENT`), hors périmètre.
Les mentions « Wikidata → P1256 » et « 5 libellés désignent 70 éléments » sont des mesures internes (R1B), non vérifiables sur le Web.

## 2. Le théorème de découpage (splitting set), pour le § 2.3

### 2.1 Ce que dit la source

Sources lues : (a) la bibliographie ci-dessus ; (b) R. Ben-Eliyahu-Zohary, « How to Split a Logic Program », arXiv:2109.08284,
§ 2.3, définitions 2.5 et théorème 2.6, « adopted from [14] » (= Lifschitz-Turner 1994) ; (c) l'annexe B de l'article
arXiv:cs/0404051 (« Knowledge and the Action Description Language A ^K »), qui reprend les définitions B.1 à B.4 avec la
mention « (Lifschitz & Turner, 1994) ». **Je n'ai pas lu l'article de 1994 lui-même** (pas d'accès libre) ; les énoncés ci-dessous
sont ceux que ces deux articles lui attribuent et qui concordent entre eux.

**Programmes visés.** Programmes logiques étendus et disjonctifs au sens de Gelfond et Lifschitz : règles
`L1 or … or Lq ← Lq+1, …, Lm, not Lm+1, …, not Ln`, où les `Li` sont des littéraux (atome ou `¬atome`, négation classique) ; ensembles de
règles **propositionnelles** (un programme à variables est remplacé par ses instances closes). Les programmes normaux
(une tête, négation par défaut seule) en sont un cas particulier.

**Sémantique.** Les *ensembles réponses* (answer sets) de Gelfond-Lifschitz 1991 (Gelfond, Lifschitz, « Classical negation in logic programs
and disjunctive databases », *New Generation Computing* 9, p. 365-385, DOI 10.1007/BF03037169, vérifié Crossref), qui
généralisent les modèles stables de 1988. Pour un programme normal : les modèles stables.

**Définitions** (annexe B de cs/0404051, définitions B.1-B.3 ; § 2.3 de 2109.08284) :

- *Ensemble de découpage* : un ensemble U de littéraux tel que, pour toute règle r de Π, `tête(r) ∩ U ≠ ∅ ⇒ lit(r) ⊆ U`, où `lit(r)` = tête, corps
  positif et corps négatif (les atomes sous `not` comptent).
- *Partie basse* `b_U(Π)` = les règles r telles que `lit(r) ⊆ U`. *Partie haute* = Π − b_U(Π).
- *Évaluation partielle* `e_U(Π, X)` : pour chaque règle dont `pos(r) ∩ U ⊆ X` et `neg(r) ∩ U ∩ X = ∅`, la règle
  où l'on supprime les littéraux de U.
- *Solution* de Π relativement à U : un couple (X, Y) où X est un ensemble réponse de `b_U(Π)`, Y un ensemble réponse de
  `e_U(Π − b_U(Π), X)`, et X ∪ Y consistant.

**Théorème (Splitting Set Theorem).** Soit U un ensemble de découpage de Π. Un ensemble de littéraux A est un ensemble réponse
consistant de Π **si et seulement si** A = X ∪ Y pour une solution (X, Y) de Π relativement à U.
(Forme de 2109.08284 pour les programmes normaux : S est un modèle stable de P ssi S = X ∪ Y, X modèle stable de `b_U(P)`, Y modèle stable de
`Reduce(P, X, U − X)`.)

**Conséquence directe.** Les têtes des règles de la partie haute sont hors de U ; donc pour tout ensemble réponse A de Π,
`A ∩ U = X` est un ensemble réponse de `b_U(Π)`. La conclusion est une **inclusion de A ∩ U dans les ensembles réponses de la partie basse**,
pas « A ∩ U ne dépend que de la partie basse » au sens fonctionnel, tant qu'il peut y avoir plusieurs ensembles réponses ou aucun.

### 2.2 Ce que l'étude en dit, et ce qui est exact

| énoncé du § 2.3 | verdict |
|---|---|
| « Si S tient (toute règle dont la tête est dans U a son corps, littéraux négatifs compris, dans U), U est un ensemble de découpage au sens de Lifschitz et Turner » | **Exact**, au passage près de l'« ensemble de prédicats » à l'« ensemble de littéraux clos » : S est la condition de la définition B.1, relevée du niveau des atomes clos à celui des prédicats (si tous les atomes d'un prédicat sont dans U, la condition sur les prédicats entraîne la condition sur les instances closes, à domaine de constantes identique ; voir 2.3 point g). |
| « Pour un programme stratifié, le modèle restreint à U est alors le modèle de la seule partie basse b_U(P) » | **Exact comme corollaire, mais le théorème n'est pas ce qui l'établit seul.** Un programme normal stratifié a un unique modèle stable, qui est son modèle parfait (Apt, Blair, Walker, « Towards a theory of declarative knowledge », in J. Minker (éd.), *Foundations of Deductive Databases and Logic Programming*, Morgan Kaufmann, 1988, p. 89-148 ; pages de mémoire, non vérifiées ; unicité du modèle stable des programmes stratifiés : Gelfond-Lifschitz 1988, non reverifié ici). Alors l'unique ensemble réponse A de Π vérifie `A ∩ U = X`, l'unique ensemble réponse de `b_U(Π)` (sous-programme d'un programme stratifié, donc stratifié). La stratification n'est pas une hypothèse du théorème : elle sert à obtenir **l'unicité** et **l'existence**. Sans elle (ou en présence de contraintes d'intégrité `← corps`, qui sont dans la partie haute), la partie haute peut ne pas avoir d'ensemble réponse et faire disparaître tous les modèles, y compris leur partie basse. |
| « Les faits de `fig` et de `sortie_fig` sont donc fonction de (D_fig, K) seuls, ce qui donne NI » | **Vrai pour le programme logique idéalisé, sous modèle stable/parfait. Non démontré pour le code.** Le théorème parle d'un ensemble de règles et d'une sémantique déclarative. Il ne dit rien d'un moteur Prolog. |
| « le noyau calcule la base de Belnap comme plus petit point fixe d'une clôture monotone… S suffit, sous trois conditions d'implémentation, que le contrôle statique seul ne voit pas » | **Plausible mais hors théorème** : S1 à S3 sont des conditions ajoutées par l'étude, justement parce que le théorème ne couvre pas les procédures qui lisent la base (statuts, preuves, certification) ni le temps. L'étude le reconnaît (§ 11). |

### 2.3 S'applique-t-il à un programme Prolog avec négation par l'échec évaluée par SLDNF ?

**Non, pas directement.** Il manque cinq choses. Elles sont énoncées de la plus importante à la moins importante.

1. **Autre sémantique.** Le théorème vaut pour les ensembles réponses (modèles stables). SLDNF est une procédure de preuve dont la
   correction se démontre par rapport à la **complétion de Clark** (K. L. Clark, « Negation as failure », in H. Gallaire, J. Minker (éd.),
   *Logic and Data Bases*, Plenum, 1978, p. 293-322 : de mémoire, non vérifié) et, pour les programmes stratifiés, au modèle parfait ;
   la complétude ne vaut que pour des classes restreintes (programmes « allowed », sans bouclage ; Cavedon et Lloyd 1989, *J. Logic Programming* 7(3), p. 177-191,
   DOI 10.1016/0743-1066(89)90020-4, vérifié Crossref ; Kunen 1989, *ibid.* 7(3), p. 231-245, DOI 10.1016/0743-1066(89)90022-8, vérifié ; synthèse :
   K. R. Apt, R. N. Bol, « Logic programming and negation: A survey », *J. Logic Programming* 19-20, 1994, p. 9-71, DOI 10.1016/0743-1066(94)90024-8, vérifié Crossref, **non relu pour les énoncés précis**).
   Le pont « SLDNF = modèle stable » n'est donc pas donné par Lifschitz-Turner. Il faut le démontrer (ou le citer avec ses hypothèses) pour le fragment
   que le moteur exécute : programme stratifié et « allowed » (aucune négation d'un but non clos), terminaison, pas de bouclage. Aucun de ces points n'est établi dans l'étude.
2. **Les prédicats non logiques du code réel.** Prolog (SWI) a l'ordre des clauses, la coupure, `findall/setof`, `assert/retract`, variables globales,
   tabulation, limites de temps et d'inférences. Le théorème suppose un ensemble de règles sans ordre ni état. Dans le code lu
   (worktree `oedipamaas-r3-wt`, comptage de lignes, **pas un audit**) : `satisfaction.pl` (1 588 lignes) contient 19 `assert*`, 15 `retract*`,
   3 `call_with_time_limit/depth_limit`, 39 `\+` et un `:- table atteignables/4` ; `oedipamaas.pl` (1 409 lignes) 22 `nb_setval/b_setval`,
   3 limites de temps, 16 `\+`. L'étude suppose un « programme stratifié sur U » ; **le code réel n'en est pas un** au sens du théorème, et le contrôle
   statique est écrit à la main sur un graphe abstrait (§ 11).
3. **Il y a un argument plus simple et mieux adapté qui évite le théorème.** Pour SLDNF (comme pour SLD), une dérivation d'un but G
   n'utilise que les clauses des prédicats **accessibles dans le graphe d'appel statique** depuis G. Si l'ensemble U est clos par accessibilité
   (c'est exactement la condition S, lue comme « les corps des clauses de U n'appellent que U »), alors les réponses (et leur ordre), les échecs, la
   non-terminaison et les exceptions d'un but sur U sont **identiques** pour deux programmes qui ne diffèrent que hors U. C'est une propriété syntaxique de
   pertinence, démontrable par récurrence sur la dérivation, qui ne demande ni stratification ni modèle stable. Elle est suffisante pour NI sur les *faits*,
   et elle est le bon énoncé pour du Prolog. Elle tombe dès que l'une des conditions du point 4 est violée. **Je n'ai pas de référence à citer pour ce lemme** (énoncé standard, mais je
   n'ai pas trouvé la phrase exacte dans une source relue ici) : à présenter comme lemme à prouver, non comme citation.
4. **Conditions d'implémentation qui font tomber l'argument de pertinence, que le contrôle statique actuel ne voit pas** :
   (a) `assert/retract` ou variable globale (`nb_setval`, drapeaux) écrits hors de U et lus par U, ou l'inverse ;
   (b) appels méta (`call/N`, `=..`, `findall` sur un but construit à l'exécution, `clause/2`, `current_predicate`) : le graphe d'appel statique est incomplet ;
   (c) prédicats importés par défaut du module `user` (un nom non défini dans U est résolu ailleurs : « prédicat inconnu » ≠ « absent de U ») ;
   (d) tabulation (tables partagées, incrémentales) : l'état est global même si son contenu ne dépend que de U ;
   (e) limites de temps, d'inférences, de mémoire (c'est la condition S3 de l'étude, justement : le théorème ne dit rien du temps) ;
   (f) déclarations globales (`op/3`, drapeaux comme `double_quotes`, `term_expansion/goal_expansion`, `multifile`/`discontiguous`) ;
   (g) domaine : en modèles stables, le calcul d'un programme à variables dépend de l'univers de Herbrand, donc des constantes de **tout** le programme ; une règle non sûre en U
   (négation d'un atome non lié par un littéral positif) change de sens quand N ajoute des constantes. En SLDNF, une telle règle fait « flotter » la négation.
   (h) l'absence de test d'occurrence (`occurs_check`) rend la correction par rapport à la sémantique logique fausse en général ; à écarter par un drapeau ou à documenter.
5. **La sortie à protéger n'est pas seulement l'ensemble des faits de U.** NI (§ 2.2) porte sur « codes, statuts, preuves, certification, hypothèses, complétude, échéance, budget ». Les statuts et les preuves sont calculés par des procédures qui
   lisent la base ; le théorème ne les couvre que si la procédure *est* un programme sur U, ce qui est l'objet de la condition S1 à S3 et de l'expérience X0. Autrement dit : S1 à S3 ne sont pas des détails, ils portent
   l'essentiel de la preuve.

### 2.4 Ce que je recommande de modifier dans le texte (propositions, sans trancher)

Ces points sont des constats, non des décisions ; la rédaction relève de l'auteur de l'étude.

1. Remplacer « référence de mémoire, non revérifiée » par la référence complète du § 1 ligne 1, avec la précision « programmes étendus disjonctifs ; ensembles réponses ; programmes
   propositionnels ».
2. Séparer deux énoncés : (i) *théorème de découpage*, qui justifie la **spécification** (le programme idéalisé, sémantique stable/parfaite) ; (ii) un **lemme de pertinence SLDNF**
   (point 3 ci-dessus), à prouver ou à citer, qui justifie le **code**. Dire explicitement que (i) n'implique pas (ii).
3. Remplacer « pour un programme stratifié, le modèle restreint à U est le modèle de b_U(P) » par « tout ensemble réponse de P restreint à U est un ensemble réponse de b_U(P) ;
   si P est stratifié, il est unique » (énoncé exact), ou citer le modèle parfait (Apt-Blair-Walker).
4. Ajouter à S1-S3 les conditions : S4 (pas d'état global partagé : `assert`, `retract`, variables globales, tabulation) ; S5 (graphe d'appel extrait du code par un outil, par exemple `library(prolog_xref)` de SWI-Prolog,
   avec les déclarations `meta_predicate`, et liste des appels non résolus signalés, non ignorés) ; S6 (pas de règle non sûre dans U).
5. Garder X0 (test dynamique différentiel) comme critère qui fait foi : c'est la seule vérification qui porte sur le code réel. La preuve par théorème ne la remplace pas.
6. Ne pas écrire « théorème de Lifschitz et Turner » à la place de « résultat de Lifschitz et Turner (1994), repris par Ben-Eliyahu-Zohary… » tant que l'article d'origine n'est pas relu : l'énoncé exact (hypothèses sur l'infini, règles sans tête, séquences transfinies) y figure.

### 2.5 Ce qui reste incertain

- L'article de 1994 n'a pas été lu. Le cas de programmes infinis (le papier traite aussi des suites de découpage transfinies d'après cs/0404051) et la forme exacte des hypothèses de consistance ne sont pas relus.
- Les théorèmes de correction/complétude de SLDNF que je cite (Clark 1978 ; Cavedon-Lloyd 1989 ; Kunen 1989 ; Apt-Bol 1994) sont des références existantes (vérifiées au niveau bibliographique pour Cavedon-Lloyd, Kunen, Apt-Bol) ; leurs énoncés précis n'ont pas été relus ici.
- Mon comptage dans `satisfaction.pl` et `oedipamaas.pl` est un `grep` de lignes, pas une analyse du graphe d'appel : il ne dit pas lesquelles de ces constructions touchent U.

## 3. Références introuvables, inexactes ou mal attribuées (récapitulatif)

- **Introuvable** : aucune.
- **Inexacte ou à corriger** :
  1. PROPOSITIONS § 2.3 : « modèle restreint à U = modèle de b_U(P) » : exact seulement pour un programme normal stratifié et pour la sémantique stable/parfaite ; inapplicable tel quel à SLDNF (§ 2.2-2.3).
  2. FrameNet : « CC BY 3.0 » n'est pas établi par FrameNet (« Attribution-Only », version non précisée dans les notes 1.7) ; obligation de mention explicite à noter (ligne 4).
  3. ETUDE § 3.7 : le calcul des événements de Kowalski-Sergot 1986 est déductif, non « abductif » (ligne 15). Les « volume et pages non vérifiés » de ce même article sont maintenant vérifiés.
  4. ETUDE, bibliographie : l'URL Fordham est redirigée (301) vers `sourcebooks.fordham.edu/basis/…` (ligne 9).
  5. Perseus : contrainte « offrir à Perseus toute modification » absente de L5 (ligne 7).
- **Non vérifié** : Douay-Rheims hors annonce Gutenberg ; Getty IA/diaporama ; versets de Genèse relus seulement par recoupement avec Iconclass ; Apt-Blair-Walker, Clark, Gelfond-Lifschitz 1988 (références de mémoire, marquées comme telles) ; pages exactes de Goguen-Meseguer (11-20 de mémoire).
- **Rien de dit sur le projet ni sur sa propriétaire dans les requêtes** : les recherches portaient sur des titres d'articles, des noms d'auteurs et des énoncés de théorèmes.

Fichiers intermédiaires : `/home/user/scratch/researcher_recits_references/txt/` (textes extraits des PDF), `/home/user/scratch/researcher_recits_references/fn_extract/` (extraits FrameNet 1.7), `/home/user/scratch/researcher_recits_references/tools/cr.py` (requêtes Crossref, `python3 -I`).
