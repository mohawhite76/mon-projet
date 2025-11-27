-- Ajouter les champs pour le permis de conduire
ALTER TABLE users ADD COLUMN IF NOT EXISTS drivers_license_number VARCHAR(50);
ALTER TABLE users ADD COLUMN IF NOT EXISTS drivers_license_photo TEXT;
ALTER TABLE users ADD COLUMN IF NOT EXISTS drivers_license_verified BOOLEAN DEFAULT FALSE;

-- Ajouter les champs pour le véhicule
ALTER TABLE users ADD COLUMN IF NOT EXISTS vehicle_brand VARCHAR(100);
ALTER TABLE users ADD COLUMN IF NOT EXISTS vehicle_model VARCHAR(100);
ALTER TABLE users ADD COLUMN IF NOT EXISTS vehicle_color VARCHAR(50);
ALTER TABLE users ADD COLUMN IF NOT EXISTS vehicle_plate VARCHAR(20);
ALTER TABLE users ADD COLUMN IF NOT EXISTS vehicle_photo TEXT;

-- Ajouter les champs pour la vérification étudiant
ALTER TABLE users ADD COLUMN IF NOT EXISTS student_card_photo TEXT;
ALTER TABLE users ADD COLUMN IF NOT EXISTS student_verification_status VARCHAR(20) DEFAULT 'pending' CHECK (student_verification_status IN ('pending', 'approved', 'rejected'));
