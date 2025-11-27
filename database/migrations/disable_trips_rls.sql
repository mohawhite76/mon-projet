-- Migration: Désactiver RLS sur la table trips
-- Date: 2025-01-27
-- L'application utilise son propre système d'authentification, pas Supabase Auth

-- Supprimer toutes les politiques RLS existantes
DROP POLICY IF EXISTS "Les trajets actifs sont visibles par tous" ON trips;
DROP POLICY IF EXISTS "Les utilisateurs peuvent créer leurs propres trajets" ON trips;
DROP POLICY IF EXISTS "Les conducteurs peuvent modifier leurs trajets" ON trips;
DROP POLICY IF EXISTS "Les conducteurs peuvent supprimer leurs trajets" ON trips;

-- Désactiver Row Level Security sur la table trips
ALTER TABLE trips DISABLE ROW LEVEL SECURITY;

-- Supprimer la fonction de mise à jour de updated_at si elle existe
DROP TRIGGER IF EXISTS trips_updated_at ON trips;
DROP FUNCTION IF EXISTS update_trips_updated_at();

-- Recréer la fonction de mise à jour de updated_at
CREATE OR REPLACE FUNCTION update_trips_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Recréer le trigger
CREATE TRIGGER trips_updated_at
  BEFORE UPDATE ON trips
  FOR EACH ROW
  EXECUTE FUNCTION update_trips_updated_at();
