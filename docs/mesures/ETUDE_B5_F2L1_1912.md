# Étude : la limite de B5, le contre-exemple F2-L1 et les conclusions que renforce un alias réfuté (19/12)

Rôle : `formal-architect`. Statut : **étude** ; rien n'est décidé, rien n'est implémenté dans le dépôt. Aucun fichier du dépôt
(`/home/user/oedipamaas`) ni du worktree de la PR #61 (`/home/user/wt-pr61`, HEAD `b3ab56f`, lu seulement) n'a été modifié ; aucun commit.
Brouillon : l’archive `donnees/banc-graphes`, `etudes_1912/b5_f2l1/` (scripts, sorties, `SHA256SUMS`).

## Résumé

1. **Caractérisation (INC-5).** Ajouter des alias non certains réfutés renforce une combinaison sans hypothèse au titre d'INC-5 **si et seulement si** un groupe
   INC-5 de la preuve n'est relié, au sens de B5, que par des couples (I, J) reliés dans K, non reliés dans K⁻, et non certainement distincts (P2). Il faut alors
   un nœud intermédiaire : au moins trois classes d'alias certains sur le chemin. Un conflit direct isolé ne le fait jamais (F2-P1 (iv) est confirmée). Témoin minimal : 3 identifiants (`l1_trois`).
2. **Mécanisme non déclaré (INC-6).** Un alias réfuté peut aussi **débloquer INC-6** (P3), même par un **conflit direct isolé** (`inc6_direct`). Noyau,
   interpréteur de référence, vérificateur et O1 rendent tous `etablie` sous K et `non_certifiee` sous K⁻. **F2-P1 (i) et (ii) sont donc réfutées** : escalade, § 8.
3. **Sûreté.** S-1 n'est **pas** violé. Toute combinaison sans hypothèse est S-vraie sous Π_tous dans le fragment, quoi que disent INC-1 à INC-6 (P6). INC-5 et INC-6
   sont des gardes de prudence (appui d'identité, non-vacuité), pas des conditions de S-1. Le « 162/162 sans violation S-1 » est donc un théorème, pas un hasard. Dans les 162 cas,
   la valeur de Belnap et la robustesse sont identiques sous K et K⁻ (mêmes mondes, `vraie` même sous Π_∅) ; seule la certification change.
4. **Mais** `inc6_direct` certifie `etablie`, sans hypothèse, une conclusion **vide** (Adm_{Π_tous} = ∅, O2). C'est exactement ce qu'INC-6 étendue devait empêcher.
5. **Critère pour la sortie (C_E).** Une preuve `etablie` est marquée si sa combinaison satisfait INC-5 et INC-6 sous K et viole l'une d'elles sous K⁻. Le calcul est décidable et polynomial.
   Il ne lit que preuve/6 et les primitives de K. Ni noyau, ni vérificateur, ni oracle, ni interpréteur de référence ne sont modifiés.
6. **Vérification.** Sur les 3 000 instances F8 `complet` régénérées (SHA-256 identiques au manifeste du 17/12), C_E marque **exactement** les 162 : 162/162, Wilson
   [97,7 ; 100]. Il ne marque à tort aucune des 478 autres `etablie` (0/478, [0 ; 0,8]), dont 223 ont pourtant une arête réfutée dans K. Le vérificateur, rejoué sous K⁻, rejette les mêmes 162 preuves.
7. **Lecture exacte.** C_X (une seule preuve, exacte, de coût O(2^k(V+E)) avec k le nombre de couples interdits de la composante) attrape en plus la limite du nœud intermédiaire *sans*
   arête réfutée (`chemin_sans_arete`, où K = K⁻). C_C (composante contaminée) est polynomial mais sur-approxime (`cc_sur_approx`).
8. **Rappel.** Les taux synthétiques n'ont **aucune valeur de population** : les 162 cas sont 100 % de la variante `chemin/inc5` du générateur, par construction.
9. **Recommandation.** Garder le noyau et B5 (F-0). Marquer `exploitable: false` dans la sortie les codes `etabli` dont toute preuve satisfait C_E (application de la
   règle de fiabilité de Q-A2), le mettre en place **avec Q-A1 (a)** (avant cela, aucun K compilé n'a d'alias non certain). Mesurer C_E et C_X sur le K de la campagne B avant tout changement de K (F-2 (a)).
10. Questions pour la propriétaire : QB5-1 et QB5-2 (§ 7). Escalade à l'orchestrateur : F2-P1 réfutée, et le déblocage d'INC-6 à ajouter aux limites déclarées (§ 8).

---

## 0. Cadre, sources, séparations

**Demande (19/12, propriétaire), citée.** « Examiner séparément le contre-exemple F2-L1 et les limites de B5, notamment les cas où une conclusion devient
inconditionnelle malgré l'introduction d'un alias réfuté. » Règles du même jour qui s'appliquent ici :
- Q-A2 (a) : « une conclusion devenue plus forte uniquement par masquage d'une information incertaine pertinente ne doit pas être considérée comme fiable
  pour l'entraînement sans vérification complémentaire » ;
- Q-A4 (a) : « toute conclusion dépendant d'une clôture postulée doit rester accessible, mais être inexploitable pour la production de données
  d'entraînement fiables » ;
- « ne pas ouvrir de nouveaux chantiers théoriques sans limitation démontrée ni objectif empirique mesurable ».

Registre : F-0 (B5 ratifiée « sous réserve de conserver explicitement [ses] limites »), F-2 (a) (le conflit reste dans K ; mesurer avant de modifier les
invariants de K), F-3 (a) (INC-6 maintenue).

**Lu.** `SPEC_CAMPAGNE_A.md` (§ 0, 1, 2.0 à 2.3, 8) ; `essais/` (essai_b5_limite.py, essai_b5_limite_noyau.pl, sorties.txt) ; `RESULTATS.md` (§ 2, 5, 6) et
`outils/` (agreger.py, mesure_o1.py, obs_noyau.pl) de la mesure du 17/12 ; dans le worktree : `docs/NOYAU_0_4.md` (arbitrages de la tranche 2 et § 6), `docs/REGISTRE_DECISIONS.md`
(F-0 à F-3), `oedipamaas/socle/satisfaction.pl` (`lies_inc5/3`, `inc5_violee/3`, `inc5_appuis_violee/3`, `inc6_violee/5`, `certainement_distincts/4`, `inc4_violee/5`),
`oedipamaas/socle/verificateur.pl` (V6 : `inc5/3`, `inc6/3`), `oedipamaas/socle/sortie_noyau.pl` (en-tête, `codes_vers_json/5`, `exploitabilite/9`),
`tests/oracle/oracle_monde_t2.py` (O2 : `evaluer_instance`, `aretes_refutees`, `k_moins`), `tests/oracle/oracle_noyau_04.py` (O1, entrées seulement),
`tests/plunit/campagne_a/ksa_gen.pl` (générateur F8), `ksa_mk.pl` (MK6, MK7), `tests/plunit/donnees_campagne_a/` (LISEZMOI, FORMAT_EXPORT).
Rien de la liste interdite du § 3 de `ORGANISATION_AGENTS.md` n'a été ouvert. Les sorties brutes ont été lues par extraction ciblée (la liste des 162 instances),
jamais en masse.

**Trois séparations tenues.** (1) La valeur de Belnap d'un atome dans une interprétation, la robustesse sur les mondes admissibles (S-vraie, § 2.0 de la
campagne) et le statut de certification. (2) La validité d'une dérivation positive et celle de sa certification (INC-1 à INC-6). (3) Les appuis positifs et
négatifs. Tout ce qui suit porte sur la **certification** : on verra que, dans les cas étudiés, les appuis et la robustesse sont identiques sous K et K⁻.

