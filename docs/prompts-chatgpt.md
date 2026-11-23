# Prompts ChatGPT — maquettes Deukendo

27 prompts pour 22 écrans (5 écrans sont découpés en deux moitiés).
Pour la génération d'image dans ChatGPT.

---

## Ce qui change par rapport à un outil de maquette

ChatGPT dessine une **image**, il ne construit pas un écran. Trois conséquences
qui commandent tout ce fichier :

1. **Il oublie la fin d'un prompt trop long.** Au-delà d'une dizaine d'éléments,
   les derniers disparaissent ou fusionnent. D'où les écrans découpés en A / B.
2. **Il écrit mal le français accentué** dans une image : « Règles de vie »
   devient « Regles de vle », « Sacré-Cœur » devient « Sacre-Coeur ».
   D'où le bloc TEXTE EXACT à la fin de chaque prompt — on lui redonne les
   chaînes isolées, c'est ce qui améliore le plus le résultat.
3. **Il dérive sur les couleurs** au fil des images. D'où la méthode de
   référence ci-dessous, qui compte plus que n'importe quel réglage.

## La méthode — à suivre dans cet ordre

1. Générer **`05 Accueil`** en premier. Itérer jusqu'à ce que le fond crème,
   le bleu nuit et les cartes à filet soient justes. Ne pas passer à la suite
   avant.
2. **Garder cette image.** Pour chaque écran suivant, la joindre à la requête
   et écrire en tête du prompt :

   ```text
   Reference image attached: match its exact colors, card style, border
   treatment, type hierarchy and icon weight. Same product, different screen.
   ```

   C'est ce qui tient la cohérence. Sans l'image de référence, la palette dérive
   dès le troisième écran.
3. Coller le **BLOC SYSTÈME**, puis **un seul** bloc écran. Jamais deux.
4. Une nouvelle conversation après 5 ou 6 images : le contexte se charge et la
   qualité baisse. Rejoindre l'image de référence dans la nouvelle conversation.

---

# BLOC SYSTÈME

À coller avant chaque bloc écran, sans rien en retirer.

```text
TASK
Render a single high-fidelity mobile UI mockup as an image.
393 x 852 pixels, portrait, iOS. Flat vector style.
The screen fills the entire image: no device frame, no phone bezel, no hand,
no desk, no shadow under the screen, no background scene, no annotations,
no measurement labels, no arrows pointing at elements, no watermark.

PRODUCT
Deukendo — a flatshare app for Senegal: find a room, choose your flatmates,
agree on house rules before moving in. Trust is the product.
Users: students and young professionals in Dakar, 20-35.
Register: calm, trustworthy, warm, quietly premium — the restraint of a
well-made iOS app, never a colorful startup template.
ALL interface text in French, correctly accented.

COLORS — use exactly these, no others
  Background      #F5F0E1  warm cream — the screen background, NEVER white
  Cards           #FFFDF8  barely lighter than the cream
  Text / primary  #1E3D59  deep navy — headings, body text, filled buttons
  Borders         #E6DFCC  1px hairline card borders
  Secondary text  #5E7489
  Muted text      #93A6B5
  Accent          #2A9D8F  teal — links, active states, toggles, progress
  Accent wash     #E4F3F1  tag and chip backgrounds
  Yellow          #FFC13B  trust and verification ONLY (wash #FFF4DC)
  Orange          #FF6E40  errors, reports, delete ONLY (wash #FFEAE3)
  Mist            #BFD7E5  text on navy backgrounds only

STYLE RULES
- Flat color fields. No gradients, no glass, no glow, no 3D, no neon.
- Cards: cream-white fill, 1px #E6DFCC border, 18px corner radius, NO shadow.
  The thin border does the work, not a shadow.
- Buttons: 18px radius, 54px tall, full width. Filled = navy fill, cream text.
  Secondary = cream-white fill, 1px border, navy text.
- Inputs: cream-white fill, 1px border, 18px radius, a small outline icon at
  the left, placeholder text in muted grey-blue.
- Tags and chips: fully rounded, teal wash fill, small teal text.
- Status badges: fully rounded pill, wash fill with matching text —
  teal for accepted, yellow for pending, orange for refused.
- Generous whitespace, 20px side margins, clear vertical rhythm. Airy,
  not dense. Never fill the screen because it looks empty.
- Typography: a clean geometric sans like Inter. Tight letter-spacing on the
  large sizes. Four sizes only, and the hierarchy must be obvious at a glance:
  a big bold heading, a medium bold row title, a regular body in secondary
  grey-blue, a small caption in muted grey-blue. Two weights maximum per screen.
- Icons: thin rounded outline strokes, consistent weight, never filled except
  the active tab item and verified checkmarks.
- Photography inside the mockup: warm sunlit Dakar interiors — tiled floors,
  shuttered windows, plants, soft daylight. NOT white western studio lofts,
  NOT stock minimalism.
- Yellow and orange appear ONLY where this prompt names them. If the screen
  has no warning or error, they do not appear at all.
- Exactly ONE filled navy button per screen.

TEXT RENDERING
Every French string must be spelled exactly as given, with its accents:
é è ê à ç ô œ. Do not translate, do not invent labels, do not use Lorem ipsum
or placeholder text like "Title". Keep the text crisp and legible.
```

---

# 01 — Bienvenue

```text
SCREEN: Bienvenue — the pre-login welcome screen.
EXCEPTION, this screen only: the background is deep navy #1E3D59, full-bleed.
All text is cream. No cream background here.

Top to bottom, 28px side margins:
1. A simple geometric logo mark in cream, 54px: a roof sheltering two abstract
   human figures. Thin strokes, no detail.
2. The wordmark "deukendo" in cream, very large, bold, lowercase, tight spacing.
3. One subtitle line in pale blue #BFD7E5.
4. Three rows, each a thin cream outline icon beside two lines of text — a
   bold cream title and a pale blue caption. Icons: a magnifier, two people,
   a shield.
5. A wide gap, then three stacked actions:
   - a cream filled button with NAVY text
   - a button with a 1px cream border, transparent fill, cream text
   - a centered pale blue text link
Nothing else: no illustration, no photo, no pattern, no decoration.

TEXT EXACT
"deukendo"
"La colocation plus simple et plus rassurante."
"Trouvez une chambre" / "Par quartier, budget et date d'entrée."
"Choisissez vos colocataires" / "Règles de vie annoncées dès le départ."
"Échangez en confiance" / "Profils vérifiés et avis après chaque colocation."
"Créer un compte"
"J'ai déjà un compte"
"Continuer sans compte"
```

