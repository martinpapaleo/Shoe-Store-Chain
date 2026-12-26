ALTER TABLE shoe_store_chain.price_history
    ADD CONSTRAINT chk_price_history_price CHECK (price > 0);

-- valid_to is inclusive: the last day the price applies.

ALTER TABLE shoe_store_chain.price_history
    ADD CONSTRAINT chk_price_history_dates CHECK (valid_to >= valid_from);

ALTER TABLE shoe_store_chain.receipt_detail
    ADD CONSTRAINT chk_receipt_detail_quantity CHECK (quantity > 0);

ALTER TABLE shoe_store_chain.receipt_detail
    ADD CONSTRAINT chk_receipt_detail_unit_price CHECK (unit_price > 0);

ALTER TABLE shoe_store_chain.receipt_detail
    ADD CONSTRAINT chk_receipt_detail_subtotal CHECK (subtotal = quantity * unit_price);

ALTER TABLE shoe_store_chain.receipt_payment
    ADD CONSTRAINT chk_receipt_payment_amount CHECK (amount > 0);

ALTER TABLE shoe_store_chain.return_detail
    ADD CONSTRAINT chk_return_detail_quantity_returned CHECK (quantity_returned > 0);

ALTER TABLE shoe_store_chain.product_model_x_branch
    ADD CONSTRAINT chk_product_model_x_branch_quantity CHECK (quantity >= 0);

ALTER TABLE shoe_store_chain.receipt_header
    ADD CONSTRAINT chk_receipt_header_total CHECK (total > 0);

ALTER TABLE shoe_store_chain.stock_movement
    ADD CONSTRAINT chk_stock_movement_quantity CHECK (quantity > 0);

ALTER TABLE shoe_store_chain.stock_movement
    ADD CONSTRAINT chk_stock_movement_type
    CHECK (movement_type IN ('SALE', 'RESTOCK', 'RETURN', 'ADJUSTMENT_IN', 'ADJUSTMENT_OUT'));

ALTER TABLE shoe_store_chain.return
    ADD CONSTRAINT chk_return_status 
    CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'COMPLETED'));

ALTER TABLE shoe_store_chain.receipt_header
    ADD CONSTRAINT chk_receipt_header_status 
    CHECK (status IN ('PENDING', 'COMPLETED', 'CANCELLED'));

ALTER TABLE shoe_store_chain.shipment
    ADD CONSTRAINT chk_shipment_status
    CHECK (status IN ('BOOKED', 'IN_TRANSIT', 'DELIVERED', 'ON_HOLD', 'CANCELLED'));

ALTER TABLE shoe_store_chain.employee_period
    ADD CONSTRAINT chk_employee_period_dates CHECK (start_date <= end_date);

ALTER TABLE shoe_store_chain.branch
    ADD CONSTRAINT chk_branch_dates CHECK (opening_date <= closing_date);

ALTER TABLE shoe_store_chain.shipment
    ADD CONSTRAINT chk_shipment_dates CHECK (shipped_at <= delivered_at);

ALTER TABLE shoe_store_chain.receipt_header
    ADD CONSTRAINT chk_receipt_header_delivery_type CHECK (delivery_type IN ('PICKUP','SHIPPING'));

-- A model cannot have two prices on the same day.
ALTER TABLE shoe_store_chain.price_history
    ADD CONSTRAINT exc_price_history_overlap
    EXCLUDE USING gist (
        model_id WITH =,
        daterange(valid_from, valid_to, '[]') WITH &&
    );

ALTER TABLE shoe_store_chain.employee_period
    ADD CONSTRAINT exc_employee_period_overlap
    EXCLUDE USING gist (
        employee_id WITH =,
        daterange(start_date, end_date, '[]') WITH &&
    );

-- Names are compared ignoring case and surrounding spaces.
CREATE UNIQUE INDEX unq_payment_method_name
    ON shoe_store_chain.payment_method (LOWER(TRIM(name)));

CREATE UNIQUE INDEX unq_sales_channel_name
    ON shoe_store_chain.sales_channel (LOWER(TRIM(name)));

CREATE UNIQUE INDEX unq_role_role_description 
    ON shoe_store_chain.role (LOWER(TRIM(role_description)));

CREATE UNIQUE INDEX unq_branch_name 
    ON shoe_store_chain.branch (LOWER(TRIM(name)));

CREATE UNIQUE INDEX unq_product_model_variant
    ON shoe_store_chain.product_model (product_id, LOWER(TRIM(size)), LOWER(TRIM(color)));

CREATE UNIQUE INDEX unq_customer_email
    ON shoe_store_chain.customer (LOWER(TRIM(email)));

ALTER TABLE shoe_store_chain.customer
    ADD CONSTRAINT unq_customer_national_id UNIQUE (national_id);

ALTER TABLE shoe_store_chain.employee
    ADD CONSTRAINT unq_employee_national_id UNIQUE (national_id);