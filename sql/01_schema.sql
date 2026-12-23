-- Shoe Store Chain: operational schema (PostgreSQL 16)
-- Generated from DBSchema (physical model, script SQL_Editor_004); do not edit by hand.
-- btree_gist is required later by the exclusion constraints (see 02_constraints.sql, pending).
CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE SCHEMA IF NOT EXISTS shoe_store_chain;

CREATE  TABLE shoe_store_chain.branch ( 
	branch_id            integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	name                 varchar(100)  NOT NULL  ,
	address              varchar(100)  NOT NULL  ,
	phone                varchar(100)  NOT NULL  ,
	opening_date         date  NOT NULL  ,
	closing_date         date    ,
	CONSTRAINT pk_branch PRIMARY KEY ( branch_id )
 ) ;

CREATE  TABLE shoe_store_chain.customer ( 
	customer_id          integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	first_name           varchar(100)  NOT NULL  ,
	last_name            varchar(100)  NOT NULL  ,
	national_id          varchar(100)  NOT NULL  ,
	email                varchar  NOT NULL  ,
	phone                varchar(100)  NOT NULL  ,
	created_at           timestamptz  NOT NULL  ,
	deactivated_at       timestamptz    ,
	CONSTRAINT pk_customer PRIMARY KEY ( customer_id )
 ) ;

CREATE  TABLE shoe_store_chain.employee ( 
	employee_id          integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	first_name           varchar(100)  NOT NULL  ,
	last_name            varchar(100)  NOT NULL  ,
	national_id          varchar(100)  NOT NULL  ,
	date_of_birth        date  NOT NULL  ,
	created_at           timestamptz  NOT NULL  ,
	deactivated_at       timestamptz    ,
	CONSTRAINT pk_employee PRIMARY KEY ( employee_id )
 ) ;

CREATE  TABLE shoe_store_chain.payment_method ( 
	payment_method_id    integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	name                 varchar(100)  NOT NULL  ,
	created_at           timestamptz  NOT NULL  ,
	deactivated_at       timestamptz    ,
	CONSTRAINT pk_payment_method PRIMARY KEY ( payment_method_id )
 ) ;

CREATE  TABLE shoe_store_chain.product ( 
	product_id           integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	product_name         varchar(100)  NOT NULL  ,
	brand                varchar(100)  NOT NULL  ,
	category             varchar(100)  NOT NULL  ,
	season               varchar(100)  NOT NULL  ,
	created_at           timestamptz  NOT NULL  ,
	discontinued_at      timestamptz    ,
	CONSTRAINT pk_product PRIMARY KEY ( product_id )
 ) ;

CREATE  TABLE shoe_store_chain.product_model ( 
	model_id             integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	product_id           integer  NOT NULL  ,
	"size"               varchar  NOT NULL  ,
	color                varchar(100)  NOT NULL  ,
	sku                  varchar(100)  NOT NULL  ,
	created_at           timestamptz  NOT NULL  ,
	discontinued_at      timestamptz    ,
	CONSTRAINT pk_product_model PRIMARY KEY ( model_id )
 ) ;

CREATE UNIQUE INDEX unq_product_model ON shoe_store_chain.product_model ( sku ) ;

CREATE  TABLE shoe_store_chain.price_history ( 
	price_id             integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	model_id             integer  NOT NULL  ,
	price                numeric(10,2)  NOT NULL  ,
	valid_from           date  NOT NULL  ,
	valid_to             date    ,
	CONSTRAINT pk_price_history PRIMARY KEY ( price_id )
 ) ;

CREATE  TABLE shoe_store_chain.product_model_x_branch ( 
	branch_id            integer  NOT NULL  ,
	model_id             integer  NOT NULL  ,
	quantity             integer  NOT NULL  ,
	updated_at           timestamptz  NOT NULL  ,
	CONSTRAINT pk_product_model_x_branch PRIMARY KEY ( branch_id, model_id )
 ) ;

CREATE  TABLE shoe_store_chain."role" ( 
	role_id              integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	role_description     varchar(100)  NOT NULL  ,
	created_at           timestamptz  NOT NULL  ,
	deactivated_at       timestamptz    ,
	CONSTRAINT pk_role PRIMARY KEY ( role_id )
 ) ;

