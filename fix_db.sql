-- Rename columns in properties
ALTER TABLE properties RENAME COLUMN weight TO atomic_mass;
ALTER TABLE properties RENAME COLUMN melting_point TO melting_point_celsius;
ALTER TABLE properties RENAME COLUMN boiling_point TO boiling_point_celsius;

-- Set NOT NULL constraints on melting_point_celsius and boiling_point_celsius
ALTER TABLE properties ALTER COLUMN melting_point_celsius SET NOT NULL;
ALTER TABLE properties ALTER COLUMN boiling_point_celsius SET NOT NULL;

-- Set UNIQUE and NOT NULL constraints on symbol and name in elements
ALTER TABLE elements ADD CONSTRAINT elements_symbol_unique UNIQUE (symbol);
ALTER TABLE elements ADD CONSTRAINT elements_name_unique UNIQUE (name);
ALTER TABLE elements ALTER COLUMN symbol SET NOT NULL;
ALTER TABLE elements ALTER COLUMN name SET NOT NULL;

-- Add foreign key from properties(atomic_number) to elements(atomic_number)
ALTER TABLE properties ADD FOREIGN KEY (atomic_number) REFERENCES elements(atomic_number);

-- Create types table and populate it
CREATE TABLE types (
    type_id SERIAL PRIMARY KEY,
    type VARCHAR(30) NOT NULL
);

INSERT INTO types (type) SELECT DISTINCT type FROM properties;

-- Add type_id to properties, populate it, set NOT NULL and FK, drop old type column
ALTER TABLE properties ADD COLUMN type_id INT REFERENCES types(type_id);
UPDATE properties SET type_id = types.type_id FROM types WHERE properties.type = types.type;
ALTER TABLE properties ALTER COLUMN type_id SET NOT NULL;
ALTER TABLE properties DROP COLUMN type;

-- Capitalize first letter of all symbols in elements
UPDATE elements SET symbol = INITCAP(symbol);

-- Remove trailing zeros from atomic_mass
ALTER TABLE properties ALTER COLUMN atomic_mass TYPE DECIMAL;
UPDATE properties SET atomic_mass = TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM atomic_mass::TEXT))::DECIMAL;

-- Delete nonexistent element with atomic_number 1000
DELETE FROM properties WHERE atomic_number = 1000;
DELETE FROM elements WHERE atomic_number = 1000;

-- Insert Fluorine (9) and Neon (10)
INSERT INTO elements (atomic_number, symbol, name) VALUES
(9, 'F', 'Fluorine'),
(10, 'Ne', 'Neon');

INSERT INTO properties (atomic_number, atomic_mass, melting_point_celsius, boiling_point_celsius, type_id)
VALUES
(9, 18.998, -220, -188.1, (SELECT type_id FROM types WHERE type = 'nonmetal')),
(10, 20.18, -248.6, -246.1, (SELECT type_id FROM types WHERE type = 'nonmetal'));