---

# 02 — Connexion

```text
SCREEN: Connexion — sign in. Cream background. No navigation bar.
Content starts well below the top of the screen.

1. A large bold navy heading.
2. Two lines of body text in secondary grey-blue.
3. An input with a mail outline icon: a small navy label above, placeholder
   inside in muted grey.
4. An input with a lock outline icon, its value shown as eight dots, a muted
   eye-off icon at the right inside the field.
5. A row: a small square unchecked navy checkbox with a label at the left; a
   teal text link at the right.
6. A full-width navy filled button with cream text.
7. A thin horizontal line with the word "ou" in muted grey centered on it.
8. A full-width button with a 1px border, cream-white fill, navy text, a phone
   outline icon at the left of the label.
9. A centered bottom row: a muted caption followed by a teal text link.

TEXT EXACT
"Content de vous revoir"
"Connectez-vous pour retrouver vos annonces, vos favoris et vos conversations."
"Adresse e-mail" / "vous@exemple.sn"
"Mot de passe"
"Rester connecté"
"Mot de passe oublié ?"
"Se connecter"
"ou"
"Continuer avec le numéro de téléphone"
"Pas encore de compte ?" / "Créer un compte"
```

---

# 03A — Inscription, haut de l'écran

```text
SCREEN: Inscription — sign up, TOP HALF of the screen only.
Cream background. A navigation bar at the top: a navy back chevron at the left
and a bold navy title beside it, no border under it.

1. A large bold navy heading.
2. A caption line in muted grey.
3. A small bold navy section label.
4. TWO role cards side by side, equal width, 18px radius:
   - LEFT, selected: teal wash #E4F3F1 fill, 1.5px navy border, a navy
     magnifier icon, a bold navy title, a caption under it.
   - RIGHT, not selected: cream-white fill, 1px hairline border, a muted key
     icon, a bold navy title, a caption.
5. Two half-width inputs side by side.
6. An input with a mail outline icon.
7. An input with a phone outline icon, and a muted caption line under it.
Cut the image here: the screen continues below, so the last element may be
partially visible at the bottom edge.

TEXT EXACT
"Créer un compte"
"Quelques informations pour commencer"
"Votre profil sera visible par les personnes avec qui vous échangez."
"Je suis…"
"Colocataire" / "Je cherche une chambre"
"Propriétaire" / "J'ai une place libre"
"Prénom" / "Awa"
"Nom" / "Diallo"
"Adresse e-mail" / "vous@exemple.sn"
"Téléphone" / "+221 77 000 00 00"
"Votre numéro n'est partagé qu'après acceptation."
```

---

# 03B — Inscription, bas de l'écran

```text
SCREEN: Inscription — sign up, BOTTOM HALF, scrolled down.
Cream background. No navigation bar: the content runs to the top edge.

1. A partially visible input at the very top edge, to signal the scroll.
2. An input with a lock outline icon, label above, placeholder inside.
3. A second input with a lock outline icon.
4. A checkbox row: a small square unchecked navy checkbox at the left and two
   lines of text wrapping beside it, with two phrases in teal inside the
   sentence, as inline links.
5. A full-width navy filled button with cream text.
6. A centered row: a muted caption followed by a teal text link.
Empty cream space below. Do not fill it.

TEXT EXACT
"Mot de passe" / "Au moins 8 caractères"
"Confirmer le mot de passe" / "Ressaisissez votre mot de passe"
"J'accepte les conditions d'utilisation et la politique de confidentialité
de Deukendo."  — with "conditions d'utilisation" and "politique de
confidentialité" in teal
"Créer mon compte"
"Déjà inscrit ?" / "Se connecter"
```

---

# 04 — Mot de passe oublié

```text
SCREEN: Mot de passe oublié — password reset. Cream background.
A navigation bar with only a navy back chevron at the left, no title.
This is the sparsest screen of the app. Keep it almost empty.

1. A 72px circle filled with pale yellow #FFF4DC, aligned left, containing a
   yellow #FFC13B outline icon of a lock with a circular arrow.
2. A large bold navy heading.
3. Two lines of body text in secondary grey-blue.
4. An input with a mail outline icon.
5. A full-width navy filled button with cream text.
6. A centered teal text link.
A large area of empty cream below the last element. This emptiness is
deliberate — do not add anything to fill it.

TEXT EXACT
"Mot de passe oublié"
"Saisissez l'adresse e-mail de votre compte. Nous vous envoyons un lien pour
définir un nouveau mot de passe."
"Adresse e-mail" / "vous@exemple.sn"
"Envoyer le lien"
"Revenir à la connexion"
```

---

# 05 — Accueil

```text
SCREEN: Accueil — the home screen. GENERATE THIS ONE FIRST and keep the
result as the reference image for every other screen.

Top: a deep navy #1E3D59 panel across the full width, its BOTTOM two corners
rounded by 18px, its top edge flush with the top of the image. Inside it, in
cream and pale blue:
  - a small cream roof-and-figures logo mark beside the lowercase cream
    wordmark "deukendo"
  - a bell outline icon at the top right inside a 40px translucent circle,
    with a tiny teal dot on it
  - a large bold cream greeting line
  - a pale blue #BFD7E5 caption under it
  - a search field: cream-white fill, 14px radius, a muted magnifier icon at
    the left, muted placeholder text, a teal filter icon at the right
  - a row of three statistics separated by two thin vertical pale blue lines:
    each a large bold cream number above a small pale blue label

On the cream background below:
  - a bold navy section title with a teal text link at the right
  - a horizontal row of 3 small cards, the third cut off at the right edge:
    cream-white fill, 1px hairline border, 18px radius, each with a small
    teal-wash square holding a building outline icon, a bold navy title and
    a muted caption
  - a bold navy section title with a muted caption under it, and a teal text
    link at the right
  - ONE listing card:
      cream-white fill, 1px hairline border, 18px radius, no shadow.
      A 160px photo of a warm sunlit Dakar bedroom at the top, its corners
      matching the card. A translucent circular heart button floats at the
      photo's top right. A teal-wash pill sits at the photo's bottom left.
      Under the photo: a bold navy title on two lines; a caption row with a
      pin outline icon; a price row with a large bold navy amount followed by
      a small muted "/ mois", and at the right of the same row a yellow star
      icon with a navy rating and a muted count; then a thin hairline and a
      bottom row of two muted captions with small outline icons.

Bottom: a tab bar on cream with a 1px hairline along its top edge. Four items,
each an icon above a small label. The first is active: navy, with a FILLED
icon. The other three are muted with outline icons. The third carries a small
teal circular badge with a cream number.

TEXT EXACT
"deukendo" / "Bonjour Awa" / "La colocation plus simple et plus rassurante."
"Ville, quartier ou budget…"
"1 248" / "annonces"   "860" / "colocataires"   "32" / "quartiers"
"Quartiers recherchés" / "Tout voir"
"Sacré-Cœur" / "184 annonces"   "Point E" / "126 annonces"   "Mermoz" / "98 annonces"
"Annonces récentes" / "Mises à jour aujourd'hui" / "Tout voir"
"Appartement"
"Chambre meublée dans appartement partagé"
"Sacré-Cœur 3, Dakar"
"95 000 FCFA" / "/ mois" / "4,6" / "(12)"
"Dispo 1er déc." / "3 chambres"
Tab bar: "Accueil" "Recherche" "Messages" "Profil", badge "2"
```

