# Documentation de Passation Technique - Robus Mobile Customers

Date de passation : 2026-09-21

## 1. Perimetre

Cette passation couvre deux parties liees :

- Application mobile Flutter client : `/home/sabdydev/Documents/projet_carrement_web/flutter/robus_mobile_custumers`
- Backend Laravel/API/admin : `/var/www/robus`

L'application mobile Robus consomme l'API `https://api2.robus.africa/api/v1/` et expose des parcours clients pour l'authentification, le wallet, les rechargements, transferts, historiques, commissions, paiement partage, KYC et operations via fournisseurs mobile money.

## 2. Stack Technique

### Mobile

- Framework : Flutter
- Package name projet : `robus`
- Version actuelle : `1.0.0+12`
- Dart SDK : `^3.10.1`
- Gestion d'etat principale : `provider`
- HTTP : `http`
- Stockage local : `shared_preferences`, `flutter_secure_storage`
- Notifications/temps reel : Pusher via `pusher_channels_flutter`
- Liens externes : `url_launcher`
- QR : `qr_flutter`, `mobile_scanner`

### Backend

- Framework : Laravel `9.52.16`
- PHP : `8.1`
- Auth API : Laravel Passport
- Temps reel : Pusher
- Admin/back-office : Laravel + Livewire
- Paiements externes principaux : Paystack, Pixel Innov/PixPay
- Commandes planifiees : Laravel Scheduler

## 3. Repertoires Importants

### Mobile Flutter

- `lib/main.dart` : entree principale de l'application.
- `lib/config.dart` : URLs API, Pusher, contacts support.
- `lib/db/databaseHelper.dart` : couche HTTP principale vers le backend.
- `lib/providers/combine.dart` : provider global utilise dans plusieurs ecrans.
- `lib/views/auth/` : connexion, inscription, OTP, mot de passe.
- `lib/views/home.dart` : tableau de bord principal.
- `lib/views/reloadUv/` : achat/rechargement UV.
- `lib/views/envoi/` : envoi/transfert, dont Pixel Innov Mobile Zone.
- `lib/views/sharePaiement/` : generation et partage de lien de paiement.
- `lib/helpers/pixel_confirm_helper.dart` : instructions de confirmation par operateur/pays.
- `lib/helpers/payment_link_helper.dart` : normalisation et ouverture des liens de paiement externes.
- `assets/images/`, `assets/sounds/`, `assets/gifs/`, `assets/svg/` : ressources embarquees.

### Backend Laravel

- `routes/api.php` : routes API mobile.
- `routes/web.php` : routes web, callbacks IPN Pixel Innov.
- `app/Http/Controllers/PixelPaymentController.php` : logique Pixel Innov/PixPay.
- `app/Http/Services/PixelInnovService.php` : client HTTP vers PixPay.
- `app/Http/Controllers/Api/` : controleurs API mobile metiers.
- `app/Models/Wallets/` : modeles wallet et transactions.
- `app/Models/PixelInnoveService.php` : configuration des services PixPay.
- `app/Console/Kernel.php` : planification des taches.
- `app/Console/Commands/SyncPendingPixelTransactions.php` : resynchronisation PixPay.
- `config/services.php` : configuration services tiers.

## 4. Configuration Mobile

Le mobile pointe actuellement vers la production :

```dart
const apiUrl = 'https://api2.robus.africa/api/v1/';
const path = 'https://api2.robus.africa';
const pathPublic = 'https://api2.robus.africa/public';
const baseUrl = 'https://api2.robus.africa';
```

Pour travailler en local, modifier temporairement `lib/config.dart`, par exemple :

```dart
const apiUrl = 'http://10.0.2.2:9800/api/v1/';
const path = 'http://10.0.2.2:9800';
```

Ne pas committer une configuration locale si la branche cible est production.

## 5. Configuration Backend

Variables sensibles a maintenir dans `/var/www/robus/.env` :

- `APP_URL`
- `DB_*`
- `PASSPORT_*`
- `PUSHER_*`
- `PIXEL_INNOV_API_KEY`
- `PIXEL_INNOV_API_KEY_XAF`
- `PIXEL_INNOV_SANDBOX`
- `PIXEL_INNOV_PUBLIC_URL`
- `PIXEL_INNOV_WAVE_BUSINESS_NAME_ID`
- secrets Paystack et autres fournisseurs si actifs

Apres modification de `.env`, executer :

```bash
cd /var/www/robus
php artisan config:clear
```

Si la production utilise le cache Laravel :

```bash
php artisan config:cache
```

## 6. Commandes Utiles

