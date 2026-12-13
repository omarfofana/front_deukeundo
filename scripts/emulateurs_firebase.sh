#!/bin/zsh
# Remplit les émulateurs Firebase locaux (Auth + Firestore) pour tester l'app
# sans toucher au vrai projet : deux comptes de test et une annonce publiée.
#
# 1. Démarrer les émulateurs (dans un autre terminal) :
#      firebase emulators:start --only auth,firestore --project deukendo
# 2. Remplir :
#      ./scripts/emulateurs_firebase.sh
# 3. Lancer l'app branchée sur les émulateurs :
#      flutter run --dart-define=EMULATEURS=true
#
# Les données disparaissent à l'arrêt des émulateurs. Ces comptes n'existent
# que dans l'émulateur Auth local.

set -e

PROJET="deukendo"
AUTH="http://localhost:9099"
FIRESTORE="http://localhost:8080/v1/projects/$PROJET/databases/(default)/documents"

# Comptes de test (émulateur uniquement).
COMPTE_A_EMAIL="khady.test@deukeundo.test"
COMPTE_A_MDP="khady-test-1"
COMPTE_A_NOM="Khady Ndiaye"
COMPTE_B_EMAIL="ousmane.test@deukeundo.test"
COMPTE_B_MDP="ousmane-test-1"
COMPTE_B_NOM="Ousmane Diop"

# Crée un compte et affiche son uid.
creer_compte() {
  curl -s -X POST "$AUTH/identitytoolkit.googleapis.com/v1/accounts:signUp?key=cle-emulateur" \
    -H 'Content-Type: application/json' \
    -d "{\"email\":\"$1\",\"password\":\"$2\",\"displayName\":\"$3\",\"returnSecureToken\":true}" |
    python3 -I -c 'import json,sys; print(json.load(sys.stdin)["localId"])'
}

UID_A=$(creer_compte "$COMPTE_A_EMAIL" "$COMPTE_A_MDP" "$COMPTE_A_NOM")
UID_B=$(creer_compte "$COMPTE_B_EMAIL" "$COMPTE_B_MDP" "$COMPTE_B_NOM")
echo "Compte A : $COMPTE_A_EMAIL ($UID_A)"
echo "Compte B : $COMPTE_B_EMAIL ($UID_B)"

# Annonce publiée par le compte B. « Bearer owner » contourne les règles,
# ce qui n'est possible que sur l'émulateur.
curl -s -X POST "$FIRESTORE/annonces" \
  -H 'Authorization: Bearer owner' \
  -H 'Content-Type: application/json' \
  -d @- > /dev/null <<EOF
{
  "fields": {
    "titre": {"stringValue": "Chambre dans duplex avec terrasse"},
    "quartier": {"stringValue": "Fann Résidence"},
    "ville": {"stringValue": "Dakar"},
    "prix": {"integerValue": "130000"},
    "charges": {"integerValue": "20000"},
    "type": {"stringValue": "Duplex"},
    "chambres": {"integerValue": "4"},
    "disponibleLe": {"stringValue": "15 décembre"},
    "note": {"doubleValue": 0},
    "nombreAvis": {"integerValue": "0"},
    "auteur": {"stringValue": "Ousmane D."},
    "surface": {"integerValue": "16"},
    "compatibilite": {"integerValue": "0"},
    "meuble": {"booleanValue": true},
    "description": {"stringValue": "Duplex de quatre chambres avec terrasse sur le toit, à 10 min de l’UCAD."},
    "adresse": {"stringValue": "Fann Résidence · Bus 7 et 8"},
    "publieIlYa": {"stringValue": "à l’instant"},
    "equipements": {"arrayValue": {"values": [{"stringValue": "Wi-Fi inclus"}, {"stringValue": "Terrasse"}]}},
    "photos": {"arrayValue": {"values": [
      {"stringValue": "assets/images/annonces/duplex.jpg"},
      {"stringValue": "assets/images/annonces/salle_a_manger.jpg"}
    ]}},
    "colocataires": {"arrayValue": {}},
    "proprietaireUid": {"stringValue": "$UID_B"},
    "statut": {"stringValue": "Publiée"},
    "vues": {"integerValue": "0"},
    "candidatures": {"integerValue": "0"}
  }
}
EOF
echo "Annonce publiée par le compte B."
