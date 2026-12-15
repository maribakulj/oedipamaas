import re
# (nom, motif en, motif fr) ; l'ordre compte (non-aggressive avant aggressive)
TYPES=[
 ('non_agressif', r'non-aggressive, friendly or neutral', r'non-agressives?, amicales? ou neutres?'),
 ('agressif', r'(?<!non-)aggressive, (unfriendly|hostile)', r'(?<!non-)agressives?, hostiles?'),
 ('jeunesse', r'early life, prime youth', r'première période de la vie, petite enfance'),
 ('amours', r'love-affairs?', r'amours'),
 ('exploits', r'most important deeds', r'exploits majeurs'),
 ('souffrance', r'suffering, misfortune', r'souffrance, mésaventures'),
 ('aspects', r'specific aspects, allegorical aspects', r'aspects spécifiques, aspects allégoriques'),
 ('attributs', r'\battributes\b', r'\battributs\b'),
 ('progeniture', r'offspring, companion', r'progéniture, compagnon'),
 ('triomphe', r'\btriumph\b', r'\btriomphe\b'),
 ('veneration', r'veneration, honoured', r'culte, honoré'),
 ('naissance', r'\bbirth\b', r'\bnaissance\b'),
 ('enfance', r'infancy, upbringing', r'enfance, éducation'),
 ('apotheose', r'apotheosis, deification', r'apothéose, déification'),
]
def typ(label, lang):
    out=[]
    for name,pe,pf in TYPES:
        if re.search(pe if lang=='en' else pf, label): out.append(name)
    return out
