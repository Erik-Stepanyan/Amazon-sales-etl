USE project;


--1․Ամենամեծ բացարձակ զեղչով 10 ապրանքների հիմնական տվյալները։ (շատ գումար է խնայվում)
SELECT TOP 10 
    product_id, 
    product_name, 
    category,
    actual_price, 
    discounted_price,
    (actual_price - discounted_price) AS discount_amount_value -- (գումար - զեղչվածի գումար)= խնայված գումար
FROM products
WHERE actual_price IS NOT NULL AND discounted_price IS NOT NULL
ORDER BY discount_amount_value DESC;



--2.  5 լավագույն  և 5 վատագույն կատեգորիաներ
    SELECT * 
    FROM (SELECT DISTINCT TOP(5) 
        p.category,
        COUNT(r.review_id) AS total_written_reviews,-- մեկնաբանությունների քանակ
        ROUND(AVG(CAST(p.rating AS FLOAT)), 2) AS average_rating, -- միջին ռեյտինգ
        SUM(p.rating_count) AS total_rating_votes -- գնահատողների քանակ
    FROM products AS p
    LEFT JOIN reviews r 
        ON p.product_id = r.product_id
    WHERE p.category IS NOT NULL 
      AND p.rating IS NOT NULL
    GROUP BY p.category
    HAVING COUNT(r.review_id) >= 5
    ORDER BY average_rating DESC) AS lav
    UNION ALL 
    SELECT *
    FROM ( SELECT DISTINCT TOP(5) 
        p.category,
        COUNT(r.review_id) AS total_written_reviews, -- մեկնաբանությունների քանակ
        ROUND(AVG(CAST(p.rating AS FLOAT)), 2) AS average_rating, -- միջին ռեյտինգ
        SUM(p.rating_count) AS total_rating_votes -- գնահատողների քանակ
    FROM products AS p
    LEFT JOIN reviews AS r 
        ON p.product_id = r.product_id
    WHERE p.category IS NOT NULL 
      AND p.rating IS NOT NULL
    GROUP BY p.category
    HAVING COUNT(r.review_id) >= 5
    ORDER BY average_rating ASC) AS vat;



--3․ Շատ զեղչերից օգտվողներ (հաճախորդներ որոնց անիմաստ է գովազդել չզեղչված ապրանք)
SELECT TOP (15)
    u.user_id,
    u.user_name,
    COUNT(r.review_id) AS total_deals_bought,            -- ինչքան ապրանք է գնահատել
    ROUND(AVG(CAST(p.discount_percentage AS FLOAT)), 2) AS avg_discount_pct, -- գնումների միջին զեղչ
    ROUND(AVG(CAST(p.actual_price AS FLOAT)), 2) AS avg_original_price,      -- ապրանքների միջին գին
    ROUND(AVG(CAST(p.discounted_price AS FLOAT)), 2) AS avg_paid_price       -- միջին առևտուրի արժեք
FROM users AS u
JOIN reviews AS r ON u.user_id = r.user_id
JOIN products AS p ON r.product_id = p.product_id
WHERE p.discount_percentage IS NOT NULL
GROUP BY u.user_id, u.user_name
HAVING AVG(p.discount_percentage) > 50.0 
ORDER BY avg_discount_pct DESC, total_deals_bought DESC;



--4. Արդյո՞ք երկար մեկնաբանություններ գրում են զայրացած հաճախորդները , որոնք դնում են ցածր գնահատական 

SELECT 
    CAST(ROUND(p.rating, 0) AS INT) AS rating_bucket,    -- գնահատականների կլորացում
    COUNT(r.review_id) AS total_reviews,                 -- մեկնաբանությունների քանակը
    AVG(LEN(r.review_content)) AS avg_review_length_chars -- մեկնաբանության միջին երկարություն
FROM reviews AS r
JOIN products AS p ON r.product_id = p.product_id
WHERE p.rating IS NOT NULL 
  AND r.review_content IS NOT NULL
  AND r.review_content NOT IN ('No Content', '')        -- դատարկներից խուսափելու համար