### Mobile

```bash
flutter pub get
dart format lib
dart analyze
flutter run
flutter build apk --release
flutter build appbundle --release
```

Analyse ciblee recommandee apres petites modifications :

```bash
dart analyze lib/helpers/payment_link_helper.dart lib/views/reloadUv/pixel_innov_send.dart lib/views/envoi/pixel_innov_cashin_send.dart
```

Note : `flutter analyze` complet remonte beaucoup d'infos/warnings historiques non lies aux changements recents.

### Backend

```bash
cd /var/www/robus
composer install
php artisan migrate
php artisan route:list
php artisan config:clear
php artisan cache:clear
php artisan queue:work
php artisan schedule:run
php artisan pixel:sync-pending
```

Validation syntaxique rapide :

```bash
php -l app/Http/Controllers/PixelPaymentController.php
php -l config/services.php
```

## 7. Flux API Principaux

Toutes les routes mobiles sont sous :

```text
https://api2.robus.africa/api/v1
```

### Auth

- `POST /auth/signUp`
- `POST /auth/login`
- `POST /auth/verify`
- `POST /auth/resendCode`
- `POST /auth/active_account`
- `POST /auth/password/reset`
- Routes protegees par `auth:api`.

### User/Wallet

- `GET /user/dashboard`
- `GET /user/historicals`
- `GET /user/info`
- `POST /user/info/update`
- `POST /user/info/active_compte`
- `GET /user/providers`
- `GET /providers/*`

### Paystack

- `POST /paystack/initialize`
- `GET /paystack/verify/{reference}`
- `POST /paystack/webhook`

### Pixel Innov/PixPay

- `GET /pixelInnov/services`
- `GET /pixelInnov/zone-services`
- `POST /pixelInnov/calculate`
- `POST /pixelInnov/initialize`
- `POST /pixelInnov/status`

Mobile Zone :

- `GET /pixelInnov/mobile-transfer/services`
- `POST /pixelInnov/mobile-transfer/calculate`
- `POST /pixelInnov/mobile-transfer/initialize`
- `POST /pixelInnov/mobile-transfer/status`

IPN web PixPay :

- `POST /payment_pixelInnov/callback`
- `POST /payment_pixelInnov/mobile-transfer/callback`

## 8. Fonctionnement PixPay/Pixel Innov

Le backend appelle PixPay via :

```text
POST https://proxy-coreapi.pixelinnov.net/api_v1/transaction/airtime
```

ou sandbox selon `.env` :

```text
POST https://standbox-api.pixelinnov.net/api_v1/transaction/airtime
```

Le client HTTP est dans :

```text
/var/www/robus/app/Http/Services/PixelInnovService.php
```

Le controleur principal est :

```text
/var/www/robus/app/Http/Controllers/PixelPaymentController.php
```

Le backend conserve les transactions PixPay dans les modeles wallet/reload et utilise les IPN pour finaliser les operations.

Une tache planifiee resynchronise les transactions Pixel Innov restees `PENDING` :

```php
$schedule->command('pixel:sync-pending')->everyFiveMinutes()->withoutOverlapping();
```

## 9. Point Specifique Wave

Pour Wave CI/SN, PixPay demande un champ supplementaire :

```json
"business_name_id": "identifiant Wave du partenaire"
```

L'implementation actuelle ajoute automatiquement ce champ pour les services Wave si la variable suivante est renseignee :

```env
PIXEL_INNOV_WAVE_BUSINESS_NAME_ID=
```

Cette valeur doit etre fournie par PixPay/Pixel Innov. Elle ne doit pas etre inventee.

Question a confirmer avec PixPay :

```text
Pouvez-vous nous communiquer le business_name_id Wave associe au compte marchand Robus, et confirmer si /transaction/airtime renvoie un lien ouvrable vers Wave dans sms_link, sms_link1, sms_link2, payment_link, payment_url, link ou redirect_url ?
```

Le mobile sait ouvrir un lien PixPay si le backend le renvoie. Si PixPay retourne `sms_link: null`, l'application affiche l'instruction demandant au client de valider dans Wave, mais ne peut pas ouvrir Wave automatiquement.

Fichiers concernes :

- Backend : `PixelPaymentController.php`, `config/services.php`, `.env.example`
- Mobile : `lib/helpers/payment_link_helper.dart`, `pixel_innov_send.dart`, `pixel_innov_cashin_send.dart`

## 10. Ajout d'un Pays ou Operateur

Pour ajouter ou corriger un operateur/pays :