## 1. Définitions

On fixe un K valide (INV-K5, INV-X1), en mode `complet`, un graphe G du fragment (§ 2.0 de la campagne), LT, LQ.
- **cl(I)** : la classe d'alias certains de I (fondement `attestee` ou `postulat`, Π_tous). **cd(I, J)** : un `distincts` certain relie cl(I) et cl(J)
  (`certainement_distincts/4`). Par INV-K5, aucun alias certain ne relie deux classes cd.
- **G(K)** : le graphe d'alias quelconques (tous les `alias/2` visibles) ; I ~_K J : I et J sont dans la même composante de G(K).
- **Arête réfutée** : un alias non certain (U, V) avec cd(U, V) (§ 2.0). **K⁻** : K privé de ses arêtes réfutées ; K et K⁻ ont les mêmes mondes admissibles
  (une arête réfutée est fausse dans tout monde de Adm_{Π_tous}, et un fait non certain ne contraint rien).
- **Liaison B5** (`lies_inc5/3`) : I ≈_K J ⇔ I ~_K J et non cd(I, J).
- **Liaison exacte** : I ≈^x_K J ⇔ il existe un chemin de G(K) de I à J dont la promotion (tenir ses alias pour certains) laisse K conforme à INV-K5. De façon équivalente,
  il existe un chemin dans le graphe des classes qui ne passe jamais par les deux classes d'un couple cd.
- **CSH** : une combinaison sans hypothèse (chaque appui de nom est R1 sous une clôture certaine de (LT, C), à chaînes entièrement certaines ; chaque contrainte a une
  valeur sans hypothèse). Une CSH **valide** satisfait INC-1 à INC-6. Le statut `etablie` est celui d'une CSH valide rendue en premier (au premier parcours : F-26).
