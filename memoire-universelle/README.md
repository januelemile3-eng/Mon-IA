# Memoria — centre de mémoire universel

Application web statique, pensée mobile, avec stockage cloud Supabase et format d'échange JSON ouvert.

## Déploiement
1. Dans Supabase, crée un projet gratuit et ouvre **SQL Editor**.
2. Exécute tout le fichier `schema.sql`.
3. Dans Authentication > URL Configuration, ajoute l'URL GitHub Pages de l'application aux URL autorisées.
4. Publie le dossier `memoire-universelle/` via GitHub Pages (le dépôt Mon-IA peut garder son application racine).
5. Ouvre l'application, colle l'URL du projet et la clé publique **anon**, puis connecte-toi avec ton e-mail.
6. Ne mets jamais la clé `service_role` dans le navigateur ou dans GitHub.

## Pages par discussion
Une fiche de type `conversation` est créée pour chaque discussion désignée par l'utilisateur. Son contenu doit être une synthèse exhaustive fidèle ou une transcription/import autorisé. Un lien ChatGPT privé n'est pas automatiquement lisible par l'application : fournir un export ou coller le contenu est nécessaire si le lien n'est pas publiquement accessible. Une fiche peut recevoir un lien public en lecture seule depuis son bouton « Lien IA ».

## Schéma portable
Chaque record suit `memoria.record.v1` :
- `id`: identifiant UUID
- `title`, `content`: contenu principal
- `kind`: fact | preference | decision | task | conversation | reference
- `tags`: casquettes libres, normalisées en minuscules quand possible
- `source_url`: origine facultative
- `metadata`: données complémentaires JSON
- `created_at`, `updated_at`: horodatage ISO

Exports : `memoria.export.v1`, JSON UTF-8. Les données ne sont pas enfermées dans Supabase.

## Recherche et coûts
Recherche côté navigateur sur les fiches déjà chargées : aucun appel à un modèle IA, aucun embedding payant, aucun coût de recherche IA. Les requêtes cloud sont limitées à la synchronisation, l'ajout, la suppression et la création de partage. Les limites gratuites du fournisseur cloud peuvent évoluer ; « gratuit à vie » ne peut pas être garanti par un fournisseur tiers.

## API pour les IA
Pour les accès authentifiés, Supabase expose la table via son API REST PostgREST. Pour le partage sans compte, la fonction RPC `read_memory_share(share_token)` renvoie une seule fiche en lecture seule. La page partageable affiche cette même fiche.
