---
name: arcane-supabase
description: Comptes et sauvegardes en ligne d'Arcane Surge sur Supabase (projet cfcygkmrpxcjideljxxo). À utiliser pour lire ou modifier la sauvegarde d'un joueur (or, objets…), restaurer une ancienne version, vérifier l'historique des 5 dernières sauvegardes, ou toucher aux tables, fonctions et règles d'accès.
---

# Arcane Surge — Supabase

## Projet

- **Référence :** `cfcygkmrpxcjideljxxo` (projet partagé avec les apps de l'« Académie » : mêmes comptes).
- **Client du jeu :** `scripts/core/cloud.gd`. Il contient l'URL et la clé **publiable**, qui est publique par
  conception.
- **Feu vert du joueur :** il a autorisé à **tout valider sur Supabase sans lui demander**.
- **Règle de conservation :** **au plus 5 sauvegardes d'historique par joueur.**

## Tables et fonctions utilisées par le jeu

| Objet | Rôle |
|---|---|
| `public.profiles` | `id` (uuid du compte), `username` (pseudo). |
| `public.arcane_saves` | Une ligne par joueur (`user_id`, `data` jsonb = tout `Profile.data`). Upsert `on_conflict=user_id`. |
| `public.arcane_save_history` | Historique, rempli par le déclencheur `arcane_saves_history` (avant chaque mise à jour qui change `data`). Ne garde que les **5** dernières versions. SQL : `docs/supabase/arcane_save_history.sql`. |
| `rpc/resolve_login` | Connexion par pseudo ou e-mail, comme les autres apps. |
| `rpc/arcane_tower_submit`, `rpc/arcane_tower_board` | Classement de la Tour des Échos. |

Avant toute écriture, regarder les colonnes réelles :
`select column_name, data_type from information_schema.columns where table_name = 'arcane_saves';`

## Modifier la sauvegarde d'un joueur (exemple : +50 000 or)

```sql
update public.arcane_saves s
   set data = jsonb_set(
                jsonb_set(s.data, '{gold}', to_jsonb(coalesce((s.data->>'gold')::int, 0) + 50000)),
                '{updated}', to_jsonb(extract(epoch from now())))
 where s.user_id = (select id from public.profiles where username = '<pseudo>');
```

- **Pourquoi `updated` :** le jeu garde la version qui a **le plus de progression**, sinon la **plus récente**
  (`Cloud.prefer_remote`). Mettre `updated` à maintenant fait gagner la version en ligne sur l'appareil.
- **Effets de bord :** l'ancienne version part dans l'historique (5 au plus).
- **Leçon apprise :** la boutique dépend d'une graine fixe par profil (`shop.seed`). Ne jamais effacer ni
  modifier la clé `shop`, sinon la vitrine se re-tire.
- **Avant de l'aider :** le joueur doit fermer le jeu, ou le recharger après la modification.

## Restaurer une ancienne version

```sql
select id, saved_at, (data->'player'->>'level') as niveau
  from public.arcane_save_history
 where user_id = '<uuid>'
 order by saved_at desc;

update public.arcane_saves
   set data = (select data from public.arcane_save_history where id = <id>)
 where user_id = '<uuid>';
```

Le jeu propose aussi cette restauration dans l'écran **Sauvegarde** (`fetch_history`).

## Sécurité

- **RLS activée.** Un joueur ne lit que ses propres lignes. Après une modification de schéma, relancer les
  conseillers de Supabase (sécurité, performance).
- **Données personnelles.** Ne jamais copier d'e-mail ni d'autre donnée personnelle dans le code, les commits ou
  un service externe.
