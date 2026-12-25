CADEAU 24 — VERSION MULTI-PAGES

Fichiers:
- index.html : site avec navigation entre Accueil, Mon arbre et Déposer un cadeau.
- supabase-setup.sql : tables et règles de sécurité Supabase.
- vercel.json : configuration de déploiement.

IMPORTANT — BASE DE DONNÉES
Cette version utilise la fonction SQL submit_gift pour attribuer un emplacement unique
aux cadeaux même lorsque les messages sont cachés par Row Level Security.
Dans Supabase > SQL Editor, exécute le fichier supabase-setup.sql complet avant publication.
Le script met à jour les policies et crée la fonction RPC.

CONFIGURATION
Le Project URL et la Publishable key publics du projet sont déjà inscrits dans index.html.
Ne place jamais une Secret key ou service_role key dans le navigateur.

TEST
1. Ouvre le site: la page Accueil apparaît.
2. Crée un arbre avec ton prénom.
3. Tu arrives à Mon arbre; partage le lien.
4. Ouvre le lien dans un autre navigateur/téléphone.
5. Le visiteur choisit Déposer un cadeau et envoie un message.
6. Les messages restent cachés avant le 31 décembre 2026 à 00:00, heure de Tunisie.

PUBLICATION
1. Crée un dépôt GitHub nommé cadeau24.
2. Téléverse le contenu du dossier cadeau24 (index.html, supabase-setup.sql, vercel.json, README.txt).
3. Dans Vercel, importe le dépôt GitHub et déploie.
4. Vercel publiera un lien HTTPS pour ton site.

LIMITES
La Publishable key est conçue pour être publique. Les politiques RLS protègent la lecture des
messages jusqu'à la date d'ouverture. Le formulaire est public; ajoute une protection anti-spam
avant une diffusion à grande échelle.
