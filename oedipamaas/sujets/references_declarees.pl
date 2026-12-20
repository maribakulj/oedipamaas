/*  La table des références déclarée (docs/CANAL_SUJETS.md, § 5 : `declare(reference(R))`).

    Données écrites à la main, versionnées avec le code : les abréviations et les noms usuels des livres bibliques (français et
    anglais) et l'œuvre classique que Iconclass cite sous forme de référence (Ovide, Métamorphoses : le livre, puis le vers).
    Cette table ne dit PAS à quelle notation une référence correspond : elle dit seulement comment lire une référence (quel livre,
    quel chapitre, quels versets). L'association référence -> notation est calculée à la construction de la table des sujets
    (construire_table.pl) : une référence n'est associée à une notation que si la table a cette notation ET que son libellé Iconclass
    cite la même référence (même livre, même chapitre).

    Noms en minuscules, sans point final (« Gn. » se lit « gn »), sans accent ajouté par nous : les variantes avec et sans accent sont
    écrites toutes deux. Un nom désigne un seul livre (contrôlé par les tests : aucun nom partagé). Les abréviations ambiguës d'Iconclass
    (« Jo. », « Ez. » parfois) qui ne sont pas dans la liste ne sont pas lues : la référence reste un texte, et ne désigne rien.

    livre_biblique(Cle, NomIconclass, Noms)       Cle : atome stable ; NomIconclass : le nom que porte le libellé anglais d'Iconclass
    oeuvre_classique(Cle, Auteurs, Oeuvres, Max)  Auteurs, Oeuvres : noms reconnus ; Max : le plus grand numéro de livre
    version_references_declarees(V)                                                                                       */
:- module(references_declarees, [livre_biblique/3, oeuvre_classique/4, version_references_declarees/1]).
:- encoding(utf8).

version_references_declarees('1').