---

# 06 — Recherche

```text
SCREEN: Recherche — search with filters. Cream background.
A navigation bar: a bold navy title at the left, a teal text link at the right.
A tab bar at the bottom, same as the reference image, with the SECOND item
active instead of the first.

1. An ACTIVE search field: cream-white fill, 1.5px navy border, a muted
   magnifier at the left, navy value text, a muted circular close icon right.
2. A filter group "Budget mensuel": a bold navy value line above a slider —
   a navy active track between two round navy handles, a pale #E6DFCC track
   on either side — and a small muted caption at each end below it.
3. A filter group "Type de logement": four square tiles in a row, 18px radius,
   each an outline icon above a small label. The SECOND is selected: teal wash
   fill, 1.5px navy border, navy icon and label. The other three: cream-white
   fill, 1px hairline border, muted icon and label.
4. A filter group "Date d'entrée": a field with a calendar outline icon, a
   navy value, a muted chevron pointing down at the right.
5. A filter group "Quartiers": six rounded chips wrapping onto two lines. The
   first two are selected: navy fill, cream label, a small cream check icon.
   The other four: cream-white fill, 1px hairline border, grey-blue label.
6. A row: a bold navy result count at the left; at the right a teal
   up-down-arrows icon with a teal label.
7. One listing card, identical to the reference image, cut off by the tab bar
   at the bottom.

TEXT EXACT
"Rechercher" / "Réinitialiser"
"Dakar"
"Budget mensuel" / "60 000 – 120 000 FCFA" / "0 FCFA" / "300 000 FCFA"
"Type de logement" / "Chambre" / "Appartement" / "Villa" / "Studio"
"Date d'entrée" / "À partir du 1er décembre 2026"
"Quartiers" / "Sacré-Cœur" / "Point E" / "Mermoz" / "Ouakam" / "Almadies" / "Yoff"
"12 logements trouvés" / "Prix croissant"
Tab bar: "Accueil" "Recherche" "Messages" "Profil"
```

---

# 07A — Détail annonce, haut de l'écran

```text
SCREEN: Détail annonce — listing detail, TOP HALF. Cream background below
the photo. No navigation bar: the photo runs to the very top of the image.

1. A full-bleed photograph, 300px tall: a warm sunlit bedroom in Dakar, tiled
   floor, wooden shutters half open, a plant, soft daylight. A subtle
   navy-to-transparent darkening at the top. Three 40px translucent circular
   buttons float on it: a back chevron at the top left, a heart outline and a
   share outline at the top right. A dark translucent pill at the bottom right
   with a small photo icon and a count.
2. A large bold navy title on two lines.
3. A caption row: a pin outline icon with the location at the left; at the
   right a yellow star icon, a navy rating, a muted review count.
4. A cost card: cream-white fill, 1px hairline border, 18px radius — a bold
   navy row title, then two rows with a grey-blue label at the left and a navy
   amount at the right, then a thin hairline, then a bolder total row with a
   large navy amount and a small muted "/ mois".
5. A bold navy section title, then six rounded pills in two columns:
   cream-white fill, 1px hairline border, each a small outline icon and a
   small label.
Cut the image here. The last pills may be partially visible at the bottom edge.

TEXT EXACT
"1 / 8"
"Chambre meublée dans appartement partagé"
"Sacré-Cœur 3, Dakar" / "4,6" / "· 12 avis"
"Coût mensuel" / "Loyer" / "95 000 FCFA" / "Charges" / "15 000 FCFA"
"Total" / "110 000 FCFA" / "/ mois"
"Le logement"
"Appartement" / "3 chambres" / "2 colocataires" / "Meublé" / "Wi-Fi" / "Dispo 1er déc."
```

---

# 07B — Détail annonce, bas de l'écran

```text
SCREEN: Détail annonce — listing detail, BOTTOM HALF, scrolled down.
Cream background. No navigation bar.

1. A bold navy section title, then a three-line body paragraph in secondary
   grey-blue, followed by a teal text link.
2. A bold navy section title, then four rows, each a teal check-circle outline
   icon beside one line of body text.
3. A bold navy section title, then a card: cream-white fill, 1px hairline
   border, 18px radius — a 48px circular portrait photo of a smiling Senegalese
   woman, a bold navy name, a muted caption, a small pale-yellow pill with a
   yellow check-badge icon and a yellow label, and a muted chevron at the far
   right.
4. A discreet row: a muted flag outline icon and a muted caption.
5. A sticky bottom action bar on cream with a 1px hairline along its top edge:
   a narrower button with a 1px border, cream-white fill, navy text and a chat
   bubble outline icon at the left of its label, beside a WIDER navy filled
   button with cream text. No tab bar on this screen.

TEXT EXACT
"Description"
"Chambre lumineuse et meublée dans un appartement calme à deux pas de
Sacré-Cœur 3. Cuisine équipée, eau et électricité incluses dans les charges.
Quartier bien desservi, commerces à pied."
"Lire la suite"
"Règles de vie"
"Non-fumeur à l'intérieur du logement"
"Pas de fête après 22h en semaine"
"Ménage des parties communes à tour de rôle"
"Visiteurs annoncés au moins 24h à l'avance"
"L'annonceur" / "Aïssatou D." / "Membre depuis 2024" / "Vérifiée"
"Signaler cette annonce"
"Message" / "Postuler à cette colocation"
```

