:- encoding(utf8).
/*  Campagne A, lot A2 : la couverture des générateurs (SPEC_CAMPAGNE_A.md, § 3.1, dernier alinéa).

    « Chaque générateur publie sa couverture (nombre de cas où le mécanisme visé se produit) ; une famille dont le mécanisme se produit
    dans moins de 5 % des cas tirés est rejetée et son générateur revu, AVANT toute mesure (jamais d'après les sorties du noyau). »

    ksa_couverture(+Famille, +Graine, +N, -Couv)
        Couv = couv(Famille, Graine, N, Valides, Invalides, Flags, SousSeuil, Bornes)
          Flags     [Flag-Compte] : pour chaque mécanisme (tous ceux que ksa_struct:ksa_flags/7 rend)
          SousSeuil les mécanismes VISÉS (ksa_struct:ksa_mecanismes_vises/2) dont la part est < 5 % : doit être []
          Valides   les cas dont le K est valide dans les DEUX modes ; Invalides : les autres (tous, pour f10 ; aucun ailleurs)
          Bornes    le nombre de cas qui dépassent une borne du fragment d'O2 (§ 3.1) : doit être 0
    Le calcul est structurel (ksa_struct.pl) : il ne charge ni le noyau ni son vérificateur.  */
:- module(ksa_couverture, [ ksa_couverture/4, ksa_seuil_couverture/1 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(ksa_gen).
:- use_module(ksa_struct).

ksa_seuil_couverture(0.05).

ksa_couverture(Fam, Graine, N, couv(Fam, Graine, N, Valides, Invalides, Flags, SousSeuil, Bornes)) :-
    must_be(positive_integer, N),
    findall(Fl-Val-B,
            ( between(0, N, I0), I0 < N, ksa_gen_cas(Fam, Graine, I0, gcas(_, _, M, LT, LQ, G, R, _)),
              ksa_struct:ksa_flags(Fam, M, LT, LQ, G, R, Fl),
              ksa_struct:ksa_invalidite(complet, M, V1), ksa_struct:ksa_invalidite(attestees_seules, M, V2),
              ( V1 == [], V2 == [] -> Val = valide ; Val = invalide ),
              ksa_struct:ksa_bornes_famille(Fam, M, LT, LQ, G, R, Dep), ( Dep == [] -> B = dans_les_bornes ; B = depasse ) ),
            Rs),
    aggregate_all(count, member(_-valide-_, Rs), Valides),
    aggregate_all(count, member(_-invalide-_, Rs), Invalides),
    aggregate_all(count, member(_-_-depasse, Rs), Bornes),
    findall(Fl, ( member(Fls-_-_, Rs), member(Fl, Fls) ), Tous0), sort(Tous0, Tous),
    findall(Fl-C, ( member(Fl, Tous), aggregate_all(count, ( member(Fls-_-_, Rs), memberchk(Fl, Fls) ), C) ), Flags),
    ksa_struct:ksa_mecanismes_vises(Fam, Vises), ksa_seuil_couverture(Seuil),
    findall(Fl-C, ( member(Fl, Vises),
                    ( memberchk(Fl-C, Flags) -> true ; C = 0 ),
                    C / N < Seuil ), SousSeuil).
