/*  La sortie du noyau 0.4 dans le protocole 1.3 (docs/INTEGRATION_NOYAU.md, § 3 et « Protocole 1.3 » ; docs/NOYAU_0_4.md, § 7 ; docs/USAGES_SORTIE.md) : les codes de
    codage:coder/5, tels que le noyau les rend, en dicts JSON. Aucune logique de raisonnement : chaque champ est lu dans les structures du noyau (statut,
    détail, annexe, preuves) ou dans l'index des requêtes compilées (statut de compilation et ses raisons). Ce que le noyau
    ne fournit pas est dit « disponible: false », jamais reconstruit.

    codes_vers_json(+Langue, +Reglage, +Codes, +KCtx, -Res)
        KCtx : kctx(Module, Version, Usage) : le module de K, sa version (K:version/1) et son usage ("normal" | "tests" : un K
               d'essai ne rend aucun code exploitable). Un atome ou une chaîne (la version seule) est admis pour les tests de
               la traduction : sans module de K, un code qui a des preuves est refusé (domain_error), puisque ses postulats et
               ses connaissances ne sont pas calculables.
        Reglage : reglage(Budget, DelaiMs, EnRetard[, Verdicts[, VerdictsMoins]]) : VerdictsMoins, les verdicts du vérificateur par preuve
                  sous K⁻ (K privé de ses alias réfutés : alias_refutes.pl), [Empreinte-accepte|rejete(Raisons)|non_verifie], notés par la
                  commande ; [] (formes /3 et /4) : aucun verdict K⁻ ; sans effet si K n'a aucun alias réfuté (garde C_E, docs/USAGES_SORTIE.md).
                  Verdicts, les verdicts du vérificateur par preuve
                  (variant_sha1 de la preuve - "accepte" | "rejete"), notés par la commande autour de verificateur:verifier/5 ;
                  une preuve sans verdict noté est « non_verifie » ; une preuve notée « non_verifie » est une preuve dont la vérification
                  n'a pas été commencée parce que l'échéance du document était passée (oedipamaas.pl : on ne COMMENCE plus de
                  vérification passé le délai, on n'interrompt jamais un appel du vérificateur). Un code `rejete_par_le_verificateur`
                  dont aucune preuve n'est rejetée et dont une preuve est ainsi non vérifiée n'est pas rejeté : il est écrit
                  `incomplet` (complet: faux), avec ses preuves restituées « non_verifie » (C+ faux : jamais exploitable). EnRetard, les notations dont une requête SUFFISANTE a été interrompue par le délai
                  du document (resultat(incomplet, [temps_depasse], incomplet) : l'échéance du noyau, relevée par la commande, oedipamaas.pl ;
                  depuis F-27 les requêtes nécessaires interrompues n'y sont plus : elles ne disent rien de l'établissement)
        Codes : [code(Notation, Statut, Detail, annexe(Complet, Necessaire))] (codage.pl ; Complet : la complétude DÉCISIONNELLE du code ;
                Necessaire : un statut du noyau, aucune, mal_formee ou interrompue(S) : F-27)
        Res   : sortie(Codes, Ecartes, SansSuffisante, Complet)
                  Codes : les dicts du protocole, sans les codes « sans_suffisante » (E4 : ils ne sont pas des candidats ;
                  leurs notations vont dans SansSuffisante, que la commande n'écrit qu'avec l'option diagnostic)
                  Ecartes : les réfutations (E2), une par substitution réfutée
                  Complet : la complétude DÉCISIONNELLE du document (F-27) : faux si le calcul de la suffisante ou la vérification de l'un
                            des codes (sans_suffisante compris) s'est arrêté avant la fin ; l'arrêt d'une seule condition nécessaire n'y entre pas
    diagnostic_des_codes(+Codes, -CompletDiagnostique, -NecessairesInterrompues) : la complétude DIAGNOSTIQUE d'un ensemble de codes du
        noyau (sans_suffisante compris) : vraie si aucune nécessaire n'est interrompue(_) ; le nombre de codes dont elle l'est
    Une preuve (preuve/6 du noyau) est une solution certifiable (docs/NOYAU.md, § 4.3 et § 4.4 ; définitions 1 et 2 de
    docs/INTERPRETATIONS_ADMISSIBLES.md) : de l'existence d'une preuve se déduisent, sans calcul, belnap = "V" (valeur
    (1,0)), derivation.positive = vrai (arbre positif), derivation.negative = faux (chaque atome sélectionné est vrai, (1,0)),
    certification.negative = faux (C- demande un arbre négatif, absent). certification.positive vaut « certifié sans
    hypothèse » : vrai si la liste des hypothèses de la preuve est vide, faux pour une conclusion sous hypothèses (statut
    conditionnel).

    Arbitrages de la propriétaire du 19/12 (Q-A2, Q-A3, Q-A4) : aucun statut, aucune preuve, aucun terme refutation/3 ne change ; seuls
    les fondements écrits d'une réfutation et l'exploitabilité sont touchés.
      - Postulats des réfutations (Q-A3 (a)) : pour un code `suffisante_ecartee`, chaque refutation dont un fondement est documentaire(_)
        reçoit, après les fondements du noyau, une chaîne « postulat(P) » (P écrit comme ~w ; triées, sans doublon) par postulat des faits dont
        dépend chacune de ses contraintes `meme` réfutées documentairement : les faits de faits_de_contrainte/4 (B1) appliqué aux justifications
        que le noyau a relevées (satisfaction:justifications_des_refutations/1, relevées par codage:coder/5 et lues par
        codage:justifications_des_refutations/2). La même liste sert `ecartes[].fondements` et
        `raisons_non_etablissement[refutation_locale].detail.refutations[].fondements` (elles restent égales). Une réfutation sans postulat est
        écrite à l'identique ; les autres fondements (auteur, cite(S), texte, négation d'un atome) n'ont aucun postulat. Limite : seuls les
        postulats des distinctions documentaires. Avec un module de K, une réfutation à fondement documentaire sans justification relevée est
        une erreur (domain_error), jamais une liste vide ; avec un contexte de K sans module (version seule : tests de la traduction), rien
        n'est calculé et le comportement antérieur est gardé.
      - Raisons d'inexploitabilité nouvelles (Q-A4 (a), Q-A2 (a), R2-3, C_E), dans l'ordre de exploitabilite/12, d'un code `etabli` : « K d'essai
        (usage tests) », « hypothèse non attestée », puis « alias réfuté » (garde C_E, SPEC_CE, § 3 : docs/USAGES_SORTIE.md), puis
        « clôture postulée » (une preuve emploie un fait exhaustif(_), de désignation ou
        lexical, fondé par un postulat ; les postulats d'inclusion, de `distincts` ou d'`alias` n'y comptent pas), puis « K en mode
        attestees_seules : information incertaine masquée (vérification en mode complet requise) », puis « compilation partielle », « code
        incomplet », « document incomplet ». Le code reste rendu en entier (statut, preuves, qualification.postulats inchangés) ; il n'est plus
        `certifie` en usage (`certifie` ⇔ `exploitable`).
      - Lecture du mode (R2-3) : K:mode/1 si le module de K le définit (K compilés : connaissances_k:mode/1), sinon « mode(attestees_seules) »
        dans la version de K ; un K qui ne déclare aucun mode (adaptateur historique, format 0.3, dont `--k-convention d30`) ne masque rien de
        déclaré : pas de restriction par R2-3. Mais l'adaptateur historique déclare ses clôtures par le postulat `convention:d30_inventaire_clos` :
        ce sont des clôtures postulées, donc aucun code n'est exploitable avec `--k-convention d30`.

    Limites du noyau 0.3, qui ne sont pas celles de la commande (rien n'est reconstruit pour les combler) :
      - appui_manquant : donnée seulement pour le statut incomplet, dont le détail est partiel(Satisfaits, Manquants) ;
        codage:statut/9 jette ce détail pour sans_suffisante ; quand il n'est pas rendu, la raison est omise ;
      - non_certifiable : le détail est la liste des substitutions ; le noyau ne rend pas l'appui négatif connu, ce que
        dit detail.appui_negatif (disponible: false) ;
      - ecartes : seulement les réfutations du statut suffisante_ecartee (refutation/3) ; celles d'une condition
        nécessaire écartée ne sont pas dans le résultat de codage:coder/5 ;
      - qualification : K 0.3 ne porte aucun statut proposée, attestée ou rejetée : connaissances_non_attestees et
        connaissances_contestees valent null (indisponible), et non [] (qui dirait « rien de non attesté », alors qu'un
        sens_suppose peut reposer sur une connaissance non attestée) ;
      - satisfaction.necessaire (annexe du noyau : la condition nécessaire), trois valeurs : vrai si elle est établie (etablie, ou
        sous hypothèses, même si son calcul a été interrompu après cette conclusion) ; faux si elle n'est pas établie au terme d'un
        calcul COMPLET (ecartee, contradictoire, non_certifiee, inconnue : un non-établissement, pas une réfutation) ; null si la
        requête n'en a pas (aucune : sans objet), si son calcul est interrompu sans conclusion (interrompue(incomplet) : D32, jamais
        de conclusion négative d'un calcul interrompu) ou si elle est mal formée (mal_formee : non calculée). Depuis la 1.3, le code
        incomplet dit lui aussi sa nécessaire (elle est un calcul séparé) ; satisfaction.necessaire_etat (« absente », « calculee »,
        « interrompue », « mal_formee ») distingue une nécessaire absente d'un calcul interrompu ;
      - verificateur (par preuve) : le verdict de verificateur:verifier/5 noté par la commande : accepte ; rejete ; non_verifie
        (codage.pl s'arrête à la première preuve rejetée : les suivantes ne sont pas examinées). certification.positive
        est vrai si la preuve est sans hypothèse ET acceptée ; une preuve rejetée a C+ faux et reste restituée ;
      - une réfutation (ecartes) n'est jamais dans les preuves d'un code (L6) ; la portée vaut « substitution » ;
      - rejete_par_le_verificateur : les preuves rejetées sont restituées avec leur certification, comme les autres ;
        suffisante_mal_formee : les erreurs du compilateur ne sont pas restituées (aucune raison disponible) ;
      - modalite, alternative, portee, ambigu (T1/T2) : non fournies, disponible: false sur tout code non établi.
    Les usages (protocole 1.2, docs/USAGES_SORTIE.md) : chaque code porte `usage` {classe, appui_lexical, raison, nature} et chaque
    preuve `appui_lexical`. C'est un classement de présentation, calculé d'après la forme des preuves et le statut déjà établi ; il
    ne change aucun champ existant (statut, preuves, hypothèses, exploitabilité, qualification, raisons) et ne rend jamais un code
    exploitable. classe_d_une_preuve/2, classe_d_un_code/2 et usage_d_un_code/7 en sont le calcul. Étape 0 de la V1 (24/12) : la
    règle 2 (appui_lexical_direct) exige en plus que la requête soit `compilee` ; une définition partielle ne certifie rien, un code dont la
    requête est partielle ou non prise en charge est au mieux `exploratoire`.
    Le protocole 1.3 (F-27 : le découplage de la condition nécessaire et de la complétude décisionnelle) : `complet`, par code et pour le
    document, est la complétude DÉCISIONNELLE (le calcul de ce qui peut changer un statut ou des preuves : la suffisante et la vérification
    de ses preuves) ; `complet_diagnostic` (nouveau) est la complétude diagnostique (le calcul de la nécessaire s'est terminé, ou
    elle est absente ou mal formée) ; l'exploitabilité ne lit que la complétude décisionnelle. Une nécessaire interrompue ne change
    ni un statut, ni une preuve, ni une exploitabilité (INV-NEC) : elle se lit dans `necessaire_etat`, `complet_diagnostic` et, pour le
    document, `interruption_diagnostique`. Elle n'ajoute aucune raison de non-établissement.
    Le protocole 1.7 : les propositions en deux rangs (docs/USAGES_SORTIE.md, § 3, règle 5). K peut publier `rang_relation(R, 2)` pour
    une relation R (l'identifiant atomique des `rel(R)` de ses provenances `prov_k/2`) ; aucun autre rang n'est publié (un autre
    nombre pour une relation, citée ou non, est un domain_error dès le premier document), et une relation sans ce fait est de
    rang 1. Chaque preuve
    porte `rang` (2 si l'une de ses hypothèses est de rang 2 : sa provenance cite au moins une relation et toutes celles qu'elle
    cite sont de second rang, docs/PIVOT_SENS_A_SENS.md, § 3 bis ; sinon 1) ; chaque code porte
    `usage.rang` (2 si toutes ses preuves acceptées, au moins une, sont de rang 2 ; sinon 1) ; les codes de rang 1 précèdent ceux
    de rang 2 dans `codes`. Aucun code n'est retiré ; aucun statut, preuve, hypothèse ni exploitabilité ne change. Un K qui ne
    définit pas rang_relation/2 n'a aucune relation de rang 2 : la sortie le dit (`versions.k_rangs`, k_rangs/2).
    Le protocole 1.8 : les deux modes (docs/USAGES_SORTIE.md, § 3 bis). La sortie dit si le second rang a été calculé
    (`versions.second_rang`, second_rang/2), d'après les termes regle_pivot_dbnary et pivot_rang_2 du manifeste du K chargé.
    Le protocole 1.9 (docs/CHEMIN_COMPLET_2612.md, I-3, I-5) : chaque preuve porte `temoins` (un par jugement : atome, référent,
    assertion du graphe, champ, décalages, mot, portée, type d'appui), `type_preuve` et `sans_lien_lexical` ; `usage.sans_lien_lexical`
    dit si les preuves acceptées qui donnent la classe sont toutes sans lien lexical ; la politique d'approbation (les familles) a une
    identité et une empreinte (politique_du_noyau/1). Aucun statut, classe ni terme de preuve ne change.
    Le protocole 1.11 (docs/HYPOTHESE_MEME_SENS.md) : chaque preuve témoignée (celles du diagnostic comprises) porte
    `meme_sens_suppose`, un élément par témoin `mot_egal`, dans l'ordre de `temoins` : l'hypothèse, non prouvée, que le mot a le même
    sens dans le texte et dans le libellé. Présentation seulement : ni `hypotheses`, ni `raisons_non_etablissement`, ni statut, ni
    catégorie n'en dépendent. Les formes sans témoins (codes_vers_json/5) ne le portent pas : elles ne connaissent pas le passage.
    Les statuts que le protocole 1.0 ne sait pas écrire (conditionnel_par_derivation, qui demande l'option derivations(oui),
    jamais donnée par la commande) lèvent une erreur : pas de repli silencieux.
*/
:- module(sortie_noyau, [ codes_vers_json/5, codes_vers_json/6, codes_vers_json/7, preuves_avant_interruption_json/3, preuves_avant_interruption_json/4,
                          preuves_avant_interruption_json/5, qualification_du_noyau/1, politique_du_noyau/1, kctx_de/3,
                          classe_d_une_preuve/2, classe_d_un_code/2, usage_d_un_code/5, usage_d_un_code/6, usage_d_un_code/7,
                          usage_d_un_code/8, rang_d_une_preuve/3, rang_d_un_code/2, k_rangs/2, second_rang/2,
                          usage_sans_appui_lexical/1, diagnostic_des_codes/3 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(pairs)).
:- use_module(protocole).
:- use_module(renforcement, []).
:- use_module(alias_refutes, []).
:- use_module(etiquettes, [etiquette_du_code/2]).   % perimetre_appui (docs/ETIQUETTE_APPUI.md, § 3)
:- use_module(identite_famille, [paires_libres/2, identites_de_preuve/3, preuve_dans_le_regime/3]).
:- use_module(categories, [categorie_du_code/2, fidelite_des_versions/3, natures_de_la_preuve/4, strates_de_la_politique/1]).
:- use_module(signature_famille, [signature/3]).
:- use_module(versions_libelle, [politique_des_versions/1]).
:- use_module(satisfaction, []).

% la qualification du document (E9) : dite à chaque sortie, avec le nombre de familles justifiées que lit codage.pl
qualification_du_noyau(Q) :-
    (   current_predicate(codage:familles_de_la_politique/1), codage:familles_de_la_politique(Fs), Fs \== []
    ->  length(Fs, N), format(string(F), "~d famille(s) justifiée(s)", [N])
    ;   F = "aucune famille justifiée"
    ),
    format(string(Q), "noyau 0.4, non qualifié pour la production ; ~s ; ecartes : seulement les réfutations des conditions suffisantes (codage.pl ne rend pas les autres : limite du noyau) ; un document interrompu (complet: false) dépend du temps, donc de la machine et du lot ; complet est décisionnel (suffisantes et vérification), complet_diagnostic dit la complétude des conditions nécessaires (protocole 1.3)", [F]).

% politique_du_noyau(-Politique) (I-3 ; protocoles 1.9 et 1.10, versions.politique) : {identifiant, empreinte, familles, strates, versions_attestees}. Les
% familles sont les entrées de codage.pl, triées, chacune avec son régime d'identité (1.10) ; les strates sont celles de categories.pl
% (1.10). L'identifiant et les empreintes sont ceux de protocole:identite_de_politique/6 (write_canonical), que le validateur
% recalcule. La langue et le régime en font partie : deux approbations de langues ou de régimes différents ont deux empreintes.
politique_du_noyau(_{identifiant: Id, empreinte: H, familles: Fs, strates: Ss, versions_attestees: Vs}) :-
    codage:familles_de_la_politique(Es),
    strates_de_la_politique(Strates),
    politique_des_versions(Entrees),
    maplist(entree_de_version, Entrees, Normalisees0), sort(Normalisees0, Versions),
    identite_de_politique(Es, Strates, Versions, Id, H, Hs),
    maplist(famille_de_la_politique, Es, Hs, Fs),
    maplist(strate_de_la_politique_json, Strates, Ss),
    maplist(entree_de_version_json, Versions, Vs).
entree_de_version_json(version_attestee(Sig, L, notations(Ns), qualification(Id, D, R)),
                       _{signature: Sig, langue: L, notations: Ns, qualification: _{id: Id, date: D, reference: R}}).
entree_de_version_json(version_exclue(N, L, S), _{notation: N, langue: L, source: S}).
famille_de_la_politique(famille_justifiee(Sig, LQ), H, J) :- famille_json(Sig, LQ, H, "sans_objet", J).
famille_de_la_politique(famille_justifiee(Sig, LQ, Regime), H, J) :- atom_string(Regime, R), famille_json(Sig, LQ, H, R, J).
famille_json(Sig, LQ, H, Regime, _{signature: Sig, langue: L, empreinte: H, regime_identite: Regime}) :-
    atom_string(LQ, L).
strate_de_la_politique_json(strate(Id, LQ, Sig, Natures, Niveau, Mesure, versions(K, B, R)),
                            _{id: Id, langue: LQ, signature: Sig, natures: Ns, niveau: Niveau, mesure: Mesure,
                              versions: _{k: K, base: B, regles: R}}) :-
    maplist(atom_string, Natures, Ns).

% kctx_de(+Module, +Usage, -KCtx) : le contexte de K de la traduction : le module, sa version (K:version/1), son usage
kctx_de(K, Usage, kctx(K, Version, Usage)) :-
    must_be(oneof(["normal", "tests"]), Usage),
    K:version(V0), format(string(Version), "~w", [V0]).

% le contexte de K de la traduction : (Module, Version, Usage) ; une version seule (atome ou chaîne) : sans module de K
kctx(kctx(K, V, U), K, V, U) :- !.
kctx(V, none, S, "normal") :- ( string(V) ; atom(V) ), !, format(string(S), "~w", [V]).
kctx(KCtx, _, _, _) :- domain_error(contexte_de_k, KCtx).

% codes_vers_json/5 : la forme d'avant la 1.9, sans témoins (elle ne connaît ni le graphe ni le texte), sans identités ni catégorie ;
% codes_vers_json/6 : la forme du protocole courant, avec source(Graphe, Champ, TexteDuChamp) (avec_temoins/4) ; codes_vers_json/7 : la
% même avec les versions(K, Base, Regles) que la sortie cite, auxquelles les strates qualifiées sont comparées (la commande l'emploie).
% Sans versions (/6), une strate qui pourrait s'appliquer à un code est une erreur, jamais un « non »
codes_vers_json(Langue, Reglage, Codes, KCtx, Res) :- codes_vers_json_(Langue, Reglage, Codes, KCtx, sans_temoins, sans_categorie, Res).

codes_vers_json(Langue, Reglage, Codes, KCtx, Source, Res) :-
    codes_vers_json(Langue, Reglage, Codes, KCtx, Source, aucune, Res).

codes_vers_json(Langue, Reglage, Codes, KCtx, Source, Versions, Res) :-
    lire_la_source(Source, Lu),
    strates_de_la_politique(Strates),
    codes_vers_json_(Langue, Reglage, Codes, KCtx, Lu, categories(Strates, Versions), Res).

codes_vers_json_(Langue, Reglage, Codes, KCtx0, Lu, Cat, sortie(Js, Ecartes, SansSuff, Complet)) :-
    reglage_complet(Reglage, Reg),
    kctx(KCtx0, K, Version, Usage),
    controler_les_rangs(K, Version),
    must_be(list, Codes),
    ( forall(member(C, Codes), C = code(_, _, _, annexe(_, _))) -> true ; domain_error(codes_du_noyau, Codes) ),
    Reg = r(_, _, _, Verdicts, _),
    % un code dont la vérification n'a pas été commencée (échéance passée) est un code incomplet, non un code rejeté
    maplist(reclasser(Verdicts), Codes, Codes1),
    findall(N, member(code(N, sans_suffisante, _, _), Codes1), SansSuff0), sort(SansSuff0, SansSuffN),
    maplist([N, S]>>format(string(S), "~w", [N]), SansSuffN, SansSuff),
    % la complétude du document est DÉCISIONNELLE (F-27) : l'annexe Complet de chaque code ne dit que sa suffisante et sa vérification
    (   forall(member(code(_, _, _, annexe(Co, _)), Codes1), Co == complet) -> Complet = true ; Complet = false ),
    include(garder, Codes1, Gardes),
    maplist(un_code(Langue, Reg, Complet, K, Version, Usage, Lu, Cat), Gardes, Js0),
    rang_1_puis_rang_2(Js0, Js),
    findall(E, ( member(code(N, suffisante_ecartee, Det, _), Codes1), fondements_des_refutations(K, N, suffisante_ecartee, Det, Det1),
                 member(R, Det1), un_ecarte(N, R, E) ), Ecartes).

garder(code(_, St, _, _)) :- St \== sans_suffisante.

% B4 (protocole 1.7) : les codes de rang 1, puis ceux de rang 2 ; l'ordre reçu est gardé à l'intérieur de chaque rang
rang_1_puis_rang_2(Js0, Js) :- partition(de_rang_1, Js0, Premiers, Seconds), append(Premiers, Seconds, Js).
de_rang_1(J) :- get_dict(usage, J, U), get_dict(rang, U, 1).

% diagnostic_des_codes(+Codes, -CompletDiagnostique, -NecessairesInterrompues) : la complétude diagnostique d'un ensemble de codes du
% noyau, sans_suffisante compris : le calcul de la nécessaire de chaque code est terminé (ou absent, ou mal formé : non calculé n'est pas
% interrompu) ; le nombre de codes dont la nécessaire est interrompue(_). Une annexe hors de la forme du noyau est un domain_error.
diagnostic_des_codes(Codes, CompletDiag, N) :-
    must_be(list, Codes),
    findall(x, ( member(C, Codes), ( C = code(_, _, _, annexe(_, Ne)) -> true ; domain_error(codes_du_noyau, C) ), Ne = interrompue(_) ), Xs),
    length(Xs, N),
    ( N =:= 0 -> CompletDiag = true ; CompletDiag = false ).

% reglage(Budget, DelaiMs, EnRetard) ou reglage(Budget, DelaiMs, EnRetard, Verdicts) : Verdicts, les verdicts du vérificateur
% par preuve, [Empreinte-accepte|rejete|non_verifie] (l'empreinte est variant_sha1 de la preuve) ; sans eux, aucune preuve n'est vérifiée
% reglage(B, D, E, Vs, VsMoins) : VsMoins, les verdicts sous K⁻ (garde C_E) ; les formes /3 et /4 valent VsMoins = []
reglage_complet(reglage(B, D, E), r(B, D, E, [], [])) :- !.
reglage_complet(reglage(B, D, E, Vs), r(B, D, E, Vs, [])) :- !.
reglage_complet(reglage(B, D, E, Vs, VsM), r(B, D, E, Vs, VsM)) :- !.
reglage_complet(R, _) :- domain_error(reglage, R).

% --- La vérification non commencée -----------------------------------------------------------------------------------------
% codage.pl rend `rejete_par_le_verificateur` dès qu'une preuve n'est pas acceptée : la commande ne commence plus de vérification
% passé le délai du document, et note alors « non_verifie » pour chaque preuve non examinée. Un code dont aucune preuve n'est
% rejetée, et dont une preuve au moins est ainsi non vérifiée, n'est pas rejeté par le vérificateur : son calcul s'est arrêté
% avant la fin de la vérification. Il devient `incomplet` (complet: faux) ; ses preuves restent restituées, non vérifiées. Sa condition
% nécessaire reste celle que le calcul a donnée (F-27 : elle est un calcul séparé, qui ne dépend pas de la vérification ; avant la 1.3
% elle était dite null).

reclasser(Verdicts, code(N, rejete_par_le_verificateur, Det, annexe(_, Ne)), code(N, incomplet, Det, annexe(incomplet, Ne))) :-
    is_list(Det), Det \== [], forall(member(P, Det), P = preuve(_, _, _, _, _, _)),
    findall(V, ( member(P, Det), verdict_de(Verdicts, P, V) ), Vs),
    \+ memberchk("rejete", Vs), memberchk("non_verifie", Vs), !.
reclasser(_, C, C).

% preuves_qui_comptent_du_code(+FamilleJustifiee, +Notation, +Langue, +Preuves, -Comptent) : codage:preuves_qui_comptent/5, la règle
% même, d'après la requête de l'index ; sans famille justifiée, toutes les preuves
preuves_qui_comptent_du_code(FJ, N, Langue, Ps, Comptent) :-
    (   FJ == true, Ps \== []
    ->  requete_du_code(N, Langue, _, Qs, Famille),
        codage:preuves_qui_comptent(Famille, Qs, Langue, Ps, Comptent)
    ;   Comptent = Ps
    ).

% le verdict noté d'une preuve : échoue si aucun n'a été noté (la preuve n'a pas été examinée par la suite d'un rejet)
verdict_de(Verdicts, P, V) :- variant_sha1(P, H), memberchk(H-V, Verdicts).

% --- Un code -----------------------------------------------------------------------------------------------------------

% un_code/10 : le code du protocole : celui du 1.1 (un_code_1_1/8, inchangé), auquel s'ajoutent usage (code, avec son rang : 1.7) et
% appui_lexical et rang (1.7) de chaque preuve ; avec la source des témoins (1.9), temoins, type_preuve et sans_lien_lexical de chaque
% preuve et usage.sans_lien_lexical, et meme_sens_suppose (1.11) : rien d'autre ne change (USAGES_SORTIE § 1)
% un_code/8 : la même sans source de témoins ni catégorie (comme codes_vers_json/5) : la forme d'avant la 1.9 ; un_code/10 : avec la
% catégorie (1.10) et les identités de chaque preuve
un_code(Langue, Reg, DocComplet, K, Kversion, Usage, Code, J) :-
    un_code(Langue, Reg, DocComplet, K, Kversion, Usage, sans_temoins, sans_categorie, Code, J).

un_code(Langue, Reg, DocComplet, K, Kversion, Usage, Lu, Cat, Code, J) :-
    un_code_1_1(Langue, Reg, DocComplet, K, Kversion, Usage, Code, J0),
    Code = code(N, St, Det, _),
    preuves_du_detail(St, Det, Ps),
    get_dict(satisfaction, J0, Sat0), get_dict(preuves, Sat0, PJs0),
    maplist(avec_appui_lexical, Ps, PJs0, PJs1),
    maplist(avec_rang(K), Ps, PJs1, PJs2),
    preuves_temoignees(Lu, N, Ps, PJs2, PJs),
    rang_du_code_json(PJs, Rang),
    classe_du_code_json(PJs, ClasseCode),
    sans_appui_lexical_accepte(Ps, PJs, SansAppui),
    get_dict(exploitabilite, J0, Expl), get_dict(exploitable, Expl, Exploitable), get_dict(complet, J0, CodeComplet),
    get_dict(compilation, J0, Compilation), get_dict(statut, Compilation, CompStS), atom_string(CompSt, CompStS),
    usage_d_un_code(St, Exploitable, CodeComplet, ClasseCode, SansAppui, CompSt, Rang, UsageDuCode),
    usage_temoigne(Lu, PJs, ClasseCode, UsageDuCode, UsageJ),
    J1 = J0.put(satisfaction, Sat0.put(preuves, PJs)).put(usage, UsageJ),
    avec_categorie(Cat, Langue, DocComplet, K, Kversion, Usage, Code, Ps, J1, J2),
    (   Lu = lu(_, _, _, _, _, [_|_]), CodeComplet == true, perimetre_du_code(Lu, Ps, PJs, Perimetre)
    ->  J = J2.put(perimetre_appui, Perimetre)
    ;   J = J2
    ).

% --- Les identités et la catégorie (protocole 1.10) --------------------------------------------------------------------------

% requete_du_code(+Notation, +Langue, -Type, -Suffisante, -Famille) : la requête de la notation, d'après l'index
requete_du_code(N, L, Type, Qs, Famille) :-
    (   requetes_index:requete_compilee(N, L, Type, Qs, _, _, _, Famille) -> true
    ;   existence_error(requete_compilee, N-L)
    ).

% identites_des_preuves(+Suffisante, +Preuves, -Identites) : par preuve, la liste JSON de ses paires libres liées (A.4), triée
identites_des_preuves(_, [], []) :- !.
identites_des_preuves(requete(_, F), Ps, Identites) :- !,
    paires_libres(F, Paires),
    maplist(identites_json(Paires), Ps, Identites).
identites_des_preuves(Q, _, _) :- domain_error(suffisante_d_un_code_prouve, Q).

identites_json(Paires, P, Js) :-
    identites_de_preuve(Paires, P, Is),
    maplist(identite_json, Is, Js0),
    map_list_to_pairs(get_dict(variables), Js0, Paires0), keysort(Paires0, Triees), pairs_values(Triees, Js).
identite_json(identite(X, Y, Nature, Classes), _{variables: [Xs, Ys], nature: N, classes: C}) :-
    nom_de_variable(X, Xs), nom_de_variable(Y, Ys),
    atom_string(Nature, N), atom_string(Classes, C).
nom_de_variable(V, S) :- cle_variable(V, K), format(string(S), "~w", [K]).

avec_identites(Is, PJ0, PJ) :- PJ = PJ0.put(identites, Is).

avec_categorie(sans_categorie, _, _, _, _, _, _, _, J, J) :- !.
avec_categorie(categories(Strates, Versions), Langue, DocComplet, K, Kversion, Usage, code(N, St, _, _), Ps, J0, J) :-
    requete_du_code(N, Langue, Type, Qs, Famille),
    identites_des_preuves(Qs, Ps, Identites),
    get_dict(satisfaction, J0, Sat0), get_dict(preuves, Sat0, PJs0),
    maplist(avec_identites, Identites, PJs0, PJs),
    get_dict(qualification, J0, Q), get_dict(famille_justifiee, Q, FJ),
    (   FJ == true, Ps \== []
    ->  ( codage:famille_de_requete_justifiee(Famille, Qs, Langue, Regime) -> true ; domain_error(regime_d_une_famille_justifiee, N-Langue) )
    ;   Regime = aucun
    ),
    maplist(preuve_de_categorie(Regime, Qs), Ps, PJs, Preuves),
    (   Strates \== [], Ps \== [] -> signature(Type, Qs, Signature) ; Signature = aucune ),
    versions_du_code(FJ, N, Langue, Fidelite, VersionsDuLibelle),
    cloture_postulee_du_code(K, Ps, Cloture),
    k_masque_l_incertain(K, Kversion, Masque),
    get_dict(compilation, J0, Comp), get_dict(statut, Comp, CompS), atom_string(CompSt, CompS), get_dict(raisons, Comp, CompRs),
    renforcement:part_compilee(CompRs, Part), ( Part = renforcee(_) -> Renforcee = true ; Renforcee = false ),
    ( Usage == "tests" -> KEssai = true ; KEssai = false ),
    get_dict(usage, J0, U), get_dict(classe, U, ClasseUsage), get_dict(rang, U, Rang),
    get_dict(exploitabilite, J0, Expl), get_dict(raison, Expl, RaisonExpl),
    get_dict(complet, J0, CodeComplet),
    categorie_du_code(faits{statut: St, usage: ClasseUsage, exploitabilite: RaisonExpl, code_complet: CodeComplet,
                            document_complet: DocComplet, rang: Rang, compilation: CompSt, renforcee: Renforcee,
                            famille_justifiee: FJ, k_essai: KEssai, cloture: Cloture, masque: Masque, fidelite: Fidelite,
                            preuves: Preuves, langue: Langue, signature: Signature, strates: Strates, versions: Versions},
                      Categorie),
    J = J0.put(satisfaction, Sat0.put(preuves, PJs)).put(categorie, Categorie).put(versions_libelle, VersionsDuLibelle).

% versions_du_code(+FamilleJustifiee, +Notation, +Langue, -Fidelite, -Json) (1.10, VER-26) : sans famille justifiée, la fidélité n'est pas
% calculée (non_evaluee) et le champ est null ; sinon la fidélité est celle du statut, et le champ dit l'état de chaque version
versions_du_code(false, _, _, non_evaluee, null).
versions_du_code(true, N, Langue, Fidelite, Js) :-
    fidelite_des_versions(N, Langue, Fidelite),
    codage:etats_des_versions_du_code(N, Etats),
    maplist(etat_de_version_json, Etats, Js0),
    map_list_to_pairs(get_dict(langue), Js0, Paires0), keysort(Paires0, Triees), pairs_values(Triees, Js).
etat_de_version_json(version(L, Etat, _), _{langue: LS, etat: ES, raison: R}) :-
    atom_string(L, LS),
    etat_et_raison(Etat, ES, R).
etat_et_raison(absente, "absente", null).
etat_et_raison(formalisee, "formalisee", null).
etat_et_raison(contredite(S), "contredite", R) :- terme_texte(S, R).
etat_et_raison(non_formalisee(S), "non_formalisee", R) :- terme_texte(S, R).

% ce que la décision lit d'une preuve : acceptée par le vérificateur, ses natures d'hypothèse (B.2), si elle est dans le régime
% d'identité de l'approbation (false sans approbation), et son rang
preuve_de_categorie(Regime, Qs, P, PJ, preuve(Acceptee, Natures, Dans, Rang)) :-
    get_dict(rang, PJ, Rang),
    ( get_dict(verificateur, PJ, "accepte") -> Acceptee = true ; Acceptee = false ),
    get_dict(appui_lexical, PJ, ClasseS), atom_string(Classe, ClasseS),
    classes_des_appuis_lexicaux(P, Cs), ( Cs == [] -> Avec = false ; Avec = true ),
    natures_de_la_preuve(P, Classe, Avec, Natures),
    (   Regime \== aucun, Qs = requete(_, F), preuve_dans_le_regime(Regime, F, P) -> Dans = true ; Dans = false ).

% preuves_temoignees(+Lu, +Notation, +PreuvesDuNoyau, +PreuvesJson, -PreuvesJson) : les témoins (1.9) puis, d'après eux,
% meme_sens_suppose (1.11)
preuves_temoignees(sans_temoins, _, _, PJs, PJs) :- !.
preuves_temoignees(Lu, N, Ps, PJs0, PJs) :-
    maplist(avec_temoins(Lu), Ps, PJs0, PJs1),
    maplist(avec_meme_sens(N), Ps, PJs1, PJs).
usage_temoigne(sans_temoins, _, _, U, U) :- !.
usage_temoigne(_, PJs, Classe, U0, U) :- sans_lien_lexical_du_code(PJs, Classe, Sans), U = U0.put(sans_lien_lexical, Sans).

% avec_appui_lexical(+PreuveDuNoyau, +PreuveJson, -PreuveJson) : la classe de la preuve (USAGES_SORTIE § 2)
avec_appui_lexical(P, PJ0, PJ) :-
    classe_d_une_preuve(P, Classe), atom_string(Classe, Lex), PJ = PJ0.put(appui_lexical, Lex).

% avec_rang(+K, +PreuveDuNoyau, +PreuveJson, -PreuveJson) : le rang de la preuve (A1, A3)
avec_rang(K, P, PJ0, PJ) :- rang_d_une_preuve(K, P, Rang), PJ = PJ0.put(rang, Rang).

% --- Les deux rangs (protocole 1.7 ; docs/USAGES_SORTIE.md, § 3, règle 5) ---------------------------------------------------

% k_rangs(+K, -Publication) : "publies" si le module de K définit rang_relation/2 (même sans aucun fait), "absents" sinon (K == none
% compris : sans module de K). Comme pour C_E (alias_refutes.pl) : un prédicat hérité de `user` ou de `system` n'est pas celui de K.
k_rangs(K, Publication) :-
    must_be(atom, K),
    ( k_definit_les_rangs(K) -> Publication = "publies" ; Publication = "absents" ).
k_definit_les_rangs(K) :-
    K \== none,
    predicate_property(K:rang_relation(_, _), defined),
    \+ rangs_herites(K).
rangs_herites(K) :-
    herite_de_user_ou_system(K, rang_relation(_, _)).

% Héritage de `user` ou de `system` : la règle de C_E, alias_refutes:herite_de_user_ou_system/2 (une seule copie). Un prédicat
% que K définit lui-même, ou qu'il importe d'un autre module, est celui de K, même si `user` l'importe depuis K (use_module de
% connaissances_k sans liste vide) ; avant cette règle, ce K était pris pour un héritier et la sortie disait "sans_objet" et
% "absents" sans erreur. Limite (celle de C_E) : un K qui importerait EXPLICITEMENT un prédicat que `user` importe aussi, du même
% module, est tenu pour héritier ; aucun K passé à la sortie ne le fait.
herite_de_user_ou_system(K, H) :-
    alias_refutes:herite_de_user_ou_system(K, H), !.

% second_rang(+K, -Valeur) (protocole 1.8) : ce que la sortie d'une passe unique dit du second rang, d'après les termes
% regle_pivot_dbnary et pivot_rang_2 du manifeste du K chargé (K:manifeste/1). Règle à deux rangs (0.2 ou 0.2.2) et cache, ou
% sans terme pivot_rang_2 (K construit avant ce terme : le second rang y est caché ; Révision 9 ter) -> "non_calcule" (mode
% opérationnel) ; règle à deux rangs et visible_marque -> "passage_unique" ; une autre règle (0.1, qui écrit aussi pivot_rang_2(cache) : tous les sens y
% sont visibles), pas de terme de règle, un K sans manifeste (adaptateur historique) ou K == none -> "sans_objet".
% Aucun repli : une valeur inconnue d'un des deux termes, ou un terme répété, est une erreur. "calcule" et "interrompu" ne sont
% écrits que par la fusion des deux passes (fusion_rangs.pl).
second_rang(K, Valeur) :-
    must_be(atom, K),
    (   k_definit_le_manifeste(K)
    ->  K:manifeste(Manifeste),
        must_be(list, Manifeste),
        % les valeurs connues sont celles du constructeur (k/transformer.pl), que le chemin de la commande ne charge pas
        terme_du_pivot(Manifeste, regle_pivot_dbnary,
                       [pivot_traduction_anglaise_0_1, pivot_sens_a_sens_0_2, pivot_sens_a_sens_0_2_2], Regle),
        terme_du_pivot(Manifeste, pivot_rang_2, [cache, visible_marque], Rang2),
        second_rang_des_termes(Regle, Rang2, Valeur)
    ;   Valeur = "sans_objet"
    ).
% la valeur du terme Nom/1 du manifeste, ou `absent`
terme_du_pivot(Manifeste, Nom, Connues, Valeur) :-
    Terme =.. [Nom, X],
    findall(X, member(Terme, Manifeste), Xs),
    (   Xs == [] -> Valeur = absent
    ;   Xs = [V], atom(V), memberchk(V, Connues) -> Valeur = V
    ;   atom_concat(Nom, '_du_manifeste', Domaine), domain_error(Domaine, Xs)
    ).
second_rang_des_termes(Regle, Rang2, Valeur) :-
    (   regle_a_deux_rangs(Regle), memberchk(Rang2, [cache, absent]) -> Valeur = "non_calcule"
    ;   regle_a_deux_rangs(Regle), Rang2 == visible_marque -> Valeur = "passage_unique"
    ;   Valeur = "sans_objet"
    ).
% les règles du pivot dont le K garde un second rang (docs/PIVOT_SENS_A_SENS.md, précision 0.2.2)
regle_a_deux_rangs(pivot_sens_a_sens_0_2).
regle_a_deux_rangs(pivot_sens_a_sens_0_2_2).
% comme pour rang_relation/2 : un prédicat hérité de `user` ou de `system` n'est pas celui de K
k_definit_le_manifeste(K) :-
    K \== none,
    predicate_property(K:manifeste(_), defined),
    \+ manifeste_herite(K).
manifeste_herite(K) :-
    herite_de_user_ou_system(K, manifeste(_)).

% A1 : rang_d_une_preuve(+K, +Preuve, -Rang) : 2 si au moins une hypothèse de la preuve (les siennes, pas celles du code) porte sur un
% fait de rang 2 ; 1 sinon. Le rang est celui du fait (docs/PIVOT_SENS_A_SENS.md, § 3 bis), lu dans la provenance prov_k(L, _) de son
% fondement : 2 si L cite au moins une relation rel(R) et que toutes celles qu'elle cite sont de second rang ; les autres éléments de L
% sont ignorés. Toutes les hypothèses et toutes leurs relations sont lues : un rang publié autre que 2 reste une erreur.
rang_d_une_preuve(K, preuve(_, _, _, _, _, Hs), Rang) :- !,
    must_be(list, Hs),
    (   k_definit_les_rangs(K)
    ->  findall(RangDuFait, ( member(hyp(_, connaissance(_, prov_k(Items, _), _)), Hs), rang_d_une_provenance(K, Items, RangDuFait) ),
                Rangs),
        ( memberchk(2, Rangs) -> Rang = 2 ; Rang = 1 )
    ;   Rang = 1
    ).
rang_d_une_preuve(_, P, _) :- domain_error(preuve_du_noyau, P).

rang_d_une_provenance(K, Items, Rang) :-
    findall(R, member(rel(R), Items), Rs0),
    sort(Rs0, Rs),
    include(relation_de_second_rang(K), Rs, Seconds),
    ( Rs \== [], Seconds == Rs -> Rang = 2 ; Rang = 1 ).

% controler_les_rangs(+K, +Version) : K qui publie les rangs ne publie que des rang_relation(R, 2) : tout autre rang, d'une
% relation citée ou non, est une erreur dès le premier document. Tout le prédicat est lu une fois par processus et par K : le
% succès est mémorisé sous la version de K (empreinte comprise) et, comme la signature de K du noyau, la génération du
% prédicat ; un échec n'est pas mémorisé.
:- dynamic rangs_controles/3.
controler_les_rangs(K, Version) :-
    (   \+ k_definit_les_rangs(K) -> true
    ;   ( predicate_property(K:rang_relation(_, _), last_modified_generation(G)) -> true ; G = statique ),
        (   rangs_controles(K, Version, G) -> true
        ;   (   K:rang_relation(R, N), N \== 2
            ->  findall(M, K:rang_relation(R, M), Ms0), sort(Ms0, Ms), domain_error(rang_de_relation_publie, R-Ms)
            ;   assertz(rangs_controles(K, Version, G))
            )
        )
    ).

% K publie rang_relation(R, 2) seulement : un autre rang pour une relation citée est une erreur, jamais ignoré
relation_de_second_rang(K, R) :-
    must_be(atomic, R),
    findall(N, K:rang_relation(R, N), Ns0), sort(Ns0, Ns),
    (   Ns == [] -> fail
    ;   Ns == [2] -> true
    ;   domain_error(rang_de_relation_publie, R-Ns)
    ).

% A2 : rang_d_un_code(+RangsDesPreuvesAcceptees, -Rang) : 1 si l'une est de rang 1 ou s'il n'y en a aucune ; 2 si toutes sont de rang 2
rang_d_un_code(Rangs, Rang) :-
    must_be(list(oneof([1, 2])), Rangs),
    ( ( Rangs == [] ; memberchk(1, Rangs) ) -> Rang = 1 ; Rang = 2 ).
rang_du_code_json(PJs, Rang) :-
    findall(R, ( member(PJ, PJs), get_dict(verificateur, PJ, "accepte"), get_dict(rang, PJ, R) ), Rs),
    rang_d_un_code(Rs, Rang).

un_code_1_1(Langue, r(Budget, Delai, EnRetard, Verdicts, VerdictsMoins), DocComplet, K, Kversion, Usage, code(N, St, Det, annexe(Co, Ne)), J) :-
    ( St \== conditionnel_par_derivation -> true ; domain_error(statut_du_protocole_1_1, St) ),
    format(string(Notation), "~w", [N]),
    compilation(N, Langue, CompSt, CompRs, _, CompRaw),
    famille_justifiee(N-Langue, FJ),
    preuves_du_detail(St, Det, Ps),
    maplist(preuve_json(Verdicts), Ps, PJs),
    hypotheses_des_preuves(Ps, Hs),
    maplist(hypothese_json, Hs, HJs),
    ( Co == complet -> CodeComplet = true ; Co == incomplet -> CodeComplet = false ; domain_error(complet_du_code, Co) ),
    necessaire(Ne, Nec, NecEtat),                         % la nécessaire, d'après son propre calcul
    ( Ne = interrompue(_) -> CodeCompletDiag = false ; CodeCompletDiag = true ),
    preuves_qui_comptent_du_code(FJ, N, Langue, Ps, Comptent),                       % 1.10 (W1) : celles du régime d'identité
    % établi sans aucune preuve du régime : un statut et une politique qui ne vont pas ensemble, jamais un code exploitable
    (   St == etabli, Ps \== [], Comptent == [] -> throw(error(erreur_interne(etabli_sans_preuve_du_regime(N, Langue)),
                                                              context(sortie_noyau:codes_vers_json/7, _)))
    ;   true ),
    cloture_postulee_du_code(K, Ps, Cloture),                                      % Q-A4 (a)
    k_masque_l_incertain(K, Kversion, Masque),                                       % Q-A2 (a), R2-3
    % les versions du libellé (versions_libelle.pl) : dites d'un code établissable dont la famille est justifiée. Leur raison s'ajoute aux
    % autres causes, sans en remplacer (A5) : quand elles seules retirent « etabli », les causes d'un code établi sont calculées aussi
    (   St == etablissable, FJ == true -> codage:versions_bloquantes(N, Langue, Bloquantes) ; Bloquantes = [] ),
    couverture_du_regime(St, FJ, N, Langue, Ps, Couvert),                                % 1.10 (A.3) : la cause d'un etablissable
    statut_avant_les_versions(St, Bloquantes, CompRaw, Couvert, St0),
    qualification_alias_refutes_du_code(K, St0, Hs, Comptent, VerdictsMoins, QCE),       % C_E (SPEC_CE, § 3) : lot 1, établi sans hypothèse
    exploitabilite(St0, HJs, CompSt, CodeComplet, DocComplet, Usage, FJ, CompRaw, Cloture, Masque, QCE, Couvert, Expl0),
    ajouter_les_versions(Bloquantes, St0, Expl0, Expl),
    % l'interruption du code : le délai du document (le noyau l'a relevée, ou la vérification n'a pas été commencée) ou le budget
    (   ( memberchk(N, EnRetard) ; St == incomplet, Ps \== [] )
    ->  ( Ps \== [] -> Interrompu = _{delai_ms: Delai, phase: "verification"} ; Interrompu = _{delai_ms: Delai} )
    ;   Interrompu = _{budget: Budget}
    ),
    fondements_des_refutations(K, N, St, Det, Det1),                                 % Q-A3 (a) : les postulats des réfutations documentaires
    raisons(St, Det1, Co, CompSt, CompRs, Interrompu, HJs, Bloquantes, Raisons),
    atom_string(St, StS), atom_string(CompSt, CompStS),
    qualification_du_code(K, Ps, Hs, Kversion, FJ, Q),
    J = _{notation: Notation,
          satisfaction: _{statut: StS, necessaire: Nec, necessaire_etat: NecEtat, preuves: PJs},
          compilation: _{statut: CompStS, raisons: CompRs},
          qualification: Q,
          exploitabilite: Expl,
          hypotheses: HJs,
          complet: CodeComplet,
          complet_diagnostic: CodeCompletDiag,
          raisons_non_etablissement: Raisons}.

% couverture_du_regime(+St, +FJ, +Notation, +Langue, +Preuves, -Couvert) : pour un code etablissable d'une famille justifiée, au moins
% une preuve est-elle dans le régime d'identité de l'approbation ? (codage:famille_couvre/4, la règle même du statut) ; true ailleurs
couverture_du_regime(etablissable, true, N, Langue, Ps, Couvert) :- !,
    requete_du_code(N, Langue, _, Qs, Famille),
    ( codage:famille_couvre(Famille, Qs, Langue, Ps) -> Couvert = true ; Couvert = false ).
couverture_du_regime(_, _, _, _, _, true).

% qualification_alias_refutes_du_code(+K, +St, +Hs, +Ps, +VerdictsMoins, -Q) : la garde C_E ne vaut que pour un code `etabli` sans hypothèse (lot 1) ;
% sans module de K (version seule), aucun alias réfuté. Sur un K sans alias réfuté : aucun, sans coût.
qualification_alias_refutes_du_code(K, St, Hs, Ps, VerdictsMoins, Q) :-
    (   St == etabli, Hs == [], K \== none
    ->  alias_refutes:qualification_alias_refutes(K, Ps, VerdictsMoins, Q)
    ;   Q = aucun
    ).

% --- La qualification d'un code (NOYAU 0.4, § 7) -------------------------------------------------------------------------------
% connaissances_non_attestees, connaissances_contestees : les faits que les hypothèses de ses preuves emploient (une hypothèse
% connaissance(Fait, …) nomme son fait ; une négation non établie, ses faits non certains, chacun classé d'après K:fondement/2), et
% ceux dont dépend chacune de leurs contraintes (B1, tranche 2 : voir faits_de_contrainte/4) ;
% postulats : les postulats que ses preuves emploient (les faits de leurs chemins cités, de leur exhaustivité, et ceux dont dépend chacune
% de leurs contraintes), d'après K:fondement/2 ; une liste vide dit « aucun », non « indisponible » (null est réservé à noyau-0.3).

qualification_du_code(K, Ps, Hs, Kversion, FJ, _{k: Kversion, famille_justifiee: FJ, connaissances_non_attestees: Na,
                                               connaissances_contestees: Co, postulats: Po}) :-
    findall(N-F, ( member(hyp(Nat, Ct), Hs), fait_non_certain(K, Nat, Ct, N, F) ), NFs0),
    findall(N-F, ( member(P, Ps), fait_de_contrainte_de_preuve(K, P, F), K:fondement(F, hypothese(N, _, _)) ), NFs1),
    append(NFs0, NFs1, NFs),
    findall(S, ( member(connaissance_non_attestee-F, NFs), format(string(S), "~q", [F]) ), Na0), sort(Na0, Na),
    findall(S, ( member(connaissance_contestee-F, NFs), format(string(S), "~q", [F]) ), Co0), sort(Co0, Co),
    findall(Id, ( member(P, Ps), postulats_de_preuve(K, P, Id) ), Po0), sort(Po0, Po).

% le fait d'une hypothèse connaissance(Fait, …) est de la nature de l'hypothèse ; les faits d'une négation non établie sont classés
% un par un, d'après K:fondement/2 (la nature de l'hypothèse est celle du plus fort : contestée si l'un l'est)
fait_non_certain(_, Nat, connaissance(F, _, _), Nat, F).
fait_non_certain(K, _, negation_non_etablie(_, _, Fs), N, F) :-
    member(F, Fs),
    (   K == none -> domain_error(k_pour_classer_un_fait, F) ; true ),
    findall(Nat, K:fondement(F, hypothese(Nat, _, _)), [N]).

% les postulats d'une preuve : le fondement postulat(Id, _) d'un fait de ses chemins cités (sens du mot et du type, pas, exhaustivité
% d'une couverture) ; la liste des faits est celle du vérificateur (§ 5 : V4), relue ici pour dire ce que la preuve emploie
postulats_de_preuve(K, P, Id) :- postulat_de_preuve(K, P, _, Id).

% postulat_de_preuve(+K, +Preuve, -Fait, -Id) : le fait F de la preuve (ceux de postulats_de_preuve/3) dont le fondement est postulat(Id, _)
postulat_de_preuve(K, preuve(_, Vs, _, _, Js, _), F, Id) :-
    (   K == none -> domain_error(k_pour_les_postulats, preuve)
    ;   Vs = [_, _, _, langues(LT, LQ)] -> true
    ;   domain_error(versions_de_la_preuve, Vs)
    ),
    (   member(j(_, A, appui(_, _, _, Lien)), Js), atome_cat_type(A, Cat, T),
        fait_du_lien(K, LT, LQ, Cat, T, Lien, F)
    ;   fait_de_contrainte_de_preuve(K, preuve(_, Vs, _, _, Js, _), F)                    % B1 : ceux dont dépendent les contraintes
    ),
    findall(F0, K:fondement(F, F0), [postulat(Id, _)]).

% Q-A4 (a), 19/12 : la preuve emploie-t-elle une clôture postulée ? un fait exhaustif(_) (clôture de désignation exhaustif(designe(L, C)) ou
% clôture lexicale exhaustif(sens(L, Cat, W))) dont le fondement est un postulat, parmi les faits que postulats_de_preuve/3 parcourt
% (chemins cités, exhaustivités, faits des contraintes : B1). Les postulats d'une autre forme (inclusion, distincts, alias) n'y comptent pas.
preuve_a_cloture_postulee(K, P) :-
    postulat_de_preuve(K, P, F, _), nonvar(F), F = exhaustif(_), !.

% B1 (NOYAU 0.4, « Tranche 2 après la revue sémantique » ; § 7) : les faits de K dont dépend chaque contrainte d'une preuve. La justification
% documentaire(I1, I2, Src, Cles1, Cles2) porte les clés des noms admissibles de chaque classe (la preuve ne porte pas le graphe : un nom de classe qui ne
% désigne ni I1 ni I2 conditionne pourtant la distinction, car chaque nom admissible doit avoir une désignation certainement close). Seuls des faits
% certains fondent une distinction documentaire (§ 6) : ils peuvent grossir `postulats`, jamais `connaissances_*` ; ils sont pourtant classés par le
% même code, d'après K:fondement/2, sans exception.
fait_de_contrainte_de_preuve(K, preuve(_, Vs, _, _, Js, _), F) :-
    (   K == none -> domain_error(k_pour_les_postulats, preuve)
    ;   Vs = [_, _, _, langues(LT, _)] -> true
    ;   domain_error(versions_de_la_preuve, Vs)
    ),
    member(j(_, _, contrainte(J)), Js),
    faits_de_contrainte(K, LT, J, Fs), member(F, Fs).

% faits_de_contrainte(+K, +LT, +Justification, -Faits) : les faits dont dépend la justification d'une contrainte, triés. Une justification
% qui ne s'appuie sur aucun fait de K (etablie(…), nombre(…), egalite, hypothese) n'en a aucun. Pour documentaire(I1, I2, Src, Cles1, Cles2) :
%   - les désignations closes de chaque classe : pour chaque clé citée, exhaustif(designe(LT, C)) et tous les designe(LT, C, J) de Dom(LT, C) ;
%     les candidats de la classe sont les individus de ces désignations ;
%   - pour chaque couple de candidats, un témoin canonique : un fait distincts certain entre leurs classes d'alias certains, et les pas
%     d'alias certains qui y mènent (le moins de faits postulés, puis le moins de faits, puis l'ordre standard) ; pour le couple cité, la source
%     du témoin est Src. Un couple cité sans témoin est une erreur : la justification ne vient pas de ce K.
faits_de_contrainte(K, LT, documentaire(I1, I2, Src, Ns1, Ns2), Fs) :- !,
    must_be(list(atomic), Ns1), must_be(list(atomic), Ns2),
    ( Ns1 \== [], Ns2 \== [] -> true ; domain_error(cles_de_documentaire, documentaire(I1, I2, Src, Ns1, Ns2)) ),
    cloture_des(K, LT, Ns1, FA, CA), cloture_des(K, LT, Ns2, FB, CB),
    (   temoin_distincts(K, I1, I2, Src, W0) -> true
    ;   domain_error(documentaire_sans_temoin_dans_k, documentaire(I1, I2, Src))
    ),
    findall(W, ( member(J1, CA), member(J2, CB), \+ ( J1 == I1, J2 == I2 ), temoin_distincts(K, J1, J2, _, W) ), Ws),
    append([FA, FB, W0|Ws], Fs0), sort(Fs0, Fs).
faits_de_contrainte(_, _, J, []) :-
    (   J = etablie(_) ; J = nombre(_) ; J == egalite ; J == hypothese ), !.
faits_de_contrainte(_, _, J, _) :- domain_error(justification_de_contrainte, J).

% la clôture de clés de noms : leurs exhaustivités, leurs designe, et les candidats qu'elles désignent ; une clé sans exhaustif(designe) est une erreur
cloture_des(K, LT, Cs, Fs, Cands) :-
    findall(F, ( member(C, Cs),
                 (   F = exhaustif(designe(LT, C))
                 ;   satisfaction:dom_designe(K, LT, C, Dom), member(J, Dom), F = designe(LT, C, J) ) ),
            Fs0),
    sort(Fs0, Fs),
    forall(member(C, Cs), ( K:exhaustif(designe(LT, C)) -> true ; domain_error(cle_de_documentaire_sans_cloture, designe(LT, C)) )),
    findall(J, ( member(C, Cs), satisfaction:dom_designe(K, LT, C, Dom), member(J, Dom) ), Js0), sort(Js0, Cands).

% le témoin canonique de la distinction de J1 et J2 : les faits (triés) du moins coûteux des triplets (chemin d'alias certains de J1 à X,
% fait distincts certain entre X et Y, chemin d'alias certains de J2 à Y) ; Src, si elle est donnée, est la source du fait distincts
temoin_distincts(K, J1, J2, Src, Fs) :-
    chemins_certains(K, J1, As), chemins_certains(K, J2, Bs),
    findall(c(NP, Len, Fs1)-Fs1,
            ( member(X-c(NPa, La, Fa), As), member(Y-c(NPb, Lb, Fb), Bs),
              (   satisfaction:distincts_k(K, X, Y, S), F = distincts(X, Y, S)
              ;   satisfaction:distincts_k(K, Y, X, S), F = distincts(Y, X, S) ),
              ( var(Src) -> true ; S == Src ),
              satisfaction:fait_certain(K, [], F),
              ( postulat_de(K, F) -> NPf = 1 ; NPf = 0 ),
              NP is NPa + NPb + NPf, Len is La + Lb + 1,
              append([[F], Fa, Fb], Fs0), sort(Fs0, Fs1) ),
            Cs),
    msort(Cs, [_-Fs|_]).
postulat_de(K, F) :- findall(F0, K:fondement(F, F0), [postulat(_, _)]).

% les chemins d'alias certains depuis I : [J-c(NbPostules, Longueur, Faits)], le meilleur par individu J atteint (I compris, chemin vide),
% par une relaxation jusqu'au point fixe ; l'ordre est le coût (postulés, longueur), puis l'ordre standard de la liste de faits
chemins_certains(K, I, Best) :- relaxer_chemins(K, [I-c(0, 0, [])], [I-c(0, 0, [])], Best0), msort(Best0, Best).
relaxer_chemins(_, Best, [], Best) :- !.
relaxer_chemins(K, Best0, Front, Best) :-
    findall(B-c(NP1, L1, [F|Fs0]),
            ( member(A-c(NP0, L0, Fs0), Front),
              satisfaction:alias_pas(K, A, Pas), member(p(B, F, c), Pas),
              ( postulat_de(K, F) -> NP1 is NP0 + 1 ; NP1 = NP0 ), L1 is L0 + 1 ),
            Cand0),
    msort(Cand0, Cand),
    foldl(ameliorer_chemin, Cand, Best0-[], Best1-Neufs),
    relaxer_chemins(K, Best1, Neufs, Best).
ameliorer_chemin(B-C, Best0-N0, Best-N) :-
    (   memberchk(B-C0, Best0)
    ->  (   C @< C0 -> selectchk(B-C0, Best0, Best1), Best = [B-C|Best1], N = [B-C|N0] ; Best = Best0, N = N0 )
    ;   Best = [B-C|Best0], N = [B-C|N0]
    ).

atome_cat_type(nom(_, Ks), nom, Ks).
atome_cat_type(type(_, T), n, T).
atome_cat_type(genre(T), n, T).
atome_cat_type(propriete(_, T), a, T).
atome_cat_type(evenement(_, T), v, T).
atome_cat_type(relation(_, T, _), r, T).

fait_du_lien(K, LT, LQ, Cat, T, couverture(W, _, Chs), F) :-
    (   member(Ch, Chs), fait_du_chemin(K, LT, LQ, Cat, W, T, Ch, F)
    ;   atom(W), K:exhaustif(sens(LT, Cat, W)), F = exhaustif(sens(LT, Cat, W))
    ).
fait_du_lien(K, LT, LQ, Cat, T, chemin(W, Ch), F) :- fait_du_chemin(K, LT, LQ, Cat, W, T, Ch, F).
% les liens d'un nom (NOYAU 0.4, § 6) : les faits designe et alias de ses chaînes, et exhaustif(designe(LT, C)) quand le lien est une désignation
% (R1) ; une désignation par la clé n'emploie aucun fait de K. Cat vaut `nom` et T la liste Ks de l'atome.
fait_du_lien(K, LT, LQ, nom, Ks, designation(C, _, Chs), F) :-
    (   member(Ch, Chs), satisfaction:faits_chaine_nom(K, LT, C, LQ, Ks, Ch, Fs), member(F, Fs)
    ;   F = exhaustif(designe(LT, C)), K:exhaustif(designe(LT, C))
    ).
fait_du_lien(K, LT, LQ, nom, Ks, designation_chaine(C, Ch), F) :-
    satisfaction:faits_chaine_nom(K, LT, C, LQ, Ks, Ch, Fs), member(F, Fs).

fait_du_chemin(K, LT, LQ, Cat, W, T, [S0|Ch], F) :-
    last([S0|Ch], Sn),
    (   atom(W), K:sens(LT, Cat, W, S0), F = sens(LT, Cat, W, S0)
    ;   atom(T), K:sens(LQ, Cat, T, Sn), F = sens(LQ, Cat, T, Sn)
    ;   append(_, [A, B|_], [S0|Ch]), ( K:inclus(A, B) -> F = inclus(A, B) ; F = sous(A, B) )
    ).

% satisfaction.necessaire et satisfaction.necessaire_etat (5e précision ; D32 : un calcul interrompu ne donne jamais de conclusion négative ;
% F-27 : la nécessaire est un calcul séparé, dont la valeur se dit d'après son propre calcul). necessaire(+Annexe, -Valeur, -Etat) :
%   Valeur true   la condition nécessaire est établie (etablie, ou sous hypothèses), même si son calcul a été interrompu ensuite
%          false  elle n'est pas établie au terme d'un calcul COMPLET (ecartee, contradictoire, non_certifiee, inconnue) : un
%                 non-établissement, pas une réfutation
%          null   la requête n'a pas de condition nécessaire (aucune), ou son calcul est interrompu sans conclusion
%                 (interrompue(incomplet)), ou elle est mal formée (mal_formee : elle n'a pas été calculée)
%   Etat   "absente" (aucune), "calculee" (calcul complet), "interrompue" (calcul arrêté avant la fin, quelle que soit la valeur),
%          "mal_formee" : la distinction d'une nécessaire absente et d'un calcul interrompu. Jamais false avec « interrompue ».
% Toute autre annexe (dont l'ancien `incomplet`, que codage.pl n'écrit plus) est un domain_error : pas de repli.
necessaire(Ne, Nec, Etat) :-
    (   Ne == aucune -> Nec = null, Etat = "absente"
    ;   Ne == mal_formee -> Nec = null, Etat = "mal_formee"
    ;   Ne = interrompue(S)
    ->  Etat = "interrompue",
        (   S == incomplet -> Nec = null
        ;   memberchk(S, [etablie, etablie_sous_hypotheses]) -> Nec = true
        ;   domain_error(statut_de_la_condition_necessaire_interrompue, S)
        )
    ;   memberchk(Ne, [etablie, etablie_sous_hypotheses]) -> Nec = true, Etat = "calculee"
    ;   memberchk(Ne, [ecartee, contradictoire, non_certifiee, inconnue]) -> Nec = false, Etat = "calculee"
    ;   domain_error(statut_de_la_condition_necessaire, Ne)
    ).

% le statut de compilation de la requête, et ses raisons : lus dans l'index compilé (jamais recalculés)
% Rs : les raisons en texte (« ~q », ce que la sortie publie) ; Raw : les raisons de l'index telles quelles (termes, ou chaînes si l'index en porte : une
% note bien formée en chaîne « renforcee(r) » équivaut partout au terme, § 5 ter), que lit la raison d'exploitabilité (renforcement:part_compilee/2)
compilation(N, L, St, Rs, Famille, Raw) :-
    (   requetes_index:requete_compilee(N, L, _, _, _, St, Raw, Famille) -> true
    ;   existence_error(requete_compilee, N-L)
    ),
    maplist(terme_texte, Raw, Rs).

% I3, I-5 : la signature exacte de la suffisante est-elle approuvée dans la langue de la requête ? La règle est celle du statut
% (codage:famille_de_requete_justifiee/3)
famille_justifiee(N-L, Bool) :-
    requetes_index:requete_compilee(N, L, _, Qs, _, _, _, Famille),
    !,
    (   codage:famille_de_requete_justifiee(Famille, Qs, L) -> Bool = true ; Bool = false ).
famille_justifiee(N-L, _) :- existence_error(requete_compilee, N-L).

terme_texte(T, S) :- format(string(S), "~q", [T]).

% les preuves : pour les statuts qui en portent, Detail est la liste des preuves du noyau
% un code `incomplet` n'a pas de preuve, sauf celui dont la vérification n'a pas été commencée (reclasser/3) : son détail est alors la
% liste des preuves trouvées, non vérifiées
preuves_du_detail(St, Det, Ps) :-
    (   memberchk(St, [etabli, etablissable, candidat, conditionnel, rejete_par_le_verificateur])
    ->  must_be(list, Det), ( forall(member(P, Det), P = preuve(_, _, _, _, _, _)) -> Ps = Det ; domain_error(preuves, Det) )
    ;   St == incomplet, is_list(Det), Det = [_|_], forall(member(P, Det), P = preuve(_, _, _, _, _, _))
    ->  Ps = Det
    ;   Ps = []
    ).

preuve_json(Verdicts, P, _{referents: Rf, belnap: "V",
                           derivation: _{positive: true, negative: false},
                           certification: _{positive: Pos, negative: false},
                           verificateur: Verif,
                           hypotheses: HJs,
                           terme: T}) :-
    P = preuve(_, _, _, Sigma, _, Hs),
    referents_json(Sigma, Rf),
    maplist(hypothese_json, Hs, HJs),
    % le verdict du vérificateur de cette preuve : accepte, rejete, ou non_verifie (le vérificateur ne l'a pas examinée :
    % codage.pl s'arrête à la première preuve rejetée, ou l'échéance du document était passée) ; il vient des appels de
    % verificateur:verifier/6, jamais d'une déduction
    variant_sha1(P, H),
    (   memberchk(H-Vd, Verdicts) -> Verif = Vd ; Verif = "non_verifie" ),
    % une preuve est une solution certifiable : valeur (1,0) ; C+ : certifiée sans hypothèse et acceptée par le
    % vérificateur (une preuve rejetée a C+ faux)
    ( Hs == [], Verif == "accepte" -> Pos = true ; Pos = false ),
    format(string(T), "~q", [P]).

referents_json(Sigma, Dict) :-
    findall(K-V, ( member(X-Val, Sigma), cle_variable(X, K), format(string(V), "~w", [Val]) ), Ps),
    dict_pairs(Dict, referents, Ps).
cle_variable(v(Nom), K) :- !, ( atom(Nom) -> K = Nom ; term_to_atom(Nom, K) ).
cle_variable(X, K) :- term_to_atom(X, K).

hypotheses_des_preuves(Ps, Hs) :-
    findall(H, ( member(preuve(_, _, _, _, _, L), Ps), member(H, L) ), Hs0), sort(Hs0, Hs).

% une hypothèse du noyau 0.4 : hyp(Nature, Contenu), de nature de la liste fermée (NOYAU 0.4, § 2) : {nature, contenu} ; une
% hypothèse de connaissance connaissance(Fait, Provenance, Conditions) dit aussi fait, provenance et conditions
hypothese_json(hyp(N, Ct), J) :- !,
    natures_hypotheses_1_1(Ns),
    ( atom(N), memberchk(N, Ns) -> true ; domain_error(nature_d_hypothese, N) ),
    must_be(callable, Ct),
    atom_string(N, Nature), format(string(C), "~q", [Ct]),
    (   Ct = connaissance(F, Pv, Cd)
    ->  format(string(Fs), "~q", [F]), format(string(Ps), "~q", [Pv]), format(string(Cs), "~q", [Cd]),
        J = _{nature: Nature, contenu: C, fait: Fs, provenance: Ps, conditions: Cs}
    ;   J = _{nature: Nature, contenu: C}
    ).
hypothese_json(H, _) :- domain_error(hypothese_du_noyau_0_4, H).

% --- Les usages (protocole 1.2 ; docs/USAGES_SORTIE.md) --------------------------------------------------------------------------
% Un classement de présentation, jamais un statut de vérité : il se lit dans les champs du code et ne les modifie pas.
%
% Le lien lexical d'un appui (§ 2) : un jugement j(C, A, appui(_, _, _, Lien)) d'une preuve dont le lien est chemin(W, Ch) (R2, la
% lecture supposée), ou couverture(W, S0, Chs) (R1) ; la chaîne de la couverture est l'unique élément de Chs dont la tête est S0 (s'il
% n'y en a pas exactement un : domain_error, jamais un repli). Les autres liens (cle/1, alias/2, egal, negation/6, contrainte/1) ne sont
% pas lexicaux. La classe d'un appui lexical : mot_egal_type (un seul nœud, mêmes langues, W == T), direct (un seul nœud), inclusion
% (deux nœuds ou plus). La classe d'une preuve est la pire de ses appuis, mot_egal_type > direct > inclusion ; sans appui lexical,
% mot_egal_type (comme dans l'étude, règle b2 sur une liste vide). La classe d'un code est la meilleure de ses preuves acceptées ; null
% sans preuve acceptée.

% classe_d_une_preuve(+Preuve, -Classe) : Classe : mot_egal_type | direct | inclusion
classe_d_une_preuve(P, Classe) :-
    classes_des_appuis_lexicaux(P, Cs),
    pire_classe(Cs, Classe).

% classes_des_appuis_lexicaux(+Preuve, -Classes) : la classe de chacun de ses appuis lexicaux ([] : aucun appui lexical)
classes_des_appuis_lexicaux(preuve(_, Vs, _, _, Js, _), Cs) :-
    must_be(list, Js),
    (   Vs = [_, _, _, langues(LT, LQ)] -> true ; domain_error(versions_de_la_preuve, Vs) ),
    findall(C, ( member(J, Js), J = j(_, A, appui(_, _, _, Lien)), lien_lexical(Lien, W, Ch),
                 type_de_l_atome(A, T), classe_d_un_appui(Ch, LT, LQ, W, T, C) ),
            Cs).

% sans_appui_lexical_accepte(+PreuvesDuNoyau, +PreuvesJson, -Booleen) : true si le code a au moins une preuve acceptée par le
% vérificateur et qu'aucune de ses preuves acceptées n'a d'appui lexical (la classe mot_egal_type y vaut par défaut)
sans_appui_lexical_accepte(Ps, PJs, Sans) :-
    findall(Cs, ( nth1(I, PJs, PJ), get_dict(verificateur, PJ, "accepte"), nth1(I, Ps, P), classes_des_appuis_lexicaux(P, Cs) ), Acceptees),
    (   Acceptees \== [], forall(member(Cs, Acceptees), Cs == []) -> Sans = true ; Sans = false ).

% lien_lexical(+Lien, -Mot, -Chaine) : réussit seulement pour un lien lexical
lien_lexical(chemin(W, Ch), W, Ch).
lien_lexical(couverture(W, S0, Chs), W, Ch) :-
    must_be(list, Chs),
    findall(C, ( member(C, Chs), C = [S0|_] ), Cs),
    (   Cs = [Ch] -> true ; domain_error(couverture_sans_chaine_unique, couverture(W, S0, Chs)) ).

type_de_l_atome(type(_, T), T) :- !.
type_de_l_atome(genre(T), T) :- !.
type_de_l_atome(propriete(_, T), T) :- !.
type_de_l_atome(evenement(_, T), T) :- !.
type_de_l_atome(relation(_, T, _), T) :- !.
type_de_l_atome(A, _) :- domain_error(atome_d_un_appui_lexical, A).

classe_d_un_appui([_], LT, LQ, W, T, Classe) :- !,
    (   LT == LQ, W == T -> Classe = mot_egal_type ; Classe = direct ).
classe_d_un_appui([_, _|_], _, _, _, _, inclusion) :- !.
classe_d_un_appui(Ch, _, _, _, _, _) :- domain_error(chaine_d_un_appui_lexical, Ch).

% la pire classe : mot_egal_type > direct > inclusion ; aucun appui lexical : mot_egal_type
rang_de_classe(mot_egal_type, 0).
rang_de_classe(direct, 1).
rang_de_classe(inclusion, 2).
pire_classe([], mot_egal_type) :- !.
pire_classe(Cs, Classe) :- classe_extreme(Cs, max, Classe).
classe_extreme(Cs, Sens, Classe) :-
    findall(R-C, ( member(C, Cs), rang_de_classe(C, R) ), Ps),
    (   Ps == [] -> domain_error(classes_d_appui_lexical, Cs) ; true ),
    pairs_keys(Ps, Rs),
    (   Sens == max -> max_list(Rs, Rx) ; min_list(Rs, Rx) ),
    rang_de_classe(Classe, Rx).

% classe_d_un_code(+ClassesDesPreuvesAcceptees, -Classe) : la meilleure ; null (l'atome) si aucune preuve n'est acceptée
classe_d_un_code([], null) :- !.
classe_d_un_code(Cs, Classe) :- classe_extreme(Cs, min, Classe).

% la classe du code d'après ses preuves JSON : celles que le vérificateur a acceptées
classe_du_code_json(PJs, Classe) :-
    findall(C, ( member(PJ, PJs), get_dict(verificateur, PJ, "accepte"), get_dict(appui_lexical, PJ, S), atom_string(C, S) ), Cs),
    classe_d_un_code(Cs, Classe).

% usage_d_un_code(+Statut, +Exploitable, +Complet, +ClasseDuCode, +SansAppuiLexical, +StatutDeCompilation, -Usage) : les règles de
% USAGES_SORTIE § 3, dans l'ordre ; la première qui vaut donne l'usage. Total : un statut, une classe d'appui lexical ou un statut de
% compilation qui n'est dans aucune liste est un domain_error. StatutDeCompilation : le statut de compilation de la requête du code
% (protocole:statuts_compilation/1), lu dans l'index par compilation/6 ; la règle 2 exige `compilee` (étape 0 de la V1, 24/12). Quand c'est
% la seule condition de la règle 2 qui manque, la raison de la règle 3 le dit : « définition partielle » (compilation partielle) ou
% « compilation non_prise_en_charge ». SansAppuiLexical vaut true quand aucune preuve acceptée du code n'a d'appui lexical : la raison d'un
% usage appui_lexical_direct le dit alors en clair (USAGES_SORTIE § 2, amendement du 14/12), comme celle de la règle 3 d'un code rétrogradé
% par la compilation. Le manifeste du lot ne compte que les codes appui_lexical_direct (usage_sans_appui_lexical/1).
usage_d_un_code(St, Exploitable, Complet, Classe, SansAppuiLexical, CompSt,
                _{classe: Cl, appui_lexical: Lex, raison: Raison, nature: "presentation"}) :-
    must_be(boolean, Exploitable), must_be(boolean, Complet), must_be(boolean, SansAppuiLexical),
    (   memberchk(Classe, [null, mot_egal_type, direct, inclusion]) -> true ; domain_error(classe_d_appui_lexical, Classe) ),
    (   Classe == null -> Lex = null ; atom_string(Classe, Lex) ),
    (   memberchk(St, [etabli, conditionnel, etablissable, candidat,
                       rejete_par_le_verificateur, incomplet, suffisante_ecartee, contradictoire, non_certifie, suffisante_mal_formee])
    ->  true
    ;   domain_error(statut_des_usages, St)
    ),
    (   atom(CompSt), statuts_compilation(CompSts), memberchk(CompSt, CompSts) -> true ; domain_error(statut_de_compilation, CompSt) ),
    (   Exploitable == true
    ->  Cl = "certifie", Raison = "règle 1 : le code est exploitable"
    ;   conditions_de_la_regle_2_hors_compilation(St, Complet, Classe), CompSt == compilee
    ->  Cl = "appui_lexical_direct",
        (   SansAppuiLexical == true
        ->  raison_sans_appui_lexical(Mention),
            format(string(Raison), "règle 2 : statut ~w, code complet, définition compilée, appui lexical mot_egal_type par défaut : ~s",
                   [St, Mention])
        ;   format(string(Raison), "règle 2 : statut ~w, code complet, définition compilée, appui lexical mot_egal_type", [St])
        )
    ;   memberchk(St, [etabli, conditionnel, etablissable, candidat]), Classe \== null
    ->  Cl = "exploratoire",
        (   conditions_de_la_regle_2_hors_compilation(St, Complet, Classe)
        ->  cause_de_retrogradation(CompSt, Cause),
            format(string(Retrogradation), "règle 3 : statut ~w, au moins une preuve acceptée ; pas appui_lexical_direct : ~s", [St, Cause]),
            (   SansAppuiLexical == true
            ->  raison_sans_appui_lexical(Mention), format(string(Raison), "~s ; ~s", [Retrogradation, Mention])
            ;   Raison = Retrogradation
            )
        ;   format(string(Raison), "règle 3 : statut ~w, au moins une preuve acceptée", [St])
        )
    ;   Cl = "hors_usage",
        (   memberchk(St, [etabli, conditionnel, etablissable, candidat])
        ->  format(string(Raison), "règle 4 : statut ~w, aucune preuve acceptée", [St])
        ;   format(string(Raison), "règle 4 : statut ~w", [St])
        )
    ).

% usage_d_un_code/8 (protocole 1.7) : usage_d_un_code/7 avec le rang du code (rang_d_un_code/2), que l'usage porte. Rang 1 : les règles
% 1 à 4, sans aucun changement (B3). Rang 2 : la règle 5, qui ne retire que les règles 1 et 2 (révision 1) : le code passe aux règles 3
% et 4 comme les autres (exploratoire ou hors_usage).
usage_d_un_code(St, Exploitable, Complet, Classe, SansAppuiLexical, CompSt, Rang, Usage) :-
    must_be(oneof([1, 2]), Rang),
    usage_d_un_code(St, Exploitable, Complet, Classe, SansAppuiLexical, CompSt, Usage0),
    (   Rang == 1
    ->  Usage = Usage0.put(rang, 1)
    ;   regle_5(St, Exploitable, Classe, Usage0, Usage)
    ).

% regle_5/5 : les cas qu'un code de rang 2 ne doit pas présenter lèvent une erreur, jamais une classe choisie en silence :
%   - exploitable (B2 : certifie <=> exploitable, et un code de rang 2 n'est pas certifie) ;
%   - aucune preuve acceptée (A2 : un tel code est de rang 1).
% Ce que les règles 1 ou 2 donneraient (certifie est exclu par B2 ; appui_lexical_direct) devient exploratoire ; la raison d'un code
% exploratoire est celle de la règle 5. Un code que la règle 4 range en hors_usage le reste, avec la raison de la règle 4.
regle_5(St, Exploitable, Classe, Usage0, Usage) :-
    (   Exploitable == true -> domain_error(exploitabilite_d_un_code_de_rang_2, exploitable)
    ;   Classe == null -> domain_error(code_de_rang_2_avec_preuve_acceptee, St)
    ;   true
    ),
    Regle = "règle 5 : rang 2, seules des preuves de second rang",
    (   Usage0.classe == "hors_usage"
    ->  Usage = Usage0.put(rang, 2)
    ;   Usage0.classe == "appui_lexical_direct"
    ->  format(string(Raison), "~s ; aurait été appui_lexical_direct par la ~s", [Regle, Usage0.raison]),
        Usage = Usage0.put(_{classe: "exploratoire", raison: Raison, rang: 2})
    ;   Usage = Usage0.put(_{raison: Regle, rang: 2})
    ).

% ce qui retire appui_lexical_direct à un code qui remplit les autres conditions de la règle 2
cause_de_retrogradation(partielle, "définition partielle (compilation partielle)").
cause_de_retrogradation(non_prise_en_charge, "compilation non_prise_en_charge").

% les conditions de la règle 2 autres que la compilation
conditions_de_la_regle_2_hors_compilation(St, Complet, Classe) :-
    memberchk(St, [etabli, conditionnel]), Complet == true, Classe == mot_egal_type.

% usage_d_un_code/5 et /6 : les anciennes interfaces, sans le statut de compilation. Elles rendent l'usage quand il n'en dépend pas ; quand
% il en dépend (un code non exploitable qui remplit les autres conditions de la règle 2), elles lèvent une erreur : appeler
% usage_d_un_code/7. Aucune valeur n'est supposée dans ce cas.
usage_d_un_code(St, Exploitable, Complet, Classe, Usage) :-
    usage_sans_statut_de_compilation(St, Exploitable, Complet, Classe, false, 5, Usage).
usage_d_un_code(St, Exploitable, Complet, Classe, SansAppuiLexical, Usage) :-
    usage_sans_statut_de_compilation(St, Exploitable, Complet, Classe, SansAppuiLexical, 6, Usage).

% le seul usage qui dépend de la compilation est celui qui vaudrait appui_lexical_direct pour une requête compilée
usage_sans_statut_de_compilation(St, Exploitable, Complet, Classe, SansAppuiLexical, Arite, Usage) :-
    usage_d_un_code(St, Exploitable, Complet, Classe, SansAppuiLexical, compilee, SiCompilee),
    (   SiCompilee.classe == "appui_lexical_direct"
    ->  throw(error(domain_error(usage_sans_statut_de_compilation, St),
                    context(sortie_noyau:usage_d_un_code/Arite,
                            'la règle 2 demande le statut de compilation de la requête : appeler usage_d_un_code/7')))
    ;   Usage = SiCompilee
    ).

% la mention de la raison quand aucune preuve acceptée n'a d'appui lexical ; usage_sans_appui_lexical/1 la reconnaît (le manifeste
% du lot compte les codes appui_lexical_direct qui la portent : l'usage est un schéma fermé, la raison est le seul endroit où la sortie le
% dit. Un code rétrogradé par la compilation porte la mention sans être compté : le compteur reste défini sur appui_lexical_direct)
raison_sans_appui_lexical("aucune preuve acceptée n'a d'appui lexical (preuve par clé, alias ou égalité)").
usage_sans_appui_lexical(Usage) :-
    get_dict(classe, Usage, "appui_lexical_direct"), get_dict(raison, Usage, R),
    raison_sans_appui_lexical(M), sub_string(R, _, _, 0, M).

% --- Les témoins (protocole 1.9 ; docs/CHEMIN_COMPLET_2612.md, I-3, I-5) ------------------------------------------------------------
% Un témoin par jugement j(...) de la preuve (les atomes de la requête satisfaits, contraintes comprises) : ce que la preuve cite, lu
% dans le graphe, jamais reconstruit. La source : source(Graphe, Champ, TexteDuChamp) : le graphe des preuves (celui que le noyau a lu :
% son empreinte est celle de chaque preuve, vérifiée), le champ du document d'où vient le texte analysé ("description" | "texte") et sa
% valeur telle que reçue ; les décalages sont ceux de passage/3, reportés dans ce champ (qui peut commencer par des blancs que la
% lecture retire). Une preuve qui ne correspond pas au graphe (empreinte, assertion absente ou multiple) est une erreur, jamais un
% null. sans_source : un document sans texte de figure ; aucune preuve n'y est possible (une preuve est alors une erreur).
lire_la_source(sans_source, sans_source) :- !.
lire_la_source(source(G, Champ, Brut), Lu) :- !,
    lire_la_source(source(G, Champ, Brut, []), Lu).
% source/4 : de plus, les étiquettes d'appui du lecteur (option de sûreté etiquettes ; docs/ETIQUETTE_APPUI.md), hors du graphe
lire_la_source(source(G, Champ, Brut, Etiquettes), lu(H, G, Champ, Texte, Avance, Etiquettes)) :- !,
    must_be(list, G), must_be(string, Champ), must_be(string, Brut), must_be(list, Etiquettes),
    ( memberchk(texte(Texte), G) -> true ; existence_error(assertion, texte/1) ),
    decalage_du_champ(Brut, Texte, Avance),
    satisfaction:empreinte(G, H).
lire_la_source(S, _) :- domain_error(source_des_temoins, S).

% le texte analysé est le champ sans ses blancs de bord (oedipamaas:champ/3) : le nombre de caractères qui le précèdent dans le champ
decalage_du_champ(Brut, Texte, Avance) :-
    (   sub_string(Brut, Avance, _, Apres, Texte),
        sub_string(Brut, 0, Avance, _, Tete), blancs(Tete),
        sub_string(Brut, _, Apres, 0, Queue), blancs(Queue)
    ->  true
    ;   domain_error(champ_du_texte_analyse, Brut)
    ).
blancs(S) :- split_string(S, "", " \t\n", [""]).

% avec_temoins(+Lu, +PreuveDuNoyau, +PreuveJson, -PreuveJson) : temoins, type_preuve et sans_lien_lexical (aucun chemin ni couverture)
avec_temoins(Lu, P, PJ0, PJ) :-
    temoins(Lu, P, Ts),
    type_de_la_preuve(Ts, Type),
    classes_des_appuis_lexicaux(P, Cs), ( Cs == [] -> Sans = true ; Sans = false ),
    PJ = PJ0.put(_{temoins: Ts, type_preuve: Type, sans_lien_lexical: Sans}).

% avec_meme_sens(+Notation, +PreuveDuNoyau, +PreuveJson, -PreuveJson) (1.11, docs/HYPOTHESE_MEME_SENS.md, § 2) : PreuveJson porte
% déjà ses témoins, un par jugement, dans le même ordre ; un élément par témoin mot_egal (M1 : l'identité de forme, rien d'autre)
avec_meme_sens(N, preuve(_, Vs, _, _, Js, _), PJ0, PJ) :-
    ( Vs = [_, _, _, langues(_, LQ)] -> true ; domain_error(versions_de_la_preuve, Vs) ),
    format(string(Notation), "~w", [N]),
    atom_string(LQ, Langue),
    get_dict(temoins, PJ0, Ts),
    pairs_keys_values(Paires, Js, Ts),
    include(jugement_a_mot_egal, Paires, Egales),
    maplist(meme_sens(Notation, Langue), Egales, Elements),
    PJ = PJ0.put(meme_sens_suppose, Elements).
jugement_a_mot_egal(_-T) :- get_dict(type_appui, T, "mot_egal").
% le mot est celui de l'atome de la requête (M2) ; le passage et l'atome sont ceux du témoin (M3, M4)
meme_sens(Notation, Langue, j(_, A, _)-T,
          _{mot: Mot, langue: Langue,
            texte: _{referent: R, champ: Ch, debut: D, fin: F, forme: Forme},
            libelle: _{notation: Notation, atome: Atome},
            enonce: Enonce}) :-
    type_de_l_atome(A, W),
    format(string(Mot), "~w", [W]),
    get_dict(referent, T, R), get_dict(champ, T, Ch), get_dict(debut, T, D), get_dict(fin, T, F), get_dict(mot, T, Forme),
    get_dict(atome, T, Atome),
    enonce_meme_sens(Mot, Langue, Notation, Enonce).

temoins(Lu, preuve(_, Vs, _, _, Js, _), Ts) :-
    must_be(list, Js),
    controler_le_graphe(Lu, Vs),
    maplist(temoin(Lu, Vs), Js, Ts).
controler_le_graphe(sans_source, Vs) :- !, domain_error(preuve_sans_texte_de_figure, Vs).
controler_le_graphe(lu(H, _, _, _, _, _), Vs) :-
    (   Vs = [_, _, graphe(H1), _], H1 == H -> true ; domain_error(graphe_de_la_preuve, Vs) ).

temoin(Lu, Vs, j(_, A, Appui), Temoin) :-
    !,
    Temoin0 = _{atome: As, referent: R, assertion: Fj, champ: Ch, debut: D, fin: F, mot: M, portee: Po,
                type_appui: Ty, raison: Rn, raison_type: Rt},
    format(string(As), "~q", [A]),
    referent_de_l_appui(Appui, R),
    type_d_appui(Appui, Vs, A, Ty, Rt),
    assertion_de_l_appui(Lu, A, Appui, Support),
    support_json(Lu, A, Appui, Support, Fj, Ch, D, F, M, Po, Rn),
    (   etiquette_de_l_appui(Lu, Support, V, _) -> atom_string(V, VS), Temoin = Temoin0.put(perimetre, VS) ; Temoin = Temoin0 ).
temoin(_, _, J, _) :- domain_error(jugement_d_une_preuve, J).

% l'étiquette de l'assertion d'un appui ; une contrainte n'en a pas, une assertion dérivée non plus (son identifiant est neuf)
etiquette_de_l_appui(lu(_, _, _, _, _, Etiquettes), appui(_, Id), Valeur, Regles) :-
    memberchk(etiquette(Id, Valeur, Regles), Etiquettes).

% le champ perimetre_appui d'un code (§ 3), sur ses preuves que le vérificateur a acceptées ; échoue s'il n'en a pas, et si une
% preuve n'a pas été vérifiée (code incomplet : on ne sait pas ce qu'elle dirait)
perimetre_du_code(Lu, Ps, PJs, Champ) :-
    \+ ( member(PJ, PJs), get_dict(verificateur, PJ, "non_verifie") ),
    maplist(acceptee_ou_non(Lu), Ps, PJs, ParPreuve0),
    exclude(==(ecartee), ParPreuve0, ParPreuve),
    etiquette_du_code(ParPreuve, Champ).
acceptee_ou_non(Lu, preuve(_, _, _, _, Js, _), PJ, Temoins) :-
    (   get_dict(verificateur, PJ, "accepte")
    ->  convlist(etiquette_du_jugement(Lu), Js, Temoins)
    ;   Temoins = ecartee
    ).
etiquette_du_jugement(Lu, j(_, A, Appui), Valeur-Regles) :-
    assertion_de_l_appui(Lu, A, Appui, Support),
    etiquette_de_l_appui(Lu, Support, Valeur, Regles).

referent_de_l_appui(appui(_, E, _, _), R) :- !, format(string(R), "~w", [E]).
referent_de_l_appui(contrainte(_), null) :- !.
referent_de_l_appui(A, _) :- domain_error(appui_du_noyau, A).

% assertion_de_l_appui(+Lu, +Atome, +Appui, -Support) : appui(Fait, Id) | sans(Raison)
assertion_de_l_appui(lu(_, G, _, _, _, _), A, appui(O, _, _, _), appui(Fait, Id)) :- !,
    findall(Fait0-Id0, fait_de_l_atome(A, O, G, Fait0, Id0), Fs0),
    sort(Fs0, Fs),
    ( Fs = [Fait-Id] -> true ; domain_error(assertion_unique_de_l_appui, A-O-Fs) ).
assertion_de_l_appui(lu(_, G, _, _, _, _), A, contrainte(J), Support) :-
    support_de_contrainte(J, A, G, Support).

% l'assertion que porte l'appui d'un atome, et son identifiant (celui qui porte la portée ; un rôle prend celle de son événement)
fait_de_l_atome(type(_, _), O, G, entite(O, W, P), O) :- !, member(entite(O, W, P), G).
fait_de_l_atome(genre(_), O, G, entite(O, W, P), O) :- !, member(entite(O, W, P), G).
fait_de_l_atome(nom(_, _), O, G, nom(O, E, N, P), O) :- !, member(nom(O, E, N, P), G).
fait_de_l_atome(propriete(_, _), O, G, propriete(O, E, W, P), O) :- !, member(propriete(O, E, W, P), G).
fait_de_l_atome(evenement(_, _), O, G, evenement(O, W, P), O) :- !, member(evenement(O, W, P), G).
fait_de_l_atome(relation(_, _, _), O, G, relation(O, E1, W, E2, P), O) :- !, member(relation(O, E1, W, E2, P), G).
fait_de_l_atome(role(_, _, _), role(V, Ro, E), G, role(V, Ro, E), V) :- !, member(role(V, Ro, E), G).
fait_de_l_atome(A, _, _, _, _) :- domain_error(atome_d_un_appui, A).

support_de_contrainte(etablie(distinct(E1, E2)), _, G, contrainte(Fait)) :- !,
    ( memberchk(distinct(E1, E2), G) -> Fait = distinct(E1, E2)
    ; memberchk(distinct(E2, E1), G) -> Fait = distinct(E2, E1)
    ; domain_error(assertion_de_la_distinction, distinct(E1, E2)) ).
support_de_contrainte(nombre(E), nombre(_, N), G, contrainte(nombre(E, N))) :- !,
    ( memberchk(nombre(E, N), G) -> true ; domain_error(assertion_du_nombre, nombre(E, N)) ).
support_de_contrainte(documentaire(_, _, _, _, _), _, _, sans("contrainte justifiée par des désignations de K, non par une assertion du graphe")) :- !.
support_de_contrainte(egalite, _, _, sans("égalité des référents : aucune assertion du graphe")) :- !.
support_de_contrainte(hypothese, _, _, sans("contrainte supposée : aucune assertion du graphe")) :- !.
support_de_contrainte(J, _, _, _) :- domain_error(justification_de_contrainte, J).

% le passage d'un appui est celui de l'appui (celui de l'événement pour un rôle) ; une contrainte n'en a pas
support_json(lu(_, G, Champ, Texte, Avance, _), _, appui(_, _, P, _), appui(Fait, Id), Fj, Ch, D, F, M, Po, Rn) :- !,
    format(string(Fj), "~q", [Fait]),
    portee_de(G, Id, Po),
    (   memberchk(passage(P, D0, F0), G)
    ->  controler_le_passage(Texte, passage(P, D0, F0)),
        L is F0 - D0, sub_string(Texte, D0, L, _, M),
        D is D0 + Avance, F is F0 + Avance, Ch = Champ, Rn = null
    ;   Ch = null, D = null, F = null, M = null, Rn = "le graphe ne porte pas le passage de cet appui"
    ).
support_json(_, _, _, contrainte(Fait), Fj, null, null, null, null, null, "l'assertion ne porte pas de passage") :- !,
    format(string(Fj), "~q", [Fait]).
support_json(_, _, _, sans(Raison), null, null, null, null, null, null, Raison).

% un passage hors du texte analysé (ou dont la fin précède le début) est une erreur qui le nomme, jamais un échec muet
controler_le_passage(Texte, passage(P, D, F)) :-
    must_be(integer, D), must_be(integer, F),
    string_length(Texte, N),
    ( 0 =< D, D =< F, F =< N -> true ; domain_error(passage_hors_bornes, passage(P, D, F)) ).

% la portée de l'assertion, telle que le graphe la porte (null : le graphe n'en porte aucune pour elle)
portee_de(G, Id, Po) :-
    valeur_de_portee(G, Id, polarite, Pol),
    valeur_de_portee(G, Id, modalite, Mod),
    valeur_de_portee(G, Id, enonciateur, Qui),
    valeur_de_portee(G, Id, portee, Por),
    (   [Pol, Mod, Qui, Por] == [absent, absent, absent, absent] -> Po = null
    ;   negation_json(Pol, Neg), texte_de_portee(Mod, ModJ), texte_de_portee(Qui, Cit), texte_de_portee(Por, Men),
        Po = _{negation: Neg, modalite: ModJ, citation: Cit, mention: Men}
    ).
valeur_de_portee(G, Id, Nom, Valeur) :-
    T =.. [Nom, Id, X],
    findall(X, member(T, G), Xs0), sort(Xs0, Xs),
    (   Xs == [] -> Valeur = absent ; Xs = [V] -> Valeur = v(V) ; domain_error(portee_unique, Nom-Id-Xs) ).
negation_json(absent, null).
negation_json(v(Pol), Neg) :- ( Pol == neg -> Neg = true ; Pol == pos -> Neg = false ; domain_error(polarite, Pol) ).
texte_de_portee(absent, null).
texte_de_portee(v(V), S) :- format(string(S), "~q", [V]).

% le type d'appui d'un jugement. Une contrainte (distincts, meme, nombre…) est « contrainte », quelle que soit sa justification. Le même
% mot (un seul nœud, mêmes langues, mot égal : la classe mot_egal_type) est « mot_egal » que son lien soit un chemin ou une couverture ;
% une désignation dont une chaîne passe par un alias (deux individus ou plus) est « alias ». Un lien non lexical d'un autre genre n'a
% aucun type de la liste : null, dit.
type_d_appui(appui(_, _, _, L), Vs, A, Ty, Rt) :- !, type_du_lien(L, Vs, A, Ty, Rt).
type_d_appui(contrainte(_), _, _, "contrainte", null).

type_du_lien(L, Vs, A, Ty, null) :-
    lien_lexical(L, W, Ch), !,
    ( Vs = [_, _, _, langues(LT, LQ)] -> true ; domain_error(versions_de_la_preuve, Vs) ),
    type_de_l_atome(A, T),
    classe_d_un_appui(Ch, LT, LQ, W, T, Classe),
    (   Classe == mot_egal_type -> Ty = "mot_egal"
    ;   L = chemin(_, _) -> Ty = "chemin_de_sens"
    ;   Ty = "couverture"
    ).
type_du_lien(designation(_, _, Chs), _, _, Ty, null) :- !,
    ( member([_, _|_], Chs) -> Ty = "alias" ; Ty = "designation" ).
type_du_lien(designation_chaine(_, Ch), _, _, Ty, null) :- !,
    ( Ch = [_, _|_] -> Ty = "alias" ; Ty = "designation" ).
type_du_lien(designation_par_cle(_), _, _, "designation", null) :- !.
type_du_lien(egal, _, _, "egalite", null) :- !.
type_du_lien(L, _, _, null, Rt) :-
    lien_sans_type(L), !,
    format(string(Rt), "lien ~q : aucun type d'appui de la liste", [L]).
type_du_lien(L, _, _, _, _) :- domain_error(lien_d_un_appui, L).
lien_sans_type(cle(_)).
lien_sans_type(alias(_, _)).
lien_sans_type(negation_nom(_)).
lien_sans_type(negation(_, _, _, _, _, _)).

% le type d'une preuve : celui de tous ses appuis qui ne sont pas des contraintes, sinon « mixte » (null compris) ; null sans un tel appui
type_de_la_preuve(Ts, Type) :-
    findall(T, ( member(Tm, Ts), get_dict(type_appui, Tm, T), T \== "contrainte" ), Ty0), sort(Ty0, Ty),
    (   Ty == [] -> Type = null ; Ty = [Type] -> true ; Type = "mixte" ).

% usage.sans_lien_lexical : vrai si toutes les preuves acceptées qui donnent la classe du code sont sans lien lexical ; null sans classe
sans_lien_lexical_du_code(_, null, null) :- !.
sans_lien_lexical_du_code(PJs, Classe, Bool) :-
    atom_string(Classe, C),
    findall(S, ( member(PJ, PJs), get_dict(verificateur, PJ, "accepte"), get_dict(appui_lexical, PJ, C), get_dict(sans_lien_lexical, PJ, S) ), Ss),
    (   Ss == [] -> domain_error(preuves_de_la_classe, Classe) ; true ),
    (   forall(member(S, Ss), S == true) -> Bool = true ; Bool = false ).

% --- L'exploitabilité (§ 3 : les quatre dimensions) ----------------------------------------------------------------------
% jamais exploitable : un statut autre qu'établi (un conditionnel, un établissable : la famille n'est pas justifiée), une
% hypothèse (une connaissance non attestée ou contestée, ou un sens supposé), une compilation partielle, un code ou un document
% incomplet, un K d'essai (usage tests : ses jugements sont d'essai, non validés), une clôture postulée (Q-A4 (a), 19/12), un K en mode
% attestees_seules (Q-A2 (a), R2-3, 19/12). « Incomplet » s'entend au sens DÉCISIONNEL (F-27) : la
% complétude diagnostique (la nécessaire) n'y entre pas

% exploitabilite/7 : l'ancienne interface (protocole 1.1), sans la famille ni les raisons de compilation. Elle ne peut pas dire la cause du plafond
% d'un code etablissable : pour ce statut, elle lève une erreur (appeler exploitabilite/9) ; pour les autres, elle est exploitabilite/9, dont les deux
% arguments en plus ne servent pas.
exploitabilite(St, Hs, CompSt, CodeComplet, DocComplet, Usage, Expl) :-
    (   St == etablissable
    ->  throw(error(domain_error(statut_sans_cause_du_plafond, etablissable),
                    context(sortie_noyau:exploitabilite/7, 'la cause du plafond d''un code etablissable demande la famille et les raisons de compilation : appeler exploitabilite/9')))
    ;   exploitabilite(St, Hs, CompSt, CodeComplet, DocComplet, Usage, false, [], Expl)
    ).

% exploitabilite(+St, +Hs, +CompSt, +CodeComplet, +DocComplet, +Usage, +FJ, +CompRs, -Expl) : FJ (true | false), la famille de constructions du code
% est-elle justifiée (famille_justifiee/2, d'après codage:famille_justifiee/1, comme le statut) ; CompRs, les raisons de compilation de la requête,
% de l'index (termes, ou chaînes ; renforcement:part_compilee/2 lit les deux). Ils ne servent qu'à la raison d'un code etablissable
% (L1, docs/RENFORCEMENT_SUFFISANTE.md, § 5 ter) ; `exploitable` ne dépend d'aucun des deux.
exploitabilite(St, Hs, CompSt, CodeComplet, DocComplet, Usage, FJ, CompRs, Expl) :-
    exploitabilite(St, Hs, CompSt, CodeComplet, DocComplet, Usage, FJ, CompRs, false, false, Expl).

% exploitabilite/11 : Cloture (true | false) : une preuve du code emploie une clôture postulée (Q-A4 (a)) ; Masque (true | false) : K est en
% mode attestees_seules (Q-A2 (a), R2-3). Ordre des raisons : K d'essai, hypothèse non attestée, alias réfuté (C_E : exploitabilite/12, `aucun` ici),
% clôture postulée, masquage, puis les autres.
% (avec C_E : exploitabilite/12.) Sans qualification C_E : `aucun`.
exploitabilite(St, Hs, CompSt, CodeComplet, DocComplet, Usage, FJ, CompRs, Cloture, Masque, Expl) :-
    exploitabilite(St, Hs, CompSt, CodeComplet, DocComplet, Usage, FJ, CompRs, Cloture, Masque, aucun, Expl).

% exploitabilite/12 : QCE, la qualification C_E du code (alias_refutes:qualification_alias_refutes/4) : aucun | independante_observee |
% depend(N, R) | autre_motif(Raison) | incomplet(K, N, R) ; hors `aucun` et `independante_observee`, le code n'est pas exploitable, de raison
% « alias réfuté : ... » (SPEC_CE, § 3 ; docs/USAGES_SORTIE.md). Ordre des raisons : K d'essai, hypothèse non attestée, ALIAS RÉFUTÉ (C_E),
% clôture postulée, masquage, compilation partielle, code incomplet, document incomplet.
exploitabilite(St, Hs, CompSt, CodeComplet, DocComplet, Usage, FJ, CompRs, Cloture, Masque, QCE, Expl) :-
    exploitabilite(St, Hs, CompSt, CodeComplet, DocComplet, Usage, FJ, CompRs, Cloture, Masque, QCE, true, Expl).

% exploitabilite/13 (1.10) : Couvert, au moins une preuve est-elle dans le régime d'identité de l'approbation (false : la cause d'un code
% etablissable d'une famille justifiée)
exploitabilite(St, Hs, CompSt, CodeComplet, DocComplet, Usage, FJ, CompRs, Cloture, Masque, QCE, Couvert,
               _{exploitable: Exp, raison: Raison}) :-
    must_be(callable, QCE),
    (   memberchk(QCE, [aucun, independante_observee]) -> true
    ;   QCE = depend(_, _) -> true
    ;   QCE = autre_motif(_) -> true
    ;   QCE = incomplet(_, _, _) -> true
    ;   domain_error(qualification_alias_refutes, QCE)
    ),
    must_be(boolean, Cloture), must_be(boolean, Masque),
    (   memberchk(St, [conditionnel, conditionnel_par_derivation]) -> Exp = false, Raison = "conditionnel"
    ;   St == etablissable -> Exp = false, raison_du_plafond(FJ, CompRs, Couvert, Raison)
    ;   St \== etabli -> Exp = false, atom_string(St, Raison)
    ;   Usage == "tests" -> Exp = false, Raison = "K d'essai (usage tests) : jugements d'essai, non validés"
    ;   Hs \== [] -> Exp = false, Raison = "hypothèse non attestée"
    ;   QCE = depend(N, R) -> Exp = false, raison_alias_refute_depend(N, R, Raison)
    ;   QCE = autre_motif(Raison0) -> Exp = false, Raison = Raison0
    ;   QCE = incomplet(Ex, N, R) -> Exp = false, raison_alias_refute_incomplet(Ex, N, R, Raison)
    ;   Cloture == true -> Exp = false, Raison = "clôture postulée"
    ;   Masque == true -> Exp = false, Raison = "K en mode attestees_seules : information incertaine masquée (vérification en mode complet requise)"
    ;   CompSt \== compilee -> Exp = false, Raison = "compilation partielle"
    ;   CodeComplet == false -> Exp = false, Raison = "code incomplet"
    ;   DocComplet == false -> Exp = false, Raison = "document incomplet"
    ;   Exp = true, Raison = "etabli, complet, sans hypothèse, compilation complète"
    ).

% les raisons C_E (SPEC_CE, § 3) : « aucune des N preuves rendues » dit les preuves RENDUES, jamais toutes les preuves possibles
raison_alias_refute_depend(N, R, Raison) :-
    format(string(Raison), "alias réfuté : aucune des ~d preuves rendues ne tient sans les alias réfutés (preuve indépendante non observée ; énumération des preuves non exhaustive : son absence n'est pas établie) ; alias réfutés : ~s", [N, R]).
raison_alias_refute_incomplet(Ex, N, R, Raison) :-
    format(string(Raison), "alias réfuté : vérification sans les alias réfutés incomplète (~d sur ~d preuves examinées) ; alias réfutés : ~s", [Ex, N, R]).

% cloture_postulee_du_code(+K, +Preuves, -Bool) : Q-A4 (a) : l'une des preuves du code emploie une clôture postulée (preuve_a_cloture_postulee/2)
cloture_postulee_du_code(K, Ps, Bool) :-
    (   Ps \== [], member(P, Ps), preuve_a_cloture_postulee(K, P) -> Bool = true ; Bool = false ).

% k_masque_l_incertain(+K, +Version, -Bool) : Q-A2 (a), R2-3 : K est en mode attestees_seules (il masque les connaissances incertaines : une conclusion
% peut y être plus forte qu'en `complet`). Le mode se lit par K:mode/1 si le module le définit (K compilés : connaissances_k:mode/1), sinon dans la
% version de K (mode(attestees_seules)) ; un K qui ne déclare aucun mode (adaptateur historique, format 0.3) ne masque rien de déclaré.
k_masque_l_incertain(K, Version, Bool) :-
    (   K \== none, predicate_property(K:mode(_), defined), \+ predicate_property(K:mode(_), built_in)    % mode/1 du système : pas celui d'un K
    ->  ( K:mode(M) -> true ; domain_error(mode_de_k, K) ),
        ( M == attestees_seules -> Bool = true ; Bool = false )
    ;   sub_string(Version, _, _, _, "mode(attestees_seules)") -> Bool = true
    ;   Bool = false
    ).

% raison_du_plafond(+FJ, +CompRs, +Couvert, -Raison) : L1 et A.3. Les causes d'un statut etablissable, lues dans les données du statut (la
% famille ; le régime d'identité ; la note renforcee(_) des raisons de compilation, renforcement:part_compilee/2). Les seuls textes
% admis :
%   famille non justifiée, sans note  : « etablissable : la famille de constructions n'est pas justifiée »
%   famille non justifiée, note R     : « etablissable : la famille de constructions n'est pas justifiée ; suffisante renforcée (R) »
%   famille justifiée, note R         : « etablissable : suffisante renforcée (R), plafond F-28 »
%   famille justifiée, non couverte   : « etablissable : l'approbation de la famille ne couvre pas la coréférence de deux entités de la
%                                       requête » (suivi de « ; suffisante renforcée (R) » avec une note)
%   famille justifiée, couverte, sans note : ne se produit pas (le statut serait etabli) : erreur levée, aucun texte
% R : les règles des notes, triées, séparées par « , ».
raison_du_plafond(FJ, CompRs, Couvert, Raison) :-
    must_be(boolean, FJ), must_be(boolean, Couvert),
    renforcement:part_compilee(CompRs, Part),
    (   FJ == false, Part == equivalente
    ->  Raison = "etablissable : la famille de constructions n'est pas justifiée"
    ;   FJ == false, Part = renforcee(Regles)
    ->  regles_texte(Regles, R),
        format(string(Raison), "etablissable : la famille de constructions n'est pas justifiée ; suffisante renforcée (~s)", [R])
    ;   FJ == true, Couvert == false
    ->  Regime = "etablissable : l'approbation de la famille ne couvre pas la coréférence de deux entités de la requête",
        (   Part = renforcee(Regles) -> regles_texte(Regles, R), format(string(Raison), "~s ; suffisante renforcée (~s)", [Regime, R])
        ;   Raison = Regime
        )
    ;   FJ == true, Part = renforcee(Regles)
    ->  regles_texte(Regles, R),
        format(string(Raison), "etablissable : suffisante renforcée (~s), plafond F-28", [R])
    ;   throw(error(domain_error(cause_du_plafond_etablissable, famille_justifiee_sans_note_renforcee),
                    context(sortie_noyau:exploitabilite/9, 'un code etablissable dont la famille est justifiée et couvre une preuve doit porter une note renforcee(_) : sinon son statut serait etabli')))
    ).

regles_texte(Regles, Texte) :-
    maplist([R, S]>>format(string(S), "~w", [R]), Regles, Ss),
    atomic_list_concat(Ss, ', ', A), atom_string(A, Texte).

% --- Les raisons de non-établissement ----------------------------------------------------------------------------------------
% un code établi n'en a aucune. Sinon : celles que le noyau fournit, lues dans ses structures, puis celles de T1/T2 qu'il
% ne fournit pas (E7), non disponibles. Un statut « établissable » n'a de raison listée que celles qui s'y appliquent
% (la famille non justifiée est dans le statut lui-même).

raisons(etabli, _, Co, _, _, Interrompu, _, _, Rs) :- !,
    (   Co == incomplet -> Rs = [_{code: "budget_interrompu", disponible: true, detail: Interrompu}] ; Rs = [] ).
raisons(St, Det, Co, CompSt, CompRs, Interrompu, Hs, Bloquantes, Rs) :-
    findall(R, raison_fournie(St, Det, Co, CompSt, CompRs, Interrompu, Hs, R), Fournies),
    raison_des_versions(Bloquantes, Versions),
    findall(_{code: Nom, disponible: false, detail: "non fournie par le noyau"},
            ( raisons_t1t2(Ts), member(T, Ts), atom_string(T, Nom) ), Indispo),
    append([Fournies, Versions, Indispo], Rs).

% les versions qui bloquent (versions_libelle.pl) : une seule raison, qui porte « version_non_etablie(L) » par version bloquante (une raison ne
% figure qu'une fois dans la liste : protocole.pl) ; aucune version bloquante : aucune raison
raison_des_versions([], []) :- !.
raison_des_versions(Bloquantes, [_{code: "version_non_etablie", disponible: true, detail: _{versions: Vs}}]) :-
    maplist(version_bloquante, Bloquantes, Vs).

version_bloquante(L-Etat, _{raison: Raison, langue: LS, etat: ES}) :-
    nom_de_la_version(L, Raison), atom_string(L, LS), terme_texte(Etat, ES).
nom_de_la_version(L, S) :- format(string(S), "version_non_etablie(~w)", [L]).

% statut_avant_les_versions(+Statut, +Bloquantes, +CompRs, +Couvert, -Statut0) : etabli quand les versions seules plafonnent le code (aucune
% note renforcee(_), F-28 ; une preuve dans le régime d'identité) ; sinon le statut lui-même
statut_avant_les_versions(etablissable, [_|_], CompRs, true, etabli) :- renforcement:part_compilee(CompRs, equivalente), !.
statut_avant_les_versions(St, _, _, _, St).

% ajouter_les_versions(+Bloquantes, +Statut0, +Expl0, -Expl) : la raison d'exploitabilité ; sans version bloquante, inchangée. Les versions
% s'ajoutent : au texte du plafond (F-28, régime d'identité), ou devant la cause qu'aurait eue le code établi (clôture postulée, K masqué, alias réfuté...)
ajouter_les_versions([], _, Expl, Expl) :- !.
ajouter_les_versions(Bloquantes, St0, Expl0, _{exploitable: false, raison: Raison}) :-
    pairs_keys(Bloquantes, Ls),
    maplist(nom_de_la_version, Ls, Noms),
    atomic_list_concat(Noms, ', ', A),
    (   St0 == etabli
    ->  format(string(Versions), "etablissable : ~w", [A]),
        (   Expl0.exploitable == true -> Raison = Versions
        ;   format(string(Raison), "~s ; ~s", [Versions, Expl0.raison])
        )
    ;   format(string(Raison), "~s ; ~w", [Expl0.raison, A])
    ).

raison_fournie(St, _, _, _, _, _, _, R) :-
    St == sans_suffisante, R = _{code: "sans_suffisante", disponible: true, detail: _{statut: "sans_suffisante"}}.
% les atomes sans appui : seulement si le noyau les rend (partiel/2) ; sinon la raison n'est pas donnée
raison_fournie(incomplet, Det, _, _, _, _, _, R) :-
    Det = [partiel(_, Manq)],
    maplist(atome_manquant, Manq, As), R = _{code: "appui_manquant", disponible: true, detail: _{atomes: As}}.
raison_fournie(St, _, _, _, _, _, Hs, R) :-
    memberchk(St, [conditionnel, conditionnel_par_derivation]),
    findall(S, ( member(H, Hs), S = H.contenu ), Ss),
    R = _{code: "hypothese_requise", disponible: true, detail: _{hypotheses: Ss}}.
raison_fournie(contradictoire, Det, _, _, _, _, _, R) :-
    findall(_{referents: Rf, nature: Nat, atomes: As},
            ( member(contradictoire(S, Nature, Atomes), Det), referents_json(S, Rf), atom_string(Nature, Nat),
              findall(_{atome: A, positifs: Ps, negatifs: Ns},
                      ( member(At-Qp-Qn, Atomes), terme_texte(At, A),
                        maplist(terme_texte, Qp, Ps), maplist(terme_texte, Qn, Ns) ), As) ),
            Subs),
    Subs \== [],
    R = _{code: "contradiction", disponible: true, detail: _{substitutions: Subs}}.
raison_fournie(non_certifie, Det, _, _, _, _, _, R) :-
    findall(_{referents: Rf}, ( member(S, Det), referents_json(S, Rf) ), Subs),
    Subs \== [],
    R = _{code: "non_certifiable", disponible: true,
          detail: _{substitutions: Subs,
                    appui_negatif: _{disponible: false,
                                     detail: "le noyau ne rend que les substitutions non certifiables, pas l'appui négatif connu"}}}.
raison_fournie(suffisante_ecartee, Det, _, _, _, _, _, R) :-
    findall(_{referents: Rf, fondements: Fs}, ( member(refutation(S, _, Fd), Det), referents_json(S, Rf), fondements_textes(Fd, Fs) ),
            Refs),
    Refs \== [],
    R = _{code: "refutation_locale", disponible: true, detail: _{refutations: Refs}}.
% le budget épuisé, ou le délai du document (le détail dit lequel)
raison_fournie(St, _, Co, _, _, Interrompu, _, R) :-
    ( St == incomplet -> true ; Co == incomplet ),
    R = _{code: "budget_interrompu", disponible: true, detail: Interrompu}.
raison_fournie(St, _, _, CompSt, CompRs, _, _, R) :-
    St \== etabli, CompSt \== compilee,
    atom_string(CompSt, CS),
    R = _{code: "compilation_partielle", disponible: true, detail: _{statut: CS, raisons: CompRs}}.

atome_manquant(_-A, S) :- !, terme_texte(A, S).
atome_manquant(A, S) :- terme_texte(A, S).

% --- Les réfutations --------------------------------------------------------------------------------------------------------------

un_ecarte(N, refutation(S, Portee, Fondements), _{notation: Notation, portee: P, referents: Rf, fondements: Fs}) :-
    format(string(Notation), "~w", [N]), format(string(P), "~w", [Portee]),
    referents_json(S, Rf), fondements_textes(Fondements, Fs).

% --- Les postulats des réfutations documentaires (Q-A3 (a), 19/12 ; docs/NOYAU_0_4.md, § 7) ----------------------------------------------
% fondements_des_refutations(+K, +Notation, +Statut, +Det, -Det1) : pour un code `suffisante_ecartee`, chaque refutation(S, P, Fd) dont un fondement
% est documentaire(_) reçoit, après ses fondements, un terme postulat_de_refutation(Id) par postulat des faits dont dépend chacune de ses contraintes `meme`
% réfutées documentairement (faits_de_contrainte/4 appliqué aux justifications que le noyau a relevées : codage:justifications_des_refutations/2),
% triés, sans doublon. Le terme refutation/3 du noyau est inchangé ; une réfutation sans postulat est écrite à l'identique. Les autres fondements
% (auteur, cite(S), texte, négation d'un atome) n'ont aucun postulat. Avec un contexte de K sans module (version seule : tests de la traduction),
% rien n'est calculé (comme pour les preuves : sans K, ni postulats ni connaissances ne sont calculables). Avec un module de K, une réfutation à
% fondement documentaire sans justification relevée est une erreur (domain_error), jamais une liste de postulats vide.
fondements_des_refutations(K, N, St, Det, Det1) :-
    (   St == suffisante_ecartee, K \== none
    ->  maplist(refutation_avec_postulats(K, N), Det, Det1)
    ;   Det1 = Det
    ).

refutation_avec_postulats(K, N, refutation(S, P, Fd), refutation(S, P, Fd1)) :- !,
    (   memberchk(documentaire(_), Fd)
    ->  (   current_predicate(codage:justifications_des_refutations/2), codage:justifications_des_refutations(N, Tous),
            member(S1-Js, Tous), S1 == S
        ->  true
        ;   domain_error(refutation_documentaire_sans_justification, N-S)
        ),
        findall(Id, ( member(justif(LT, J), Js), faits_de_contrainte(K, LT, J, Fs), member(F, Fs),
                      findall(F0, K:fondement(F, F0), [postulat(Id, _)]) ),
                Ids0),
        sort(Ids0, Ids),
        findall(postulat_de_refutation(Id), member(Id, Ids), Ps),
        append(Fd, Ps, Fd1)
    ;   Fd1 = Fd
    ).
% un élément qui n'est pas une réfutation du noyau passe tel quel (comportement antérieur : un_ecarte/3 ne retient que refutation/3)
refutation_avec_postulats(_, _, R, R).

% les fondements en chaînes : ceux du noyau (~q), puis les postulats (« postulat(P) » : P écrit comme ~w), triés
fondements_textes(Fd, Fs) :-
    partition([T]>>( nonvar(T), T = postulat_de_refutation(_) ), Fd, Ps, Autres),
    maplist(terme_texte, Autres, Fs1),
    findall(S, ( member(postulat_de_refutation(Id), Ps), format(string(S), "postulat(~w)", [Id]) ), Ss0), sort(Ss0, Ss),
    append(Fs1, Ss, Fs).

% --- Les preuves trouvées avant une interruption (NOYAU 0.4, Q3) ------------------------------------------------------------------
% preuves_avant_interruption_json(+Verdicts, +Entrees, -Json) : Entrees : [pi(Notation, Preuves)], les preuves du noyau trouvées
% avant l'interruption d'une requête de la notation (non rendues dans `codes`) ; Verdicts : ceux que la commande a notés en les
% vérifiant. Json : [{notation, mention, preuves}] : code par code, chaque preuve avec son verdict, la mention « calcul incomplet »,
% hors de `codes`, de tout statut et de toute mesure. Une preuve non vérifiée y est « non_verifie » (C+ faux).
preuves_avant_interruption_json(Verdicts, Entrees, Json) :-
    must_be(list, Entrees),
    mention_calcul_incomplet(Mention),
    maplist(entree_avant_interruption(Verdicts, Mention), Entrees, Json).

% preuves_avant_interruption_json(+K, +Verdicts, +Entrees, -Json) (protocole 1.7, que la commande écrit) : la même liste, chaque preuve
% avec son rang (A3) ; la forme à trois arguments ne connaît pas K et reste celle des protocoles antérieurs (sans rang)
preuves_avant_interruption_json(K, Verdicts, Entrees, Json) :-
    must_be(atom, K),
    preuves_avant_interruption_json(Verdicts, Entrees, Json0),
    maplist(entree_avec_rangs(K), Entrees, Json0, Json).

% preuves_avant_interruption_json(+K, +Verdicts, +Entrees, +Source, -Json) (protocole 1.9, que la commande écrit) : la forme /4, chaque
% preuve avec ses témoins (avec_temoins/4) et meme_sens_suppose (1.11)
preuves_avant_interruption_json(K, Verdicts, Entrees, Source, Json) :-
    lire_la_source(Source, Lu),
    preuves_avant_interruption_json(K, Verdicts, Entrees, Json0),
    maplist(entree_avec_temoins(Lu), Entrees, Json0, Json1),
    maplist(entree_avec_identites, Entrees, Json1, Json).
% 1.10 : les identités de chaque preuve, d'après la requête de la notation dans la langue de la requête de la preuve
entree_avec_identites(pi(N, Ps), E0, E) :-
    (   Ps = [preuve(_, [_, _, _, langues(_, LQ)], _, _, _, _)|_] -> true ; domain_error(versions_de_la_preuve, Ps) ),
    requete_du_code(N, LQ, _, Qs, _),
    identites_des_preuves(Qs, Ps, Identites),
    get_dict(preuves, E0, PJs0), maplist(avec_identites, Identites, PJs0, PJs), E = E0.put(preuves, PJs).
entree_avec_temoins(Lu, pi(N, Ps), E0, E) :-
    get_dict(preuves, E0, PJs0), preuves_temoignees(Lu, N, Ps, PJs0, PJs), E = E0.put(preuves, PJs).
entree_avec_rangs(K, pi(_, Ps), E0, E) :-
    get_dict(preuves, E0, PJs0), maplist(avec_rang(K), Ps, PJs0, PJs), E = E0.put(preuves, PJs).

entree_avant_interruption(Verdicts, Mention, pi(N, Ps), _{notation: Notation, mention: Mention, preuves: PJs}) :-
    must_be(nonvar, N), format(string(Notation), "~w", [N]),
    ( Ps = [_|_], forall(member(P, Ps), P = preuve(_, _, _, _, _, _)) -> true ; domain_error(preuves, Ps) ),
    maplist(preuve_json(Verdicts), Ps, PJs0),
    maplist(avec_appui_lexical, Ps, PJs0, PJs).
