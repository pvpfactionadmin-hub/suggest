# Centre de demandes Discord

Site statique compatible GitHub Pages + API Cloudflare Workers + base Cloudflare D1 (SQLite).

## 1. Publier le site sur GitHub Pages
1. Dans le dépôt **Settings → Pages**, choisis **Deploy from a branch**.
2. Sélectionne la branche `main` et le dossier `/ (root)`, puis Save.
3. Le site sera publié à l'adresse `https://pvpfactionadmin-hub.github.io/suggest/`.

## 2. Créer la base SQLite avec Cloudflare D1
Dans un terminal avec Wrangler installé et connecté :
```bash
cd worker
npx wrangler d1 create discord-feedback
```
Copie le `database_id` retourné dans `worker/wrangler.toml`, à la place de `REMPLACE_PAR_TON_DATABASE_ID`.
Puis initialise la table :
```bash
npx wrangler d1 execute discord-feedback --remote --file=schema.sql
```

## 3. Déployer l'API
Définis les secrets (ne les mets jamais dans les fichiers du site) :
```bash
npx wrangler secret put ADMIN_TOKEN
```
Choisis une longue clé aléatoire et conserve-la pour te connecter au panel.
Déploie :
```bash
npx wrangler deploy
```
Dans les paramètres du Worker, ajoute la variable d'environnement `ALLOWED_ORIGIN` avec l'origine GitHub Pages, par exemple `https://pvpfactionadmin-hub.github.io`.
Copie l'URL du Worker dans `site/config.js` (sans slash final) et publie ces fichiers à la racine du dépôt. Si tu as conservé le dossier `site`, déplace son contenu à la racine ou règle GitHub Pages sur ce dossier via une branche dédiée.

## 4. Sécurité
- Le token staff est vérifié côté Worker et n'est jamais stocké dans le JavaScript public.
- Les demandes sont validées côté serveur et les réponses sont affichées comme texte.
- Ne publie jamais `ADMIN_TOKEN` ni un mot de passe dans le dépôt.
- GitHub Pages ne peut pas exécuter SQLite : D1 est la base SQLite hébergée distante.
