-- Migration: Ajout des coordonnées géographiques pour les trajets
-- Date: 2025-01-27

-- Ajouter les colonnes de coordonnées à la table trips
ALTER TABLE trips
  ADD COLUMN departure_lat DECIMAL(10, 8),
  ADD COLUMN departure_lng DECIMAL(11, 8),
  ADD COLUMN destination_lat DECIMAL(10, 8),
  ADD COLUMN destination_lng DECIMAL(11, 8),
  ADD COLUMN distance INTEGER,
  ADD COLUMN duration INTEGER;

-- Créer des index pour les requêtes géographiques
CREATE INDEX idx_trips_departure_coords ON trips(departure_lat, departure_lng);
CREATE INDEX idx_trips_destination_coords ON trips(destination_lat, destination_lng);

COMMENT ON COLUMN trips.departure_lat IS 'Latitude du lieu de départ';
COMMENT ON COLUMN trips.departure_lng IS 'Longitude du lieu de départ';
COMMENT ON COLUMN trips.destination_lat IS 'Latitude de la destination';
COMMENT ON COLUMN trips.destination_lng IS 'Longitude de la destination';
COMMENT ON COLUMN trips.distance IS 'Distance du trajet en kilomètres';
COMMENT ON COLUMN trips.duration IS 'Durée estimée du trajet en minutes';
