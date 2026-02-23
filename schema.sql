-- 1. Table: brands
CREATE TABLE brands (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(50)
);

-- 2. Table: models
CREATE TABLE models (
    id SERIAL PRIMARY KEY,
    brand_id INT NOT NULL REFERENCES brands(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    year_start INT,
    year_end INT,
    body_type VARCHAR(50)
);

-- 3. Table: cars
CREATE TABLE cars (
    id SERIAL PRIMARY KEY,
    model_id INT NOT NULL REFERENCES models(id) ON DELETE CASCADE,
    engine_type VARCHAR(50),
    horsepower INT,
    transmission VARCHAR(50),
    price_usd DECIMAL(10,2),
    release_year INT
);

-- 4. Table: sales
CREATE TABLE sales (
    id SERIAL PRIMARY KEY,
    car_id INT NOT NULL REFERENCES cars(id) ON DELETE CASCADE,
    country VARCHAR(50),
    sale_date DATE,
    quantity INT,
    total_revenue DECIMAL(12,2)
);

-- 5. Table: dealers
CREATE TABLE dealers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    country VARCHAR(50),
    city VARCHAR(50)
);

-- 6. Indexes
CREATE INDEX idx_models_brand ON models(brand_id);
CREATE INDEX idx_cars_model ON cars(model_id);
CREATE INDEX idx_sales_car ON sales(car_id);