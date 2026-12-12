# ParaBloom - entity relationship diagram

```mermaid
erDiagram
    USERS ||--o{ ADDRESSES : "owns"
    USERS ||--o{ ORDERS : "places"
    USERS ||--o{ USER_WISHLIST : "saves"
    BRANDS ||--o{ PRODUCTS : "brands"
    CATEGORIES ||--o{ PRODUCTS : "groups"
    PRODUCTS ||--o{ USER_WISHLIST : "is saved in"
    PRODUCTS ||--o{ PRODUCT_NEEDS : "has"
    PRODUCTS ||--o{ PRODUCT_IMAGES : "shows"
    PRODUCTS ||--o{ PRODUCT_VARIANTS : "sells"
    PRODUCTS ||--o{ REVIEWS : "receives"
    PRODUCTS ||--o{ ORDER_ITEMS : "snapshot of"
    ORDERS ||--|{ ORDER_ITEMS : "contains"

    USERS {
        bigint id PK
        varchar name
        varchar email UK "lowercase"
        varchar phone
        varchar password_hash "BCrypt"
        varchar role "USER|ADMIN"
        boolean active
        int loyalty_points
        varchar loyalty_tier "BRONZE|SILVER|GOLD"
        varchar locale "fr_FR"
        varchar market "FR|GB"
    }
    ADDRESSES {
        bigint id PK
        bigint user_id FK
        varchar label "Maison|Bureau|Autre"
        varchar street
        varchar city
        varchar phone
        varchar postcode
        varchar country
    }
    BRANDS {
        bigint id PK
        varchar name UK
        varchar slug UK
        varchar logo_url
        text description
    }
    CATEGORIES {
        bigint id PK
        varchar name UK
        varchar slug UK
        varchar image_url
        text description
    }
    PRODUCTS {
        bigint id PK
        varchar name
        varchar brand
        bigint brand_id FK
        varchar category
        bigint category_id FK
        numeric price
        numeric old_price
        numeric rating
        int review_count
        int stock
        text description
        text description_en
        text ingredients
        text usage_advice
        text precautions
        varchar image_url
        numeric vat_rate
        int loyalty_points
        boolean featured
        boolean is_new
        varchar slug
    }
    PRODUCT_IMAGES {
        bigint id PK
        bigint product_id FK
        varchar url
        varchar alt
        int position
        varchar kind
    }
    PRODUCT_VARIANTS {
        bigint id PK
        bigint product_id FK
        varchar label "50 ml|100 ml"
        numeric price
        numeric old_price
        int stock
        varchar sku UK
    }
    PRODUCT_NEEDS {
        bigint product_id FK
        varchar need "Peau sèche|Anti-âge|Bio|Sans parabène"
    }
    BANNERS {
        bigint id PK
        varchar title
        varchar subtitle
        varchar image_url
        varchar link_type "none|search|category|brand"
        varchar link_value
        int position
        boolean active
    }
    PROMO_CODES {
        bigint id PK
        varchar code UK
        int discount_percent
        boolean active
    }
    ORDERS {
        bigint id PK
        varchar reference UK "PB-2026001"
        bigint user_id FK
        varchar customer_name
        varchar customer_email
        timestamptz created_at
        varchar status "RECEIVED|PREPARING|IN_DELIVERY|DELIVERED"
        boolean pickup
        varchar payment_method "CARD|WALLET|COD"
        numeric subtotal
        numeric discount
        numeric delivery
        numeric total
        varchar promo_code
        varchar shipping_label
        varchar shipping_street
        varchar shipping_city
        varchar shipping_phone
        numeric vat_amount
        numeric vat_rate
        varchar delivery_option "STANDARD|EXPRESS|PICKUP"
        numeric delivery_fee
        varchar pickup_point_id
        varchar pickup_point_name
        text order_notes
        int loyalty_points_earned
        int loyalty_points_redeemed
    }
    ORDER_ITEMS {
        bigint id PK
        bigint order_id FK
        bigint product_id "no FK, snapshot"
        bigint variant_id "no FK, snapshot"
        varchar variant_label
        varchar product_name
        varchar product_size
        int quantity
        numeric unit_price
    }
    REVIEWS {
        bigint id PK
        bigint product_id FK
        varchar author_name
        int stars "1..5"
        text content
        boolean verified
        timestamptz created_at
    }
    USER_WISHLIST {
        bigint user_id FK
        bigint product_id FK
    }
```

Indexes: `users(email)`, `addresses(user_id)`, `products(category)`,
`products(brand)`, `products(price)`, `products(brand_id)`,
`products(category_id)`, `product_images(product_id)`,
`product_variants(product_id)`, `orders(user_id)`, `orders(status)`,
`order_items(order_id)`, `reviews(product_id)`.

`order_items.product_id` and `order_items.variant_id` are intentionally not
foreign keys: order lines keep a historical snapshot even when a product or
variant is later removed.