CREATE  TABLE shoe_store_chain.employee_period ( 
	emp_period_id        integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	employee_id          integer  NOT NULL  ,
	branch_id            integer  NOT NULL  ,
	role_id              integer  NOT NULL  ,
	start_date           date  NOT NULL  ,
	end_date             date    ,
	CONSTRAINT pk_employee_period PRIMARY KEY ( emp_period_id )
 ) ;

CREATE  TABLE shoe_store_chain.sales_channel ( 
	channel_id           integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	name                 varchar(100)  NOT NULL  ,
	created_at           timestamptz  NOT NULL  ,
	deactivated_at       timestamptz    ,
	CONSTRAINT pk_sales_channel PRIMARY KEY ( channel_id )
 ) ;

CREATE  TABLE shoe_store_chain.receipt_header ( 
	receipt_id           integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	branch_id            integer  NOT NULL  ,
	emp_period_id        integer    ,
	customer_id          integer    ,
	channel_id           integer  NOT NULL  ,
	delivery_type        varchar    ,
	datetime             timestamptz  NOT NULL  ,
	status               varchar  NOT NULL  ,
	total                numeric(10,2)  NOT NULL  ,
	CONSTRAINT pk_receipt_header PRIMARY KEY ( receipt_id )
 ) ;

CREATE  TABLE shoe_store_chain.receipt_detail ( 
	detail_id            integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	receipt_id           integer  NOT NULL  ,
	model_id             integer  NOT NULL  ,
	quantity             integer  NOT NULL  ,
	unit_price           numeric(10,2)  NOT NULL  ,
	subtotal             numeric(10,2)  NOT NULL  ,
	CONSTRAINT pk_receipt_detail PRIMARY KEY ( detail_id )
 ) ;

CREATE  TABLE shoe_store_chain.receipt_payment ( 
	payment_id           integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	receipt_id           integer  NOT NULL  ,
	payment_method_id    integer  NOT NULL  ,
	amount               numeric(10,2)  NOT NULL  ,
	created_at           timestamptz  NOT NULL  ,
	CONSTRAINT pk_receipt_payment PRIMARY KEY ( payment_id )
 ) ;

CREATE  TABLE shoe_store_chain."return" ( 
	return_id            integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	receipt_id           integer  NOT NULL  ,
	"date"               date  NOT NULL  ,
	reason               varchar(100)  NOT NULL  ,
	status               varchar  NOT NULL  ,
	CONSTRAINT pk_return PRIMARY KEY ( return_id )
 ) ;

CREATE  TABLE shoe_store_chain.return_detail ( 
	return_detail_id     integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	detail_id            integer  NOT NULL  ,
	return_id            integer  NOT NULL  ,
	quantity_returned    integer  NOT NULL  ,
	CONSTRAINT pk_return_detail PRIMARY KEY ( return_detail_id )
 ) ;

CREATE  TABLE shoe_store_chain.shipment ( 
	shipment_id          integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	receipt_id           integer  NOT NULL  ,
	carrier              varchar(100)  NOT NULL  ,
	tracking_number      varchar(100)  NOT NULL  ,
	delivery_address     varchar(100)  NOT NULL  ,
	status               varchar  NOT NULL  ,
	shipped_at           timestamptz  NOT NULL  ,
	delivered_at         timestamptz    ,
	CONSTRAINT pk_shipment PRIMARY KEY ( shipment_id ),
	CONSTRAINT unq_shipment UNIQUE ( receipt_id ) 
 ) ;

CREATE  TABLE shoe_store_chain.stock_movement ( 
	movement_id          integer  NOT NULL GENERATED ALWAYS  AS IDENTITY ,
	branch_id            integer  NOT NULL  ,
	model_id             integer  NOT NULL  ,
	movement_type        varchar  NOT NULL  ,
	quantity             integer  NOT NULL  ,
	created_at           timestamptz  NOT NULL  ,
	CONSTRAINT pk_stock_movement PRIMARY KEY ( movement_id )
 ) ;

ALTER TABLE shoe_store_chain.employee_period ADD CONSTRAINT fk_employee_period_role FOREIGN KEY ( role_id ) REFERENCES shoe_store_chain."role"( role_id )   ;

