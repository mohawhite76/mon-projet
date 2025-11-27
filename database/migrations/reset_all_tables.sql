-- Migration: Réinitialisation complète de la base de données
-- Date: 2025-01-27
-- ATTENTION: Cette migration supprime TOUTES les données !

-- Supprimer toutes les tables existantes
DROP TABLE IF EXISTS messages CASCADE;
DROP TABLE IF EXISTS bookings CASCADE;
DROP TABLE IF EXISTS trips CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Supprimer les fonctions et triggers existants
DROP FUNCTION IF EXISTS update_trips_updated_at() CASCADE;
DROP FUNCTION IF EXISTS update_users_updated_at() CASCADE;

-- ===========================================
-- TABLE: users
-- ===========================================
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  phone VARCHAR(20),
  university VARCHAR(100) NOT NULL,
  student_id VARCHAR(50),
  avatar TEXT,
  bio TEXT,
  verified BOOLEAN DEFAULT FALSE,
  verification_code VARCHAR(10),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Index pour les recherches
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_university ON users(university);

-- ===========================================
-- TABLE: trips
-- ===========================================
CREATE TABLE trips (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  driver_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

  -- Informations de base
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

-- Index pour optimiser les requêtes
CREATE INDEX idx_trips_driver_id ON trips(driver_id);
CREATE INDEX idx_trips_date_time ON trips(date_time);
CREATE INDEX idx_trips_status ON trips(status);
CREATE INDEX idx_trips_departure ON trips(departure);
CREATE INDEX idx_trips_destination ON trips(destination);
CREATE INDEX idx_trips_departure_coords ON trips(departure_lat, departure_lng);
CREATE INDEX idx_trips_destination_coords ON trips(destination_lat, destination_lng);
CREATE INDEX idx_trips_pets_allowed ON trips(pets_allowed);
CREATE INDEX idx_trips_instant_booking ON trips(instant_booking);

-- ===========================================
-- TABLE: bookings
-- ===========================================
CREATE TABLE bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  trip_id UUID NOT NULL REFERENCES trips(id) ON DELETE CASCADE,
  passenger_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  seats INTEGER NOT NULL CHECK (seats >= 1 AND seats <= 8),
  status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'cancelled', 'rejected')),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),

  -- Contrainte: un passager ne peut pas réserver deux fois le même trajet
  UNIQUE(trip_id, passenger_id)
);

-- Index pour optimiser les requêtes
CREATE INDEX idx_bookings_trip_id ON bookings(trip_id);
CREATE INDEX idx_bookings_passenger_id ON bookings(passenger_id);
CREATE INDEX idx_bookings_status ON bookings(status);

-- ===========================================
-- TABLE: messages
-- ===========================================
CREATE TABLE messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sender_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  recipient_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Index pour optimiser les requêtes
CREATE INDEX idx_messages_sender_id ON messages(sender_id);
CREATE INDEX idx_messages_recipient_id ON messages(recipient_id);
CREATE INDEX idx_messages_created_at ON messages(created_at DESC);
CREATE INDEX idx_messages_conversation ON messages(sender_id, recipient_id);

-- ===========================================
-- FONCTIONS ET TRIGGERS
-- ===========================================

-- Fonction pour mettre à jour updated_at sur trips
CREATE OR REPLACE FUNCTION update_trips_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trips_updated_at
  BEFORE UPDATE ON trips
  FOR EACH ROW
  EXECUTE FUNCTION update_trips_updated_at();

-- Fonction pour mettre à jour updated_at sur users
CREATE OR REPLACE FUNCTION update_users_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER users_updated_at
  BEFORE UPDATE ON users
  FOR EACH ROW
  EXECUTE FUNCTION update_users_updated_at();

-- Fonction pour mettre à jour updated_at sur bookings
CREATE OR REPLACE FUNCTION update_bookings_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER bookings_updated_at
  BEFORE UPDATE ON bookings
  FOR EACH ROW
  EXECUTE FUNCTION update_bookings_updated_at();

-- ===========================================
-- COMMENTAIRES
-- ===========================================

-- Users
COMMENT ON TABLE users IS 'Table des utilisateurs (étudiants)';
COMMENT ON COLUMN users.verified IS 'Indique si l''email a été vérifié';
COMMENT ON COLUMN users.verification_code IS 'Code de vérification envoyé par email';

-- Trips
COMMENT ON TABLE trips IS 'Table des trajets proposés par les conducteurs';
COMMENT ON COLUMN trips.departure_lat IS 'Latitude du lieu de départ';
COMMENT ON COLUMN trips.departure_lng IS 'Longitude du lieu de départ';
COMMENT ON COLUMN trips.destination_lat IS 'Latitude de la destination';
COMMENT ON COLUMN trips.destination_lng IS 'Longitude de la destination';
COMMENT ON COLUMN trips.distance IS 'Distance du trajet en kilomètres';
COMMENT ON COLUMN trips.duration IS 'Durée estimée du trajet en minutes';
COMMENT ON COLUMN trips.luggage_size IS 'Taille des bagages acceptés';
COMMENT ON COLUMN trips.instant_booking IS 'Réservation instantanée sans validation';

-- Bookings
COMMENT ON TABLE bookings IS 'Table des réservations de places';
COMMENT ON COLUMN bookings.status IS 'Statut: pending, confirmed, cancelled, rejected';

-- Messages
COMMENT ON TABLE messages IS 'Table des messages entre utilisateurs';
COMMENT ON COLUMN messages.read IS 'Indique si le message a été lu';
