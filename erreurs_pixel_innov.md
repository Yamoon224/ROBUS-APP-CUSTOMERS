# Erreurs Pixel Innov — Robus Africa

> Compte marchand : **ROBUS_AFRICA_XOF**
> API Key : `PIX_c7f1b5e7-d1c3-4f8a-a4bc-f84b5c0e4ae8`
> Production : `https://api2.robus.africa`
> Dernière mise à jour : 31 août 2026

---

## 1. "You are not allowed to use payin channel"

**Service concerné :** Tous les services Cash In (cashin_MTN_CI, cashin_OM_CI, cashin_WAVE_CI…)
**Service IDs :** 6, 8, 170, 174, 150, 152, 154, 158, 160, 162, 164, 166, 168, 50, 148

**Log :**
```
statut_code: 500
message: "Sorry, You are not allowed to use payin channel"
```

**Cause :**
Le canal **payin (Cash In)** n'est pas activé sur le compte marchand Pixel Innov. Les services sont visibles dans le back office mais ne sont pas encore opérationnels — activation manuelle requise par Pixel Innov (validation KYC ou permission à accorder côté serveur).

**Solution :**
Contacter le support Pixel Innov et demander l'activation du canal payin pour le compte **ROBUS_AFRICA_XOF**.

---

## 2. Transaction FAILED — Solde PixPay = 0

**Service concerné :** Tous les services Cash Out (cashout_MTN_CI, cashout_WAVE_CI, cashout_OM_CI…)
**Service IDs :** 5, 7, 171, 175, 151, 153, 155, 159, 161, 163, 165, 167, 169, 49, 149

**Log :**
```json
{
  "statut_code": 500,
  "data": {
    "transaction_id": "PIX_41815244",
    "state": "FAILED",
    "p_last_wallet_amount": 0,
    "p_new_wallet_amount": null,
    "provider_id": null,
    "transaction_channel": null,
    "response": null
  }
}
```

**Cause :**
Le canal Cash Out (payout) est **activé** — Pixel Innov accepte les requêtes et génère des `transaction_id`. Mais le **wallet marchand PixPay est à 0 FCFA** : il n'y a pas d'argent à envoyer vers le téléphone du client.

Le wallet PixPay se remplit via :
- Les transactions Cash In (dès qu'elles seront activées)
- Un rechargement manuel depuis le dashboard Pixel Innov

**Solution :**
1. Activer le canal Cash In (voir erreur n°1) pour alimenter le wallet automatiquement
2. Ou faire un rechargement manuel du wallet marchand PixPay via le dashboard Pixel Innov

---

## 3. "destination field is no applicable"

**Service concerné :** `cashout_MTN_CI` (service_id=5)

**Log :**
```
statut_code: 500
message: "destination field is no applicable"
```

**Cause :**
Pixel Innov rejette le champ `destination` pour certains appels. Observé uniquement avec le numéro de l'initiateur de la requête (auto-débit interdit) ou avec un numéro dans un format non reconnu.

**Solution :**
Utiliser un numéro de téléphone différent de celui du compte Robus effectuant la transaction. Vérifier le format : 10 chiffres avec le zéro initial (ex: `0500156008`).

---

## 4. "enlever localhost ou 127.x.x.x dans redirect_url"

**Log :**
```
statut_code: 500
message: "enlever localhost ou 127.x.x.x dans redirect_url"
```

**Cause :**
Pixel Innov refuse les URLs locales (`localhost`, `127.0.0.1`) dans les champs `ipn_url`, `redirect_url` et `redirect_error_url`. Ces URLs doivent être des adresses HTTPS publiques.

**Solution (appliquée) :**
Ajout de la variable `PIXEL_INNOV_PUBLIC_URL=https://api2.robus.africa` dans le `.env`. Le backend utilise désormais cette URL pour construire les callbacks :
- `https://api2.robus.africa/payment_pixelInnov/callback`
- `https://api2.robus.africa/payment_pixelInnov/success`
- `https://api2.robus.africa/payment_pixelInnov/error`

---

## 5. "you are not authorize"

**Log :**
```
statut_code: 500
message: "you are not authorize"
api_key utilisée: PIX_26cdfbc9-469c-4ac2-a914-138bdc9f50ae
```

**Cause :**
Ancienne clé API invalide utilisée dans les requêtes.

**Solution (appliquée) :**
Mise à jour de la clé API dans le `.env` :
```
PIXEL_INNOV_API_KEY=PIX_c7f1b5e7-d1c3-4f8a-a4bc-f84b5c0e4ae8
```

---

## 6. Message vide "" pour Wave

**Service concerné :** `cashout_WAVE_CI` (service_id=7)

**Cause :**
Pixel Innov retourne `"message": ""` (chaîne vide) pour Wave. L'opérateur `??` en PHP et Dart ne remplace que `null`, pas une chaîne vide — résultat : toast vide affiché dans l'app.

**Solution (appliquée) :**
- **Backend :** `trim((string) ($response['message'] ?? ''))` + vérification `!== ''`
- **Flutter :** `.toString().trim()` + `.isNotEmpty` avant affichage

---

## Résumé des actions à faire chez Pixel Innov

| # | Action | Priorité |
|---|--------|----------|
| 1 | Activer le canal **payin (Cash In)** sur le compte ROBUS_AFRICA_XOF | 🔴 Urgent |
| 2 | Recharger le **wallet marchand PixPay** (Cash Out bloqué à 0 FCFA) | 🔴 Urgent |
| 3 | Confirmer le whitelist de l'IPN : `https://api2.robus.africa/payment_pixelInnov/callback` | 🟡 Important |
| 4 | Confirmer que les 30 services du back office sont opérationnels en production | 🟡 Important |