GROUP BY CAST(ROUND(p.rating, 0) AS INT)
ORDER BY rating_bucket ASC; 



--5. Հաճախորդների տեսակների բաժանում՝ ըստ թողած գնահատականների և մեկնաբանությունների
SELECT 
    u.user_id,
    u.user_name,
    COUNT(r.review_id) AS total_reviews_written,      -- հաճախորդի ուղարկած մեկանաբանությունների քանակ
    ROUND(AVG(p.rating), 2) AS avg_assigned_rating,    --  հաճախորդի տված գնահատականների միջինը
    
    --միջին գնահատականի հիման վրա բաժանում
    CASE 
        WHEN AVG(p.rating) >= 4.3 THEN 'Brand Advocate'
        WHEN AVG(p.rating) <= 3.5 THEN 'Serial Critic'
        ELSE 'Neutral Buyer'
    END AS user_behavior_segment
FROM users AS u
JOIN reviews AS r ON u.user_id = r.user_id
JOIN products AS p ON r.product_id = p.product_id
GROUP BY u.user_id, u.user_name
HAVING COUNT(r.review_id) >= 2 
ORDER BY total_reviews_written DESC;



--6. Արդյո՞ք զեղչի չափը կապ ունի ապրանքի որակի հետ։

WITH d AS (
    SELECT 
        product_id,
        rating,
        discount_percentage, 
        -- Բաժանում ըստ զեղչի չափի
        CASE 
            WHEN discount_percentage = 0 THEN '0%'
            WHEN discount_percentage > 0 AND discount_percentage <= 20 THEN '1% - 20%'
            WHEN discount_percentage > 20 AND discount_percentage <= 50 THEN '21% - 50%'
            WHEN discount_percentage > 50 AND discount_percentage <= 70 THEN '51% - 70%'
            WHEN discount_percentage > 70 THEN '70% +'
        END AS discount_range
    FROM products
    WHERE discount_percentage IS NOT NULL AND rating IS NOT NULL
)
SELECT 
    discount_range,
    COUNT(product_id) AS total_products,              -- ապրանքների քանակը կոնկրետ բաժնում
    ROUND(AVG(CAST(rating AS FLOAT)), 2) AS average_rating,           -- միջին գնահատական
    ROUND(AVG(CAST(discount_percentage AS FLOAT)), 2) AS avg_discount_in_bucket -- զեղչերի միջինը
FROM d
GROUP BY discount_range
ORDER BY MIN(discount_percentage) ASC;         
--Ստացվում է որ իրոք մեծ զեղչերով ապրանքների գնահատականը ցածր է համեմատաբար



--7. Մարքեթինգի հարկը (անվանումներում հատուկ բառերի ազդեցությունը գնի վրա)
WITH m AS (
    SELECT 
        product_id,
        category,
        actual_price,
        discount_percentage,
        -- Հատուկ (գրավիչ) բառերի առկայությունը
        CASE 
            WHEN product_name LIKE '%Pro%' 
              OR product_name LIKE '%Ultra%' 
              OR product_name LIKE '%Smart%' 
              OR product_name LIKE '%Premium%' 
              OR product_name LIKE '%Gaming%' THEN 'Marketing Buzzword (Pro/Ultra/Smart...)'
            ELSE 'Regular Product Name'
        END AS product_type
    FROM products
    WHERE actual_price IS NOT NULL AND category IS NOT NULL
)
SELECT  TOP(10)
    category,
    product_type,
    COUNT(product_id) AS total_products,                -- ապրանքների քանակ
    ROUND(AVG(CAST(actual_price AS FLOAT)), 2) AS avg_base_price,       -- միջին արժեք
    ROUND(AVG(CAST(discount_percentage AS FLOAT)), 2) AS avg_discount   -- միջին զեղչ այդ ապրանքների համար
FROM m
GROUP BY category, product_type
HAVING COUNT(product_id) >= 2
ORDER BY avg_base_price DESC;