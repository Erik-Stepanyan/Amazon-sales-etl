CREATE DATABASE project;
USE project; 

--Amazon Sales Dataset

-- 1.(PRODUCTS)
CREATE TABLE products (
    product_id VARCHAR(50) NOT NULL,
    product_name NVARCHAR(MAX) NOT NULL,        
    category NVARCHAR(500) NULL,
    discounted_price DECIMAL(10, 2) NULL,       
    actual_price DECIMAL(10, 2) NULL,
    discount_percentage DECIMAL(5, 4) NULL,     
    rating DECIMAL(3, 2) NULL,
    rating_count INT DEFAULT 0 NULL,
    about_product NVARCHAR(MAX) NULL,
    img_link VARCHAR(MAX) NULL,
    product_link VARCHAR(MAX) NULL,
    
   
    CONSTRAINT PK_products PRIMARY KEY (product_id)
);

-- 2. (USERS)
CREATE TABLE users (
    user_id VARCHAR(100) NOT NULL,
    user_name NVARCHAR(255) NOT NULL,
    
    -- (Constraints)
    CONSTRAINT PK_users PRIMARY KEY (user_id)
);

-- 3. (REVIEWS)
CREATE TABLE reviews (
    review_id VARCHAR(100) NOT NULL,
    product_id VARCHAR(50) NOT NULL,
    user_id VARCHAR(100) NOT NULL,
    review_title NVARCHAR(MAX) NULL,
    review_content NVARCHAR(MAX) NULL,
    
    --  (Constraints)
    CONSTRAINT PK_reviews PRIMARY KEY (review_id),
    
    -- (Foreign Keys)
    CONSTRAINT FK_reviews_products FOREIGN KEY (product_id) 
        REFERENCES products (product_id) ON DELETE CASCADE,
    CONSTRAINT FK_reviews_users FOREIGN KEY (user_id) 
        REFERENCES users (user_id) ON DELETE CASCADE
);

CREATE INDEX IX_reviews_product_id ON reviews(product_id);
CREATE INDEX IX_reviews_user_id ON reviews(user_id);
CREATE INDEX IX_products_rating ON products(rating);