---

# 08 — Favoris

```text
SCREEN: Mes favoris — saved listings. Cream background.
A navigation bar: a navy back chevron and a bold navy title beside it.
A deliberately simple screen: a caption and two cards, nothing more.

1. A muted caption line under the navigation bar.
2. TWO listing cards, identical in style to the reference image, with a clear
   generous gap between them. On BOTH photos the floating circular heart
   button is FILLED in orange #FF6E40 instead of being an outline, to mark
   them as saved.
   First card: a sunlit bedroom with a tiled floor.
   Second card: a bright shared living room with a plant and shutters.
No tab bar. No filters. No empty-state illustration.

TEXT EXACT
"Mes favoris"
"2 annonces enregistrées"
Card 1: "Appartement" / "Chambre meublée dans appartement partagé" /
"Sacré-Cœur 3, Dakar" / "95 000 FCFA" / "/ mois" / "4,6" / "(12)" /
"Dispo 1er déc." / "3 chambres"
Card 2: "Villa" / "Grande chambre dans villa calme" / "Ouakam, Dakar" /
"120 000 FCFA" / "/ mois" / "4,4" / "(9)" / "Dispo 1er janv." / "5 chambres"
```

---

# 09 — Postuler

```text
SCREEN: Postuler — apply to a listing. Cream background.
A navigation bar: a navy back chevron and a bold navy title.

1. A compact recap card: cream-white fill, 1px hairline border, 18px radius —
   a 64px square photo thumbnail of a bedroom with 12px radius at the left, a
   bold navy title on two lines, a muted caption under it.
2. A bold navy section title, then a pale yellow #FFF4DC banner with 18px
   radius: a yellow info outline icon and two lines of body text.
3. Four rule rows, each its own card: cream-white fill, 1px hairline border —
   a small square checkbox at the left, the rule in bold navy. The first three
   checkboxes are CHECKED: navy fill with a cream tick. The fourth is empty
   with a muted border. The first two rows also carry a small pale-yellow pill
   with a yellow label at the right.
4. A bold navy section title, then a tall empty text area: cream-white fill,
   1px hairline border, 18px radius, muted placeholder text at the top left,
   and a small muted counter at the bottom right under it.
5. A field with a calendar outline icon and a navy date value.
6. A last row: a muted eye outline icon and two lines of muted caption.
7. A sticky bottom bar on cream with a hairline top edge: one full-width navy
   filled button with cream text.

TEXT EXACT
"Postuler"
"Chambre meublée dans appartement partagé" / "Sacré-Cœur 3 · 110 000 FCFA / mois"
"Règles à accepter"
"Votre candidature ne peut pas être envoyée tant que les règles obligatoires
ne sont pas acceptées."
"Non-fumeur à l'intérieur du logement" / "Obligatoire"
"Pas de fête après 22h en semaine" / "Obligatoire"
"Ménage des parties communes à tour de rôle"
"Visiteurs annoncés au moins 24h à l'avance"
"Message de présentation"
"Présentez-vous en quelques lignes : activité, rythme de vie, date d'entrée
souhaitée…"
"0 / 500"
"Date d'entrée souhaitée" / "1er décembre 2026"
"Votre profil et vos avis seront visibles par l'annonceur. Votre téléphone ne
sera partagé que si votre candidature est retenue."
"Envoyer ma candidature"
```

---

# 10 — Candidatures

```text
SCREEN: Candidatures — applications received. Cream background.
A navigation bar: a navy back chevron and a bold navy title.

1. A segmented control: a fully rounded cream-white track with a 1px hairline
   border, split in two equal halves. The LEFT half is a navy rounded pill
   with a cream label. The right half has a grey-blue label on the track.
2. THREE application cards, cream-white fill, 1px hairline border, 18px radius:

   Card 1 — a 44px circular portrait photo of a young Senegalese woman, a bold
   navy name, a muted caption, a second muted caption below. A pale-yellow
   pill with a yellow label at the top right. A row with a teal check-badge
   outline icon and a teal caption. A thin hairline, then two equal buttons
   side by side: one with a 1px border, cream-white fill and ORANGE text; one
   navy filled with cream text.

   Card 2 — a circular portrait photo of a young man, a bold navy name, two
   muted captions. A teal-wash pill with a teal label at the top right. A teal
   check-badge icon with a teal caption. A hairline, then ONE button with a 1px
   border, cream-white fill, navy text and a chat bubble outline icon.

   Card 3, visibly faded to about 60% opacity — a circular portrait photo, a
   bold navy name, two muted captions. An orange-wash #FFEAE3 pill with an
   ORANGE label at the top right. A row with an ORANGE warning-circle outline
   icon and an orange caption. No buttons at all.

TEXT EXACT
"Candidatures" / "Reçues" / "Envoyées"
Card 1: "Awa Diallo" / "Chambre meublée · Sacré-Cœur 3" / "Envoyée le 12 novembre 2026" /
"En attente" / "Règles de vie acceptées" / "Refuser" / "Accepter"
Card 2: "Cheikh Ba" / "Studio partagé · Mermoz" / "Envoyée le 5 novembre 2026" /
"Acceptée" / "Règles de vie acceptées" / "Ouvrir la conversation"
Card 3: "Ndèye Fall" / "Grande chambre · Ouakam" / "Envoyée le 28 octobre 2026" /
"Refusée" / "Règles obligatoires non acceptées"
```

---

# 11A — Publier une annonce, haut de l'écran

```text
SCREEN: Publier une annonce — publish a listing, TOP HALF. Cream background.
A navigation bar: a navy back chevron, a bold navy title, a teal text link
at the right.

1. A thin progress bar under the navigation bar: a 4px pale #E6DFCC track with
   its first two thirds filled teal, and a small muted caption right-aligned
   above or below it.
2. A bold navy section title, then a horizontal row of three square tiles,
   104px each, 18px radius:
   - first, an ADD tile: teal wash #E4F3F1 fill, a 1.5px DASHED teal border,
     a teal camera-plus outline icon above a small teal label
   - then two photo thumbnails of sunlit interiors, each with a tiny
     translucent circular close button at its top right. The first photo
     carries a small navy pill with a cream label at its bottom.
   A muted caption under the row.
3. A bold navy section title, then an input with a navy value, then a tall
   empty text area with muted placeholder text.
4. A bold navy section title, then two half-width fields side by side, each
   with a navy value and a muted chevron pointing down.
Cut the image here.

TEXT EXACT
"Publier une annonce" / "Brouillon" / "Étape 1 sur 2"
"Photos du logement" / "Ajouter" / "Couverture"
"Jusqu'à 8 photos. La première sert de couverture."
"Informations principales"
"Titre de l'annonce" / "Chambre meublée dans appartement partagé"
"Description" / "Décrivez le logement, l'ambiance, le quartier…"
"Localisation" / "Ville" / "Dakar" / "Quartier" / "Sacré-Cœur 3"
```

