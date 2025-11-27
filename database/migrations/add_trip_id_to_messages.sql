-- Ajouter la colonne trip_id à la table messages
ALTER TABLE messages ADD COLUMN IF NOT EXISTS trip_id UUID REFERENCES trips(id) ON DELETE SET NULL;

-- Créer un index pour optimiser les requêtes
CREATE INDEX IF NOT EXISTS idx_messages_trip_id ON messages(trip_id);