1. Verifier que le pays existe cote backend dans les tables pays/devises.
2. Ajouter ou activer le service PixPay dans `pixel_innove_services`.
3. Renseigner le bon `service_id` PixPay.
4. Verifier `operation_type` : `Cash In` ou `Cash Out`.
5. Verifier la zone devise : `is_xof`, `is_xaf`, `is_cdf`, `is_gmd`.
6. Adapter les instructions mobile dans `lib/helpers/pixel_confirm_helper.dart`.
7. Tester `GET /pixelInnov/services` depuis un compte client du pays cible.
8. Tester `POST /pixelInnov/calculate`.
9. Tester `POST /pixelInnov/initialize`.
10. Verifier IPN et statut final.

Exemples de pays presents dans les limites PixPay du backend :

- CI : XOF
- SN : XOF
- ML : XOF
- BF : XOF
- BJ : XOF
- TG : XOF
- CM : XAF
- GN : GNF
- CD : CDF
- GM : GMD

## 11. Taches Planifiees et Exploitation

Le scheduler Laravel doit tourner en production :

```bash
* * * * * cd /var/www/robus && php artisan schedule:run >> /dev/null 2>&1
```

Taches importantes :

- `app:close-status` toutes les minutes : statut ouverture/fermeture application.
- `CheckAppCompanyStatus` toutes les minutes : statut company.
- `pixel:sync-pending` toutes les 5 minutes : rattrapage PixPay si IPN manque.

Surveiller les logs :

```bash
tail -f /var/www/robus/storage/logs/laravel.log
```

Rechercher les logs PixPay :

```bash
grep -i "Pixel Innov" /var/www/robus/storage/logs/laravel.log
```

## 12. Verification Avant Livraison

Checklist mobile :

- `flutter pub get`
- `dart format` sur les fichiers modifies
- `dart analyze` cible sur les fichiers modifies
- Test login
- Test dashboard
- Test achat UV classique
- Test achat UV PixPay
- Test Wave si `business_name_id` fourni
- Test historique transaction

Checklist backend :

- `php -l` sur les fichiers modifies
- `php artisan route:list`
- `php artisan config:clear`
- Test `GET /api/v1/pixelInnov/services`
- Test `POST /api/v1/pixelInnov/calculate`
- Test `POST /api/v1/pixelInnov/initialize`
- Controle `storage/logs/laravel.log`
- Verification IPN PixPay

## 13. Risques et Points d'Attention

- Des secrets apparaissent dans certains fichiers de documentation ou configuration historiques. Ils doivent etre retires du depot et remplaces par des variables d'environnement. Les jetons exposes doivent etre revoques.
- `lib/config.dart` contient des valeurs sensibles Pusher et contacts. Idealement migrer vers une configuration par environnement.
- `flutter analyze` complet remonte beaucoup de warnings historiques. Ne pas confondre ces warnings avec les regressions d'une tache.
- PixPay peut retourner `sms_link: null` pour Wave meme si la transaction est initiee. L'ouverture automatique de Wave depend du lien retourne par PixPay ou du comportement push de Wave.
- Les operations PixPay touchent aux soldes wallet : toujours tester avec de petits montants et verifier les remboursements sur echec.
- Ne pas utiliser de commandes destructives en production sans backup base de donnees.

## 14. Contacts et Informations a Transmettre au Repreneur

Fournir hors depot :

- Acces serveur production.
- Acces base de donnees.
- Acces compte PixPay/Pixel Innov.
- `business_name_id` Wave fourni par PixPay.
- Cles API PixPay XOF/XAF.
- Acces Paystack.
- Acces Pusher.
- Acces GitLab/GitHub.
- Procedure de deploiement exacte production.
- Contacts support PixPay/Wave.

## 15. Dernieres Modifications Notables

### Support Wave PixPay

- Ajout du champ `business_name_id` pour les services Wave.
- Ajout de `PIXEL_INNOV_WAVE_BUSINESS_NAME_ID`.
- Extraction plus robuste des liens de paiement PixPay.
- Normalisation mobile des liens sans schema (`pay.paylink.sn/...` devient `https://pay.paylink.sn/...`).

### Commandes executees pour verification

```bash
php -l /var/www/robus/app/Http/Controllers/PixelPaymentController.php
php -l /var/www/robus/config/services.php
dart format lib/helpers/payment_link_helper.dart lib/views/reloadUv/pixel_innov_send.dart lib/views/envoi/pixel_innov_cashin_send.dart
dart analyze lib/helpers/payment_link_helper.dart lib/views/reloadUv/pixel_innov_send.dart lib/views/envoi/pixel_innov_cashin_send.dart
```