---

# 11B — Publier une annonce, bas de l'écran

```text
SCREEN: Publier une annonce — publish a listing, BOTTOM HALF, scrolled down.
Cream background. No navigation bar.

1. An input with a pin outline icon and muted placeholder text, with a muted
   caption line under it.
2. A bold navy section title, then a field with a navy value and a muted
   chevron pointing down.
3. Two stepper fields side by side: each a cream-white field with a 1px
   hairline border, a muted minus button at the left end, a muted plus button
   at the right end, and a bold navy number centered between them. A small
   navy label above each.
4. A bold navy section title, then two half-width inputs side by side, each
   with a small wallet outline icon and a navy number value.
5. A field with a navy value and a muted chevron pointing down.
6. A field with a calendar outline icon and a navy date value.
7. A teal wash #E4F3F1 strip with 18px radius: a grey-blue caption at the left
   and a large bold navy amount at the right.
8. A sticky bottom bar on cream with a hairline top edge: one full-width navy
   filled button with cream text.

TEXT EXACT
"Adresse" / "Rue, repère proche"
"Seule une adresse approximative est montrée aux visiteurs."
"Logement" / "Type de logement" / "Appartement"
"Nombre de chambres" / "3" / "Chambres libres" / "1"
"Conditions financières"
"Loyer mensuel (FCFA)" / "95 000" / "Charges (FCFA)" / "15 000"
"Caution demandée" / "2 mois de loyer"
"Disponible à partir du" / "1er décembre 2026"
"Coût total pour le locataire" / "110 000 FCFA / mois"
"Continuer vers les règles de vie"
```

---

# 12A — Règles de vie, la liste

```text
SCREEN: Règles de vie — house rules, step 2 of publishing, TOP HALF.
Cream background. A navigation bar: a navy back chevron and a bold navy title.

1. A thin progress bar: a 4px track filled teal across its FULL width, with a
   small muted caption.
2. A pale yellow #FFF4DC banner, 18px radius: a yellow info outline icon and
   two lines of body text.
3. A bold navy section title with a small muted count beside it.
4. FOUR rule cards, cream-white fill, 1px hairline border, 18px radius. Each:
   a small teal-wash pill with a teal category label at the top; the rule
   itself in bold navy; on two of them a muted caption line under the rule;
   and at the right edge a muted pencil outline icon beside an ORANGE trash
   outline icon. The first two cards also carry a small pale-yellow pill with
   a yellow label.
Cut the image here.

TEXT EXACT
"Règles de vie" / "Étape 2 sur 2"
"Les règles marquées obligatoires doivent être acceptées par le candidat avant
qu'il puisse envoyer sa candidature."
"Règles définies" / "4"
"Santé" / "Non-fumeur à l'intérieur du logement" / "Le balcon est autorisé." / "Obligatoire"
"Tranquillité" / "Pas de fête après 22h en semaine" / "Obligatoire"
"Propreté" / "Ménage des parties communes à tour de rôle" /
"Un planning est affiché dans la cuisine."
"Visites" / "Visiteurs annoncés au moins 24h à l'avance"
```

---

# 12B — Règles de vie, ajouter une règle

```text
SCREEN: Règles de vie — house rules, BOTTOM HALF, scrolled down.
Cream background. No navigation bar.

1. A rule card partially visible at the very top edge, to signal the scroll.
2. A bold navy section title.
3. One large inset card holding the whole form: cream-white fill, 1px hairline
   border, 18px radius, generous padding. Inside it, stacked:
   - a field with a navy value and a muted chevron pointing down
   - an input with muted placeholder text
   - a tall empty text area with muted placeholder text
   - a row: a bold navy label with a muted caption under it at the left, and
     at the right a toggle switch in the ON state — a teal rounded track with
     a cream circular knob pushed to the right
   - a full-width button with a 1px border, cream-white fill, navy text and a
     plus outline icon at the left of its label
4. A sticky bottom bar on cream with a hairline top edge: one full-width navy
   filled button with cream text.

TEXT EXACT
"Ajouter une règle"
"Catégorie" / "Finances"
"Intitulé" / "Ex. : pas d'animaux domestiques"
"Précision (facultatif)" / "Expliquez la règle en une ou deux phrases"
"Règle obligatoire" / "Le candidat devra l'accepter"
"Ajouter la règle"
"Publier l'annonce"
```

---

# 13 — Mes annonces

```text
SCREEN: Mes annonces — my listings. Cream background.
A navigation bar: a navy back chevron, a bold navy title, a navy plus icon
at the right.

1. A statistics card: cream-white fill, 1px hairline border, 18px radius,
   holding three equal columns separated by two thin vertical hairlines. Each
   column: a large bold navy number above a small muted label.
2. THREE listing management cards, cream-white fill, 1px hairline border,
   18px radius. Each: a 72px square photo thumbnail with 12px radius at the
   left; a bold navy title on two lines; a muted caption; a row of two muted
   captions with small outline icons (an eye, a document); a status pill at
   the top right. Under a thin hairline, three actions in a row separated by
   thin vertical hairlines, each a small outline icon above a small label —
   the third action's icon AND label both in ORANGE #FF6E40.

   Card 1 — a teal-wash pill with a teal label. A photo of a sunlit bedroom.
   Card 2 — a pale-yellow pill with a yellow label. Instead of a photo, a
   muted placeholder square with a thin image outline icon centered in it.
   Card 3 — a neutral grey-cream pill with a grey-blue label, and the entire
   card content faded to about 60% opacity.

TEXT EXACT
"Mes annonces"
"3" / "annonces"   "12" / "candidatures"   "318" / "vues"
Card 1: "Publiée" / "Chambre meublée dans appartement partagé" /
"Sacré-Cœur 3 · 110 000 FCFA" / "86 vues" / "3 candidatures"
Card 2: "Brouillon" / "Place libre en colocation étudiante" /
"Point E · 80 000 FCFA" / "0 vue" / "0 candidature"
Card 3: "Indisponible" / "Studio partagé proche université" /
"Mermoz · 68 000 FCFA" / "232 vues" / "9 candidatures"
Actions on every card: "Modifier" / "Candidatures" / "Supprimer"
```

