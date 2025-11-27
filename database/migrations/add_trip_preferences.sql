-- Migration: Ajout des préférences de trajet
-- Date: 2025-01-27

-- Ajouter les nouvelles colonnes à la table trips
ALTER TABLE trips
  ADD COLUMN luggage_size VARCHAR(20) DEFAULT 'medium' CHECK (luggage_size IN ('small', 'medium', 'large')),
  ADD COLUMN pets_allowed BOOLEAN DEFAULT FALSE,
  ADD COLUMN smoking_allowed BOOLEAN DEFAULT FALSE,
  ADD COLUMN music_allowed BOOLEAN DEFAULT TRUE,
  ADD COLUMN conversation_level VARCHAR(20) DEFAULT 'moderate' CHECK (conversation_level IN ('talkative', 'moderate', 'quiet')),
  ADD COLUMN detours_allowed VARCHAR(20) DEFAULT 'discuss' CHECK (detours_allowed IN ('yes', 'no', 'discuss')),
  ADD COLUMN planned_stops TEXT,
  ADD COLUMN instant_booking BOOLEAN DEFAULT FALSE;

-- Créer des index pour les filtres courants
CREATE INDEX idx_trips_pets_allowed ON trips(pets_allowed);
CREATE INDEX idx_trips_instant_booking ON trips(instant_booking);

COMMENT ON COLUMN trips.luggage_size IS 'Taille des bagages acceptés: small (petit sac), medium (valise moyenne), large (grandes valises)';
COMMENT ON COLUMN trips.pets_allowed IS 'Animaux de compagnie acceptés';
COMMENT ON COLUMN trips.smoking_allowed IS 'Fumeur autorisé dans le véhicule';
COMMENT ON COLUMN trips.music_allowed IS 'Musique durant le trajet';
COMMENT ON COLUMN trips.conversation_level IS 'Niveau de conversation préféré: talkative (bavard), moderate (normal), quiet (calme)';
COMMENT ON COLUMN trips.detours_allowed IS 'Détours possibles: yes, no, discuss';
COMMENT ON COLUMN trips.planned_stops IS 'Arrêts prévus durant le trajet';
COMMENT ON COLUMN trips.instant_booking IS 'Réservation instantanée (true) ou validation manuelle (false)';