ALTER TABLE shoe_store_chain.employee_period ADD CONSTRAINT fk_employee_period_branch FOREIGN KEY ( branch_id ) REFERENCES shoe_store_chain.branch( branch_id )   ;

ALTER TABLE shoe_store_chain.employee_period ADD CONSTRAINT fk_employee_period_employee FOREIGN KEY ( employee_id ) REFERENCES shoe_store_chain.employee( employee_id )   ;

ALTER TABLE shoe_store_chain.price_history ADD CONSTRAINT fk_price_history_product_model FOREIGN KEY ( model_id ) REFERENCES shoe_store_chain.product_model( model_id )   ;

ALTER TABLE shoe_store_chain.product_model ADD CONSTRAINT fk_product_model_product FOREIGN KEY ( product_id ) REFERENCES shoe_store_chain.product( product_id )   ;

ALTER TABLE shoe_store_chain.product_model_x_branch ADD CONSTRAINT fk_product_model_x_branch_branch FOREIGN KEY ( branch_id ) REFERENCES shoe_store_chain.branch( branch_id )   ;

ALTER TABLE shoe_store_chain.product_model_x_branch ADD CONSTRAINT fk_product_model_x_branch_product_model FOREIGN KEY ( model_id ) REFERENCES shoe_store_chain.product_model( model_id )   ;

ALTER TABLE shoe_store_chain.receipt_detail ADD CONSTRAINT fk_receipt_detail_receipt_header FOREIGN KEY ( receipt_id ) REFERENCES shoe_store_chain.receipt_header( receipt_id )   ;

ALTER TABLE shoe_store_chain.receipt_detail ADD CONSTRAINT fk_receipt_detail_product_model FOREIGN KEY ( model_id ) REFERENCES shoe_store_chain.product_model( model_id )   ;

ALTER TABLE shoe_store_chain.receipt_header ADD CONSTRAINT fk_receipt_header_branch FOREIGN KEY ( branch_id ) REFERENCES shoe_store_chain.branch( branch_id )   ;

ALTER TABLE shoe_store_chain.receipt_header ADD CONSTRAINT fk_receipt_header_employee_period FOREIGN KEY ( emp_period_id ) REFERENCES shoe_store_chain.employee_period( emp_period_id )   ;

ALTER TABLE shoe_store_chain.receipt_header ADD CONSTRAINT fk_receipt_header_customer FOREIGN KEY ( customer_id ) REFERENCES shoe_store_chain.customer( customer_id )   ;

ALTER TABLE shoe_store_chain.receipt_header ADD CONSTRAINT fk_receipt_header_sales_channel FOREIGN KEY ( channel_id ) REFERENCES shoe_store_chain.sales_channel( channel_id )   ;

ALTER TABLE shoe_store_chain.receipt_payment ADD CONSTRAINT fk_receipt_payment_receipt_header FOREIGN KEY ( receipt_id ) REFERENCES shoe_store_chain.receipt_header( receipt_id )   ;

ALTER TABLE shoe_store_chain.receipt_payment ADD CONSTRAINT fk_receipt_payment_payment_method FOREIGN KEY ( payment_method_id ) REFERENCES shoe_store_chain.payment_method( payment_method_id )   ;

ALTER TABLE shoe_store_chain."return" ADD CONSTRAINT fk_return_receipt_header FOREIGN KEY ( receipt_id ) REFERENCES shoe_store_chain.receipt_header( receipt_id )   ;

ALTER TABLE shoe_store_chain.return_detail ADD CONSTRAINT fk_return_detail_receipt_detail FOREIGN KEY ( detail_id ) REFERENCES shoe_store_chain.receipt_detail( detail_id )   ;

ALTER TABLE shoe_store_chain.return_detail ADD CONSTRAINT fk_return_detail_return FOREIGN KEY ( return_id ) REFERENCES shoe_store_chain."return"( return_id )   ;

ALTER TABLE shoe_store_chain.shipment ADD CONSTRAINT fk_shipment_receipt_header FOREIGN KEY ( receipt_id ) REFERENCES shoe_store_chain.receipt_header( receipt_id )   ;

ALTER TABLE shoe_store_chain.stock_movement ADD CONSTRAINT fk_stock_movement_product_model_x_branch FOREIGN KEY ( branch_id, model_id ) REFERENCES shoe_store_chain.product_model_x_branch( branch_id, model_id )   ;