---

# 14 — Ma cohabitation

```text
SCREEN: Ma cohabitation — my current flatshare. Cream background.
A navigation bar: a navy back chevron and a bold navy title.

1. A hero card: cream-white fill, 1px hairline border, 18px radius — a 100px
   full-width photo of a bright shared living room at the top with 12px
   radius, a teal-wash pill with a teal label floating at its top right; below
   the photo a bold navy title and a muted caption; then a thin hairline and
   two half-width columns, each a muted caption above a bold value — the first
   value in navy, the second in muted grey.
2. A bold navy section title, then ONE card containing three rows separated by
   thin hairlines. Each row: a 44px circular portrait photo, a bold navy name,
   a small teal-wash role pill, and a teal chat bubble outline icon button at
   the right. The THIRD row has NO chat icon and its pill is navy with a cream
   label instead of teal.
3. A bold navy section title, then three rows, each a teal check-circle
   outline icon beside one line of body text, followed by a teal text link.
4. Two stacked full-width buttons: first a navy filled button with cream text
   and a star outline icon at the left of its label; then a button whose
   1px border, icon and text are ALL orange #FF6E40 on a cream-white fill,
   with an exit-arrow outline icon.

TEXT EXACT
"Ma cohabitation"
"Chambre meublée dans appartement partagé" / "Sacré-Cœur 3 · Dakar" / "En cours"
"Début" / "1er mars 2026" / "Fin prévue" / "Non définie"
"Colocataires"
"Aïssatou Diop" / "Propriétaire"
"Moussa Faye" / "Colocataire"
"Awa Diallo" / "Vous"
"Règles acceptées"
"Non-fumeur à l'intérieur du logement"
"Pas de fête après 22h en semaine"
"Ménage des parties communes à tour de rôle"
"Voir les 5 règles"
"Évaluer mes colocataires"
"Terminer la cohabitation"
```

---

# 15 — Messagerie

```text
SCREEN: Messages — conversation list. Cream background.
A navigation bar: a bold navy title at the left.
A tab bar at the bottom, same as the reference image, with the THIRD item
active instead of the first.

1. A resting search field: cream-white fill, 14px radius, 1px hairline border,
   a muted magnifier icon at the left, muted placeholder text.
2. THREE conversation rows directly on the cream background — NOT cards —
   separated by thin hairlines that start after the avatar, not at the screen
   edge. Each row: a 52px circular portrait photo at the left, then a bold
   navy name, a muted caption under it, then the last message on one truncated
   line; at the right, a timestamp above or beside any badge.

   Row 1, UNREAD — a small teal dot at the avatar's bottom right; the last
   message in BOLD NAVY instead of grey; the timestamp in TEAL; and a 20px
   teal circular badge with a cream number under the timestamp.
   Row 2 — the last message in secondary grey-blue, the timestamp in muted
   grey, no badge, no dot.
   Row 3 — same as row 2.

TEXT EXACT
"Messages" / "Rechercher une conversation"
Row 1: "Aïssatou D." / "Chambre meublée · Sacré-Cœur 3" /
"Bonjour, la chambre est toujours disponible ?" / "14:32" / "2"
Row 2: "Moussa F." / "Place libre · Point E" /
"On peut faire la visite samedi matin." / "Hier"
Row 3: "Fatou S." / "Studio partagé · Mermoz" /
"Merci pour votre candidature." / "Lun"
Tab bar: "Accueil" "Recherche" "Messages" "Profil"
```

---

# 16 — Conversation

```text
SCREEN: Conversation — a chat thread. Cream background.
A navigation bar: a navy back chevron, then a 36px circular portrait photo,
then a bold navy name with a muted caption line under it, and a muted flag
outline icon at the far right.

1. A pinned context strip under the navigation bar: cream-white fill, 1px
   hairline border, 14px radius — a 40px square photo thumbnail of a bedroom,
   a muted caption, and a teal text link at the right.
2. A centered date separator: a small muted word with a thin hairline running
   out from each side of it.
3. FIVE message bubbles, each at most 78% of the width, 18px radius with the
   corner nearest its own side squared off, and a small muted timestamp under
   each bubble:
   - right side, navy fill, cream text
   - left side, cream-white fill with a 1px hairline border, navy text
   - right side, navy
   - left side, cream-white
   - right side, navy, with a tiny cream double-check icon beside its timestamp
4. A pale yellow #FFF4DC strip above the composer, 14px radius: a yellow
   shield outline icon and a muted caption.
5. A composer bar on cream with a 1px hairline top edge: a muted paperclip
   outline icon, then a fully rounded cream-white field with a 1px hairline
   border and muted placeholder text, then a 44px TEAL circular button with a
   cream send arrow icon.
No tab bar on this screen.

TEXT EXACT
"Aïssatou D." / "Chambre meublée · Sacré-Cœur 3"
"110 000 FCFA / mois · Dispo 1er déc." / "Voir"
"Aujourd'hui"
"Bonjour, la chambre est toujours disponible ?" / "14:20"
"Bonjour ! Oui, elle est libre à partir du 1er décembre." / "14:25"
"Le prix de 95 000 FCFA inclut-il les charges ?" / "14:28"
"Non, comptez 15 000 FCFA de charges en plus (eau, électricité)." / "14:30"
"Parfait. Une visite serait possible ce week-end ?" / "14:32"
"Ne versez jamais d'argent avant la visite."
"Écrire un message"
```

---

# 17 — Profil

