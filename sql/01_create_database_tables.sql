/* ============================================================
   Olist E-Commerce SQL Analysis
   01 - Veritabani ve tablolarin olusturulmasi
   ============================================================ */

USE master;
GO
IF DB_ID('OlistDB') IS NOT NULL
BEGIN
    ALTER DATABASE OlistDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE OlistDB;
END
GO
CREATE DATABASE OlistDB;
GO
USE OlistDB;
GO

-- Ana (parent) tablolar
CREATE TABLE customers (
    customer_id              VARCHAR(32) PRIMARY KEY,
    customer_unique_id       VARCHAR(32) NOT NULL,
    customer_zip_code_prefix VARCHAR(5),
    customer_city            NVARCHAR(100),
    customer_state           CHAR(2)
);

CREATE TABLE sellers (
    seller_id              VARCHAR(32) PRIMARY KEY,
    seller_zip_code_prefix VARCHAR(5),
    seller_city            NVARCHAR(100),
    seller_state           CHAR(2)
);

CREATE TABLE products (
    product_id                  VARCHAR(32) PRIMARY KEY,
    product_category_name       NVARCHAR(100),
    product_name_lenght         INT,   -- yazim hatasi orijinal veri setinden gelir
    product_description_lenght  INT,
    product_photos_qty          INT,
    product_weight_g            INT,
    product_length_cm           INT,
    product_height_cm           INT,
    product_width_cm            INT
);

CREATE TABLE orders (
    order_id                      VARCHAR(32) PRIMARY KEY,
    customer_id                   VARCHAR(32) NOT NULL REFERENCES customers(customer_id),
    order_status                  VARCHAR(20),
    order_purchase_timestamp      DATETIME2,
    order_approved_at             DATETIME2,
    order_delivered_carrier_date  DATETIME2,
    order_delivered_customer_date DATETIME2,
    order_estimated_delivery_date DATETIME2
);

-- Siparise bagli (child) tablolar
CREATE TABLE order_items (
    order_id            VARCHAR(32) NOT NULL REFERENCES orders(order_id),
    order_item_id       INT NOT NULL,
    product_id          VARCHAR(32) NOT NULL REFERENCES products(product_id),
    seller_id           VARCHAR(32) NOT NULL REFERENCES sellers(seller_id),
    shipping_limit_date DATETIME2,
    price               DECIMAL(10,2),
    freight_value       DECIMAL(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments (
    order_id             VARCHAR(32) NOT NULL REFERENCES orders(order_id),
    payment_sequential   INT NOT NULL,
    payment_type         VARCHAR(20),
    payment_installments INT,
    payment_value        DECIMAL(10,2),
    PRIMARY KEY (order_id, payment_sequential)
);

CREATE TABLE order_reviews (
    review_id               VARCHAR(32)   NOT NULL,
    order_id                VARCHAR(32)   NOT NULL REFERENCES orders(order_id),
    review_score            TINYINT       NOT NULL CHECK (review_score BETWEEN 1 AND 5),
    review_comment_title    NVARCHAR(100) NULL,
    review_comment_message  NVARCHAR(500) NULL,
    review_creation_date    DATETIME2     NULL,
    review_answer_timestamp DATETIME2     NULL,
    PRIMARY KEY (review_id, order_id)   -- review_id tek basina benzersiz degil
);

-- Dogal PK yok, IDENTITY ile surrogate key eklendi
CREATE TABLE geolocation (
    geolocation_id              INT IDENTITY(1,1) PRIMARY KEY,
    geolocation_zip_code_prefix VARCHAR(5) NOT NULL,
    geolocation_lat             DECIMAL(18,15),
    geolocation_lng             DECIMAL(18,15),
    geolocation_city            NVARCHAR(100),
    geolocation_state           CHAR(2)
);

-- products ile FK yok: 2 kategori ceviri dosyasinda bulunmuyor
CREATE TABLE product_category_translation (
    product_category_name         NVARCHAR(100) PRIMARY KEY,
    product_category_name_english NVARCHAR(100)
);
GO
