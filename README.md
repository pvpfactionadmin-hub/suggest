# DreamWorld — site communautaire

Site public de la communauté, hébergé sur GitHub Pages et connecté à Supabase.

## Pages

- `index.html` : espace public pour envoyer une suggestion, un bug ou un signalement.
- `staff.html` : présentation publique des membres actifs de l'équipe avec leurs avatars.
- `panel.html` : espace privé pour gérer les demandes, l'équipe, les sanctions et les notes internes.

## Configuration Supabase

1. Dans Supabase > Authentication > Users, créer ou vérifier le compte `staff@suggest.fr`.
2. Dans SQL Editor, exécuter une fois le contenu de `supabase_setup.sql`.
3. Le script crée les tables `staff_members`, `staff_notes` et `sanctions`, configure leurs politiques RLS et crée le bucket public `staff-avatars`.
4. Garder les inscriptions publiques désactivées. Le site utilise le compte staff partagé pour l'accès au panel.
5. Dans `config.js`, seule l'URL du projet et la clé publishable sont exposées. Ne jamais ajouter une clé `service_role` ou `sb_secret` au dépôt.

## Outils du panel

- Messages : lire les demandes, répondre et changer leur statut.
- Équipe : ajouter un membre, son rôle, sa présentation et une photo (PNG/JPG/WEBP, 3 Mo max), modifier sa présentation, le masquer ou le retirer.
- Sanctions : enregistrer le joueur, le type, le motif, la date de fin et une référence, puis clôturer ou réactiver une entrée.
- Infos internes : enregistrer des notes accessibles uniquement au staff.

Les tables internes et les écritures sur les profils d'équipe sont protégées par RLS. Les photos sont publiquement lisibles pour apparaître sur la page équipe, mais seul le compte staff peut les téléverser.

## Publication

GitHub Pages doit être configuré sur la branche `main`, dossier `/ (root)`.

Site : https://pvpfactionadmin-hub.github.io/suggest/


## Comptes membres et événements

- Le site public permet de créer un compte avec une adresse e-mail et un mot de passe via Supabase Auth.
- Les comptes membres servent à s'inscrire aux événements et giveaways gratuits.
- Le staff conserve son compte séparé : `staff@suggest.fr`.
- Exécuter `events_auth_setup.sql` dans Supabase SQL Editor pour créer les tables et politiques RLS nécessaires.
- Dans Supabase > Authentication > Settings, activer `Allow new users to sign up`. La confirmation d'adresse e-mail peut rester activée.
- Dans le panel staff, l'onglet Événements permet de publier, dépublier et supprimer les rendez-vous.