- **Groupe INC-5** d'une combinaison : deux appuis de nom d'une même classe R, de candidats D1, D2 non vides (Ret, § 6). Pour une CSH, D = Dom(LT, C), sous K comme sous K⁻
  (R1 exige une chaîne certaine pour chaque individu de Dom, et une chaîne certaine n'emprunte aucun alias non certain).
- **Plus fort** : l'ordre des statuts de la mesure (`etablie` > `etablie_sous_hypotheses` > autre).
- **Critères sur une preuve p** (prototype `critere_b5.pl`) :
  - **C_E** (par arête) : la combinaison de p satisfait INC-5 et INC-6 sous K, et viole INC-5 ou INC-6 sous K⁻ ;
  - **C_X** (exact, INC-5) : un groupe INC-5 de p est relié au sens B5 sous K, et aucun de ses couples n'est relié au sens exact ;
  - **C_C** (par composante, INC-5) : un groupe INC-5 de p n'est relié au sens B5 que par des couples dont la composante de G(K) contient deux classes cd.

## 2. Propositions et preuves

Les preuves marquées *esquisse* sont des arguments complets dans leur structure mais non formalisés ligne à ligne ; chacune est confrontée aux exécutions du § 3.

**P1 (localisation).** Soit c une CSH valide sous K. Alors, sous K⁻, c a les mêmes liens et les mêmes valeurs de contraintes, elle satisfait INC-1 à INC-4, et elle n'est
invalide sous K⁻ que si elle y viole INC-5 ou INC-6.
*Esquisse.* Les liens R1 sans hypothèse ne citent que des faits certains : ils sont les mêmes sous K⁻. Sans hypothèse, INC-1 ne dépend pas de K, et INC-3 et INC-4 ne
se déclenchent pas (`inc4_violee/5` exige P ≠ []). Les lectures par alias quelconques ne regardent que la connexité de G, plus faible sous K⁻ : négation possible,
D26 de la distinction documentaire, « par la clé » exclu. Sous K⁻, elles retirent donc moins : une valeur sans hypothèse sous K le reste sous K⁻. Restent INC-5
(connexité B5) et INC-6 (composantes), qui ne sont pas monotones dans ce sens. □

**P2 (INC-5 : condition nécessaire et suffisante).** Pour un couple de candidats : I ≈_K J et non I ≈_{K⁻} J ⇔ I ~_K J, non I ~_{K⁻} J et non cd(I, J).
Pour un groupe (D1, D2), INC-5 est satisfaite sous K et violée sous K⁻ si et seulement si (a) un couple de D1 × D2 vérifie la condition précédente, et (b) aucun couple
de D1 × D2 n'est relié au sens B5 sous K⁻.
*Preuve.* cd ne dépend que des alias certains et des `distincts` certains, communs à K et K⁻ ; ≈ n'a donc que la connexité pour composante variable. □
**Corollaires.**
- (i) Tout chemin de G(K) qui relie un tel couple emprunte une arête réfutée (U, V). Comme non cd(I, J), on n'a pas à la fois cl(U), cl(V) = cl(I), cl(J) : le
  chemin traverse **au moins trois classes**. C'est le « nœud intermédiaire » de F-0. Un conflit **direct isolé** n'y suffit jamais : (U, V) n'y relie que cl(U) et cl(V), qui sont cd. F2-P1 (iv) est confirmée.
- (ii) Un conflit direct **non isolé** y suffit, avec la condition de P2. Témoin minimal : 3 identifiants, `l1_trois` (i_x ~ i_m ~ i_y non certains, `distincts(i_x, i_m)`).
  L'arête réfutée y est en tête de chemin. F2-L1, à 4 identifiants, place l'arête au milieu.
- (iii) Dans ces couples, la liaison exacte est fausse : tout chemin promu contient (U, V), qui sont cd. Donc C_E^{INC-5} ⊆ C_X.

**P3 (INC-6 : déblocage par un alias réfuté).** Si INC-6 est violée sous K⁻ et satisfaite sous K pour une paire (A, B), alors il existe une classe, disons A, et une
composante W de G(K) distincte de celle qui contient Comp_{K⁻}(A) ∪ Comp_{K⁻}(B). Chaque appui de nom de A a un candidat dans W, et W réunit au moins deux composantes de
G(K⁻) par une arête réfutée. Réciproquement, cette configuration suffit dès que chaque appui de A atteint W par des candidats répartis dans des composantes de G(K⁻) dont aucune n'est commune à tous les appuis.
*Esquisse.* Sous K⁻, Comp(A) ∪ Comp(B) est contenue dans une composante Z. Ajouter des arêtes ne fait que fusionner des composantes. Comp_K(A) est l'intersection, sur
les appuis, des réunions de composantes de leurs candidats. Elle ne peut sortir de la composante Z' ⊇ Z que par une composante W où chaque appui a un candidat. Si W
était déjà une composante de G(K⁻), Comp_{K⁻}(A) la contiendrait, contre l'hypothèse. □
**Corollaire.** Contrairement à INC-5, **un conflit direct isolé suffit** (`inc6_direct` : ABEL clos sur {i_a, i_p}, CAIN clos sur {i_a, i_q}, SETH clos sur {i_a},
`distincts(i_p, i_q)` attesté, `alias(i_p, i_q)` proposé ; texte : e1 « abel », « cain », e2 « seth », `distinct(e1, e2)`). F2-P1 (i) (« toute σ certifiable sous K'
l'est sous K ») et (ii) sont **fausses**. Leur argument (« les lectures sur alias quelconques (…, INC-6) ne font qu'ajouter des hypothèses ou retirer des
combinaisons ») ignore qu'INC-6 se lève quand une composante grossit. Ce n'est pas une limite de B5 (INC-6 n'emploie pas B5). C'est la non-monotonie d'INC-6 par
rapport aux arêtes de K, et elle n'est déclarée nulle part.

**P4 (au niveau du statut).** S'il existe une CSH valide sous K et aucune sous K⁻, alors **toute** CSH valide sous K vérifie C_E. Inversement, C_E(p) ne dit rien d'une
autre combinaison, qui peut être valide sous K⁻ : C_E est un critère **par preuve**.
*Preuve.* Par P1, une CSH valide sous K qui ne vérifie pas C_E est valide sous K⁻. □
Le statut rendu dépend aussi du premier parcours (F-26) : la comparaison des statuts rendus hérite de cette réserve. Sur F8, aucune instance ne la met en jeu (§ 4).

**P5 (complexités et inclusions).** On a C_E^{INC-5} ⊆ C_X ⊆ C_C (corollaire (iii) de P2 ; si aucun chemin promu n'est valide, la composante contient un couple cd).
- C_E est polynomial. Les arêtes réfutées se calculent en O(|A|·α + |D|) par union-find (classes certaines), une fois par K. INC-5 et INC-6 sur G(K⁻) coûtent O(s²·d²)
  par preuve après étiquetage des composantes (s appuis de nom, d candidats).
- C_X : décider ≈^x pour un couple est NP-complet en général. C'est le problème du chemin qui évite des paires interdites (Gabow, Maheshwari, Osterweil, 1976),
  sur le graphe des classes, dont les paires interdites sont les couples cd. C'est la raison de F-0. Le problème est toutefois **FPT en k**, le nombre de couples cd
  dont les deux classes sont dans la composante. Il existe un chemin valide si et seulement si, pour un choix d'une classe exclue dans chacun de ces couples (ni cl(I)
  ni cl(J)), cl(I) et cl(J) restent reliées, d'où O(2^k·(V+E)). Le prototype rend `indetermine` au-delà de k = 16.
- C_C est polynomial, mais sur-approxime : `cc_sur_approx` (chemin direct valide i_x ~ i_y, composante contaminée par `distincts(i_x, i_m)`) est marqué par C_C, pas par C_X.

**P6 (S-1 pour toute CSH, indépendamment d'INC-1 à INC-6).** Dans le fragment d'O2, toute CSH c rend q[σ] S-vraie sous Π_tous.
*Esquisse.* Soit W ∈ Adm_{Π_tous}. Un appui de nom de c est R1 pour un nom non nié de l'auteur, de porteur présent : W ⊨ G donne ρ(cl(E)) ∈ D(LT, C). La clôture
certaine donne D(LT, C) ⊆ ι(Dom(LT, C)). Chaque I ∈ Dom a une chaîne certaine jusqu'à J, avec `designe(LQ, Kq, J)` certain, donc ι(I) = ι(J) ∈ D(LQ, Kq) : l'atome
`nom(x, [Kq])`, donc `nom(x, Ks)`, est vrai dans W. Une contrainte `distincts` sans hypothèse vient soit du texte (`distinct/2` : vrai par W ⊨ G), soit d'une distinction documentaire.
Dans ce second cas, les clôtures certaines et le `distincts` certain aux alias certains près donnent ρ(A) ≠ ρ(B). `meme` par égalité : même classe. `et` et `ou` sont classiques.
Si Adm est vide, la conclusion est S-vraie par vacuité. □
**Conséquences.**
- (a) INC-5 et INC-6 ne sont jamais nécessaires à S-1 : ce sont des **gardes de prudence**. INC-6 empêche la vérité vide (texte et K incompatibles : `inc6_direct`
  sous K⁻). INC-5 exige que K *appuie* l'identité présupposée par deux noms d'une même classe. Dans F2-L1 sous K⁻, l'identité n'est pas exclue (Adm non vide), mais K ne l'appuie pas.
- (b) « 162/162 sans violation S-1 » découle de P6. Ce n'est pas une propriété de B5 : aucun renforcement de cette nature ne peut violer S-1.
  Ce qui est atteint, c'est la **monotonie de la certification** et la **non-vacuité** (`inc6_direct` : `etablie` avec Adm = ∅).
- (c) Hors du fragment d'O2 (énonciateur cité, nom contesté, atome `type`, plus de 3 atomes ou 6 identifiants), il n'y a pas de sémantique de référence. L'argument vaut pour toute
  extension qui garde la clause « nom non nié de l'auteur, porteur présent ⇒ ρ ∈ D(LT, C) » ; les noms contestés ou d'un énonciateur cité, qui portent
  des hypothèses, ne donnent pas de CSH. Ceci n'est **pas vérifié** par un oracle.

**P7 (exploitabilité sous C_E : monotonie par rapport aux arêtes réfutées).** Si la sortie rend inexploitable tout code `etabli` dont toutes les preuves vérifient C_E, alors
ajouter à K⁻ des alias non certains réfutés ne rend exploitable aucun code dont la combinaison n'était pas déjà valide sous K⁻. La réserve F-26 vaut pour le statut rendu.
*Esquisse.* C'est P1 et P4 : une preuve exploitable sous K ne vérifie pas C_E, donc sa combinaison est valide sous K⁻. □

**Valeur, robustesse, certification, pour F2-L1 et les 162.** Les appuis positifs sont les mêmes sous K et K⁻ (deux liens R1 à chaîne réduite à un individu, aucun
appui négatif) : la **valeur de Belnap** est la même (vraie, sans appui négatif). La **robustesse** est la même : mêmes mondes, S-vraie sous Π_tous, *et même sous Π_∅*,
car la requête redit le texte. Seul le **statut de certification** change, `etablie` sous K et `non_certifiee` sous K⁻, et il ne change que par INC-5, satisfaite *formellement* par un
chemin dont une arête est fausse dans tout monde admissible.

## 3. Témoins et contre-modèles vérifiés

Les attendus du § 2 ont été calculés à la main d'après le contrat (§ 6 de NOYAU 0.4 ; définitions des § 1 et 2 ci-dessus) avant les exécutions. Aucune sortie
n'a changé un attendu.

Commandes (dans l’archive `donnees/banc-graphes`, `etudes_1912/b5_f2l1/`) :
```
LC_ALL=C.UTF-8 swipl essai_limites.pl          # noyau K / K⁻, vérificateur (preuve de K rejouée sous K⁻, même version de K), critère  -> sorties_limites.txt
LC_ALL=C.UTF-8 swipl essai_limites.pl r        # interpréteur de référence (statut_reference) K / K⁻                                 -> sorties_reference.txt
LC_ALL=C.UTF-8 swipl essai_limites.pl modes    # mode attestees_seules                                                              -> sorties_modes.txt
python3 -I essai_oracles.py                    # O1 K / K⁻ ; O2 sous Π_tous, K et K⁻                                                -> sorties_oracles.txt
```

| cas | arête réfutée | noyau K | noyau K⁻ | référence K / K⁻ | vérif. (preuve K) sous K⁻ | O1 K / K⁻ | O2 Π_tous (K = K⁻) | `attestees_seules` | C_E / C_X / C_C |
|---|---|---|---|---|---|---|---|---|---|
| `f2_l1` (spec § 2.2) | (i_i, i_j), au milieu | `etablie`, [] | `non_certifiee` | `etablie` / `non_certifiee` | rejetée (`incompatibilites`) | `etablie` / `non_certifiee` | vraie, 3 mondes | `non_certifiee` | depend / depend / contamine |
| `l1_trois` (minimal) | (i_x, i_m), en tête | `etablie`, [] | `non_certifiee` | n. e. | rejetée | `etablie` / `non_certifiee` | vraie, 1 monde | `non_certifiee` | depend / depend / contamine |
| `direct_isole` | (i_x, i_y) | `non_certifiee` | `non_certifiee` | n. e. | — | — | — | — | — |
| `chemin_sans_arete` | aucune ; `distincts(i_x, i_n)` | `etablie`, [] | `etablie` | n. e. | acceptée | `etablie` / `etablie` | vraie, 3 mondes | `non_certifiee` | indep. / **depend** / contamine |
| `inc6_direct` | (i_p, i_q), **direct isolé** | `etablie`, [] | `non_certifiee` | `etablie` / `non_certifiee` | rejetée | `etablie` / `non_certifiee` | **vide** (0 monde) | `non_certifiee` | **depend** (inc6) / indep. / sain |
| `inc6_direct_non_vide` | (i_p, i_q), direct isolé | `etablie`, [] | `non_certifiee` | `etablie` / `non_certifiee` | rejetée | `etablie` / `non_certifiee` | vraie, 7 mondes | `etablie` | depend (inc6) / indep. / sain |
| `inc6_chemin` | (i_m, i_n), au milieu | `etablie`, [] | `non_certifiee` | `etablie` / `non_certifiee` | rejetée | `etablie` / `non_certifiee` | vraie, 7 mondes | `non_certifiee` | depend (inc6) / indep. / sain |
| `cc_sur_approx` | aucune ; `distincts(i_x, i_m)` | `etablie`, [] | `etablie` | n. e. | acceptée | `etablie` / `etablie` | vraie, 1 monde | n. e. | indep. / indep. / **contamine** |
| `temoin_neutre` (contrôle) | aucune | `etablie` | `etablie` | n. e. | acceptée | n. e. | n. e. | n. e. | indep. / indep. / sain |
| `temoin_amnon` (F3-P2) | (i_a, i_b) | `non_certifiee` | `etablie` | n. e. | — | n. e. | n. e. | n. e. | — |

n. e. : non exécuté. O2 a été appelé avec la borne `atomes_requete` portée à 4 pour les cas INC-6 : c'est la borne des cas *générés* (§ 3.1), la sémantique du § 2.0
n'en a pas, et O2 n'a pas été modifié.

Lecture.
- `f2_l1` reproduit `essais/sorties.txt` du 17/12. Les quatre composants (noyau, référence, vérificateur, O1) s'accordent partout : **ce sont des propriétés du contrat**, non des défauts d'implémentation.
- `inc6_direct` est le contre-modèle de F2-P1 (i) et (ii) (§ 8). La conclusion est certifiée sans hypothèse alors que le texte (`distinct(e1, e2)`) et K (ρ(e1) ∈ {a, p} ∩ {a, q},
  ρ(e2) = a, p ≠ q certain) sont incompatibles. S-1 tient par vacuité ; S-3 vaudrait 1 ici (le générateur du 17/12 ne produit pas cette forme : S-3 = 0 sur la campagne).
- Dans cinq témoins sur six, `complet` est **plus fort** que `attestees_seules`. Une conclusion sans hypothèse y existe seulement parce que des faits non certains, réfutés seuls ou conjointement (`chemin_sans_arete`), sont visibles. Le
  principe « une connaissance incertaine n'apporte au mieux qu'une conclusion sous hypothèse » est atteint (sens inverse de (b2), Q-A2).

## 4. Mesures (KSA-2, F8 générées, mode `complet`)

**Rappel obligatoire : aucun taux de ce paragraphe n'a de valeur de population.** Les proportions sont fixées par le générateur
(`ksa_gen.pl`, `gen(f8, …)` : formes pondérées 30/15/25/10/10/10, requêtes 20/25/15/15/15/10). Elles décrivent le comportement d'un critère sur une famille construite, rien de plus.

Données : l'export F8 a été régénéré par `ksa_cli.pl exporter --generes --familles f8 --graines 17120001,17120002,17120003` dans `ksa_f8/`. Les SHA-256 sont identiques à
ceux de `MANIFESTE.json` du 17/12 (`063e8d3e…`, `ab52684d…`, `9dfdfdc5…`). La liste des 162 vient des sorties brutes d'O1 du 17/12 (`extraire_162.py`, même règle que
`agreger.py`). Commandes :
```
for g in 17120001 17120002 17120003; do LC_ALL=C.UTF-8 swipl -g main -t halt lot_f8.pl -- ksa_f8/generes/f8_$g.jsonl sorties_lot/f8_$g.tsv; done
python3 -I agreger_lot.py > sorties_lot/agregat.txt
python3 -I o2_162.py > sorties_lot/o2_162.txt
```
`lot_f8.pl` exécute, pour chaque instance, le noyau sous K, le critère sur la première preuve, puis, dans le **même** module de K (même version), le retrait des arêtes réfutées,
le noyau sous K⁻ et le vérificateur sur la preuve de K. La durée totale est d'environ 15 s pour les 3 000 instances, deux exécutions du noyau comprises.

| mesure | résultat | Wilson 95 % |
|---|---|---|
| instances « K plus fort que K⁻ » (noyau, ce lot) | 162 ; **ensemble identique** à la liste O1 du 17/12 | — |
| statut des 162 | 162 `etablie` (K) contre `non_certifiee` (K⁻) ; toutes de la variante `chemin/inc5`, et la variante `chemin/inc5` donne 162/162 | — |
| C_E parmi les 162 (rappel) | 162/162 | [97,7 ; 100] |
| C_E parmi les 478 autres `etablie` (faux positifs) | 0/478, dont 223 `etablie` à arête réfutée (`*/neutre`) | [0 ; 0,8] |
| vérificateur rejetant la preuve de K sous K⁻ | 162, ensemble = C_E | — |
| C_X, C_C | 162 et 162 ; aucune `indetermine` ; C_E ⊆ C_X ⊆ C_C vérifié | — |
| part de C_E parmi les `etablie` de F8 | 162/640 = 25,3 % | [22,1 ; 28,8] |
| part de C_E parmi les instances F8 à conflit | 162/2 429 = 6,7 % | [5,7 ; 7,7] |
| O2 sur les 162 | `vraie` sous Π_tous, `vraie` sous Π_∅, `vraie` sous K⁻ ; mêmes mondes K / K⁻ ; 0 vide | S-1 : 0/162 violation, [0 ; 2,3] |
| répartition des 162 | clôtures attestées 144 (alias proposé 96, contesté 48), postulées 18 (9, 9) | — |

Absent de F8 par construction : les formes `inc6_*` et `chemin_sans_arete`. Les mesures de C_X ⊋ C_E et de C_E par INC-6 sont donc **nulles par structure**, non par
absence du phénomène. MK6 (F2-P1 sur KSA) est passé, le 17/12, faute de couverture de cette forme.

## 5. La règle de fiabilité et un critère calculable dans la sortie

**Le rapport à la règle.** La règle de Q-A2 vise une conclusion « devenue plus forte uniquement par masquage d'une information incertaine pertinente ». F2-L1 en est le pendant
exact. La conclusion devient plus forte uniquement par la **présence** d'une information incertaine que K **réfute** : retirer cette information, ce qui ne change aucun monde admissible,
retire la certification. Les deux règles s'appliquent au même objet : une certification qui n'est pas invariante quand on retire ou rétablit des faits incertains qui ne
changent pas les mondes. Q-A4 (a) fixe le traitement : conclusion **accessible** (le statut `etabli` reste), **inexploitable** pour des données d'entraînement fiables. L'étude en
conclut qu'une telle conclusion **ne devrait pas** être fiable pour l'entraînement. C'est une lecture de l'architecte, à confirmer (QB5-1).

**Le critère C_E pour la sortie.** Entrées : la preuve `preuve/6` (σ, appuis `j(_, nom(X, Ks), appui(O, E, P, Lien))` et contraintes `j(_, distincts(X, Y), contrainte(_))`,
en-tête `langues(LT, LQ)` ; la clé C du nom du texte est dans le lien : `designation(C, _, _)`, `designation_chaine(C, _)`, `designation_par_cle(C)`) et le module de K de
`kctx(K, V, Usage)` (`alias/2`, `distincts/3`, `designe/3`, `fondement/2`). Le graphe n'est **pas** nécessaire. Calcul :
1. les arêtes réfutées de K (une fois par K) : alias non certain (U, V) avec cd(U, V) ;
2. pour la preuve, les groupes INC-5 et les paires INC-6, recalculés sur G(K) puis sur G(K⁻) ;
3. C_E(p) ⇔ satisfaits sur G(K), et un groupe ou une paire violé sur G(K⁻). Témoins : les arêtes réfutées dont le retrait sépare les candidats.

Au niveau du code : un code `etabli` est marqué si **toutes** ses preuves `etablie` vérifient C_E (P4 : une preuve qui ne le vérifie pas tient sous K⁻). Proposition de rendu :
`exploitable: false`, raison « certification dépendant d'un alias réfuté (limite B5 / INC-6) ». Les arêtes réfutées en cause s'ajouteraient à la qualification, pour que la
relation ne se perde pas. Le statut, les preuves et les autres champs ne changent pas.

Coût : polynomial (P5). Sur F8 il est négligeable devant le noyau. Le calcul ne demande ni rechercher une autre combinaison, ni rejouer le noyau.
Décidabilité : immédiate (graphe fini). C_X (exact) est décidable aussi, en O(2^k(V+E)) ; il faut une règle pour `indetermine` (proposée : marquer, par prudence).

**Deux formes d'implémentation, à choisir par l'orchestrateur.**
- **(S) dans `sortie_noyau.pl`**, calcul propre comme le prototype `critere_b5.pl`, environ 120 lignes. C'est une quatrième écriture d'INC-5 et INC-6, à contrôler contre le
  vérificateur (différentiel sur le lot F8 : égalité 162/162 constatée). Tension avec l'en-tête de la sortie (« aucune logique de raisonnement ») : `postulats_de_preuve`
  lit déjà K, mais ce calcul est un raisonnement de graphe.
- **(V) dans la commande**, qui a G et Q : rejouer `verificateur:verifier/6` sous une **vue K⁻** de K (module qui délègue à K et cache les alias réfutés, même version),
  puis passer à la sortie un verdict « sous K⁻ » comme les `Verdicts` existants. Le vérificateur reste inchangé et reste la seule source de V6. Sur F8, ses rejets
  sous K⁻ égalent C_E. Cela touche `oedipamaas.pl` et la forme de `reglage/4` (composant critique : revue ciblée).

Le critère ne couvre pas la limite de chemin sans arête réfutée (`chemin_sans_arete`, K = K⁻). Seuls C_X ou C_C la couvrent.

## 6. Options pour la propriétaire, et conséquences

| option | sûreté (S-1) | monotonie | complexité | composants touchés | effet sur les 162 | effet sur INC-6 débloquée / chemin sans arête |
|---|---|---|---|---|---|---|
| **O1. Garder la limite déclarée** (statu quo, F-0) | inchangée (P6) | certification non monotone par rapport aux alias réfutés, dans les deux sens (F3-P2 et ici) | aucune | spécification seulement : amender F2-P1, déclarer le déblocage d'INC-6 | restent `etabli`, exploitables sous usage `normal` (latent tant que Q-A1 (a) n'est pas fait) | restent `etabli` (y compris la vérité vide d'`inc6_direct`) |
| **O2. Marquer inexploitable dans la sortie (C_E)** | inchangée | statuts inchangés ; **exploitabilité monotone** par rapport aux arêtes réfutées (P7, réserve F-26) | polynomiale | sortie (forme S) ou commande (forme V) ; `docs/USAGES_SORTIE.md` ; tests de la sortie | 162 : `etabli`, `exploitable: false` (déjà faux sous usage `tests` ; la raison change) | INC-6 débloquée : marquée ; chemin sans arête : non (sauf O2+X) |
| O2+X. idem avec C_X (exact borné, `indetermine` ⇒ marqué) | inchangée | idem | O(2^k(V+E)) par couple ; k petit attendu | idem | idem | les deux marquées |
| O2+C. idem avec C_C | inchangée | idem | polynomiale | idem | idem | les deux marquées, avec des faux positifs (`cc_sur_approx`) |
| **O3. F-2 (b), invariant de construction** (refuser un alias non certain à extrémités cd) | inchangée | K = K⁻ toujours : plus aucun effet d'arête réfutée, dans aucun sens | polynomiale (au chargement) | constructeur, validateur, chargeur (nouvelle précondition), O1/O2 (validité de K), documents de K | disparaissent (K = K⁻) ; l'information « alias proposé » est perdue ou doit être gardée hors de K | INC-6 débloquée : disparaît ; chemin sans arête : **reste** ; F3-P2 (526) et les 324 pertes hors INC-6 changent aussi |
| O4a. Lecture intermédiaire de B5 : « relié » calculé sur G(K⁻) | inchangée | ne retire que des preuves (sûr, monotone comme B5) | polynomiale | noyau, référence, vérificateur, O1, tests ; amendement de F-0 | deviennent `non_certifiee` | INC-6 débloquée : **reste** ; chemin sans arête : reste |
| O4b. O4a + INC-6 violée si violée sous K **ou** sous K⁻ | inchangée | ne retire que des preuves | polynomiale | idem | `non_certifiee` | INC-6 débloquée : `non_certifiee` ; chemin sans arête : reste |
| O4c. Lecture exacte de B5 dans le noyau | inchangée | ne retire que des preuves | NP-complet en général ; FPT en k avec repli prudent | idem, plus une borne et sa règle | `non_certifiee` | chemin sans arête : `non_certifiee` ; INC-6 : à combiner avec O4b |

Aucune option ne touche S-1 (P6). Les options O4 modifient le contrat ratifié par F-0 et demandent la revue de sûreté, l'oracle et le différentiel. O3 est ce que F-2 (a) a
différé jusqu'à une mesure réelle. O2 laisse le noyau intact et applique les règles déjà prises (Q-A2, Q-A4 (a)) à une limitation démontrée (F2-L1, 162 instances),
avec un objectif mesurable : le nombre de codes marqués sur le K de la campagne B, et 0 code marqué dont une preuve tient sous K⁻ (contrôlable par le différentiel V).

## 7. Recommandation (motivée) et questions

**Recommandation de l'architecte.**
1. **O2 avec C_E**, mis en place **avec Q-A1 (a)**. Tant que le constructeur n'émet aucun alias non certain (G-1), aucun K compilé n'a d'arête réfutée et le critère ne marque
   rien. Q-A1 (a) le rend effectif.
2. **Aucun changement du noyau ni de B5** maintenant (F-0, F-2 (a), F-3 (a)). C_X et C_C sont des **instruments de mesure** sur le K de la campagne B, comme INC-6^arête pour F-3.
   Il ne s'ouvre pas de chantier théorique : la lecture exacte (O4c) n'est justifiée que si la mesure montre des chemins sans arête réfutée.
3. **Corriger la spécification** (rédaction, orchestrateur) : F2-P1 (i) et (ii) sont réfutées ; le déblocage d'INC-6 par un alias réfuté entre dans les limites
   déclarées (réserve de F-0) ; les témoins du § 3 deviennent des cas ciblés (attendus déduits du contrat), et le générateur F8 reçoit la forme `inc6` à deux candidats
   par clé, faute de quoi MK6 ne peut pas voir le phénomène.

**QB5-1 (propriétaire).** Une conclusion `etablie` dont toutes les preuves ne tiennent que par un alias réfuté (C_E) doit-elle être rendue inexploitable pour
l'entraînement (statut gardé) ?
(a) oui, C_E (recommandée) ; (b) oui, C_E et C_X (lecture exacte bornée, `indetermine` ⇒ inexploitable) ; (c) oui, C_C (polynomial, sur-approximé) ; (d) non : la limite
reste déclarée. Si (a) à (c) changent `docs/USAGES_SORTIE.md`, l'orchestrateur peut juger qu'il s'agit d'une application directe de la règle de Q-A2. Ce n'est pas à l'architecte d'en décider.

**QB5-2 (propriétaire, information et confirmation).** La mesure de C_E et C_X sur le K de la campagne B (fréquence réelle) précède-t-elle toute décision O3 (F-2 (b)) ou
O4 (lecture de B5) ? C'est la lecture de F-2 (a) et de Q-P1 (a). L'architecte la recommande.

## 8. Escalade (orchestrateur)

- **S-1 n'est pas violé** : aucune escalade de sûreté au sens de S-1 (P6 ; 0/162 sur O2 ; témoins `vraie` ou `vide`).
- **F2-P1 (i) et (ii) sont réfutées** (proposition de la spécification de campagne, « un contre-exemple généré est une escalade »). Contre-modèle minimal `inc6_direct` :
  conflit **direct isolé**, `etablie` sans hypothèse sous K' = K⁻ + (i_p, i_q), `non_certifiee` sous K⁻. Noyau, interpréteur de référence, vérificateur et O1 sont d'accord ;
  O2 : Adm_{Π_tous} = ∅. La certification sans hypothèse d'une vérité vide est ce qu'INC-6 étendue (« sûreté », 14/12) devait empêcher : un alias réfuté défait cette garde.
  Variante non vide : `inc6_direct_non_vide` (7 mondes). La limite n'est pas couverte par F-0 (elle n'est pas de B5) : elle doit être déclarée, ou traitée (O2, O3, O4b).
- MK6 a conclu « 0 violation » faute de couverture (générateur F8 : une seule personne par clé close).

## 9. Fichiers (l’archive `donnees/banc-graphes`, `etudes_1912/b5_f2l1/`)

- `ETUDE_B5_F2L1.md` : ce document.
- `critere_b5.pl` : prototype des critères C_E, C_X, C_C (lit K et preuve/6 seulement).
- `essai_limites.pl` : témoins sur noyau, vérificateur, référence, mode `attestees_seules` → `sorties_limites.txt`, `sorties_reference.txt`, `sorties_modes.txt`.
- `essai_oracles.py` : témoins sur O1 et O2 → `sorties_oracles.txt`.
- `ksa_f8/` : export F8 régénéré (SHA-256 = manifeste du 17/12) ; `extraire_162.py` → `liste_162.json`.
- `lot_f8.pl`, `agreger_lot.py`, `o2_162.py` → `sorties_lot/` (`f8_*.tsv`, `agregat.txt`, `o2_162.txt`).
- `SHA256SUMS`.
