# Nexus Community — demandes Discord

Site statique hébergé sur GitHub Pages et connecté directement à Supabase.

## Architecture

- GitHub Pages : hébergement des pages HTML/CSS/JS.
- Supabase : base PostgreSQL, Row Level Security (RLS) et authentification du staff.
- Aucun serveur Cloudflare ni Worker n'est nécessaire.

## Fichiers principaux

- `index.html` : formulaire public.
- `staff.html` : présentation de Kriby et bonjour7858.
- `panel.html` : panel staff.
- `config.js` : URL Supabase et clé publishable.
- `app.js` : envoi des demandes.
- `panel.js` : connexion staff, lecture et mise à jour des demandes.
- `style.css` : thème futuriste sombre.

## Configuration Supabase

Le site utilise la table `public.requests` avec les colonnes :

`id`, `type`, `contact`, `subject`, `message`, `status`, `reply`, `created_at`, `updated_at`.

L'adresse e-mail de connexion staff est fixée dans `config.js` à `staff@suggest.fr`. Le mot de passe n'est jamais stocké dans GitHub : il est géré par Supabase Auth.

Dans Supabase :
1. Créer un utilisateur Auth avec l'e-mail `staff@suggest.fr` et le mot de passe choisi.
2. Désactiver les inscriptions publiques.
3. Activer RLS sur `public.requests`.
4. Appliquer les politiques SQL qui autorisent l'insertion aux visiteurs et la lecture/modification uniquement à l'utilisateur staff.
5. Garder la clé publishable dans `config.js`; ne jamais exposer une clé secret/service role.

## GitHub Pages

Dans Settings → Pages, sélectionner la branche `main` et le dossier `/ (root)`.

URL attendue : https://pvpfactionadmin-hub.github.io/suggest/

Après chaque commit sur `main`, GitHub Pages republie automatiquement le site.