```text
SCREEN: Mon profil. Cream background.
A navigation bar: a bold navy title at the left, a navy gear outline icon at
the right. A tab bar at the bottom, same as the reference image, with the
FOURTH item active instead of the first.

1. A hero card, centered content: cream-white fill, 1px hairline border, 18px
   radius — an 84px circular portrait photo of a young Senegalese woman; a
   large bold navy name; a muted caption; a rating row of five small star
   icons, four filled yellow and one half-filled, followed by a bold navy
   score and a muted review count; then a full-width button with a 1px border,
   cream-white fill, navy text and a pencil outline icon.
2. A bold navy section title, then ONE card with three rows separated by thin
   hairlines. Each row: a leading outline icon, a bold navy label, and at the
   right either a FILLED teal check-circle (first two rows) or a muted empty
   circle beside a small pale-yellow pill with a yellow label (third row).
   A muted caption under the card.
3. ONE grouped card with six rows separated by thin hairlines that start after
   the icon. Each row: a grey-blue outline icon, a bold navy label, a muted
   chevron at the right. Three of the rows show a small muted number just
   before the chevron.
4. Separated by a clear gap, a FINAL single-row card: an exit outline icon and
   a label, both in ORANGE #FF6E40, with no chevron.

TEXT EXACT
"Mon profil"
"Awa Diallo" / "Étudiante · Dakar" / "4,8" / "· 6 avis reçus"
"Modifier mon profil"
"Vérifications" / "E-mail vérifié" / "Téléphone vérifié" / "Pièce d'identité" / "À faire"
"Un profil vérifié reçoit 3 fois plus de réponses."
"Mes annonces" / "3"
"Mes favoris" / "2"
"Mes candidatures" / "4"
"Avis reçus"
"Notifications"
"Aide et sécurité"
"Se déconnecter"
Tab bar: "Accueil" "Recherche" "Messages" "Profil"
```

---

# 18A — Modifier mon profil, haut de l'écran

```text
SCREEN: Modifier mon profil — edit profile, TOP HALF. Cream background.
A navigation bar: a navy back chevron, a bold navy title, a teal text link at
the right.

1. A centered avatar block: a 96px circular portrait photo of a young
   Senegalese woman, with a 32px TEAL circular button overlapping its bottom
   right corner holding a small cream camera icon. A teal text link centered
   under it.
2. A bold navy section title, then two half-width inputs side by side, each a
   small navy label above a navy value.
3. An input with a mail outline icon and a navy value, with a small teal-wash
   pill carrying a teal label INSIDE the field at its right end.
4. An input with a phone outline icon and a navy value, with the same
   teal-wash pill inside it at the right.
5. A bold navy section title, then a tall empty text area: cream-white fill,
   1px hairline border, 18px radius, muted placeholder text at the top left,
   and a small muted counter aligned right under it.
Cut the image here.

TEXT EXACT
"Modifier mon profil" / "Enregistrer" / "Changer la photo"
"Informations personnelles"
"Prénom" / "Awa" / "Nom" / "Diallo"
"Adresse e-mail" / "awa.diallo@exemple.sn" / "Vérifié"
"Téléphone" / "+221 77 000 00 00" / "Vérifié"
"À propos de moi"
"Quelques mots sur votre rythme de vie, vos habitudes…"
"0 / 300"
```

---

# 18B — Modifier mon profil, bas de l'écran

```text
SCREEN: Modifier mon profil — edit profile, BOTTOM HALF, scrolled down.
Cream background. No navigation bar.

1. A text area partially visible at the very top edge, to signal the scroll.
2. A bold navy section title with a muted caption line under it.
3. ONE card with four rows separated by thin hairlines. Each row: a bold navy
   label at the left and a toggle switch at the right.
   Rows 1, 3 and 4 are ON: a teal rounded track with a cream circular knob
   pushed right. Row 2 is OFF: a pale #E6DFCC track with a white knob at left.
4. A bold navy section title, then ONE card with two rows separated by a thin
   hairline:
   - a lock outline icon, a bold navy label, a muted chevron at the right
   - a trash outline icon and a label, BOTH in orange #FF6E40, no chevron
Empty cream space below. Do not fill it.

TEXT EXACT
"Préférences de vie" / "Servent au matching avec les colocataires"
"Non-fumeur"
"Accepte les animaux"
"Accepte les visiteurs"
"Profil visible dans la recherche"
"Sécurité"
"Changer mon mot de passe"
"Supprimer mon compte"
```

---

# 19 — Avis

```text
SCREEN: Avis — reviews received. Cream background.
A navigation bar: a navy back chevron and a bold navy title.

1. A rating summary card: cream-white fill, 1px hairline border, 18px radius.
   At its left, a very large bold navy score above a row of five small yellow
   star icons and a muted caption. A thin vertical hairline, then at its right
   five thin horizontal distribution bars stacked, one per star level, each a
   6px pale #E6DFCC track with a TEAL fill of a different length, and a small
   muted number labelling each line from 5 down to 1.
2. TWO review cards, cream-white fill, 1px hairline border, 18px radius:

   Card 1 — a 44px circular portrait photo of a young man, a bold navy name, a
   muted caption; at the top right a row of five FILLED yellow stars. Then two
   lines of body text. Then a NESTED reply block, indented from the left, with
   a 2px TEAL vertical bar along its left edge and a teal-wash #E4F3F1 fill at
   14px radius: a teal reply-arrow outline icon with a small teal label, then
   one line of body text. Under a thin hairline, two muted text links side by
   side, each with a small outline icon.

   Card 2 — a circular portrait photo of a woman, a bold navy name, a muted
   caption; at the top right FOUR filled yellow stars and ONE yellow outline
   star. Two lines of body text. No reply block. The same two muted text links
   under a hairline.

TEXT EXACT
"Avis"
"4,7" / "8 avis" / "5" "4" "3" "2" "1"
Card 1: "Moussa F." / "Ancien colocataire · Octobre 2026" /
"Colocataire très respectueux des règles communes, paiement toujours à
l'heure. Je recommande sans hésiter." /
"Réponse du membre" / "Merci beaucoup Moussa, ce fut une très bonne colocation."
Card 2: "Fatou S." / "Propriétaire · Août 2026" /
"Logement conforme à l'annonce et bonne communication pendant toute la durée
du séjour."
Both cards: "Répondre" / "Signaler"
```

---

# 20 — Évaluation

