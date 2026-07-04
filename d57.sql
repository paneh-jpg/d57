CREATE TABLE customer (
    id BIGSERIAL PRIMARY KEY,
    name TEXT,

    created_at TIMESTAMPTZ DEFAULT now(),
    created_by BIGINT,

    updated_at TIMESTAMPTZ,
    updated_by BIGINT,

    deleted_at TIMESTAMPTZ,
    deleted_by BIGINT,

    active BOOLEAN DEFAULT true
);

CREATE TABLE orders (
    id BIGSERIAL PRIMARY KEY,

    customer_id BIGINT,
    status TEXT,
    total_amount NUMERIC,

    created_at TIMESTAMPTZ DEFAULT now(),
    created_by BIGINT,

    updated_at TIMESTAMPTZ,
    updated_by BIGINT,

    deleted_at TIMESTAMPTZ,
    deleted_by BIGINT,

    active BOOLEAN DEFAULT true
);

CREATE TABLE order_item (
    id BIGSERIAL PRIMARY KEY,

    order_id BIGINT,
    product_name TEXT,
    quantity INT,
    price NUMERIC,

    created_at TIMESTAMPTZ DEFAULT now(),
    created_by BIGINT,

    updated_at TIMESTAMPTZ,
    updated_by BIGINT,

    deleted_at TIMESTAMPTZ,
    deleted_by BIGINT,

    active BOOLEAN DEFAULT true
);

TRUNCATE TABLE order_item, orders, customer RESTART IDENTITY;

select * from customer;
select * from orders;
select * from order_item;

-- 1
select 
    customer.id as customer_id,
    customer.name,
    count(orders.id) as total_orders
from customer
left join orders 
    on customer.id = orders.customer_id
    and orders.active = true 
where customer.active = true      
group by customer.id, customer.name;

-- 2
select 
    customer.id as customer_id,
    customer.name      
from customer
left join orders
    on customer.id = orders.customer_id
where orders.id is null; 

-- 3
select 
    customer.id as customer_id,
    customer.name,
    count(orders.id) as total_orders,
    SUM(orders.total_amount) as total_amount
from customer
left join orders 
    on customer.id = orders.customer_id
where customer.active = true      
group by 
    customer.id, 
    customer.name
order by 
    customer.id;

-- 4
select
    customer.name,
    json_agg(
        json_build_object(
            'id', orders.id,
            'status', orders.status,
            'amount', orders.total_amount
        )
    ) as orders
from customer
left join orders
    on customer.id = orders.customer_id
group by customer.id, customer.name
order by customer.id;

-- 5
select 
    orders.id,
    json_agg(
        json_build_object(
            'product', order_item.product_name,
            'qty', order_item.quantity,
            'price', order_item.price
        )
    ) as items
from orders
left join order_item
    on orders.id = order_item.order_id
group by orders.id
order by orders.id;
 
-- 6: đề bài giống bài 3

-- 7: top 3
select 
    customer.id as customer_id,
    customer.name,
    count(orders.id) as total_orders,
    SUM(orders.total_amount) as total_amount
from customer
left join orders 
    on customer.id = orders.customer_id
where customer.active = true      
group by 
    customer.id, 
    customer.name
order by 
    customer.id
LIMIT 3;

-- 7: desc
select 
    customer.id as customer_id,
    customer.name,
    count(orders.id) as total_orders,
    SUM(orders.total_amount) as total_amount
from customer
left join orders 
    on customer.id = orders.customer_id
where customer.active = true      
group by 
    customer.id, 
    customer.name
order by 
    total_amount desc nulls last;

-- 8
select
    json_build_object(
        'customer', json_build_object(
            'id', customer.id,
            'name', customer.name
        ),
        'statistics', json_build_object(
            'total_orders', count(orders.id),
            'total_amount', coalesce(SUM(orders.total_amount), 0)
        ),
        'orders', coalesce(
            json_agg(
                json_build_object(
                    'id', orders.id,
                    'amount', orders.total_amount
                )
            ) filter (where orders.id is not null),
            '[]'::json
        )
    ) as response
from customer
left join orders
    on customer.id = orders.customer_id
where customer.active = true
group by
    customer.id,
    customer.name
order by
    customer.id;


-- 9
SELECT
    customer.id,
    customer.name,
    COALESCE(SUM(order_item.quantity), 0) AS total_products
FROM customer 
LEFT JOIN orders 
    ON customer.id = orders.customer_id
LEFT JOIN order_item 
    ON orders.id = order_item.order_id
GROUP BY
    customer.id,
    customer.name
order by 
    customer.id;;