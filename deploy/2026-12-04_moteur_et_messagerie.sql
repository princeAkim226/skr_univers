-- Rubrique Moteur + réparation de la messagerie (schéma bplace uniquement).
-- À exécuter AVANT de publier la version de l'app qui contient la rubrique Moteur.
-- N'efface aucune donnée. Peut être relancé sans risque.
BEGIN;

-- 1. Caractéristiques des annonces Moteur (catégorie, service, marque, année…).
ALTER TABLE bplace.products ADD COLUMN IF NOT EXISTS motor_details jsonb;

-- 2. Colonnes que l'app utilise déjà pour la messagerie mais absentes du serveur.
ALTER TABLE bplace.conversations
  ADD COLUMN IF NOT EXISTS last_message_at timestamptz DEFAULT now(),
  ADD COLUMN IF NOT EXISTS last_message_content text,
  ADD COLUMN IF NOT EXISTS customer_unread_count integer DEFAULT 0,
  ADD COLUMN IF NOT EXISTS merchant_unread_count integer DEFAULT 0;

ALTER TABLE bplace.messages ADD COLUMN IF NOT EXISTS read_at timestamptz;

-- 3. Liaisons exigées par les requêtes de l'app (noms utilisés dans le code).
--    NOT VALID : les anciennes lignes ne sont pas contrôlées.
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'conversations_customer_id_fkey'
                 AND conrelid = 'bplace.conversations'::regclass) THEN
    ALTER TABLE bplace.conversations ADD CONSTRAINT conversations_customer_id_fkey
      FOREIGN KEY (customer_id) REFERENCES bplace.users(id) ON DELETE CASCADE NOT VALID;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'conversations_merchant_id_fkey'
                 AND conrelid = 'bplace.conversations'::regclass) THEN
    ALTER TABLE bplace.conversations ADD CONSTRAINT conversations_merchant_id_fkey
      FOREIGN KEY (merchant_id) REFERENCES bplace.users(id) ON DELETE CASCADE NOT VALID;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'messages_sender_id_fkey'
                 AND conrelid = 'bplace.messages'::regclass) THEN
    ALTER TABLE bplace.messages ADD CONSTRAINT messages_sender_id_fkey
      FOREIGN KEY (sender_id) REFERENCES bplace.users(id) ON DELETE CASCADE NOT VALID;
  END IF;
END $$;

COMMIT;

NOTIFY pgrst, 'reload schema';