```text
SCREEN: Laisser un avis — leave a review. Cream background.
A navigation bar: a navy back chevron and a bold navy title.

1. A centered subject block: a 72px circular portrait photo of a young
   Senegalese man, a large bold navy name, a muted caption under it.
2. A bold navy section title, then centered: a row of FIVE LARGE star icons at
   40px — the first four FILLED yellow #FFC13B, the fifth an outline in pale
   #E6DFCC — with a muted caption centered under them.
3. A bold navy section title, then ONE card with five rows separated by thin
   hairlines. Each row: a bold navy label at the left, and at the right a row
   of five small star icons at 20px, filled yellow up to that row's score and
   pale outline beyond it. The scores from top to bottom are 5, 4, 4, 5, 3.
4. A bold navy section title, then a tall empty text area: cream-white fill,
   1px hairline border, 18px radius, muted placeholder text, with a muted
   caption line under it.
5. A pale yellow #FFF4DC banner, 18px radius: a yellow info outline icon and
   two lines of body text.
6. A sticky bottom bar on cream with a hairline top edge: one full-width navy
   filled button with cream text.

TEXT EXACT
"Laisser un avis"
"Moussa Faye" / "Colocation à Sacré-Cœur 3 · mars → octobre 2026"
"Note globale" / "4 sur 5"
"Détail par critère"
"Respect des règles de vie" / "Propreté" / "Communication" /
"Ponctualité des paiements" / "Convivialité"
"Commentaire"
"Décrivez votre expérience : respect des règles, communication, propreté…"
"Votre avis sera visible publiquement sur le profil."
"Un seul avis est possible par cohabitation. Il ne pourra plus être modifié
une fois publié."
"Publier mon avis"
```

---

# 21 — Signalement

```text
SCREEN: Signaler — report abuse. Cream background.
A navigation bar: a navy back chevron and a bold navy title.
This is the ONE screen where orange #FF6E40 leads instead of teal.

1. A large bold navy heading.
2. An orange wash #FFEAE3 banner, 18px radius: an ORANGE shield outline icon
   and two lines of body text.
3. A radio group: ONE card with six rows separated by thin hairlines. Each
   row: a circular radio button at the left and a bold navy label. Five radios
   are empty with a muted border. The THIRD is selected: a filled navy circle
   with a small cream dot at its centre — and that row's background is a
   subtle orange wash instead of cream-white.
4. A bold navy section title, then a tall empty text area: cream-white fill,
   1px hairline border, 18px radius, muted placeholder text at the top left,
   a small muted counter aligned right under it.
5. An attachment tile: full width, 72px tall, 18px radius, cream-white fill
   with a 1.5px DASHED #E6DFCC border — a muted paperclip outline icon, a bold
   navy label, and a muted caption under the label.
6. A sticky bottom bar on cream with a hairline top edge: one full-width
   filled button whose fill is ORANGE #FF6E40 with WHITE text.

TEXT EXACT
"Signaler"
"Que souhaitez-vous signaler ?"
"Votre signalement est confidentiel. Il sera examiné par l'équipe de
modération."
"Annonce frauduleuse ou fausse"
"Logement déjà occupé"
"Demande d'argent avant visite"
"Propos déplacés ou harcèlement"
"Discrimination"
"Autre"
"Précisions" / "Décrivez ce qui s'est passé…" / "0 / 1000"
"Joindre une capture d'écran" / "PNG ou JPG, 5 Mo maximum"
"Envoyer le signalement"
```

---

# 22 — Administration

```text
SCREEN: Administration — a moderation dashboard. Cream background.
A navigation bar: a navy back chevron and a bold navy title.
IMPORTANT: this must NOT look like a generic admin dashboard. Same warm cream
background, same cards, same restraint as the consumer screens. No dark theme,
no charts, no graphs, no dense data tables, no sidebar.

1. A 2x2 grid of four metric cards, cream-white fill, 1px hairline border,
   18px radius. Each: a 32px rounded wash square holding an outline icon at
   the top, then a large bold number, then a small muted label.
   - teal wash, document icon, navy number
   - teal wash, two-people icon, navy number
   - ORANGE wash, flag icon, ORANGE number
   - YELLOW wash, star icon, YELLOW number
2. A bold navy section title with a teal text link at the right, then TWO
   cards, cream-white fill, 1px hairline border, 18px radius. Each: a small
   wash pill naming the reported object type, then the subject in bold navy,
   then a row with an ORANGE flag outline icon and the reason in body text,
   then a muted timestamp. Under a thin hairline, two equal buttons: one with a
   1px border, cream-white fill and navy text; one filled ORANGE #FF6E40 with
   WHITE text.
3. A bold navy section title with a teal text link at the right, then ONE card
   with three rows separated by thin hairlines. Each row: a 40px circular
   portrait photo, a bold navy name, a muted role caption, a status pill, and
   a muted three-dots icon at the far right. The first two pills are teal
   wash with a teal label; the third is pale yellow with a yellow label.

TEXT EXACT
"Administration"
"1 248" / "Annonces"   "860" / "Utilisateurs"
"14" / "Signalements"   "23" / "Avis à vérifier"
"Signalements en attente" / "Tout voir"
"Annonce" / "Studio partagé · Mermoz" / "Demande d'argent avant visite" / "Il y a 2 h"
"Avis" / "Avis sur Ibrahima N." / "Propos déplacés" / "Hier"
Both: "Ignorer" / "Examiner"
"Derniers comptes créés" / "Gérer"
"Awa Diallo" / "Colocataire" / "Actif"
"Cheikh Ba" / "Propriétaire" / "Actif"
"Ndèye Fall" / "Colocataire" / "À vérifier"
```

---

# Relances

**Il a mis un fond blanc ou gris** — c'est la dérive la plus fréquente :

```text
The background is wrong. It must be a warm cream #F5F0E1 across the whole
screen, not white and not grey. The cards are #FFFDF8 — barely lighter than
that cream — with a 1px #E6DFCC border and NO shadow. Regenerate with
everything else identical.
```

**Il a encadré l'écran dans un téléphone** :

```text
Remove the phone frame and the background. The app screen itself must fill the
entire image edge to edge, 393 x 852. No bezel, no shadow, no scene.
```

**Le français est mal orthographié dans l'image** :

```text
The French text contains spelling errors. Regenerate with these exact strings,
accents included: [recoller le bloc TEXTE EXACT]
```

**C'est trop chargé** :

```text
Increase the whitespace by 30%, remove every color that is not navy #1E3D59,
cream #F5F0E1 or teal #2A9D8F, and make the largest heading the clear focal
point. Keep the structure and all the text identical.
```

**Il a dérivé du style de référence** :

```text
Compare with the reference image: match its exact cream background, its card
border treatment, its type hierarchy and its icon stroke weight. Regenerate
this screen to match.
```
