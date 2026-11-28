:- encoding(utf8).
% dbnary_def.pl -- définition (partagée par les deux modes) de l'extraction ciblée DBnary.
%
% Sémantique retenue (la plus large raisonnable ; voir RAPPORT.md, § choix) :
%   entree   : tout sujet de type ontolex:LexicalEntry du dump fr ; propriétés :
%              rdfs:label, lexinfo:partOfSpeech, dbnary:partOfSpeech, lime:language,
%              dcterms:language, ontolex:sense (lien entrée -> sens).
%   sens     : tout sujet de type ontolex:LexicalSense ; dbnary:senseNumber ;
%              skos:definition aplati (sens, skos:definition, texte rdf:value du noeud anonyme).
%   trad_en  : tout dbnary:Translation dont dbnary:targetLanguage = lexvo:eng, dans le
%              fichier ontolex : type, targetLanguage, writtenForm, isTranslationOf (-> entrée),
%              gloss (-> noeud de glose), usage.
%   trad_en_sens : (fichier enhancement) isTranslationOf (-> sens) des mêmes traductions.
%   version  : sujet de type lime:Lexicon du fichier lime : wiktionaryDumpVersion,
%              dcterms:created, dcterms:modified, dcterms:title, dcterms:language.
% Non retenu : formes (canonicalForm, writtenRep, phoneticRep), exemples, relations
% lexicales (synonym, hypernym...), traductions vers les autres langues, noeuds de glose,
% statistiques. Aucun lien vers un synset n'existe dans ces dumps (voir RAPPORT.md).

:- module(dbnary_def,
          [ iri/2, preds_entree/1, preds_sens_simples/1, preds_trad/1,
            preds_version/1, ontolex_ttl/1, fichiers_fr/1 ]).

iri(rdf_type,        'http://www.w3.org/1999/02/22-rdf-syntax-ns#type').
iri(rdf_value,       'http://www.w3.org/1999/02/22-rdf-syntax-ns#value').
iri(rdfs_label,      'http://www.w3.org/2000/01/rdf-schema#label').
iri(lexical_entry,   'http://www.w3.org/ns/lemon/ontolex#LexicalEntry').
iri(lexical_sense,   'http://www.w3.org/ns/lemon/ontolex#LexicalSense').
iri(ontolex_sense,   'http://www.w3.org/ns/lemon/ontolex#sense').
iri(lexinfo_pos,     'http://www.lexinfo.net/ontology/2.0/lexinfo#partOfSpeech').
iri(dbnary_pos,      'http://kaiko.getalp.org/dbnary#partOfSpeech').
iri(lime_language,   'http://www.w3.org/ns/lemon/lime#language').
iri(dcterms_language,'http://purl.org/dc/terms/language').
iri(sense_number,    'http://kaiko.getalp.org/dbnary#senseNumber').
iri(skos_definition, 'http://www.w3.org/2004/02/skos/core#definition').
iri(translation,     'http://kaiko.getalp.org/dbnary#Translation').
iri(target_language, 'http://kaiko.getalp.org/dbnary#targetLanguage').
iri(written_form,    'http://kaiko.getalp.org/dbnary#writtenForm').
iri(is_translation_of,'http://kaiko.getalp.org/dbnary#isTranslationOf').
iri(gloss,           'http://kaiko.getalp.org/dbnary#gloss').
iri(usage,           'http://kaiko.getalp.org/dbnary#usage').
iri(eng,             'http://lexvo.org/id/iso639-3/eng').
iri(lexicon,         'http://www.w3.org/ns/lemon/lime#Lexicon').
iri(dump_version,    'http://kaiko.getalp.org/dbnary#wiktionaryDumpVersion').
iri(created,         'http://purl.org/dc/terms/created').
iri(modified,        'http://purl.org/dc/terms/modified').
iri(title,           'http://purl.org/dc/terms/title').

preds_entree([rdfs_label, lexinfo_pos, dbnary_pos, lime_language, dcterms_language, ontolex_sense]).
preds_sens_simples([sense_number]).
preds_trad([target_language, written_form, is_translation_of, gloss, usage]).
preds_version([dump_version, created, modified, title, dcterms_language]).

% Le dossier de données décompressées n'est pas utilisé : on lit les .bz2 en flux.
ontolex_ttl('fr_dbnary_ontolex.ttl.bz2').
fichiers_fr(['fr_dbnary_ontolex.ttl.bz2', 'fr_dbnary_lime.ttl.bz2',
             'fr_dbnary_enhancement.ttl.bz2', 'fr_dbnary_statistics.ttl.bz2']).
