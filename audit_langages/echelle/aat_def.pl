:- encoding(utf8).
% aat_def.pl -- vocabulaire de l'extraction ciblée AAT (partagé par les deux modes).
:- module(aat_def, [iri/2, classe_noeud/1, label_pred/1, broader_pred/1, membres_cibles/1]).

iri(rdf_type,      'http://www.w3.org/1999/02/22-rdf-syntax-ns#type').
iri(identifier,    'http://purl.org/dc/elements/1.1/identifier').
iri(literal_form,  'http://www.w3.org/2008/05/skos-xl#literalForm').

% Nœuds du graphe AAT : les concepts et les trois autres classes de sujets (facettes,
% termes-guides, hiérarchies), qui sont les parents des concepts via gvp:broader*.
classe_noeud('http://vocab.getty.edu/ontology#Concept').
classe_noeud('http://vocab.getty.edu/ontology#Facet').
classe_noeud('http://vocab.getty.edu/ontology#GuideTerm').
classe_noeud('http://vocab.getty.edu/ontology#Hierarchy').

label_pred('http://www.w3.org/2008/05/skos-xl#prefLabel').
label_pred('http://www.w3.org/2008/05/skos-xl#altLabel').
label_pred('http://vocab.getty.edu/ontology#prefLabelGVP').
label_pred('http://vocab.getty.edu/ontology#prefLabelLoC').

broader_pred(P) :- atom(P), sub_atom(P, 0, _, _, 'http://vocab.getty.edu/ontology#broader').

% fichiers de l'archive nécessaires à l'extraction (concepts, termes, hiérarchie)
membres_cibles(['AATOut_1Subjects.nt', 'AATOut_2Terms.nt', 'AATOut_HierarchicalRels.nt']).
