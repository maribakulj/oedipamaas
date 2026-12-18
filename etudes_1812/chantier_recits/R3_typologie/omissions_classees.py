#!/usr/bin/env python3
"""Classement des 157 omissions (C1 M0 complet, bases haute+moyenne, statut >= conditionnel), établi sur la trace :
la sonde sonde_satisfaction.pl rejoue la requête compilée sur le graphe lu, entière et atome par atome
(travail/sonde_omissions_fusion.jsonl), et le graphe lu (travail/lemmes_c1.txt) dit ce que le lecteur a produit.

Clé : 'cas|notation' (les deux langues) ou 'cas|notation|langue' (prioritaire).
Valeur : (classe, sous_mecanisme, composant_principal, [secondaires], motif).
Le jugement est le mien (formal-architect) ; il ne modifie ni l'étalon ni la référence.
"""
C = 'omission_compilation'; L = 'omission_lecture'; K = 'omission_K'; I = 'omission_inference_de_scene'
INT = 'omission_interruption_delai'
comp, lect, kk = 'compilation_libelles', 'lecteur', 'K'

NPC_EE = (C, 'non_prise_en_charge', comp, [], "notation à lettres doublées (variante EE « mort incertaine ») : raison lettres_doublees, aucune requête")
QUAL = lambda extra='': (C, 'qualificatif_tilde_conjoint', comp, extra.split(',') if extra else [],
                         "le contexte « ~ X » du libellé est compilé en conjoint exigé (variables a1_…) : aucune description de la scène ne le remplit")
POLY = lambda extra='': (C, 'polylexical', comp, extra.split(',') if extra else [],
                         "expression polylexicale compilée en un seul type ('old man', 'young man', 'young woman'…) ; le lecteur produit tête + propriété (man>old) : aucun appui")

