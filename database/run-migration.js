import { supabaseAdmin } from '../src/config/supabase.js';
import { readFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

async function runMigration() {
  try {
    const migrationSQL = readFileSync(
      join(__dirname, 'migrations', 'add_trip_preferences.sql'),
      'utf8'
    );

    console.log('🚀 Exécution de la migration...');

    // Note: Supabase ne permet pas d'exécuter directement du SQL ALTER TABLE via l'API
    // Cette migration doit être exécutée manuellement via le Dashboard Supabase ou psql

    console.log('\n📝 Veuillez exécuter le SQL suivant dans le Dashboard Supabase:');
    console.log('   Dashboard Supabase > SQL Editor\n');
    console.log(migrationSQL);
    console.log('\n✅ Une fois exécuté, le backend sera prêt à gérer les nouvelles préférences!');

  } catch (error) {
    console.error('❌ Erreur:', error.message);
    process.exit(1);
  }
}

runMigration();
