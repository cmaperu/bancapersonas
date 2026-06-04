-- Acceso remoto para banca_user desde cualquier host Docker (%)
-- El script 01-schema.sql crea 'banca_user'@'localhost'; este script
-- agrega el acceso desde la red interna de Docker Compose.
GRANT ALL PRIVILEGES ON banca_db.* TO 'banca_user'@'%' IDENTIFIED BY 'banca_pass123';
FLUSH PRIVILEGES;