D = {
 # --- non prises en charge
 'cain-abel-F1|31EE23421': NPC_EE, 'crucifixion-erection-F6|31EE2356': NPC_EE, 'david-goliath-F4|31EE23422': NPC_EE,
 'lucrece-mort-F1|31EE238': NPC_EE, 'lucrece-mort-F1|31EE234632': NPC_EE, 'mort-cesar-F1|31EE234632': NPC_EE,
 'mort-harold-F7|31EE23461': NPC_EE, 'mort-harold-F7|31EE2346': NPC_EE, 'oedipe-jocaste-F4|31EE2355': NPC_EE,
 'oedipe-jocaste-F4|31EE23625': NPC_EE,
 'bethsabee-bain-F3|31AA': (C, 'non_prise_en_charge', comp, [], "libellé de type concept (« figure humaine nue ») : non_prise_en_charge"),
 'navire-etat-F5|44G3129|en': (C, 'non_prise_en_charge', comp, [], "« not imprisoned » : construction négative, requête non prise en charge"),
 'navire-etat-F5|44G3129|fr': (C, 'contexte_negatif_compile_positif', comp, [], "« en dehors de la prison » compilé en type(dehors) ∧ type(prison) : exige une prison figurée"),
 # --- qualificatif « ~ » compilé en conjoint
 'abraham-fils-identite-F4|33B6': QUAL('inference_de_scene'), 'cain-abel-F1|33B6': QUAL('inference_de_scene'),
 'david-goliath-F4|33B6': QUAL('inference_de_scene'), 'mort-cesar-F1|33B6': QUAL('inference_de_scene'),
 'persee-meduse-F1|33B6': QUAL('inference_de_scene'),
 'jugement-salomon-F2|31D111': QUAL(), 'naissance-bouddha-F3|31D111': QUAL(), 'madeleine-penitente-F4|11Q651': QUAL(),
 'naissance-bouddha-F3|22C311': QUAL('K'), 'noces-cana-F3|22C311': QUAL('K'),
 'radeau-meduse-F5|46C281': QUAL('inference_de_scene'), 'mort-harold-F7|45H32': QUAL(),
 # --- spécification classificatoire compilée en propriété exigée
 'abraham-fils-identite-F4|11G19': (C, 'specification_classificatoire', comp, [], "« lower angel(s) » / « ange(s) mineur(s) » : rang de la hiérarchie compilé en propriété (low, mineur) qu'aucune description ne dit"),
 'sacrifice-isaac-F2|11G19': (C, 'specification_classificatoire', comp, [], "idem 11G19 : propriete(mineur) exigée"),
 'naissance-bouddha-F3|42A2119': (C, 'specification_classificatoire', comp, ['inference_de_scene'], "« difficult and unusual » compilé en propriete(difficile) exigée ; l'insolite (naissance par le flanc) demande une inférence"),
 # --- conjonction de variantes (membres « , » ou « ; » compilés en et/2)
 'adoration-mages-F4|33A4': (C, 'conjonction_de_variantes', comp, ['inference_de_scene'], "« apporter des présents ; échanger des cadeaux » compilé en conjonction des deux membres ; coffrets = présents est une inférence"),
 'david-goliath-F4|33B9': (C, 'conjonction_de_variantes', comp, ['lecteur'], "« fuite, s'enfuir ; poursuite » exige fuite ∧ poursuite ∧ enfuir ; lemme FR « enfuenir »"),
 'mort-cesar-F1|33B9': (C, 'conjonction_de_variantes', comp, ['lecteur'], "idem 33B9 ; EN « flee » lu comme entité, FR lemme « enfuenir »"),
 'fils-prodigue-taverne-F6|41C52': (C, 'conjonction_de_variantes', comp, ['inference_de_scene'], "« beuverie, ribote, orgie » : trois synonymes exigés ensemble"),
 'jugement-salomon-F2|33B14': (C, 'conjonction_de_variantes', comp, ['inference_de_scene'], "« comportement menaçant, défier » : type(comportement) ∧ menacer ∧ défier ; la menace est une inférence (épée levée)"),
 'sacrifice-isaac-F2|33B14': (C, 'conjonction_de_variantes', comp, ['inference_de_scene'], "idem 33B14"),
 'monnaie-dictateur-F7|49L12': (C, 'conjonction_de_variantes', comp, ['K'], "« écriture romaine ; écriture basée sur l'alphabet romain » : les deux membres exigés (alphabet, baser)"),
 'mort-harold-F7|49L12': (C, 'conjonction_de_variantes', comp, ['K'], "idem 49L12"),
 'mort-harold-F7|46C131': (C, 'conjonction_de_variantes', comp, [], "« cheval, âne, mulet ; cavalier » : cheval ∧ âne ∧ mulet exigés"),
 'navire-etat-F5|46C2821': (C, 'conjonction_de_variantes', comp, ['inference_de_scene'], "« à l'aide des étoiles ou du soleil » : soleil exigé, et détermination/position"),
 'noces-cana-F3|41C5|en': (C, 'conjonction_de_variantes', comp, [], "« celebration meal, feast, banquet » : « celebration » distribué sur chaque membre et exigé"),
 'salome-tete-F1|41C5|en': (C, 'conjonction_de_variantes', comp, ['inference_de_scene'], "idem 41C5 EN ; le repas de fête est une inférence (table chargée de plats)"),
 'salome-tete-F1|41C5|fr': (I, 'repas_de_fete', 'inference', ['lecteur'], "« table chargée de plats » ⇒ repas festif : inférence ; « plats » lu de portée oeuvre"),
 'ravana-sita-F1|33B4|fr': (C, 'conjonction_de_variantes', comp, ['inference_de_scene', 'lecteur'], "« enlever, rapt » : type(rapt) ∧ enlever ; « hisse » lu comme entité ; l'enlèvement est inféré"),
 'ravana-sita-F1|33B4|en': (I, 'enlevement', 'inference', [], "« hoists her into a chariot » ⇒ abduct : inférence de scène"),
 'retour-fils-prodigue-F3|41D29|fr': (C, 'conjonction_de_variantes', comp, [], "« guenilles, haillons, hardes » + vêtir exigés ensemble"),
 'roue-fortune-F5|41D29|fr': (C, 'conjonction_de_variantes', comp, ['lecteur'], "idem 41D29 ; lemme « haillons » non singularisé"),
 # --- catégorie : action/état compilé en type d'entité (ou adjectif en événement)
 'crucifixion-erection-F6|31B6214|en': (C, 'categorie_grammaticale', comp, [], "« weeping » compilé type(weeping) ; le lecteur a woman>weeping (propriété)"),
 'fils-prodigue-taverne-F6|41C12|en': (C, 'categorie_grammaticale', comp, ['inference_de_scene'], "« drinking » compilé type(drinking) ; « un verre levé » : inférence"),
 'fils-prodigue-taverne-F6|49D53|en': (C, 'categorie_grammaticale', comp, ['lecteur'], "« counting » compilé type(counting) ; le lecteur a coin>counting"),
 'vocation-matthieu-F6|49D53|en': (C, 'categorie_grammaticale', comp, [], "type(counting) exigé ; le texte a l'événement count"),
 'persee-meduse-F1|31B1|en': (C, 'categorie_grammaticale', comp, [], "« sleeping ; unconsciousness » compilé en types ; le lecteur a woman>sleeping"),
 'navire-etat-F5|33B1|fr': (C, 'categorie_grammaticale', comp, [], "« querelle, dispute » compilés en types ; le texte a l'événement disputer"),
 'mort-harold-F7|45H1|fr': (C, 'categorie_grammaticale', comp, ['inference_de_scene'], "type(attaque) ; le texte a l'événement charger"),
 'bethsabee-bain-F3|41D92|en': (C, 'categorie_grammaticale', comp, [], "« undressed » compilé evenement(undress) ; le texte a woman>naked"),
 'joseph-putiphar-F2|41D92|en': (C, 'categorie_grammaticale', comp, ['lecteur'], "evenement(undress) exigé ; « half-clad » coupé en half/clad"),
 'retour-fils-prodigue-F3|41D29|en': (C, 'categorie_grammaticale', comp, [], "« clothed in rags » : evenement(clothe) exigé ; le texte dit « in rags »"),
 'roue-fortune-F5|41D29|en': (C, 'categorie_grammaticale', comp, [], "idem 41D29 EN"),
 # --- polylexical
 'abraham-fils-identite-F4|31D16|en': POLY(), 'adoration-mages-F4|31D16|en': POLY('lecteur'), 'adoration-mages-F4|31D12|en': POLY('lecteur'),
 'bethsabee-bain-F3|31D13|en': POLY('lecteur'), 'david-goliath-F4|31D12|en': POLY(), 'femme-adultere-F2|31D16|en': POLY('lecteur'),
 'fils-prodigue-taverne-F6|31D13|en': POLY(), 'joseph-putiphar-F2|31D12|en': POLY(), 'lucrece-mort-F1|31D13|en': POLY(),
 'lucrece-mort-F1|31D16|en': POLY(), 'madeleine-penitente-F4|31D13|en': POLY(), 'orphee-eurydice-F2|31D12|en': POLY(),
 'persee-meduse-F1|31D12|en': POLY(), 'radeau-meduse-F5|31D16|en': POLY(), 'retour-fils-prodigue-F3|31D16|en': POLY(),
 'sacrifice-isaac-F2|31D16|en': POLY(), 'sacrifice-isaac-F2|31D12|en': (C, 'polylexical', comp, ['lecteur'], "« youth, young man, adolescent » compilé en type('young man') seul (partielle : membres perdus) ; « adolescent » lu comme propriété de « kneel »"),
 'salome-tete-F1|31D13|en': POLY(), 'navire-etat-F5|46C24|en': POLY(),
 'vanite-nature-morte-F5|31A54611': (C, 'polylexical', comp, [], "« bulle de savon » / « soap-bubble » : un type ; le lecteur a bulle et savon"),
 'bethsabee-bain-F3|31A51|fr': (C, 'polylexical', comp, ['K'], "« faire sa toilette » compilé faire + type(toilette) ; « peigner » n'y mène pas"),
 'transfiguration-F3|31A2763': (C, 'polylexical', comp, [], "« flotter dans l'air » : type(air) exigé comme lieu ; le texte dit « flottent à sa hauteur »"),
 'fils-prodigue-taverne-F6|43B31|en': (C, 'bruit_de_libelle', comp, ['K'], "« public house, etc. » : type('etc.') exigé ; tavern non relié à inn"),
 'sacrifice-isaac-F2|11G4': (C, 'bruit_de_libelle', comp, ['inference_de_scene'], "« p.ex. » / « e.g. » compilés en types (p, ex, e, gram)"),
 'vanite-nature-morte-F5|23U25|fr': (C, 'lemme_ou_graphie', comp, [], "« montre » (objet) compilé evenement(montrer)"),
 'adoration-mages-F4|47I21111|fr': (C, 'lemme_ou_graphie', comp, [], "libellé « boeuf », texte « bœuf » : graphie non normalisée"),
 # --- lecture
 'adoration-mages-F4|31D16|fr': (L, 'analyseur', lect, ['K'], "« le premier, âgé, » : ni entité ni propriété âgé"),
 'sacrifice-isaac-F2|31D16|fr': (L, 'tete_inversee', lect, [], "« un vieillard barbu » lu barbu>vieillard (tête inversée)"),
 'joseph-putiphar-F2|41D92|fr': (L, 'analyseur', lect, [], "« dénudée » lu comme entité ; femme sans propriété nu"),
 'david-goliath-F4|45C11(SLING)|en': (L, 'analyseur', lect, [], "« sling » lemmatisé « sl »"),
 'jugement-salomon-F2|44B1212|en': (L, 'analyseur', lect, [], "« throne » absent du graphe lu"),
 'roue-fortune-F5|44B113|en': (L, 'analyseur', lect, [], "« a crowned king sits » : king lu comme propriété de l'entité « sit »"),
 'roue-fortune-F5|44B1212|en': (L, 'analyseur', lect, ['K'], "« enthroned » lemmatisé « enthron » (propriété) ; aucun trône"),
 'orphee-eurydice-F2|25F951|en': (L, 'analyseur', lect, [], "« three-headed dog » lu dog>head"),
 'monnaie-dictateur-F7|98B(CAESAR)9': (L, 'inscription_nom_global', lect, ['designation'], "la légende entière « CAESAR DICT PERPETVO » est un seul nom propre : la clé CAESAR n'est pas trouvée"),
 'radeau-meduse-F5|31E1|fr': (L, 'participe_nominalise', lect, ['garantie'], "« mourants » lu comme entité (aucun événement mourir) ; et morts/mourants en alternative (g_1_20), qui retire l'appui"),
 'salome-tete-F1|31E2362191|fr': (L, 'portee_oeuvre', lect, ['K'], "« plat d'argent » lu de portée oeuvre (support) : aucun plat figuré ; coupée ⇒ décapitée absent de K"),
 # --- K
 'cain-abel-F1|45C12(CLUB)|fr': (K, 'synonymie', kk, [], "massue non reliée à matraque"),
 'fils-prodigue-taverne-F6|43B31|fr': (K, 'synonymie', kk, [], "taverne non reliée à hôtel/auberge/café/bar"),
 'madeleine-penitente-F4|31A51452': (K, 'synonymie', kk, [], "vase/jar à parfum non relié à flacon/bottle"),
 'salome-tete-F1|31E2362191|en': (K, 'synonymie', kk, ['lecteur'], "dish non relié à plate ; « severed » lemmatisé « severe »"),
 'crucifixion-erection-F6|45C22|en': (K, 'derivation', kk, ['lecteur'], "« armoured » (lemme armoure) ⇏ armour"),
 'david-goliath-F4|45C221': (K, 'derivation', kk, [], "casqué/helmeted lu comme propriété ⇏ casque/helmet"),
 'roue-fortune-F5|31A3191': (K, 'derivation', kk, [], "yeux bandés / blindfolded ⇏ bandeau / blindfold"),
 'persee-meduse-F1|45C13|fr': (K, 'propriete_typique', kk, [], "lame ⇏ tranchant"),
 'femme-adultere-F2|31D16|fr': (K, 'paraphrase_compositionnelle', kk, [], "homme>âgé ⇏ vieillard"),
 'radeau-meduse-F5|31D16|fr': (K, 'paraphrase_compositionnelle', kk, [], "homme>âgé ⇏ vieillard"),
 'retour-fils-prodigue-F3|31D16|fr': (K, 'paraphrase_compositionnelle', kk, [], "homme>âgé ⇏ vieillard"),
 'bethsabee-bain-F3|31D13|fr': (K, 'paraphrase_compositionnelle', kk, [], "servante>jeune ⇏ jeune fille"),
 'naissance-bouddha-F3|31A56': (K, 'paraphrase_compositionnelle', kk, ['inference_de_scene'], "« femme de la suite » ⇏ domestique / servant"),
 # --- inférence de scène (non narrative)
 'femme-adultere-F2|44G3121': (I, 'prisonnier', 'inference', ['K', 'lecteur'], "poignets liés ⇒ prisonnier aux mains liées : inférence ; poignet ⊄ main ; EN « wrists » lu comme verbe"),
 'naissance-bouddha-F3|42A211': (I, 'accouchement', 'inference', [], "« de son flanc émerge un enfant » ⇒ femme qui accouche"),
 'monnaie-dictateur-F7|44B119': (I, 'epigraphie', 'inference', ['lecteur'], "« DICT » ⇒ dictateur : lecture de l'abréviation latine"),
 # --- interruption
 'mort-harold-F7|45C14(LANCE)|fr': (INT, 'delai_verification', 'codage_delai', [], "document interrompu (délai, phase de vérification) : code incomplet ; la sonde satisfait la requête"),
 'mort-harold-F7|45C15(ARROW)|fr': (INT, 'delai_verification', 'codage_delai', [], "idem"),
}

def classe_omission(ligne, notation):
    cas, lang = ligne.rsplit('.', 1)
    for k in ('%s|%s|%s' % (cas, notation, lang), '%s|%s' % (cas, notation)):
        if k in D: return D[k]
    return None