livre_biblique(genesis, 'Genesis', [gn, gen, genese, 'genèse', genesis]).
livre_biblique(exodus, 'Exodus', [ex, exo, exod, exode, exodus]).
livre_biblique(leviticus, 'Leviticus', [lv, lev, levitique, 'lévitique', leviticus]).
livre_biblique(numbers, 'Numbers', [nb, nm, num, nombres, numbers]).
livre_biblique(deuteronomy, 'Deuteronomy', [dt, deut, deuteronome, 'deutéronome', deuteronomy]).
livre_biblique(joshua, 'Joshua', [jos, josue, 'josué', joshua]).
livre_biblique(judges, 'Judges', [jg, jug, juges, judges]).
livre_biblique(ruth, 'Ruth', [rt, ruth]).
livre_biblique('1_samuel', '1 Samuel', ['1 s', '1 sam', '1 samuel']).
livre_biblique('2_samuel', '2 Samuel', ['2 s', '2 sam', '2 samuel']).
livre_biblique('1_kings', '1 Kings', ['1 r', '1 rois', '1 kings', '1 kgs']).
livre_biblique('2_kings', '2 Kings', ['2 r', '2 rois', '2 kings', '2 kgs']).
livre_biblique('1_chronicles', '1 Chronicles', ['1 ch', '1 chr', '1 chroniques', '1 chronicles']).
livre_biblique('2_chronicles', '2 Chronicles', ['2 ch', '2 chr', '2 chroniques', '2 chronicles']).
livre_biblique(ezra, 'Ezra', [esd, esdras, ezra]).
livre_biblique(nehemiah, 'Nehemiah', [ne, neh, nehemie, 'néhémie', nehemiah]).
livre_biblique(tobit, 'Tobit', [tb, tob, tobit, tobie]).
livre_biblique(judith, 'Judith', [jdt, judith]).
livre_biblique(esther, 'Esther', [est, esth, esther]).
livre_biblique('1_maccabees', '1 Maccabees', ['1 m', '1 mac', '1 maccabees', '1 maccabées', '1 macchabées']).
livre_biblique('2_maccabees', '2 Maccabees', ['2 m', '2 mac', '2 maccabees', '2 maccabées', '2 macchabées']).
livre_biblique(job, 'Job', [jb, job]).
livre_biblique(psalms, 'Psalms', [ps, psaume, psaumes, psalm, psalms]).
livre_biblique(proverbs, 'Proverbs', [pr, prov, proverbes, proverbs]).
livre_biblique(ecclesiastes, 'Ecclesiastes', [qo, eccl, eccles, ecclesiaste, 'ecclésiaste', qohelet, 'qohéleth', ecclesiastes]).
livre_biblique(song_of_songs, 'Song of Solomon', [ct, cant, cantique, 'cantique des cantiques', 'song of solomon', 'song of songs', 'song of sol']).
livre_biblique(wisdom, 'Wisdom', [sg, sag, sagesse, wisdom, wis]).
livre_biblique(sirach, 'Sirach', [si, sir, siracide, sirach, ecclesiasticus]).
livre_biblique(isaiah, 'Isaiah', [is, isaie, 'isaïe', 'ésaïe', isaiah]).
livre_biblique(jeremiah, 'Jeremiah', [jr, jer, jeremie, 'jérémie', jeremiah]).
livre_biblique(lamentations, 'Lamentations', [lm, lam, lamentations]).
livre_biblique(baruch, 'Baruch', [ba, bar, baruch]).
livre_biblique(ezekiel, 'Ezekiel', [ez, ezek, ezechiel, 'ézéchiel', ezekiel]).
livre_biblique(daniel, 'Daniel', [dn, dan, daniel]).
livre_biblique(hosea, 'Hosea', [os, osee, 'osée', hosea]).
livre_biblique(joel, 'Joel', [jl, joel, 'joël', yoel, 'yoël']).
livre_biblique(amos, 'Amos', [am, amos]).
livre_biblique(obadiah, 'Obadiah', [ab, abd, abdias, obadiah]).
livre_biblique(jonah, 'Jonah', [jon, jonas, jonah]).
livre_biblique(micah, 'Micah', [mi, mic, michee, 'michée', micah]).
livre_biblique(nahum, 'Nahum', [na, nah, nahum]).
livre_biblique(habakkuk, 'Habakkuk', [ha, hab, habacuc, habakkuk]).
livre_biblique(zephaniah, 'Zephaniah', [so, soph, sophonie, zephaniah, zeph]).
livre_biblique(haggai, 'Haggai', [ag, agg, aggee, 'aggée', haggai]).
livre_biblique(zechariah, 'Zechariah', [za, zach, zacharie, zechariah, zech]).
livre_biblique(malachi, 'Malachi', [ml, mal, malachie, malachi]).
livre_biblique(matthew, 'Matthew', [mt, mat, matt, matthieu, matthew]).
livre_biblique(mark, 'Mark', [mc, mr, marc, mark, mk]).
livre_biblique(luke, 'Luke', [lc, luc, luke, lk]).
livre_biblique(john, 'John', [jn, jean, john, joh]).
% § 7 ter, D15 : `act` (singulier) est retiré : « (Act 2) » est un numéro d'acte de théâtre (« Othello (Act 2) »), jamais lu comme les Actes des Apôtres
livre_biblique(acts, 'Acts', [ac, actes, acts]).
livre_biblique(romans, 'Romans', [rm, rom, romains, romans]).
livre_biblique('1_corinthians', '1 Corinthians', ['1 co', '1 cor', '1 corinthiens', '1 corinthians']).
livre_biblique('2_corinthians', '2 Corinthians', ['2 co', '2 cor', '2 corinthiens', '2 corinthians']).
livre_biblique(galatians, 'Galatians', [ga, gal, galates, galatians]).
livre_biblique(ephesians, 'Ephesians', [ep, eph, ephesiens, 'éphésiens', ephesians]).
livre_biblique(philippians, 'Philippians', [ph, phil, philippiens, philippians]).
livre_biblique(colossians, 'Colossians', [col, colossiens, colossians]).
livre_biblique('1_thessalonians', '1 Thessalonians', ['1 th', '1 thess', '1 thessaloniciens', '1 thessalonians']).
livre_biblique('2_thessalonians', '2 Thessalonians', ['2 th', '2 thess', '2 thessaloniciens', '2 thessalonians']).
livre_biblique('1_timothy', '1 Timothy', ['1 tm', '1 tim', '1 timothée', '1 timothee', '1 timothy']).
livre_biblique('2_timothy', '2 Timothy', ['2 tm', '2 tim', '2 timothée', '2 timothee', '2 timothy']).
livre_biblique(titus, 'Titus', [tt, tite, titus]).
livre_biblique(philemon, 'Philemon', [phm, philemon, 'philémon']).
livre_biblique(hebrews, 'Hebrews', [he, heb, hebreux, 'hébreux', hebrews]).
livre_biblique(james, 'James', [jc, jac, jacques, james, jas]).
livre_biblique('1_peter', '1 Peter', ['1 p', '1 pi', '1 pierre', '1 peter', '1 pet']).
livre_biblique('2_peter', '2 Peter', ['2 p', '2 pi', '2 pierre', '2 peter', '2 pet']).
livre_biblique('1_john', '1 John', ['1 jn', '1 jean', '1 john']).
livre_biblique('2_john', '2 John', ['2 jn', '2 jean', '2 john']).
livre_biblique('3_john', '3 John', ['3 jn', '3 jean', '3 john']).
livre_biblique(jude, 'Jude', [jd, jude]).
livre_biblique(revelation, 'Revelation', [ap, apoc, apocalypse, revelation, rev]).

oeuvre_classique(ovide_metamorphoses,
                 [ov, ovid, ovide, ovidius],
                 [met, 'mét', metam, 'métam', metamorphoses, 'métamorphoses', metamorphosen],
                 15).
