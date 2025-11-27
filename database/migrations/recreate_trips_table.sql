-- Migration: Recréation complète de la table trips
-- Date: 2025-01-27
-- ATTENTION: Cette migration supprime toutes les données existantes de la table trips

-- Supprimer la table trips et toutes ses dépendances
DROP TABLE IF EXISTS trips CASCADE;

-- Créer la table trips avec toutes les colonnes
CREATE TABLE trips (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  driver_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

  -- Informations de base du trajet
  departure VARCHAR(200) NOT NULL,
  destination VARCHAR(200) NOT NULL,
  date_time TIMESTAMP NOT NULL,
  seats_available INTEGER NOT NULL CHECK (seats_available >= 0 AND seats_available <= 8),
  total_seats INTEGER NOT NULL CHECK (total_seats >= 1 AND total_seats <= 8),
  price NUMERIC(10, 2) NOT NULL CHECK (price >= 0 AND price <= 500),
  description TEXT,
  meeting_point VARCHAR(200),
  status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'completed', 'cancelled')),

  -- Coordonnées géographiques
  departure_lat DECIMAL(10, 8),
  departure_lng DECIMAL(11, 8),
  destination_lat DECIMAL(10, 8),
  destination_lng DECIMAL(11, 8),
  distance INTEGER,
  duration INTEGER,

  -- Préférences de trajet
  luggage_size VARCHAR(20) DEFAULT 'medium' CHECK (luggage_size IN ('small', 'medium', 'large')),
  pets_allowed BOOLEAN DEFAULT FALSE,
  smoking_allowed BOOLEAN DEFAULT FALSE,
  music_allowed BOOLEAN DEFAULT TRUE,
  conversation_level VARCHAR(20) DEFAULT 'moderate' CHECK (conversation_level IN ('talkative', 'moderate', 'quiet')),
  detours_allowed VARCHAR(20) DEFAULT 'discuss' CHECK (detours_allowed IN ('yes', 'no', 'discuss')),
  planned_stops TEXT,
  instant_booking BOOLEAN DEFAULT FALSE,

  -- Métadonnées
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Créer les index pour optimiser les requêtes
CREATE INDEX idx_trips_driver_id ON trips(driver_id);
CREATE INDEX idx_trips_date_time ON trips(date_time);
CREATE INDEX idx_trips_status ON trips(status);
CREATE INDEX idx_trips_departure ON trips(departure);
CREATE INDEX idx_trips_destination ON trips(destination);
CREATE INDEX idx_trips_departure_coords ON trips(departure_lat, departure_lng);
CREATE INDEX idx_trips_destination_coords ON trips(destination_lat, destination_lng);
CREATE INDEX idx_trips_pets_allowed ON trips(pets_allowed);
CREATE INDEX idx_trips_instant_booking ON trips(instant_booking);

-- Ajouter les commentaires sur les colonnes
COMMENT ON TABLE trips IS 'Table des trajets proposés par les conducteurs';

COMMENT ON COLUMN trips.driver_id IS 'ID du conducteur qui propose le trajet';
COMMENT ON COLUMN trips.departure IS 'Ville de départ';
COMMENT ON COLUMN trips.destination IS 'Ville d''arrivée';
COMMENT ON COLUMN trips.date_time IS 'Date et heure du départ';
COMMENT ON COLUMN trips.seats_available IS 'Nombre de places encore disponibles';
COMMENT ON COLUMN trips.total_seats IS 'Nombre total de places proposées';
COMMENT ON COLUMN trips.price IS 'Prix par personne en euros';
COMMENT ON COLUMN trips.description IS 'Description optionnelle du trajet';
COMMENT ON COLUMN trips.meeting_point IS 'Point de rencontre pour le départ';
COMMENT ON COLUMN trips.status IS 'Statut du trajet: active, completed, cancelled';

COMMENT ON COLUMN trips.departure_lat IS 'Latitude du lieu de départ';
COMMENT ON COLUMN trips.departure_lng IS 'Longitude du lieu de départ';
COMMENT ON COLUMN trips.destination_lat IS 'Latitude de la destination';
COMMENT ON COLUMN trips.destination_lng IS 'Longitude de la destination';
COMMENT ON COLUMN trips.distance IS 'Distance du trajet en kilomètres';
COMMENT ON COLUMN trips.duration IS 'Durée estimée du trajet en minutes';

COMMENT ON COLUMN trips.luggage_size IS 'Taille des bagages acceptés: small (petit sac), medium (valise moyenne), large (grandes valises)';
COMMENT ON COLUMN trips.pets_allowed IS 'Animaux de compagnie acceptés';
COMMENT ON COLUMN trips.smoking_allowed IS 'Fumeur autorisé dans le véhicule';
COMMENT ON COLUMN trips.music_allowed IS 'Musique durant le trajet';
COMMENT ON COLUMN trips.conversation_level IS 'Niveau de conversation préféré: talkative (bavard), moderate (normal), quiet (calme)';
COMMENT ON COLUMN trips.detours_allowed IS 'Détours possibles: yes, no, discuss';
COMMENT ON COLUMN trips.planned_stops IS 'Arrêts prévus durant le trajet';
COMMENT ON COLUMN trips.instant_booking IS 'Réservation instantanée (true) ou validation manuelle (false)';

-- Activer Row Level Security (RLS)
ALTER TABLE trips ENABLE ROW LEVEL SECURITY;

-- Politique: Tout le monde peut voir les trajets actifs
CREATE POLICY "Les trajets actifs sont visibles par tous"
  ON trips FOR SELECT
  USING (status = 'active' OR auth.uid() = driver_id);

-- Politique: Seul le conducteur peut créer un trajet
CREATE POLICY "Les utilisateurs peuvent créer leurs propres trajets"
  ON trips FOR INSERT
  WITH CHECK (auth.uid() = driver_id);

-- Politique: Seul le conducteur peut modifier son trajet
CREATE POLICY "Les conducteurs peuvent modifier leurs trajets"
  ON trips FOR UPDATE
  USING (auth.uid() = driver_id)
  WITH CHECK (auth.uid() = driver_id);

-- Politique: Seul le conducteur peut supprimer son trajet
CREATE POLICY "Les conducteurs peuvent supprimer leurs trajets"
  ON trips FOR DELETE
  USING (auth.uid() = driver_id);

-- Fonction pour mettre à jour automatiquement updated_at
CREATE OR REPLACE FUNCTION update_trips_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger pour updated_at
CREATE TRIGGER trips_updated_at
  BEFORE UPDATE ON trips
  FOR EACH ROW
  EXECUTE FUNCTION update_trips_updated_at();
