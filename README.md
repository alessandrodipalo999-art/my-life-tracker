# MY LIFE TRACKER

Applicazione web personale con autenticazione Supabase.

## Pubblicazione

Il sito statico viene pubblicato tramite Render collegando questo repository GitHub.

## File applicazione

I file finali dell'applicazione (`index.html`, `manifest.webmanifest`, `sw.js` e le icone PWA) devono essere caricati nella radice del repository.

## Sicurezza e utenti

La chiave Supabase utilizzata dal browser deve essere una chiave pubblicabile. I dati degli utenti devono essere protetti dalle policy Row Level Security (RLS) di Supabase. Non inserire mai chiavi `service_role`, password o segreti in questo repository pubblico.

## Avvertenze

La visibilità pubblica del codice non rende pubblici i dati personali degli utenti. Ogni utente deve accedere con il proprio account Supabase.