CREATE DATABASE aurora16_production;
CREATE DATABASE aurora16_production_cache;
CREATE DATABASE aurora16_production_queue;
CREATE DATABASE aurora16_production_cable;

GRANT ALL PRIVILEGES ON DATABASE aurora16_production       TO aurora16;
GRANT ALL PRIVILEGES ON DATABASE aurora16_production_cache TO aurora16;
GRANT ALL PRIVILEGES ON DATABASE aurora16_production_queue TO aurora16;
GRANT ALL PRIVILEGES ON DATABASE aurora16_production_cable TO aurora16;
