--
-- PostgreSQL database dump
--

\restrict 4QUV1azkHs8hPW8vg7Xw7YI31mhfqGWkvbBhnSw0O4eFl3wtMC7BeZu2GKkBOd3

-- Dumped from database version 16.12
-- Dumped by pg_dump version 16.11 (Ubuntu 16.11-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: prevent_asset_cycle(); Type: FUNCTION; Schema: public; Owner: rootUser
--

CREATE FUNCTION public.prevent_asset_cycle() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
        has_cycle BOOLEAN;
        BEGIN
        WITH RECURSIVE chain AS (SELECT id, parent_asset_id
                                 FROM asset
                                 WHERE id = NEW.parent_asset_id
                                 UNION ALL
                                 SELECT a.id, a.parent_asset_id
                                 FROM asset a
                                          JOIN chain c ON a.id = c.parent_asset_id)
        SELECT EXISTS (SELECT 1 FROM chain WHERE id = NEW.id)
        INTO has_cycle;

        IF
        has_cycle THEN
        RAISE EXCEPTION 'Circular reference detected for asset %', NEW.id;
        END IF;

        RETURN NEW;
        END;
$$;


ALTER FUNCTION public.prevent_asset_cycle() OWNER TO "rootUser";

--
-- Name: prevent_location_cycle(); Type: FUNCTION; Schema: public; Owner: rootUser
--

CREATE FUNCTION public.prevent_location_cycle() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
        has_cycle BOOLEAN;
        BEGIN
        WITH RECURSIVE chain AS (SELECT id, parent_location_id
                                 FROM location
                                 WHERE id = NEW.parent_location_id
                                 UNION ALL
                                 SELECT a.id, a.parent_location_id
                                 FROM location a
                                          JOIN chain c ON a.id = c.parent_location_id)
        SELECT EXISTS (SELECT 1 FROM chain WHERE id = NEW.id)
        INTO has_cycle;

        IF
        has_cycle THEN
        RAISE EXCEPTION 'Circular reference detected for location %', NEW.id;
        END IF;

        RETURN NEW;
        END;
$$;


ALTER FUNCTION public.prevent_location_cycle() OWNER TO "rootUser";

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: additional_cost; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.additional_cost (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    cost double precision NOT NULL,
    date timestamp without time zone,
    description text,
    include_to_total_cost boolean NOT NULL,
    category_id bigint,
    assigned_to_id bigint,
    work_order_id bigint NOT NULL,
    is_demo boolean NOT NULL
);


ALTER TABLE public.additional_cost OWNER TO "rootUser";

--
-- Name: asset; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.asset (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    acquisition_cost double precision,
    additional_infos text,
    archived boolean NOT NULL,
    area character varying(255),
    bar_code character varying(255),
    description text,
    in_service_date timestamp without time zone,
    model character varying(255),
    name character varying(255) NOT NULL,
    serial_number character varying(255),
    status integer,
    warranty_expiration_date timestamp without time zone,
    company_id bigint NOT NULL,
    category_id bigint,
    deprecation_id bigint,
    image_id bigint,
    location_id bigint,
    parent_asset_id bigint,
    primary_user_id bigint,
    nfc_id character varying(255),
    power character varying,
    manufacturer character varying,
    custom_id character varying(255),
    is_demo boolean NOT NULL
);


ALTER TABLE public.asset OWNER TO "rootUser";

--
-- Name: asset_category; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.asset_category (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    name character varying(255) NOT NULL,
    company_settings_id bigint NOT NULL,
    description text,
    is_demo boolean NOT NULL
);


ALTER TABLE public.asset_category OWNER TO "rootUser";

--
-- Name: asset_downtime; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.asset_downtime (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    duration bigint NOT NULL,
    starts_on timestamp without time zone,
    company_id bigint NOT NULL,
    asset_id bigint NOT NULL
);


ALTER TABLE public.asset_downtime OWNER TO "rootUser";

--
-- Name: checklist; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.checklist (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    category character varying(255),
    description text,
    name character varying(255) NOT NULL,
    company_settings_id bigint NOT NULL
);


ALTER TABLE public.checklist OWNER TO "rootUser";

--
-- Name: checklist_task_bases; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.checklist_task_bases (
    checklist_id bigint NOT NULL,
    task_bases_id bigint NOT NULL
);


ALTER TABLE public.checklist_task_bases OWNER TO "rootUser";

--
-- Name: company; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.company (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    address character varying(255),
    city character varying(255),
    email character varying(255),
    employees_count integer NOT NULL,
    name character varying(255),
    phone character varying(255),
    state character varying(255),
    website character varying(255),
    zip_code character varying(255),
    company_settings_id bigint,
    logo_id bigint,
    subscription_id bigint,
    demo boolean DEFAULT false
);


ALTER TABLE public.company OWNER TO "rootUser";

--
-- Name: company_settings; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.company_settings (
    id bigint NOT NULL,
    work_order_request_configuration_id bigint,
    company_id bigint,
    general_preferences_id bigint,
    work_order_configuration_id bigint,
    ui_configuration_id bigint
);


ALTER TABLE public.company_settings OWNER TO "rootUser";

--
-- Name: cost_category; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.cost_category (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    name character varying(255) NOT NULL,
    company_settings_id bigint NOT NULL,
    description text,
    is_demo boolean NOT NULL
);


ALTER TABLE public.cost_category OWNER TO "rootUser";

--
-- Name: currency; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.currency (
    id bigint NOT NULL,
    code character varying(255),
    name character varying(255) NOT NULL
);


ALTER TABLE public.currency OWNER TO "rootUser";

--
-- Name: custom_field; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.custom_field (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    value character varying(255) NOT NULL,
    vendor_id bigint NOT NULL
);


ALTER TABLE public.custom_field OWNER TO "rootUser";

--
-- Name: custom_sequence; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.custom_sequence (
    id bigint NOT NULL,
    company_id bigint NOT NULL,
    work_order_sequence bigint DEFAULT 1 NOT NULL,
    asset_sequence bigint DEFAULT 1 NOT NULL,
    preventive_maintenance_sequence bigint DEFAULT 1 NOT NULL,
    location_sequence bigint DEFAULT 1 NOT NULL,
    request_sequence bigint DEFAULT 1 NOT NULL
);


ALTER TABLE public.custom_sequence OWNER TO "rootUser";

--
-- Name: custom_sequence_id_seq; Type: SEQUENCE; Schema: public; Owner: rootUser
--

ALTER TABLE public.custom_sequence ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.custom_sequence_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: customer; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.customer (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    address character varying(255),
    email character varying(255),
    name character varying(255) NOT NULL,
    phone character varying(255),
    website character varying(255),
    billing_address character varying(255),
    billing_address2 character varying(255),
    billing_name character varying(255),
    customer_type character varying(255),
    description text,
    rate bigint NOT NULL,
    company_id bigint NOT NULL,
    billing_currency_id bigint,
    is_demo boolean NOT NULL
);


ALTER TABLE public.customer OWNER TO "rootUser";

--
-- Name: databasechangelog; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.databasechangelog (
    id character varying(255) NOT NULL,
    author character varying(255) NOT NULL,
    filename character varying(255) NOT NULL,
    dateexecuted timestamp without time zone NOT NULL,
    orderexecuted integer NOT NULL,
    exectype character varying(10) NOT NULL,
    md5sum character varying(35),
    description character varying(255),
    comments character varying(255),
    tag character varying(255),
    liquibase character varying(20),
    contexts character varying(255),
    labels character varying(255),
    deployment_id character varying(10)
);


ALTER TABLE public.databasechangelog OWNER TO "rootUser";

--
-- Name: databasechangeloglock; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.databasechangeloglock (
    id integer NOT NULL,
    locked boolean NOT NULL,
    lockgranted timestamp without time zone,
    lockedby character varying(255)
);


ALTER TABLE public.databasechangeloglock OWNER TO "rootUser";

--
-- Name: deprecation; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.deprecation (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    current_value bigint NOT NULL,
    purchase_date timestamp without time zone,
    purchase_price bigint NOT NULL,
    rate integer NOT NULL,
    residual_value character varying(255),
    usefullife character varying(255),
    company_id bigint NOT NULL
);


ALTER TABLE public.deprecation OWNER TO "rootUser";

--
-- Name: field_configuration; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.field_configuration (
    id bigint NOT NULL,
    field_name character varying(255) NOT NULL,
    field_type integer,
    work_order_configuration_id bigint,
    work_order_request_configuration_id bigint
);


ALTER TABLE public.field_configuration OWNER TO "rootUser";

--
-- Name: file; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.file (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    name character varying(255) NOT NULL,
    type integer,
    path text NOT NULL,
    company_id bigint NOT NULL,
    task_id bigint,
    hidden boolean NOT NULL
);


ALTER TABLE public.file OWNER TO "rootUser";

--
-- Name: floor_plan; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.floor_plan (
    id bigint NOT NULL,
    area bigint NOT NULL,
    name character varying(255) NOT NULL,
    image_id bigint,
    location_id bigint NOT NULL
);


ALTER TABLE public.floor_plan OWNER TO "rootUser";

--
-- Name: general_preferences; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.general_preferences (
    id bigint NOT NULL,
    ask_feed_back_onwoclosed boolean NOT NULL,
    auto_assign_requests boolean NOT NULL,
    auto_assign_work_orders boolean NOT NULL,
    business_type integer,
    date_format integer,
    disable_closed_work_orders_notif boolean NOT NULL,
    labor_cost_in_total_cost boolean NOT NULL,
    language integer,
    time_zone character varying(255),
    wo_update_for_requesters boolean NOT NULL,
    company_settings_id bigint,
    currency_id bigint,
    simplified_work_order boolean DEFAULT false NOT NULL,
    days_before_prev_maint_notification integer DEFAULT 1 NOT NULL
);


ALTER TABLE public.general_preferences OWNER TO "rootUser";

--
-- Name: hibernate_sequence; Type: SEQUENCE; Schema: public; Owner: rootUser
--

CREATE SEQUENCE public.hibernate_sequence
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.hibernate_sequence OWNER TO "rootUser";

--
-- Name: labor; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.labor (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    duration bigint NOT NULL,
    hourly_rate bigint NOT NULL,
    include_to_total_time boolean NOT NULL,
    logged boolean NOT NULL,
    started_at timestamp without time zone,
    status integer,
    company_id bigint NOT NULL,
    assigned_to_id bigint,
    time_category_id bigint,
    work_order_id bigint NOT NULL,
    is_demo boolean NOT NULL
);


ALTER TABLE public.labor OWNER TO "rootUser";

--
-- Name: location; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.location (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    address character varying(255),
    latitude double precision,
    longitude double precision,
    name character varying(255) NOT NULL,
    company_id bigint NOT NULL,
    image_id bigint,
    parent_location_id bigint,
    custom_id character varying(255),
    is_demo boolean NOT NULL
);


ALTER TABLE public.location OWNER TO "rootUser";

--
-- Name: meter; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.meter (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    name character varying(255) NOT NULL,
    unit character varying(255),
    update_frequency integer NOT NULL,
    company_id bigint NOT NULL,
    asset_id bigint NOT NULL,
    image_id bigint,
    location_id bigint,
    meter_category_id bigint,
    is_demo boolean NOT NULL
);


ALTER TABLE public.meter OWNER TO "rootUser";

--
-- Name: meter_category; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.meter_category (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    name character varying(255) NOT NULL,
    company_settings_id bigint NOT NULL,
    description text,
    is_demo boolean NOT NULL
);


ALTER TABLE public.meter_category OWNER TO "rootUser";

--
-- Name: multi_parts; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.multi_parts (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    name character varying(255) NOT NULL,
    company_id bigint NOT NULL
);


ALTER TABLE public.multi_parts OWNER TO "rootUser";

--
-- Name: notification; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.notification (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    message character varying(255) NOT NULL,
    notification_type integer,
    resource_id bigint,
    seen boolean NOT NULL,
    user_id bigint
);


ALTER TABLE public.notification OWNER TO "rootUser";

--
-- Name: own_user; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.own_user (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    email character varying(255) NOT NULL,
    enabled boolean NOT NULL,
    first_name character varying(255) NOT NULL,
    job_title character varying(255),
    last_name character varying(255) NOT NULL,
    owns_company boolean NOT NULL,
    password character varying(255) NOT NULL,
    phone character varying(255),
    rate bigint NOT NULL,
    username character varying(255) NOT NULL,
    company_id bigint,
    image_id bigint,
    location_id bigint,
    role_id bigint NOT NULL,
    user_settings_id bigint,
    enabled_in_subscription boolean NOT NULL,
    last_login timestamp without time zone,
    created_via_sso boolean DEFAULT false NOT NULL,
    sso_provider character varying(255),
    sso_provider_id character varying(255),
    gclid character varying,
    utm_source character varying(255),
    utm_medium character varying(255),
    utm_campaign character varying(255),
    utm_term character varying(255),
    utm_content character varying(255),
    fbclid character varying(255),
    referrer text
);


ALTER TABLE public.own_user OWNER TO "rootUser";

--
-- Name: own_user_preventive_maintenances; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.own_user_preventive_maintenances (
    own_user_id bigint NOT NULL,
    preventive_maintenances_id bigint NOT NULL
);


ALTER TABLE public.own_user_preventive_maintenances OWNER TO "rootUser";

--
-- Name: own_user_work_orders; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.own_user_work_orders (
    own_user_id bigint NOT NULL,
    work_orders_id bigint NOT NULL
);


ALTER TABLE public.own_user_work_orders OWNER TO "rootUser";

--
-- Name: part; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.part (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    additional_infos text,
    area character varying(255),
    barcode character varying(255),
    category_id bigint,
    cost double precision NOT NULL,
    description text,
    min_quantity double precision NOT NULL,
    name character varying(255) NOT NULL,
    non_stock boolean NOT NULL,
    quantity double precision NOT NULL,
    company_id bigint NOT NULL,
    image_id bigint,
    unit character varying,
    is_demo boolean NOT NULL
);


ALTER TABLE public.part OWNER TO "rootUser";

--
-- Name: part_category; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.part_category (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    name character varying(255) NOT NULL,
    company_settings_id bigint NOT NULL,
    description text,
    is_demo boolean NOT NULL
);


ALTER TABLE public.part_category OWNER TO "rootUser";

--
-- Name: part_consumption; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.part_consumption (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    quantity double precision NOT NULL,
    company_id bigint NOT NULL,
    part_id bigint NOT NULL,
    work_order_id bigint
);


ALTER TABLE public.part_consumption OWNER TO "rootUser";

--
-- Name: part_preventive_maintenances; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.part_preventive_maintenances (
    part_id bigint NOT NULL,
    preventive_maintenances_id bigint NOT NULL
);


ALTER TABLE public.part_preventive_maintenances OWNER TO "rootUser";

--
-- Name: part_quantity; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.part_quantity (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    quantity double precision NOT NULL,
    company_id bigint NOT NULL,
    part_id bigint NOT NULL,
    purchase_order_id bigint,
    work_order_id bigint,
    is_demo boolean NOT NULL
);


ALTER TABLE public.part_quantity OWNER TO "rootUser";

--
-- Name: preventive_maintenance; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.preventive_maintenance (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    description text,
    due_date timestamp without time zone,
    estimated_duration double precision NOT NULL,
    priority integer,
    required_signature boolean NOT NULL,
    title character varying(255) NOT NULL,
    name character varying(255),
    company_id bigint NOT NULL,
    asset_id bigint,
    category_id bigint,
    image_id bigint,
    location_id bigint,
    primary_user_id bigint,
    team_id bigint,
    schedule_id bigint,
    estimated_start_date timestamp without time zone,
    custom_id character varying(255),
    is_demo boolean NOT NULL
);


ALTER TABLE public.preventive_maintenance OWNER TO "rootUser";

--
-- Name: preventive_maintenance_assigned_to; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.preventive_maintenance_assigned_to (
    preventive_maintenance_id bigint NOT NULL,
    assigned_to_id bigint NOT NULL
);


ALTER TABLE public.preventive_maintenance_assigned_to OWNER TO "rootUser";

--
-- Name: preventive_maintenance_customers; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.preventive_maintenance_customers (
    preventive_maintenance_id bigint NOT NULL,
    customers_id bigint NOT NULL
);


ALTER TABLE public.preventive_maintenance_customers OWNER TO "rootUser";

--
-- Name: preventive_maintenance_files; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.preventive_maintenance_files (
    preventive_maintenance_id bigint NOT NULL,
    files_id bigint NOT NULL
);


ALTER TABLE public.preventive_maintenance_files OWNER TO "rootUser";

--
-- Name: purchase_order; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.purchase_order (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    additional_info_date timestamp without time zone,
    additional_info_notes character varying(255),
    additional_info_requisitioned_name character varying(255),
    additional_info_shipping_order_category character varying(255),
    additional_info_term character varying(255),
    name character varying(255) NOT NULL,
    shipping_additional_detail character varying(255),
    shipping_address character varying(255),
    shipping_city character varying(255),
    shipping_company_name character varying(255),
    shipping_due_date timestamp without time zone,
    shipping_fax character varying(255),
    shipping_phone character varying(255),
    shipping_ship_to_name character varying(255),
    shipping_state character varying(255),
    shipping_zip_code character varying(255),
    status integer,
    company_id bigint NOT NULL,
    category_id bigint,
    vendor_id bigint,
    is_demo boolean NOT NULL
);


ALTER TABLE public.purchase_order OWNER TO "rootUser";

--
-- Name: purchase_order_category; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.purchase_order_category (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    name character varying(255) NOT NULL,
    company_settings_id bigint NOT NULL,
    description text,
    is_demo boolean NOT NULL
);


ALTER TABLE public.purchase_order_category OWNER TO "rootUser";

--
-- Name: push_notification_token; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.push_notification_token (
    id bigint NOT NULL,
    token character varying(255),
    user_id bigint NOT NULL
);


ALTER TABLE public.push_notification_token OWNER TO "rootUser";

--
-- Name: push_notification_token_id_seq; Type: SEQUENCE; Schema: public; Owner: rootUser
--

ALTER TABLE public.push_notification_token ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.push_notification_token_id_seq
    START WITH 11
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: reading; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.reading (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    value double precision NOT NULL,
    meter_id bigint NOT NULL
);


ALTER TABLE public.reading OWNER TO "rootUser";

--
-- Name: relation; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.relation (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    relation_type integer NOT NULL,
    company_id bigint NOT NULL,
    child_id bigint NOT NULL,
    parent_id bigint NOT NULL
);


ALTER TABLE public.relation OWNER TO "rootUser";

--
-- Name: request; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.request (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    description text,
    due_date timestamp without time zone,
    estimated_duration double precision NOT NULL,
    priority integer,
    required_signature boolean NOT NULL,
    title character varying(255) NOT NULL,
    cancelled boolean NOT NULL,
    company_id bigint NOT NULL,
    asset_id bigint,
    category_id bigint,
    image_id bigint,
    location_id bigint,
    primary_user_id bigint,
    team_id bigint,
    work_order_id bigint,
    cancellation_reason text,
    estimated_start_date timestamp without time zone,
    audio_description_id bigint,
    custom_id character varying(255),
    is_demo boolean NOT NULL
);


ALTER TABLE public.request OWNER TO "rootUser";

--
-- Name: request_assigned_to; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.request_assigned_to (
    request_id bigint NOT NULL,
    assigned_to_id bigint NOT NULL
);


ALTER TABLE public.request_assigned_to OWNER TO "rootUser";

--
-- Name: request_customers; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.request_customers (
    request_id bigint NOT NULL,
    customers_id bigint NOT NULL
);


ALTER TABLE public.request_customers OWNER TO "rootUser";

--
-- Name: request_files; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.request_files (
    request_id bigint NOT NULL,
    files_id bigint NOT NULL
);


ALTER TABLE public.request_files OWNER TO "rootUser";

--
-- Name: revinfo; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.revinfo (
    rev integer NOT NULL,
    revtstmp bigint NOT NULL,
    user_id bigint
);


ALTER TABLE public.revinfo OWNER TO "rootUser";

--
-- Name: revinfo_revision_id_seq; Type: SEQUENCE; Schema: public; Owner: rootUser
--

ALTER TABLE public.revinfo ALTER COLUMN rev ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.revinfo_revision_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: role; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.role (
    id bigint NOT NULL,
    code integer,
    description text,
    external_id character varying(255),
    name character varying(255) NOT NULL,
    paid boolean NOT NULL,
    role_type integer NOT NULL,
    company_settings_id bigint
);


ALTER TABLE public.role OWNER TO "rootUser";

--
-- Name: role_create_permissions; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.role_create_permissions (
    role_id bigint NOT NULL,
    create_permissions integer
);


ALTER TABLE public.role_create_permissions OWNER TO "rootUser";

--
-- Name: role_delete_other_permissions; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.role_delete_other_permissions (
    role_id bigint NOT NULL,
    delete_other_permissions integer
);


ALTER TABLE public.role_delete_other_permissions OWNER TO "rootUser";

--
-- Name: role_edit_other_permissions; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.role_edit_other_permissions (
    role_id bigint NOT NULL,
    edit_other_permissions integer
);


ALTER TABLE public.role_edit_other_permissions OWNER TO "rootUser";

--
-- Name: role_view_other_permissions; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.role_view_other_permissions (
    role_id bigint NOT NULL,
    view_other_permissions integer
);


ALTER TABLE public.role_view_other_permissions OWNER TO "rootUser";

--
-- Name: role_view_permissions; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.role_view_permissions (
    role_id bigint NOT NULL,
    view_permissions integer
);


ALTER TABLE public.role_view_permissions OWNER TO "rootUser";

--
-- Name: schedule; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.schedule (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    disabled boolean NOT NULL,
    ends_on timestamp without time zone,
    frequency integer NOT NULL,
    starts_on timestamp without time zone NOT NULL,
    preventive_maintenance_id bigint,
    due_date_delay integer,
    recurrence_type character varying(255) NOT NULL,
    recurrence_based_on character varying(255) NOT NULL,
    is_demo boolean NOT NULL
);


ALTER TABLE public.schedule OWNER TO "rootUser";

--
-- Name: schedule_days_of_week; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.schedule_days_of_week (
    schedule_id bigint NOT NULL,
    days_of_week integer
);


ALTER TABLE public.schedule_days_of_week OWNER TO "rootUser";

--
-- Name: subscription; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.subscription (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    activated boolean NOT NULL,
    cancelled boolean NOT NULL,
    ends_on timestamp without time zone,
    fast_spring_id character varying(255),
    monthly boolean NOT NULL,
    starts_on timestamp without time zone,
    users_count integer NOT NULL,
    subscription_plan_id bigint NOT NULL,
    downgrade_needed boolean NOT NULL,
    upgrade_needed boolean NOT NULL
);


ALTER TABLE public.subscription OWNER TO "rootUser";

--
-- Name: subscription_change_request; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.subscription_change_request (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    code character varying(255) NOT NULL,
    monthly boolean NOT NULL,
    company_id bigint NOT NULL,
    users_count integer DEFAULT 3 NOT NULL
);


ALTER TABLE public.subscription_change_request OWNER TO "rootUser";

--
-- Name: subscription_plan; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.subscription_plan (
    id bigint NOT NULL,
    code character varying(255),
    monthly_cost_per_user double precision NOT NULL,
    name character varying(255) NOT NULL,
    yearly_cost_per_user double precision NOT NULL
);


ALTER TABLE public.subscription_plan OWNER TO "rootUser";

--
-- Name: subscription_plan_features; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.subscription_plan_features (
    subscription_plan_id bigint NOT NULL,
    features integer
);


ALTER TABLE public.subscription_plan_features OWNER TO "rootUser";

--
-- Name: super_account_relation; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.super_account_relation (
    id bigint NOT NULL,
    super_user_id bigint NOT NULL,
    child_user_id bigint NOT NULL
);


ALTER TABLE public.super_account_relation OWNER TO "rootUser";

--
-- Name: t_asset_customer_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_asset_customer_associations (
    id_customer bigint NOT NULL,
    id_asset bigint NOT NULL
);


ALTER TABLE public.t_asset_customer_associations OWNER TO "rootUser";

--
-- Name: t_asset_file_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_asset_file_associations (
    id_asset bigint NOT NULL,
    id_file bigint NOT NULL
);


ALTER TABLE public.t_asset_file_associations OWNER TO "rootUser";

--
-- Name: t_asset_part_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_asset_part_associations (
    id_part bigint NOT NULL,
    id_asset bigint NOT NULL
);


ALTER TABLE public.t_asset_part_associations OWNER TO "rootUser";

--
-- Name: t_asset_team_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_asset_team_associations (
    id_asset bigint NOT NULL,
    id_team bigint NOT NULL
);


ALTER TABLE public.t_asset_team_associations OWNER TO "rootUser";

--
-- Name: t_asset_user_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_asset_user_associations (
    id_user bigint NOT NULL,
    id_asset bigint NOT NULL
);


ALTER TABLE public.t_asset_user_associations OWNER TO "rootUser";

--
-- Name: t_asset_vendor_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_asset_vendor_associations (
    id_vendor bigint NOT NULL,
    id_asset bigint NOT NULL
);


ALTER TABLE public.t_asset_vendor_associations OWNER TO "rootUser";

--
-- Name: t_location_customer_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_location_customer_associations (
    id_location bigint NOT NULL,
    id_customer bigint NOT NULL
);


ALTER TABLE public.t_location_customer_associations OWNER TO "rootUser";

--
-- Name: t_location_file_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_location_file_associations (
    id_location bigint NOT NULL,
    id_file bigint NOT NULL
);


ALTER TABLE public.t_location_file_associations OWNER TO "rootUser";

--
-- Name: t_location_team_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_location_team_associations (
    id_location bigint NOT NULL,
    id_team bigint NOT NULL
);


ALTER TABLE public.t_location_team_associations OWNER TO "rootUser";

--
-- Name: t_location_user_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_location_user_associations (
    id_location bigint NOT NULL,
    id_user bigint NOT NULL
);


ALTER TABLE public.t_location_user_associations OWNER TO "rootUser";

--
-- Name: t_location_vendor_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_location_vendor_associations (
    id_location bigint NOT NULL,
    id_vendor bigint NOT NULL
);


ALTER TABLE public.t_location_vendor_associations OWNER TO "rootUser";

--
-- Name: t_meter_user_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_meter_user_associations (
    id_meter bigint NOT NULL,
    id_user bigint NOT NULL
);


ALTER TABLE public.t_meter_user_associations OWNER TO "rootUser";

--
-- Name: t_multi_parts_part_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_multi_parts_part_associations (
    id_part bigint NOT NULL,
    id_multi_parts bigint NOT NULL
);


ALTER TABLE public.t_multi_parts_part_associations OWNER TO "rootUser";

--
-- Name: t_part_customer_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_part_customer_associations (
    id_part bigint NOT NULL,
    id_customer bigint NOT NULL
);


ALTER TABLE public.t_part_customer_associations OWNER TO "rootUser";

--
-- Name: t_part_file_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_part_file_associations (
    id_part bigint NOT NULL,
    id_file bigint NOT NULL
);


ALTER TABLE public.t_part_file_associations OWNER TO "rootUser";

--
-- Name: t_part_team_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_part_team_associations (
    id_part bigint NOT NULL,
    id_team bigint NOT NULL
);


ALTER TABLE public.t_part_team_associations OWNER TO "rootUser";

--
-- Name: t_part_user_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_part_user_associations (
    id_part bigint NOT NULL,
    id_user bigint NOT NULL
);


ALTER TABLE public.t_part_user_associations OWNER TO "rootUser";

--
-- Name: t_part_vendor_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_part_vendor_associations (
    id_part bigint NOT NULL,
    id_vendor bigint NOT NULL
);


ALTER TABLE public.t_part_vendor_associations OWNER TO "rootUser";

--
-- Name: t_request_file_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_request_file_associations (
    id_file bigint NOT NULL,
    id_request bigint NOT NULL
);


ALTER TABLE public.t_request_file_associations OWNER TO "rootUser";

--
-- Name: t_team_user_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_team_user_associations (
    id_user bigint NOT NULL,
    id_team bigint NOT NULL
);


ALTER TABLE public.t_team_user_associations OWNER TO "rootUser";

--
-- Name: t_work_order_file_associations; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.t_work_order_file_associations (
    id_file bigint NOT NULL,
    id_work_order bigint NOT NULL
);


ALTER TABLE public.t_work_order_file_associations OWNER TO "rootUser";

--
-- Name: task; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.task (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    notes character varying(255),
    value character varying(255),
    company_id bigint NOT NULL,
    task_base_id bigint NOT NULL,
    work_order_id bigint,
    preventive_maintenance_id bigint
);


ALTER TABLE public.task OWNER TO "rootUser";

--
-- Name: task_base; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.task_base (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    label character varying(255) NOT NULL,
    task_type integer,
    company_id bigint NOT NULL,
    asset_id bigint,
    meter_id bigint,
    user_id bigint
);


ALTER TABLE public.task_base OWNER TO "rootUser";

--
-- Name: task_option; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.task_option (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    label character varying(255),
    company_id bigint NOT NULL,
    task_base_id bigint
);


ALTER TABLE public.task_option OWNER TO "rootUser";

--
-- Name: team; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.team (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    description text,
    name character varying(255) NOT NULL,
    company_id bigint NOT NULL
);


ALTER TABLE public.team OWNER TO "rootUser";

--
-- Name: time_category; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.time_category (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    name character varying(255) NOT NULL,
    company_settings_id bigint NOT NULL,
    description text,
    is_demo boolean NOT NULL
);


ALTER TABLE public.time_category OWNER TO "rootUser";

--
-- Name: ui_configuration; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.ui_configuration (
    id bigint NOT NULL,
    requests boolean DEFAULT true NOT NULL,
    locations boolean DEFAULT true NOT NULL,
    meters boolean DEFAULT true NOT NULL,
    vendors_and_customers boolean DEFAULT true NOT NULL,
    company_settings_id bigint NOT NULL
);


ALTER TABLE public.ui_configuration OWNER TO "rootUser";

--
-- Name: ui_configuration_id_seq; Type: SEQUENCE; Schema: public; Owner: rootUser
--

ALTER TABLE public.ui_configuration ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.ui_configuration_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: user_invitation; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.user_invitation (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    email character varying(255) NOT NULL,
    role_id bigint NOT NULL
);


ALTER TABLE public.user_invitation OWNER TO "rootUser";

--
-- Name: user_settings; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.user_settings (
    id bigint NOT NULL,
    email_notified boolean NOT NULL,
    email_updates_for_purchase_orders boolean NOT NULL,
    email_updates_for_requests boolean NOT NULL,
    email_updates_for_work_orders boolean NOT NULL,
    stats_for_assigned_work_orders boolean NOT NULL
);


ALTER TABLE public.user_settings OWNER TO "rootUser";

--
-- Name: vendor; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.vendor (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    address character varying(255),
    email character varying(255),
    name character varying(255) NOT NULL,
    phone character varying(255),
    website character varying(255),
    company_name character varying(255) NOT NULL,
    description text,
    rate bigint NOT NULL,
    vendor_type character varying(255),
    company_id bigint NOT NULL,
    is_demo boolean NOT NULL
);


ALTER TABLE public.vendor OWNER TO "rootUser";

--
-- Name: verification_token; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.verification_token (
    id bigint NOT NULL,
    created_at timestamp without time zone,
    expiry_date timestamp without time zone,
    token character varying(255),
    user_id bigint NOT NULL,
    payload character varying
);


ALTER TABLE public.verification_token OWNER TO "rootUser";

--
-- Name: verification_token_id_seq; Type: SEQUENCE; Schema: public; Owner: rootUser
--

ALTER TABLE public.verification_token ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.verification_token_id_seq
    START WITH 67
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: work_order; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.work_order (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    description text,
    due_date timestamp without time zone,
    estimated_duration double precision NOT NULL,
    priority integer,
    required_signature boolean NOT NULL,
    title character varying(255) NOT NULL,
    archived boolean NOT NULL,
    completed_on timestamp without time zone,
    feedback character varying(255),
    status integer,
    company_id bigint NOT NULL,
    asset_id bigint,
    category_id bigint,
    image_id bigint,
    location_id bigint,
    primary_user_id bigint,
    team_id bigint,
    completed_by_id bigint,
    parent_preventive_maintenance_id bigint,
    parent_request_id bigint,
    signature_id bigint,
    first_time_to_react timestamp without time zone,
    estimated_start_date timestamp without time zone,
    custom_id character varying(255),
    signature text,
    is_demo boolean NOT NULL
);


ALTER TABLE public.work_order OWNER TO "rootUser";

--
-- Name: work_order_aud; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.work_order_aud (
    rev integer NOT NULL,
    revtype integer,
    due_date timestamp without time zone,
    priority integer,
    estimated_duration double precision,
    description text,
    title character varying(255),
    required_signature boolean,
    image_id bigint,
    category_id bigint,
    location_id bigint,
    team_id bigint,
    primary_user_id bigint,
    completed_by_id bigint,
    completed_on timestamp without time zone,
    status integer,
    signature_id bigint,
    archived boolean,
    parent_request_id bigint,
    feedback character varying(255),
    parent_preventive_maintenance_id bigint,
    due_date_mod boolean,
    priority_mod boolean,
    estimated_duration_mod boolean,
    description_mod boolean,
    title_mod boolean,
    required_signature_mod boolean,
    image_mod boolean,
    category_mod boolean,
    location_mod boolean,
    team_mod boolean,
    primary_user_mod boolean,
    completed_by_mod boolean,
    completed_on_mod boolean,
    status_mod boolean,
    signature_mod boolean,
    archived_mod boolean,
    parent_request_mod boolean,
    feedback_mod boolean,
    parent_preventive_maintenance_mod boolean,
    asset_id bigint,
    asset_mod boolean,
    id bigint NOT NULL,
    estimated_start_date timestamp without time zone,
    estimated_start_date_mod boolean,
    custom_id character varying(255),
    custom_id_mod boolean DEFAULT false,
    signature text,
    is_demo boolean,
    is_demo_mod boolean
);


ALTER TABLE public.work_order_aud OWNER TO "rootUser";

--
-- Name: work_order_AUD_rev_seq; Type: SEQUENCE; Schema: public; Owner: rootUser
--

ALTER TABLE public.work_order_aud ALTER COLUMN rev ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public."work_order_AUD_rev_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: work_order_assigned_to; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.work_order_assigned_to (
    work_order_id bigint NOT NULL,
    assigned_to_id bigint NOT NULL
);


ALTER TABLE public.work_order_assigned_to OWNER TO "rootUser";

--
-- Name: work_order_category; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.work_order_category (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    name character varying(255) NOT NULL,
    company_settings_id bigint NOT NULL,
    description text,
    is_demo boolean NOT NULL
);


ALTER TABLE public.work_order_category OWNER TO "rootUser";

--
-- Name: work_order_configuration; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.work_order_configuration (
    id bigint NOT NULL,
    company_settings_id bigint
);


ALTER TABLE public.work_order_configuration OWNER TO "rootUser";

--
-- Name: work_order_customers; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.work_order_customers (
    work_order_id bigint NOT NULL,
    customers_id bigint NOT NULL
);


ALTER TABLE public.work_order_customers OWNER TO "rootUser";

--
-- Name: work_order_files; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.work_order_files (
    work_order_id bigint NOT NULL,
    files_id bigint NOT NULL
);


ALTER TABLE public.work_order_files OWNER TO "rootUser";

--
-- Name: work_order_history; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.work_order_history (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    name character varying(255) NOT NULL,
    user_id bigint NOT NULL,
    work_order_id bigint NOT NULL
);


ALTER TABLE public.work_order_history OWNER TO "rootUser";

--
-- Name: work_order_meter_trigger; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.work_order_meter_trigger (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    description text,
    due_date timestamp without time zone,
    estimated_duration double precision NOT NULL,
    priority integer,
    required_signature boolean NOT NULL,
    title character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    recurrent boolean NOT NULL,
    trigger_condition integer NOT NULL,
    value integer NOT NULL,
    wait_before integer NOT NULL,
    company_id bigint NOT NULL,
    asset_id bigint,
    category_id bigint,
    image_id bigint,
    location_id bigint,
    primary_user_id bigint,
    team_id bigint,
    meter_id bigint NOT NULL,
    estimated_start_date timestamp without time zone
);


ALTER TABLE public.work_order_meter_trigger OWNER TO "rootUser";

--
-- Name: work_order_meter_trigger_assigned_to; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.work_order_meter_trigger_assigned_to (
    work_order_meter_trigger_id bigint NOT NULL,
    assigned_to_id bigint NOT NULL
);


ALTER TABLE public.work_order_meter_trigger_assigned_to OWNER TO "rootUser";

--
-- Name: work_order_meter_trigger_customers; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.work_order_meter_trigger_customers (
    work_order_meter_trigger_id bigint NOT NULL,
    customers_id bigint NOT NULL
);


ALTER TABLE public.work_order_meter_trigger_customers OWNER TO "rootUser";

--
-- Name: work_order_meter_trigger_files; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.work_order_meter_trigger_files (
    work_order_meter_trigger_id bigint NOT NULL,
    files_id bigint NOT NULL
);


ALTER TABLE public.work_order_meter_trigger_files OWNER TO "rootUser";

--
-- Name: work_order_request_configuration; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.work_order_request_configuration (
    id bigint NOT NULL,
    company_settings_id bigint
);


ALTER TABLE public.work_order_request_configuration OWNER TO "rootUser";

--
-- Name: workflow; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.workflow (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    main_condition integer NOT NULL,
    company_id bigint NOT NULL,
    action_id bigint NOT NULL,
    title character varying(255) NOT NULL,
    enabled boolean NOT NULL
);


ALTER TABLE public.workflow OWNER TO "rootUser";

--
-- Name: workflow_action; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.workflow_action (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    priority integer,
    company_id bigint NOT NULL,
    asset_id bigint,
    checklist_id bigint,
    location_id bigint,
    team_id bigint,
    user_id bigint,
    asset_status integer,
    part_action integer,
    purchase_order_action integer,
    request_action integer,
    task_action integer,
    work_order_action integer,
    purchase_order_category_id bigint,
    vendor_id bigint,
    work_order_category_id bigint,
    number_value integer,
    value character varying(255)
);


ALTER TABLE public.workflow_action OWNER TO "rootUser";

--
-- Name: workflow_condition; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.workflow_condition (
    id bigint NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    created_time_end integer,
    created_time_start integer,
    priority integer,
    company_id bigint NOT NULL,
    asset_id bigint,
    location_id bigint,
    team_id bigint,
    user_id bigint,
    label character varying(255),
    number_value integer,
    part_condition integer,
    purchase_order_condition integer,
    purchase_order_status integer,
    request_condition integer,
    task_condition integer,
    value character varying(255),
    work_order_condition integer,
    work_order_status integer,
    part_id bigint,
    purchase_order_category_id bigint,
    vendor_id bigint,
    work_order_category_id bigint,
    end_date timestamp without time zone,
    start_date timestamp without time zone
);


ALTER TABLE public.workflow_condition OWNER TO "rootUser";

--
-- Name: workflow_secondary_conditions; Type: TABLE; Schema: public; Owner: rootUser
--

CREATE TABLE public.workflow_secondary_conditions (
    workflow_id bigint NOT NULL,
    secondary_conditions_id bigint NOT NULL
);


ALTER TABLE public.workflow_secondary_conditions OWNER TO "rootUser";

--
-- Data for Name: additional_cost; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.additional_cost (id, created_at, updated_at, created_by, updated_by, cost, date, description, include_to_total_cost, category_id, assigned_to_id, work_order_id, is_demo) FROM stdin;
\.


--
-- Data for Name: asset; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.asset (id, created_at, updated_at, created_by, updated_by, acquisition_cost, additional_infos, archived, area, bar_code, description, in_service_date, model, name, serial_number, status, warranty_expiration_date, company_id, category_id, deprecation_id, image_id, location_id, parent_asset_id, primary_user_id, nfc_id, power, manufacturer, custom_id, is_demo) FROM stdin;
267	2026-02-07 09:05:13.67	2026-02-07 09:05:13.67	86	86	\N	\N	f	\N	\N	\N	\N	\N	Cross Travelling Gearbox (CTG-01)	\N	0	\N	46	170	\N	\N	223	265	\N	\N	\N	\N	A000003	f
268	2026-02-07 09:05:48.137	2026-02-07 09:05:48.137	86	86	\N	\N	f	\N	\N	\N	\N	\N	Hoist Motor (HM-01)	\N	0	\N	46	170	\N	\N	223	265	\N	\N	\N	\N	A000004	f
269	2026-02-07 09:06:24.853	2026-02-07 09:06:24.853	86	86	\N	\N	f	\N	\N	\N	\N	\N	Thruster Brake	\N	0	\N	46	\N	\N	\N	223	265	\N	\N	\N	\N	A000005	f
270	2026-02-07 09:06:49.194	2026-02-07 09:06:49.194	86	86	\N	\N	f	\N	\N	\N	\N	\N	Trolley Assembly (TA-01)	\N	0	\N	46	\N	\N	\N	223	265	\N	\N	\N	\N	A000006	f
271	2026-02-07 09:07:17.338	2026-02-07 09:07:17.338	86	86	\N	\N	f	\N	\N	\N	\N	\N	Sling Assembly	\N	0	\N	46	\N	\N	\N	223	265	\N	\N	\N	\N	A000007	f
266	2026-02-07 09:04:17.917	2026-02-12 11:12:20.807	86	86	\N	\N	f	\N	\N	Self-contained system that generates and controls hydraulic energy, consisting of a motor, pump, reservoir, and valves,	\N	\N	Hydraulic Power Pack (HPP-01)	\N	0	\N	46	170	\N	\N	223	265	\N	\N	\N	\N	A000002	f
265	2026-02-07 08:53:39.655	2026-03-04 05:22:30.359	86	95	\N	\N	f	\N	\N	\N	\N	qqww	Cane Unloader (CU-01)	\N	1	\N	46	170	\N	\N	223	\N	\N	\N	\N	qwqqw	A000001	f
\.


--
-- Data for Name: asset_category; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.asset_category (id, created_at, updated_at, created_by, updated_by, name, company_settings_id, description, is_demo) FROM stdin;
170	2026-02-02 05:57:20.932	2026-02-02 05:57:20.932	86	86	Material Handling Equipment	47	Equipment used for unloading and initial handling of cane, including feeders and unloaders. Focus on mechanical reliability, safety guards, and hydraulic systems.	f
171	2026-02-02 05:57:34.708	2026-02-02 05:57:34.708	86	86	Conveying Systems	47	Chain, belt, and elevator systems that transport cane, bagasse, or intermediate products across the plant. Maintenance emphasizes lubrication, alignment, and wear monitoring.	f
172	2026-02-02 05:57:53.206	2026-02-02 05:57:53.206	86	86	Size Reduction Equipment	47	Machines that chop, shred, or fibrize cane to prepare it for milling. Critical for throughput efficiency; requires blade inspection, vibration monitoring, and wear checks.	f
173	2026-02-02 05:58:07.575	2026-02-02 05:58:07.575	86	86	Thermal Processing Equipment	47	Units that heat juice or evaporate water to concentrate sugar solutions. Maintenance involves descaling, steam system checks, and vacuum integrity.	f
174	2026-02-02 05:59:07.271	2026-02-02 05:59:07.271	86	86	Screening & Separation Equip	47	Screens, drums, and clarifiers that separate solids from liquids. Maintenance focuses on mesh cleaning, bearing lubrication, and structural integrity.	f
175	2026-02-02 05:59:26.855	2026-02-02 05:59:26.855	86	86	Crushing & Milling Equipment	47	Mills and GRPF/TRF units that crush cane and extract juice. High-wear assets requiring daily lubrication, roller alignment, and monitoring of load conditions.	f
176	2026-02-02 05:59:45.125	2026-02-02 05:59:45.125	86	86	Crystallization Equipment	47	Vacuum pans and related systems that crystallize sugar from concentrated juice. Maintenance includes steam coil cleaning, vacuum checks, and monitoring crystallization efficiency.\n	f
177	2026-02-02 05:59:59.171	2026-02-02 05:59:59.171	86	86	Separation Equipment	47	Centrifugals and similar machines that separate sugar crystals from molasses. Maintenance emphasizes basket inspection, vibration monitoring, and balance checks.	f
178	2026-02-02 06:00:12.603	2026-02-02 06:00:12.603	86	86	Clarification Equipment	47	Clarifiers that remove impurities from juice. Maintenance involves sludge removal, agitator inspection, and chemical dosing system checks.	f
179	2026-02-02 06:00:29.093	2026-02-02 06:00:29.093	86	86	Filtration Equipment	47	Filter presses and similar units that filter juice or syrup. Maintenance includes cloth cleaning, hydraulic system checks, and leak prevention.	f
180	2026-02-02 06:00:42.182	2026-02-02 06:00:42.182	86	86	Pumping Systems	47	All pumps in the mill house used for juice, water, or syrup transfer. Maintenance focuses on seals, bearings, and motor alignment.	f
181	2026-02-02 06:00:55.534	2026-02-02 06:00:55.534	86	86	Lifting & Hoisting Equipment	47	Cranes and hoists used for maintenance and material handling. Maintenance includes wire rope inspection, brake checks, and load testing.	f
182	2026-02-02 06:01:10.157	2026-02-02 06:01:10.157	86	86	Lubrication Systems	47	Centralized lubrication systems for mills and GRPF units. Maintenance involves oil level checks, filter cleaning, and line integrity verification.\n	f
183	2026-02-02 06:01:25.788	2026-02-02 06:01:25.788	86	86	Storage Tanks	47	Tanks for juice, molasses, and intermediate products. Maintenance includes internal cleaning, corrosion checks, and structural integrity monitoring.	f
184	2026-02-02 06:01:39.005	2026-02-02 06:01:39.005	86	86	Energy Generation Equipment	47	Boilers and lime kilns that provide steam and energy for the plant. Maintenance focuses on burner inspection, refractory lining, safety valves, and pressure vessel integrity.	f
\.


--
-- Data for Name: asset_downtime; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.asset_downtime (id, created_at, updated_at, created_by, updated_by, duration, starts_on, company_id, asset_id) FROM stdin;
\.


--
-- Data for Name: checklist; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.checklist (id, created_at, updated_at, category, description, name, company_settings_id) FROM stdin;
119	2026-02-02 05:31:49.31	2026-02-02 05:31:49.31	Preventive Maintenance	\N	Cane Unloader – Daily Inspection	47
\.


--
-- Data for Name: checklist_task_bases; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.checklist_task_bases (checklist_id, task_bases_id) FROM stdin;
119	577
119	581
119	582
119	585
119	588
119	592
119	596
119	597
119	600
119	603
119	607
119	611
119	612
119	615
119	618
\.


--
-- Data for Name: company; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.company (id, created_at, updated_at, created_by, updated_by, address, city, email, employees_count, name, phone, state, website, zip_code, company_settings_id, logo_id, subscription_id, demo) FROM stdin;
1	2026-01-08 10:00:42.335	2026-01-08 10:00:42.335	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	2	\N	\N	f
46	2026-01-08 10:04:08.431	2026-02-03 10:52:06.465	\N	86	\N	\N	\N	5	glentec	\N	\N	\N	\N	47	226	45	f
\.


--
-- Data for Name: company_settings; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.company_settings (id, work_order_request_configuration_id, company_id, general_preferences_id, work_order_configuration_id, ui_configuration_id) FROM stdin;
2	3	1	10	11	\N
47	48	46	55	56	\N
\.


--
-- Data for Name: cost_category; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.cost_category (id, created_at, updated_at, created_by, updated_by, name, company_settings_id, description, is_demo) FROM stdin;
\.


--
-- Data for Name: currency; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.currency (id, code, name) FROM stdin;
1	€	Euro
2	$	Dollar
3	DH	Dirham
4	₺	Türk lirası
5	F	FCFA
62	£	Pound Sterling
108	₦	Naira
80	₩	Won
73	₪	New Israeli Sheqel
115	₱	Philippine Peso
119	₽	Russian Ruble
58	₾	Lari
102	.د.م	Moroccan Dirham
11	AMD	Armenian Dram
75	JP¥	Yen
44	ANG	Netherlands Antillean Guilder
9	AOA	Kwanza
12	AWG	Aruban Florin
13	AZN	Azerbaijan Manat
24	BAM	Convertible Mark
14	BHD	Bahraini Dinar
30	BIF	Burundi Franc
19	BMD	Bermudian Dollar
28	BND	Brunei Dollar
22	BOB	Boliviano
23	BOV	Mvdol
21	BTN	Ngultrum
25	BWP	Pula
16	BYN	Belarusian Ruble
17	BZ$	Belize Dollar
39	CDF	Congolese Franc
136	CHE	WIR Euro
89	CHF	Swiss Franc
137	CHW	WIR Franc
35	CLF	Unidad de Fomento
37	COU	Unidad de Valor Real
40	CRC	Costa Rican Colon
43	CUC	Peso Convertible
42	CUP	Cuban Peso
31	CVE	Cabo Verde Escudo
47	DJF	Djibouti Franc
48	DOP	Dominican Peso
8	DZD	Algerian Dinar
49	EGP	Egyptian Pound
51	ERN	Nakfa
53	ETB	Ethiopian Birr
55	FJD	Fiji Dollar
54	FKP	Falkland Islands Pound
59	GHS	Ghana Cedi
60	GIP	Gibraltar Pound
57	GMD	Dalasi
63	GNF	Guinean Franc
61	GTQ	Quetzal
64	GYD	Guyana Dollar
66	HNL	Lempira
65	HTG	Gourde
72	IQD	Iraqi Dinar
71	IRR	Iranian Rial
68	ISK	Iceland Krona
74	JMD	Jamaican Dollar
76	JOD	Jordanian Dinar
82	KGS	Som
38	KMF	Comorian Franc
79	KPW	North Korean Won
81	KWD	Kuwaiti Dinar
34	KYD	Cayman Islands Dollar
77	KZT	Tenge
78	Ksh	Kenyan Shilling
45	Kč	Czech Koruna
83	LAK	Lao Kip
84	LBP	Lebanese Pound
87	LRD	Liberian Dollar
85	LSL	Loti
88	LYD	Libyan Dinar
7	Lek	Lek
100	MDL	Moldovan Leu
92	MGA	Malagasy Ariary
91	MKD	Denar
104	MMK	Kyat
101	MNT	Tugrik
90	MOP	Pataca
96	MRU	Ouguiya
97	MUR	Mauritius Rupee
95	MVR	Rufiyaa
93	MWK	Malawi Kwacha
99	MXV	Mexican Unidad de Inversion (UDI)
103	MZN	Mozambique Metical
105	NAD	Namibia Dollar
107	NIO	Cordoba Oro
26	NOK	Norwegian Krone
106	NPR	Nepalese Rupee
109	OMR	Rial Omani
111	PAB	Balboa
112	PGK	Kina
113	PYG	Guarani
117	QAR	Qatari Rial
27	R$	Brazilian Real
94	RM	Malaysian Ringgit
125	RSD	Serbian Dinar
120	RWF	Rwanda Franc
69	Rp	Rupiah
110	Rs	Pakistan Rupee
114	S	Sol
124	SAR	Saudi Riyal
129	SBD	Solomon Islands Dollar
126	SCR	Seychelles Rupee
133	SDG	Sudanese Pound
121	SHP	Saint Helena Pound
127	SLL	Leone
130	SOS	Somali Shilling
134	SRD	Surinam Dollar
131	SSP	South Sudanese Pound
123	STN	Dobra
50	SVC	El Salvador Colon
138	SYP	Syrian Pound
52	SZL	Lilangeni
140	TJS	Somoni
146	TMT	Turkmenistan New Manat
145	TND	Tunisian Dinar
143	TOP	Pa’anga
144	TTD	Trinidad and Tobago Dollar
139	TWD	New Taiwan Dollar
141	TZS	Tanzanian Shilling
147	UGX	Uganda Shilling
150	USN	US Dollar (Next day)
152	UYI	Uruguay Peso en Unidades Indexadas (UI)
151	UYU	Peso Uruguayo
153	UYW	Unidad Previsional
154	UZS	Uzbekistan Sum
156	VES	Bolívar Soberano
155	VUV	Vatu
122	WST	Tala
33	XAF	CFA Franc BEAC
10	XCD	East Caribbean Dollar
70	XDR	SDR (Special Drawing Right)
18	XOF	CFA Franc BCEAO
56	XPF	CFP Franc
128	XSU	Sucre
98	XUA	ADB Unit of Account
158	YER	Yemeni Rial
86	ZAR	Rand
159	ZMW	Zambian Kwacha
160	ZWL	Zimbabwe Dollar
67	ft	Forint
41	kn	Kuna
135	kr	Swedish Krona
118	lei	Romanian Leu
116	zł	Zloty
36	¥	Yuan Renminbi
29	лв	Bulgarian Lev
6	؋	Afghani
149	د.إ	UAE Dirham
15	৳	Taka
142	฿	Baht
32	៛	Riel
157	₫	Dong
148	₴	Hryvnia
20	₹	Indian Rupee
161	CA$	Canadian Dollar
\.


--
-- Data for Name: custom_field; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.custom_field (id, name, value, vendor_id) FROM stdin;
\.


--
-- Data for Name: custom_sequence; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.custom_sequence (id, company_id, work_order_sequence, asset_sequence, preventive_maintenance_sequence, location_sequence, request_sequence) FROM stdin;
209	46	21	8	2	20	2
\.


--
-- Data for Name: customer; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.customer (id, created_at, updated_at, created_by, updated_by, address, email, name, phone, website, billing_address, billing_address2, billing_name, customer_type, description, rate, company_id, billing_currency_id, is_demo) FROM stdin;
235	2026-02-06 09:24:10.559	2026-02-06 09:24:10.559	86	86	\N	\N	Electrical Contractor	9998794343	\N	\N	\N	\N	Electrical	\N	0	46	\N	f
236	2026-02-06 09:41:23.073	2026-02-06 09:41:23.073	86	86	\N	\N	Mechanical Contractor	2322332322	\N	\N	\N	\N	\N	\N	0	46	\N	f
237	2026-02-06 09:41:58.329	2026-02-06 09:41:58.329	86	86	\N	\N	Instrumentation & Automation Contractor	3444334433	\N	\N	\N	\N	\N	\N	0	46	\N	f
\.


--
-- Data for Name: databasechangelog; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.databasechangelog (id, author, filename, dateexecuted, orderexecuted, exectype, md5sum, description, comments, tag, liquibase, contexts, labels, deployment_id) FROM stdin;
1687122810094-1	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:02.749511	1	EXECUTED	9:7d6080468ea2ff3dc389b7e35b2593ce	createTable tableName=verification_token		\N	4.22.0	\N	\N	7866401576
1687122810094-2	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:02.784162	2	EXECUTED	9:363d2309085e8259813b9e9018cf4dcb	createTable tableName=t_asset_customer_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-3	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:02.817412	3	EXECUTED	9:6242658b9c026c1df932711f7cb1ccc4	createTable tableName=t_asset_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-4	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:02.844555	4	EXECUTED	9:d2e69fa23c1a176d3d32589098800368	createTable tableName=t_asset_part_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-5	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:02.868615	5	EXECUTED	9:70225ccdad8f62ea67629a0837686994	createTable tableName=t_asset_team_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-6	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:02.892197	6	EXECUTED	9:b9659d08ee6a6a342fddd72c1fadd110	createTable tableName=t_asset_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-7	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:02.919204	7	EXECUTED	9:f4d2e0c815c42ddf91e89c323d1e4f3a	createTable tableName=t_asset_vendor_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-8	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:02.942754	8	EXECUTED	9:53df311ce9d449b410f8ed59944f2af0	createTable tableName=t_location_customer_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-9	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:02.967639	9	EXECUTED	9:8c70867e66a72903dc65eef904f3fab9	createTable tableName=t_location_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-10	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:02.992183	10	EXECUTED	9:1cc6ff00d31143264f18b238a17a2bfe	createTable tableName=t_location_team_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-11	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.017318	11	EXECUTED	9:3fa074a7c92b4c806c22215716458a93	createTable tableName=t_location_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-12	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.044401	12	EXECUTED	9:b1d54f10ff6492eea53ac7bc6f06fa00	createTable tableName=t_location_vendor_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-13	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.068454	13	EXECUTED	9:d2d9ec50b94794ef56dde53fb1349023	createTable tableName=t_meter_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-14	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.094031	14	EXECUTED	9:3082bf97537b5c003f4084efa6fb56c8	createTable tableName=t_multi_parts_part_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-15	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.117597	15	EXECUTED	9:a0b6bca2fd1917d2c3cc3e703392a29f	createTable tableName=t_part_customer_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-16	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.1434	16	EXECUTED	9:78fdde86b7b1a5c191151f5ddecdc084	createTable tableName=t_part_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-17	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.166774	17	EXECUTED	9:87b997631187806c90182ca72947fb7f	createTable tableName=t_part_team_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-18	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.192329	18	EXECUTED	9:68ad161dda785a8593399bdd78a39a8e	createTable tableName=t_part_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-19	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.220379	19	EXECUTED	9:42c7058395ad18602ed90e78fb63ecfa	createTable tableName=t_part_vendor_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-20	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.234717	20	EXECUTED	9:dfdf91f9d0ec1ea9de72f36aef1b080d	createTable tableName=t_request_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-21	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.261071	21	EXECUTED	9:17bc1bc71fd36c84b10e3b3bb88c96f4	createTable tableName=t_team_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-22	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.283438	22	EXECUTED	9:0e16c5761f598681ac488eb5f8cfc689	createTable tableName=t_work_order_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-23	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.391433	23	EXECUTED	9:1df428e283b4d64b2f5efa1af3a81888	createTable tableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-24	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.476584	24	EXECUTED	9:28cad0201924ef0f07c78899db02d7c0	createTable tableName=push_notification_token		\N	4.22.0	\N	\N	7866401576
1687122810094-25	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.542264	25	EXECUTED	9:5fd419ac2e4b41256785edd42630826f	createTable tableName=part_consumption		\N	4.22.0	\N	\N	7866401576
1687122810094-26	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.611098	26	EXECUTED	9:82e4a5059a2c7e940ab9801b287fca17	createTable tableName=part_quantity		\N	4.22.0	\N	\N	7866401576
1687122810094-27	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.634416	27	EXECUTED	9:af6b34c38b3fa2d47f239b28cb68dce7	createTable tableName=checklist_task_bases		\N	4.22.0	\N	\N	7866401576
1687122810094-28	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.733439	28	EXECUTED	9:7be910119801e1f581978769c750220a	createTable tableName=currency		\N	4.22.0	\N	\N	7866401576
1687122810094-29	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.842891	29	EXECUTED	9:2ffeb2ae687e650b1371d1d704a67307	createTable tableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-30	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.966627	30	EXECUTED	9:948caa816472af910ef14c3047f93fe9	createTable tableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-31	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:03.992484	31	EXECUTED	9:6000d4b3b551ad11ce0324f33345599d	createTable tableName=workflow_secondary_conditions		\N	4.22.0	\N	\N	7866401576
1687122810094-32	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.059784	32	EXECUTED	9:aa1481a0f777fdc6a65b8636d0f2c9dd	createIndex indexName=idx_customer_asset_customer_id, tableName=t_asset_customer_associations		\N	4.22.0	\N	\N	7866401576
1765053020-2	gemini	db/changelog/2025_12_06_1765053020_add_schedule_recurrence.xml	2026-01-08 10:00:28.197971	680	EXECUTED	9:2235786b30ddbe61dbbfcc2998cc78f4	addColumn tableName=schedule		\N	4.22.0	\N	\N	7866401576
1687122810094-33	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.120875	33	EXECUTED	9:f8159d8bcfe884e4c7f57f628418d3d7	createIndex indexName=idx_customer_asset_asset_id, tableName=t_asset_customer_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-34	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.18458	34	EXECUTED	9:44f06a87d7bbee600e916fb2a690654d	createIndex indexName=idx_file_asset_file_id, tableName=t_asset_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-35	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.252652	35	EXECUTED	9:3b56806ee8a14fb791db33f719379f32	createIndex indexName=idx_file_asset_asset_id, tableName=t_asset_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-36	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.318399	36	EXECUTED	9:74a1b25130637214a148871de334dae7	createIndex indexName=idx_asset_part_asset_id, tableName=t_asset_part_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-37	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.384969	37	EXECUTED	9:121a16c784f49b18beb977cde7361cbf	createIndex indexName=idx_asset_part_part_id, tableName=t_asset_part_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-38	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.4439	38	EXECUTED	9:7932e7b7c716b96591b23102cf3e2b03	createIndex indexName=idx_asset_team_asset_id, tableName=t_asset_team_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-39	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.510559	39	EXECUTED	9:ccbaa1cdc7324a78fc4fa40f51d7ee4e	createIndex indexName=idx_team_asset_team_id, tableName=t_asset_team_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-40	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.58502	40	EXECUTED	9:913ccb5c69e99889723709e6a4340fb7	createIndex indexName=idx_user_asset_asset_id, tableName=t_asset_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-41	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.652634	41	EXECUTED	9:457d1d76899842cc45f3cffda5f36778	createIndex indexName=idx_asset_user_user_id, tableName=t_asset_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-42	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.760595	42	EXECUTED	9:f4bcb3c75165875f8ba65afdd314207e	createIndex indexName=idx_vendor_asset_vendor_id, tableName=t_asset_vendor_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-43	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.843494	43	EXECUTED	9:f6249a5901efc5c620a3a56b62c8d164	createIndex indexName=idx_vendor_asset_asset_id, tableName=t_asset_vendor_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-44	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.912518	44	EXECUTED	9:22eed0486e63e8bfdad4e972e4096cad	createIndex indexName=idx_location_customer_customer_id, tableName=t_location_customer_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-45	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:04.976998	45	EXECUTED	9:392119562fa28b07218ce06a45fd46a6	createIndex indexName=idx_customer_location_location_id, tableName=t_location_customer_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-46	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.042946	46	EXECUTED	9:257589567da8272d5d92593bafb497b3	createIndex indexName=idx_location_file_location_id, tableName=t_location_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-47	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.109892	47	EXECUTED	9:896f64d82c3b74ee5009dd7cb53dc783	createIndex indexName=idx_file_location_file_id, tableName=t_location_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-48	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.177431	48	EXECUTED	9:cf49ba1a31263095945479a962d84124	createIndex indexName=idx_location_team_location_id, tableName=t_location_team_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-49	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.236124	49	EXECUTED	9:ed3ec304e46620044297eb906cab75dd	createIndex indexName=idx_team_location_team_id, tableName=t_location_team_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-50	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.302051	50	EXECUTED	9:ed7aaa889427b7c3e7948f1cce7d46ca	createIndex indexName=idx_user_location_user_id, tableName=t_location_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-51	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.368206	51	EXECUTED	9:4bd0bc9e4b05c76b17a173b2cb24fce0	createIndex indexName=idx_user_location_location_id, tableName=t_location_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-52	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.43532	52	EXECUTED	9:fff0c94739fac2cbfe191f477eef1085	createIndex indexName=idx_vendor_location_vendor_id, tableName=t_location_vendor_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-53	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.493888	53	EXECUTED	9:5f3c9c119ce8620e75f9e1d2db8c860b	createIndex indexName=idx_vendor_location_location_id, tableName=t_location_vendor_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-54	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.560009	54	EXECUTED	9:8fa0579c06475a5f9f7d3a62e158d768	createIndex indexName=idx_meter_user_meter_id, tableName=t_meter_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-55	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.648215	55	EXECUTED	9:212279554b3d37676cff553a11bba407	createIndex indexName=idx_meter_user_user_id, tableName=t_meter_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-56	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.726593	56	EXECUTED	9:16a54d6bd1e04d4237a3a65ddb1a4b7a	createIndex indexName=idx_part_multi_parts_part_id, tableName=t_multi_parts_part_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-57	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.793035	57	EXECUTED	9:4ed1868706196ae202ef797f246dd9e4	createIndex indexName=idx_part_multi_parts_multi_parts_id, tableName=t_multi_parts_part_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-58	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.860646	58	EXECUTED	9:3bcbeac02d3c0ddae0375099e8d0385a	createIndex indexName=idx_part_customer_part_id, tableName=t_part_customer_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-59	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.927141	59	EXECUTED	9:8684be7716f5a1e6fdc43ca5703db54a	createIndex indexName=idx_customer_part_customer_id, tableName=t_part_customer_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-60	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:05.993361	60	EXECUTED	9:8220ad3258fc2a1e061b2b00dc284edc	createIndex indexName=idx_part_file_part_id, tableName=t_part_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-61	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.060394	61	EXECUTED	9:415ab219a69137de344914217178845e	createIndex indexName=idx_file_part_file_id, tableName=t_part_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-62	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.127096	62	EXECUTED	9:c42f4b7a506dd8739c17255df720dc44	createIndex indexName=idx_part_team_part_id, tableName=t_part_team_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-63	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.201775	63	EXECUTED	9:0afcf37a23b2cf477c3447a02bf440b5	createIndex indexName=idx_part_team_team_id, tableName=t_part_team_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-64	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.268807	64	EXECUTED	9:5dc38eb3257924919f5640237b797f88	createIndex indexName=idx_part_user_part_id, tableName=t_part_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-65	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.326341	65	EXECUTED	9:fec27769a0ee50ee221d81b8f7a76238	createIndex indexName=idx_user_part_user_id, tableName=t_part_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-66	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.393392	66	EXECUTED	9:386fb257d6c5ba52c796c6cb300f81dc	createIndex indexName=idx_part_vendor_part_id, tableName=t_part_vendor_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-67	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.461403	67	EXECUTED	9:fe33112e923882cb6c61292f2ff15986	createIndex indexName=idx_vendor_part_vendor_id, tableName=t_part_vendor_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-68	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.527829	68	EXECUTED	9:34be8489f54c24a55014fd511ea523b3	createIndex indexName=idx_file_request_file_id, tableName=t_request_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-69	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.593426	69	EXECUTED	9:a0de8e73d8df6873a82c2db2bcb2f043	createIndex indexName=idx_file_request_request_id, tableName=t_request_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-70	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.651871	70	EXECUTED	9:411120a511ab52b57db1cd33b4922650	createIndex indexName=idx_user_team_user_id, tableName=t_team_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-71	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.719228	71	EXECUTED	9:4218f34920577417bcf9fd7e9937fe91	createIndex indexName=idx_user_team_team_id, tableName=t_team_user_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-72	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.78531	72	EXECUTED	9:980f349bf561d89b04f86a3143fb6076	createIndex indexName=idx_file_work_order_file_id, tableName=t_work_order_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-73	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.852017	73	EXECUTED	9:9c5e062fc66cb59d66679539eccee21c	createIndex indexName=idx_file_work_order_work_order_id, tableName=t_work_order_file_associations		\N	4.22.0	\N	\N	7866401576
1687122810094-74	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.918503	74	EXECUTED	9:0e79fbe3faddfb07c574ee850f65b69e	addUniqueConstraint constraintName=uk_h7shuxfq9i72379fte8od4pdm, tableName=checklist_task_bases		\N	4.22.0	\N	\N	7866401576
1687122810094-75	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:06.985303	75	EXECUTED	9:8bb033bb480113e349a897c537c14297	addUniqueConstraint constraintName=uk_h84pd2rtr12isnifnj655rkra, tableName=currency		\N	4.22.0	\N	\N	7866401576
1687122810094-76	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:07.05179	76	EXECUTED	9:f0d55e5a4c2eef696c7fb295fac34cc8	addUniqueConstraint constraintName=uk_ou8q9939fa4k88wjh17qwcmre, tableName=currency		\N	4.22.0	\N	\N	7866401576
1687122810094-77	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:07.110764	77	EXECUTED	9:5714a1b495979dff40ec3e1aaf82bbc3	addUniqueConstraint constraintName=uk_hw660abbm8lkw2m1ty1hhlkd7, tableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-78	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:07.177111	78	EXECUTED	9:6c963b3013909226681f942e357fac77	addUniqueConstraint constraintName=uk_my7qulnyx67jmex8shpk4dwlo, tableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-79	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:07.23581	79	EXECUTED	9:aad87c5b13fe0a427a442c255b39c5e7	addUniqueConstraint constraintName=uk_qpmhueid5ujh87ujsfu30bq3e, tableName=workflow_secondary_conditions		\N	4.22.0	\N	\N	7866401576
1687122810094-80	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:07.252313	80	EXECUTED	9:65670d9ff694684fd67cc3239c69c523	createSequence sequenceName=hibernate_sequence		\N	4.22.0	\N	\N	7866401576
1687122810094-81	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:07.318938	81	EXECUTED	9:d4b13a66deaa703dc98949717be891f3	createTable tableName=additional_cost		\N	4.22.0	\N	\N	7866401576
1687122810094-82	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:07.385587	82	EXECUTED	9:ac5a753ec96a55340e0b5afbf4689651	createTable tableName=asset_category		\N	4.22.0	\N	\N	7866401576
1687122810094-83	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:07.452149	83	EXECUTED	9:9e6ddd54654ddeb477e3ed01e88b96cd	createTable tableName=asset_downtime		\N	4.22.0	\N	\N	7866401576
1687122810094-84	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:07.544617	84	EXECUTED	9:fa9d8aabaf9cf61e92181a8b11cc8df1	createTable tableName=bank_card		\N	4.22.0	\N	\N	7866401576
1687122810094-85	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:07.637419	85	EXECUTED	9:846a8dd36a2a1ba9dcb5503cd0e2e20a	createTable tableName=checklist		\N	4.22.0	\N	\N	7866401576
1687122810094-86	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:07.746537	86	EXECUTED	9:e8b75a4e615a8568416a361686043236	createTable tableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-87	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:07.829201	87	EXECUTED	9:8861bd697fea66e60f6a42cb1d34fbd0	createTable tableName=company_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-88	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:07.906228	88	EXECUTED	9:9ab1dc5a85e23db53135e8c645938009	createTable tableName=cost_category		\N	4.22.0	\N	\N	7866401576
1687122810094-89	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:08.006437	89	EXECUTED	9:dd73c284f48ebda1586ef2bd46551365	createTable tableName=custom_field		\N	4.22.0	\N	\N	7866401576
1687122810094-90	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:08.128715	90	EXECUTED	9:ad3209fbb1d0fea2eae6b7cb89fdf905	createTable tableName=customer		\N	4.22.0	\N	\N	7866401576
1687122810094-91	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:08.216072	91	EXECUTED	9:0ceab9143ef838b591bb2f6b1cb73d0b	createTable tableName=deprecation		\N	4.22.0	\N	\N	7866401576
1687122810094-92	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:08.329096	92	EXECUTED	9:3f27ae9617c4fe86e59b0193498f7795	createTable tableName=field_configuration		\N	4.22.0	\N	\N	7866401576
1687122810094-93	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:08.470831	93	EXECUTED	9:4a7d8f7927b905ea2e4fc0e120fe9753	createTable tableName=floor_plan		\N	4.22.0	\N	\N	7866401576
1687122810094-94	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:08.591143	94	EXECUTED	9:220ad0eb5a69d4c974a0c6fc331ad102	createTable tableName=general_preferences		\N	4.22.0	\N	\N	7866401576
1687122810094-95	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.060089	95	EXECUTED	9:cb1670a76e2d431eec74744794b4e3d0	createTable tableName=labor		\N	4.22.0	\N	\N	7866401576
1687122810094-96	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.150651	96	EXECUTED	9:333111a81ae556a3dff8f26e7e61cafe	createTable tableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-97	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.259473	97	EXECUTED	9:68558fcc19a598b6216bc6e5998dd3c4	createTable tableName=meter		\N	4.22.0	\N	\N	7866401576
1687122810094-98	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.337786	98	EXECUTED	9:ba220aa03406b9fa14ecada6182cd990	createTable tableName=meter_category		\N	4.22.0	\N	\N	7866401576
1687122810094-99	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.405141	99	EXECUTED	9:9424c80d1c26fab38fbf82055dc56c7e	createTable tableName=multi_parts		\N	4.22.0	\N	\N	7866401576
1687122810094-100	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.471467	100	EXECUTED	9:2d3efb78ee507884e458919da07c73a3	createTable tableName=notification		\N	4.22.0	\N	\N	7866401576
1687122810094-101	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.487779	101	EXECUTED	9:7dce495c612430fadf39f2e586e7dfaf	createTable tableName=own_user_preventive_maintenances		\N	4.22.0	\N	\N	7866401576
1687122810094-102	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.504897	102	EXECUTED	9:9ff16d2df40839c81f7fa3e0559f4197	createTable tableName=own_user_work_orders		\N	4.22.0	\N	\N	7866401576
1687122810094-103	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.593845	103	EXECUTED	9:0ab27151e8cb52f6981a42885a7c577a	createTable tableName=part		\N	4.22.0	\N	\N	7866401576
1687122810094-104	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.621569	104	EXECUTED	9:fdf2e6871fc1263ca7cee28ac79c45ad	createTable tableName=part_preventive_maintenances		\N	4.22.0	\N	\N	7866401576
1687122810094-105	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.720902	105	EXECUTED	9:94e12ca936a11d964a511d18c35674f7	createTable tableName=preventive_maintenance		\N	4.22.0	\N	\N	7866401576
1687122810094-106	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.746528	106	EXECUTED	9:e5f48b106e3e0fb2b11cce52fbde9832	createTable tableName=preventive_maintenance_assigned_to		\N	4.22.0	\N	\N	7866401576
1687122810094-107	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.762832	107	EXECUTED	9:25a38af7368bd70ea40e444fb51dfd8a	createTable tableName=preventive_maintenance_customers		\N	4.22.0	\N	\N	7866401576
1687122810094-108	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.779344	108	EXECUTED	9:b8e77f4606aad83f938eb97e96cdbf8a	createTable tableName=preventive_maintenance_files		\N	4.22.0	\N	\N	7866401576
1687122810094-109	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.870458	109	EXECUTED	9:00cc98954f6219581a72e889d7bf7c70	createTable tableName=purchase_order		\N	4.22.0	\N	\N	7866401576
1687122810094-110	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:09.962431	110	EXECUTED	9:a569b5f3f36c2c9f069164926b75ffe5	createTable tableName=purchase_order_category		\N	4.22.0	\N	\N	7866401576
1687122810094-111	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.063534	111	EXECUTED	9:31266801594f568cb2c1e04f8808763e	createTable tableName=reading		\N	4.22.0	\N	\N	7866401576
1687122810094-112	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.171738	112	EXECUTED	9:c7dfb94a9eb470dfebcd82e39a66e50d	createTable tableName=relation		\N	4.22.0	\N	\N	7866401576
1687122810094-113	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.28102	113	EXECUTED	9:025e31ba52ea59e5c25335c34f4db14e	createTable tableName=request		\N	4.22.0	\N	\N	7866401576
1687122810094-114	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.31454	114	EXECUTED	9:ae0a357bd768059c296fc7670e950d0a	createTable tableName=request_assigned_to		\N	4.22.0	\N	\N	7866401576
1687122810094-115	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.331563	115	EXECUTED	9:61d1dc006d85c17bfabe07dcc3aed525	createTable tableName=request_customers		\N	4.22.0	\N	\N	7866401576
1687122810094-116	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.346492	116	EXECUTED	9:b5e3d77963870c38dfb3e4dcd189896c	createTable tableName=request_files		\N	4.22.0	\N	\N	7866401576
1687122810094-117	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.464401	117	EXECUTED	9:73120a066fe16fb47e14d52e98851a8d	createTable tableName=role		\N	4.22.0	\N	\N	7866401576
1687122810094-118	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.489382	118	EXECUTED	9:fa9d825dd997a59f7502e4e0530ec289	createTable tableName=role_create_permissions		\N	4.22.0	\N	\N	7866401576
1687122810094-119	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.508309	119	EXECUTED	9:7a22ee303c4525a30f643bc956fd4c67	createTable tableName=role_delete_other_permissions		\N	4.22.0	\N	\N	7866401576
1687122810094-120	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.530181	120	EXECUTED	9:96e0ac56396c935f2a676cfa52b2f605	createTable tableName=role_edit_other_permissions		\N	4.22.0	\N	\N	7866401576
1687122810094-121	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.554967	121	EXECUTED	9:b7f6567e025c09fdfb19b9e67b7e1635	createTable tableName=role_view_other_permissions		\N	4.22.0	\N	\N	7866401576
1687122810094-122	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.572345	122	EXECUTED	9:8138b94777a4670d355cefd74389fc6e	createTable tableName=role_view_permissions		\N	4.22.0	\N	\N	7866401576
1687122810094-123	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.655	123	EXECUTED	9:ab068bbd609bcd802e87dee469ef0d4c	createTable tableName=schedule		\N	4.22.0	\N	\N	7866401576
1687122810094-124	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.730698	124	EXECUTED	9:cd0c2e73e4e2964040c4d869ff5e461d	createTable tableName=subscription		\N	4.22.0	\N	\N	7866401576
1687122810094-125	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.822037	125	EXECUTED	9:2c6c47ddad432984b4d99528b8ba4ea4	createTable tableName=subscription_plan		\N	4.22.0	\N	\N	7866401576
1687122810094-126	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.847995	126	EXECUTED	9:365f0849bad63be419d09487187e3215	createTable tableName=subscription_plan_features		\N	4.22.0	\N	\N	7866401576
1687122810094-127	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:10.94942	127	EXECUTED	9:46bb119e6fcf68f0c354e7223437819a	createTable tableName=task		\N	4.22.0	\N	\N	7866401576
1687122810094-128	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.030891	128	EXECUTED	9:9549104b6ab5f6f537863466bff74839	createTable tableName=task_base		\N	4.22.0	\N	\N	7866401576
1687122810094-129	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.09763	129	EXECUTED	9:6b7486d1b98d534e87cd622dc1b4227c	createTable tableName=task_option		\N	4.22.0	\N	\N	7866401576
1687122810094-130	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.192206	130	EXECUTED	9:4e468cfd94a9c81a1a97ca3796abaef9	createTable tableName=team		\N	4.22.0	\N	\N	7866401576
1687122810094-131	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.292499	131	EXECUTED	9:51d18f3c5c1f679c01747a8d12d3ccb1	createTable tableName=time_category		\N	4.22.0	\N	\N	7866401576
1687122810094-132	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.365063	132	EXECUTED	9:be772bd298dcac011b92c133c053c884	createTable tableName=user_invitation		\N	4.22.0	\N	\N	7866401576
1687122810094-133	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.423219	133	EXECUTED	9:e72b1fcfddc175aea7b0c27473624686	createTable tableName=user_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-134	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.531159	134	EXECUTED	9:ded3ec01127838e193503fb8c3f43c89	createTable tableName=vendor		\N	4.22.0	\N	\N	7866401576
1687122810094-135	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.63498	135	EXECUTED	9:f437a6b2c434aa6f88a7775110c0bf37	createTable tableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-136	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.666178	136	EXECUTED	9:b137a46abfaf214d206d18cbefb8438d	createTable tableName=work_order_assigned_to		\N	4.22.0	\N	\N	7866401576
1687122810094-137	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.731383	137	EXECUTED	9:8077db1aba2abb3ce4233ef655532300	createTable tableName=work_order_category		\N	4.22.0	\N	\N	7866401576
1687122810094-138	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.79017	138	EXECUTED	9:cd9c9c2df72d9db3ec4402a1edf7081b	createTable tableName=work_order_configuration		\N	4.22.0	\N	\N	7866401576
1687122810094-139	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.806372	139	EXECUTED	9:e3755246517c9b529fc3af3fdab8551d	createTable tableName=work_order_customers		\N	4.22.0	\N	\N	7866401576
1687122810094-140	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.823374	140	EXECUTED	9:16dffc46d0a62d3d24ade29d3a01f1e5	createTable tableName=work_order_files		\N	4.22.0	\N	\N	7866401576
1687122810094-141	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.881539	141	EXECUTED	9:b49a58001abf56b5c2d48c7f2248e51b	createTable tableName=work_order_history		\N	4.22.0	\N	\N	7866401576
1687122810094-142	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:11.999371	142	EXECUTED	9:e7b94bcd56f5c4f5bff06255e17a7385	createTable tableName=work_order_meter_trigger		\N	4.22.0	\N	\N	7866401576
1687122810094-143	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.032337	143	EXECUTED	9:9b6cdf65ac5c9ca9b7c1b154f56e2992	createTable tableName=work_order_meter_trigger_assigned_to		\N	4.22.0	\N	\N	7866401576
1687122810094-144	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.047868	144	EXECUTED	9:c7e0854b8b41a0c22e2d461b9babed3b	createTable tableName=work_order_meter_trigger_customers		\N	4.22.0	\N	\N	7866401576
1687122810094-145	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.067279	145	EXECUTED	9:6a884969fa5a8dc2b5082693df5ea3ab	createTable tableName=work_order_meter_trigger_files		\N	4.22.0	\N	\N	7866401576
1687122810094-146	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.135813	146	EXECUTED	9:7b17fdc2254fdcb01699f868ac40f5aa	createTable tableName=work_order_request_configuration		\N	4.22.0	\N	\N	7866401576
1687122810094-147	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.206734	147	EXECUTED	9:91eee5ca12d83f9a80af684937d645b8	createTable tableName=workflow		\N	4.22.0	\N	\N	7866401576
1687122810094-148	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.311404	148	EXECUTED	9:90d27e468f7a945b3a3ade869f7046a5	createTable tableName=workflow_action		\N	4.22.0	\N	\N	7866401576
1687122810094-149	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.412335	149	EXECUTED	9:b647573e1c26797fc45a401256129126	createTable tableName=workflow_condition		\N	4.22.0	\N	\N	7866401576
1687122810094-150	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.450032	150	EXECUTED	9:88bf201cbd1e13a92f4da1ee20d0052c	addForeignKeyConstraint baseTableName=t_team_user_associations, constraintName=fk18sbate5bpyyxby399j40x7re, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-151	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.465066	151	EXECUTED	9:96602643949b994d1ac72503cf8dd02a	addForeignKeyConstraint baseTableName=t_part_customer_associations, constraintName=fk1lqox0hm74ii88ptyp0ks4hx6, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
1687122810094-152	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.482648	152	EXECUTED	9:78969d8719da7c30f5b871bb013512fd	addForeignKeyConstraint baseTableName=t_part_customer_associations, constraintName=fk1uem77bfgvi2e1a5bd2c9juoc, referencedTableName=customer		\N	4.22.0	\N	\N	7866401576
1687122810094-153	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.506693	153	EXECUTED	9:806f9e62d2a84cdd2007534b8ff64e6c	addForeignKeyConstraint baseTableName=t_asset_team_associations, constraintName=fk1wctjv9n7v7os67th2j241t0s, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
1687122810094-154	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.523745	154	EXECUTED	9:f72937f3457b94e676c32e62079fb165	addForeignKeyConstraint baseTableName=t_asset_file_associations, constraintName=fk20hrlr3c09srq7yt5ibdal2pv, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-155	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.548565	155	EXECUTED	9:cd943e1c70fdcd514f751706d3e60d5e	addForeignKeyConstraint baseTableName=purchase_order, constraintName=fk20jcn7pw6hvx0uo0sh4y1d9xv, referencedTableName=vendor		\N	4.22.0	\N	\N	7866401576
1687122810094-156	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.565258	156	EXECUTED	9:5ca584220d63d949f78694db70010b2b	addForeignKeyConstraint baseTableName=part_quantity, constraintName=fk21q7kq7mtnvshipi5oym9t2b3, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
1687122810094-157	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.590176	157	EXECUTED	9:98e249963667e5e9efb36fb0177496f2	addForeignKeyConstraint baseTableName=t_location_customer_associations, constraintName=fk26ljyp1uaoiw65qxqxtfr8i44, referencedTableName=customer		\N	4.22.0	\N	\N	7866401576
1687122810094-158	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.60708	158	EXECUTED	9:aabf36d12613f60f31f5424156b4466e	addForeignKeyConstraint baseTableName=meter_category, constraintName=fk26q7jqesxesg8d65hj8c9f1gv, referencedTableName=company_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-159	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.623779	159	EXECUTED	9:bf0260d3a4fc22f3c44b66313c42a73d	addForeignKeyConstraint baseTableName=work_order_category, constraintName=fk29i1j8j23y946usq1eth5qf6a, referencedTableName=company_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-160	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.64061	160	EXECUTED	9:5b66e1a7e39d40a3bde14c292749f65f	addForeignKeyConstraint baseTableName=purchase_order, constraintName=fk29o4jh7n4ttmsfh50ulu11hjg, referencedTableName=purchase_order_category		\N	4.22.0	\N	\N	7866401576
1687122810094-161	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.658889	161	EXECUTED	9:af8450b74ac27d76ff6255c83f917052	addForeignKeyConstraint baseTableName=role_view_other_permissions, constraintName=fk2o0cjn2xwd4jkb5bsukxlnod8, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
1687122810094-162	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.674304	162	EXECUTED	9:b8b3a18018a17405e1927a8a8538e25e	addForeignKeyConstraint baseTableName=t_team_user_associations, constraintName=fk2p1ho57toyn0pe8vq0cgtd10o, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
1687122810094-163	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.692968	163	EXECUTED	9:4bc72216b079bfdf8e925da4b520ce37	addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk2r1291umxjxrddelq96v3pl4n, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-164	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.70698	164	EXECUTED	9:d3c3cc2f314d62251e48334b3ebdb685	addForeignKeyConstraint baseTableName=t_location_user_associations, constraintName=fk2vp8mot9fhshwsh8flivg2e61, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-165	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.723846	165	EXECUTED	9:fafd928f379bf918d6353a42d009c0a1	addForeignKeyConstraint baseTableName=workflow, constraintName=fk2yopr6sxpui8gj22yt1qlot2g, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-166	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.740543	166	EXECUTED	9:99223a7a83fbcaa2fae74475763a4cae	addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk3a3u3u7kqwtapl3lskjayyyrl, referencedTableName=schedule		\N	4.22.0	\N	\N	7866401576
1687122810094-167	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.757045	167	EXECUTED	9:14b5fdff0771b89e063fae03a32a62c4	addForeignKeyConstraint baseTableName=role_delete_other_permissions, constraintName=fk3cjdng98d8kdkyhqniaatb1nq, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
1687122810094-168	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.774845	168	EXECUTED	9:6f35b54a80dc5befe5764101e06f4e58	addForeignKeyConstraint baseTableName=request, constraintName=fk3j1uj2uh9af66u9jmfjtvraar, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-169	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.790578	169	EXECUTED	9:1fa71df891d300f57c828570f5ba1e75	addForeignKeyConstraint baseTableName=work_order_configuration, constraintName=fk3kl0h9w3re1oi0vl5k8rx1ojh, referencedTableName=company_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-170	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.815635	170	EXECUTED	9:64ffe9bfd7ef69516f16753b1990ce87	addForeignKeyConstraint baseTableName=work_order, constraintName=fk3rui6pnm8in4f41ck17h595kg, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-171	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.832274	171	EXECUTED	9:8e7e2cde0976fecd08f5b9ca6ec6a917	addForeignKeyConstraint baseTableName=additional_cost, constraintName=fk3tboe213wgtlwl476ci6ue5ia, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-172	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.874541	172	EXECUTED	9:726eddbef900c1a0e8c02bae03cce894	addForeignKeyConstraint baseTableName=task, constraintName=fk40yui5s4d1qatg5yv31py6fr2, referencedTableName=task_base		\N	4.22.0	\N	\N	7866401576
1687122810094-173	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.923832	173	EXECUTED	9:0864d9fac4b99eccb6dd9e730d86b730	addForeignKeyConstraint baseTableName=work_order_meter_trigger_assigned_to, constraintName=fk42orqs7y05ghgkis54tathjv, referencedTableName=work_order_meter_trigger		\N	4.22.0	\N	\N	7866401576
1687122810094-174	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.950352	174	EXECUTED	9:acdc945a091754f5d928dac083f9366f	addForeignKeyConstraint baseTableName=work_order_meter_trigger_files, constraintName=fk48ipt6j68d2prhkoeo6tv7toc, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-175	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:12.975803	175	EXECUTED	9:78a2326faabd7f2186812bb178f943a4	addForeignKeyConstraint baseTableName=work_order, constraintName=fk4b1ej5p5dfnnqb68te2pd9hx4, referencedTableName=work_order_category		\N	4.22.0	\N	\N	7866401576
1687122810094-176	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.001793	176	EXECUTED	9:1c5790cc5f1bff6fa69b06a81b46bed7	addForeignKeyConstraint baseTableName=labor, constraintName=fk4p8pded3s0v3w690dfbv829im, referencedTableName=time_category		\N	4.22.0	\N	\N	7866401576
1687122810094-177	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.016605	177	EXECUTED	9:877ab779b7adca5ddc8b5a7415137dc4	addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk53hdmxmgd3fjb2fjsh43d1irf, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-178	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.041901	178	EXECUTED	9:13f2b16f8fc71ee09fbba06e03e9bd98	addForeignKeyConstraint baseTableName=meter, constraintName=fk578asjaixmqs7pn07tho2i1pc, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-179	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.057583	179	EXECUTED	9:33081a6bcfb78aa9d937b50ea8a7e00b	addForeignKeyConstraint baseTableName=company_settings, constraintName=fk5bl8j09pkd2jw3tpg4nlx8x9g, referencedTableName=work_order_request_configuration		\N	4.22.0	\N	\N	7866401576
1687122810094-180	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.082924	180	EXECUTED	9:84f858cd8f789ed9ce236e4145494b01	addForeignKeyConstraint baseTableName=workflow, constraintName=fk5bqe81hkk7jfmavn55a8yvca7, referencedTableName=workflow_action		\N	4.22.0	\N	\N	7866401576
1687122810094-181	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.108484	181	EXECUTED	9:21aae9487d201a13dfbeef91a3ed9e5f	addForeignKeyConstraint baseTableName=work_order_customers, constraintName=fk5c0105hu4penp7v2u9tmjg50w, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-182	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.124767	182	EXECUTED	9:8b2be00840f0eae3f5b5392aa8b5bcc8	addForeignKeyConstraint baseTableName=part_preventive_maintenances, constraintName=fk5cmcx8pexxynebufh9lh49vl6, referencedTableName=preventive_maintenance		\N	4.22.0	\N	\N	7866401576
1687122810094-183	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.141116	183	EXECUTED	9:03458d5cd401bdf32cdca47366d5dc6a	addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk5uad3bfd5192xkt6u5lx1lhjw, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-184	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.167188	184	EXECUTED	9:1fc3a77d43cd9d6cd398a2819c12e79d	addForeignKeyConstraint baseTableName=role, constraintName=fk5vkif568seghq1gpej2f64dne, referencedTableName=company_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-185	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.182683	185	EXECUTED	9:fed1a9abdb7984425dea8b879525a7c4	addForeignKeyConstraint baseTableName=request, constraintName=fk5w6no964jn5lpg4tpeugv8xx7, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-186	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.199715	186	EXECUTED	9:22d73c71d42389ccd8f5aa0b35dae8ed	addForeignKeyConstraint baseTableName=workflow_action, constraintName=fk65m0g1wolxboqe8yqq18ehysu, referencedTableName=work_order_category		\N	4.22.0	\N	\N	7866401576
1687122810094-187	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.218507	187	EXECUTED	9:8ba83acd83aa6257f79a5d30bcf89b76	addForeignKeyConstraint baseTableName=request_customers, constraintName=fk676vq0swlk6qsrpecgud7rdww, referencedTableName=customer		\N	4.22.0	\N	\N	7866401576
1687122810094-188	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.24406	188	EXECUTED	9:2fe9a436d6a23d8164162363ba03da99	addForeignKeyConstraint baseTableName=t_multi_parts_part_associations, constraintName=fk68kd07kt2lpb0oach23f1spmm, referencedTableName=multi_parts		\N	4.22.0	\N	\N	7866401576
1687122810094-189	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.269616	189	EXECUTED	9:2cf1127c1058e2bfa1ab698db5db3cd5	addForeignKeyConstraint baseTableName=t_part_user_associations, constraintName=fk690l6jljarx0xx5mq51qhgq64, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
1687122810094-190	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.299826	190	EXECUTED	9:58e9194b56c0322ce060690860e4f852	addForeignKeyConstraint baseTableName=workflow_action, constraintName=fk6nkenbmcv4vyxw23kwm4ftgaq, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-191	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.324597	191	EXECUTED	9:ef21559da7f4945ab1be4510ffed28ca	addForeignKeyConstraint baseTableName=asset, constraintName=fk6qu6wqhpppa2w4y09l3tt4q56, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-192	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.351711	192	EXECUTED	9:5b8224039111a4de76b0922f35009ecb	addForeignKeyConstraint baseTableName=work_order_meter_trigger_customers, constraintName=fk6tm1ncq9jkxakgv2imdbwnntj, referencedTableName=customer		\N	4.22.0	\N	\N	7866401576
1687122810094-193	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.374548	193	EXECUTED	9:df50c8a60b8ff43900974a20b02b1463	addForeignKeyConstraint baseTableName=t_part_vendor_associations, constraintName=fk7d9ha6pxi5gajdqeds5ekdcw5, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
1687122810094-194	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.400524	194	EXECUTED	9:99618e811044e8de893e118ef4cdc5c7	addForeignKeyConstraint baseTableName=workflow_condition, constraintName=fk7mrdl03tbxy73louegqmtff5y, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
1687122810094-195	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.424599	195	EXECUTED	9:4426d0f4499fb29cdfd2e6d03a0cb56b	addForeignKeyConstraint baseTableName=role_edit_other_permissions, constraintName=fk7rf93e2irl5320ogujwr8wcgt, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
1687122810094-196	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.44187	196	EXECUTED	9:52396f6a797b3c037b10eaf44049e20a	addForeignKeyConstraint baseTableName=meter, constraintName=fk7sr43v36jpwvqhwvuk0o8ob0w, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-197	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.468417	197	EXECUTED	9:76a02dad3a38e37d499870f23617dae2	addForeignKeyConstraint baseTableName=t_part_user_associations, constraintName=fk82khjnm7mtmukbbuwnm5okidn, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-198	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.482878	198	EXECUTED	9:175f3149ba2e5b83e18ba08fd3048226	addForeignKeyConstraint baseTableName=customer, constraintName=fk86m32arbbnl01mtk7qjeqi0mu, referencedTableName=currency		\N	4.22.0	\N	\N	7866401576
1687122810094-199	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.500034	199	EXECUTED	9:cfd0def6de831e0b58f743009bf9ca78	addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fk87doqr843tj4vmxarqujm3sgy, referencedTableName=meter		\N	4.22.0	\N	\N	7866401576
1687122810094-200	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.516811	200	EXECUTED	9:867a9371826097b33aa662a687b3fb66	addForeignKeyConstraint baseTableName=time_category, constraintName=fk87e9ddkvokl4g0d787clik15c, referencedTableName=company_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-201	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.533627	201	EXECUTED	9:54e39f7e67108fd069fe905f143f85e1	addForeignKeyConstraint baseTableName=labor, constraintName=fk88ovjan75lbo5xk7k7omt0xb6, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-202	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.5513	202	EXECUTED	9:984e061d0487e672553ebbdd3be0b5b7	addForeignKeyConstraint baseTableName=work_order, constraintName=fk89batrcg5n0tvewqhad27e8oa, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-203	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.575095	203	EXECUTED	9:85bd34aeec86b28f6492956e33d0727f	addForeignKeyConstraint baseTableName=t_meter_user_associations, constraintName=fk8ikpoqiwcc3i40wdfjl2dynv7, referencedTableName=meter		\N	4.22.0	\N	\N	7866401576
1687122810094-204	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.592188	204	EXECUTED	9:932f990ba3214d4d90bf8dc951e0a81e	addForeignKeyConstraint baseTableName=meter, constraintName=fk8jgoj4oi6b9sjqeuh9v592a6q, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-205	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.60814	205	EXECUTED	9:ca6faff986d855c291b985f8b2962537	addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fk8ldob1vt7bg8dexi3p6x86sfo, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
1687122810094-206	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.625748	206	EXECUTED	9:c41ea10cab2d1742dd42b5b0c1eb6294	addForeignKeyConstraint baseTableName=preventive_maintenance_files, constraintName=fk8mtccux67q9rtp914y4n7jvom, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-207	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.651654	207	EXECUTED	9:01509d33a7a05f01ca85750b0a194115	addForeignKeyConstraint baseTableName=t_location_vendor_associations, constraintName=fk8qdsmekvft0a8cjricw0fyjeq, referencedTableName=vendor		\N	4.22.0	\N	\N	7866401576
1687122810094-208	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.667784	208	EXECUTED	9:88aa20157b27c50cc310f49a7a0d481f	addForeignKeyConstraint baseTableName=preventive_maintenance_assigned_to, constraintName=fk8s7h4xe4shx1myrlnum9wj23h, referencedTableName=preventive_maintenance		\N	4.22.0	\N	\N	7866401576
1687122810094-209	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.684618	209	EXECUTED	9:cf837f7d5f2c0ee8a54305fa16df8cd1	addForeignKeyConstraint baseTableName=t_part_team_associations, constraintName=fk8xln4ekdxsmga312jsw9lqxg8, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
1687122810094-210	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.699896	210	EXECUTED	9:07e98380b9dc7fcda4ddcf56195d4e5f	addForeignKeyConstraint baseTableName=notification, constraintName=fk99ahq0v75lcyyue9jk2jx01xh, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-211	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.737355	211	EXECUTED	9:828ed912c7f81ef003cf816728acc756	addForeignKeyConstraint baseTableName=company_settings, constraintName=fk9lv45cb6urv0o8r8sq1exw2rt, referencedTableName=general_preferences		\N	4.22.0	\N	\N	7866401576
1687122810094-212	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.85098	212	EXECUTED	9:1dbfbe8040729182cc72c7bb027847b5	addForeignKeyConstraint baseTableName=general_preferences, constraintName=fk9of1ivg6k1wtws25cck4x7t50, referencedTableName=company_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-213	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.908616	213	EXECUTED	9:42a6c8dd817bfbdf7fe0cff941ebf3fe	addForeignKeyConstraint baseTableName=location, constraintName=fk9s1sco601u8l6ptdxf432h4kb, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-214	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.933531	214	EXECUTED	9:7dd5c841371cee5262f36b0fb4f5ecf3	addForeignKeyConstraint baseTableName=verification_token, constraintName=fk9sh6q5nyk1pmm19t235i67sxk, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-215	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.958361	215	EXECUTED	9:84102f6b7105a4477e62c5d30744f267	addForeignKeyConstraint baseTableName=own_user_work_orders, constraintName=fk9shb970menrny3c08rd8hqwd5, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-216	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.974936	216	EXECUTED	9:d0ba339daf645722333806e7e5f3a67e	addForeignKeyConstraint baseTableName=own_user_preventive_maintenances, constraintName=fk9ttebk37s6yxteght7367u6hl, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-217	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:13.992552	217	EXECUTED	9:3b81bb8761407ce2e58641157216fe00	addForeignKeyConstraint baseTableName=work_order, constraintName=fkac4vsg728gaycwq1w9o77uw3c, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-218	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.008658	218	EXECUTED	9:c28182c7a72ad8710fc5e948333b0638	addForeignKeyConstraint baseTableName=work_order, constraintName=fkajaqh96l0dquvxdfw8fj77241, referencedTableName=preventive_maintenance		\N	4.22.0	\N	\N	7866401576
1687122810094-219	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.033661	219	EXECUTED	9:a9cb273951e9a1c6f739b24c046293d1	addForeignKeyConstraint baseTableName=multi_parts, constraintName=fkam5yy13545on89ahiokjtb59q, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-220	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.050734	220	EXECUTED	9:33ec6d4880d2fb388ac428e4136d2ecc	addForeignKeyConstraint baseTableName=asset, constraintName=fkas2sx5fk8xkk8l6mppu2tmlvc, referencedTableName=deprecation		\N	4.22.0	\N	\N	7866401576
1687122810094-221	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.068681	221	EXECUTED	9:0f64a4dbe6a3f152ac52d113932e62a8	addForeignKeyConstraint baseTableName=work_order, constraintName=fkauql9ts1kbmwftgtrjbdys6a3, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
1687122810094-222	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.08387	222	EXECUTED	9:ce9bb6db3b6ae1945152ffcd1b99fbf9	addForeignKeyConstraint baseTableName=t_location_vendor_associations, constraintName=fkb6alk3ojlofcs76q4hnce764b, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-223	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.10004	223	EXECUTED	9:670e04acc49fd874e836e8defe12b3d7	addForeignKeyConstraint baseTableName=part_quantity, constraintName=fkb8l63n0csjq7q33wwbkvsj61u, referencedTableName=purchase_order		\N	4.22.0	\N	\N	7866401576
1687122810094-224	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.11771	224	EXECUTED	9:4ee984c00162694080b6ae09890e76c0	addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkbdhu8fagmbqqtyf07h10lap9o, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-225	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.133696	225	EXECUTED	9:0d6828c2556d70e413ee41287e478317	addForeignKeyConstraint baseTableName=work_order_meter_trigger_assigned_to, constraintName=fkbjgihoivnrlo4tnjf3mlb93e8, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-226	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.150308	226	EXECUTED	9:444efdb6189b743241afdd4becdc94bf	addForeignKeyConstraint baseTableName=workflow_condition, constraintName=fkbn902y2gyu5mrf43spdiw8duo, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
1687122810094-227	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.167268	227	EXECUTED	9:777140c9a40a7632380534c0745366ab	addForeignKeyConstraint baseTableName=asset, constraintName=fkbnbckrvy4gleqsugkauihx7d7, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-228	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.184637	228	EXECUTED	9:35f0c60f4e356800458d565874fd4c1e	addForeignKeyConstraint baseTableName=task, constraintName=fkbopfrnwvm6sr4iq4y1j8xa36e, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-229	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.200604	229	EXECUTED	9:c2a02d8c77896c9d25f5980808c6ce5a	addForeignKeyConstraint baseTableName=company, constraintName=fkbsm5cfeu1upv2si83iye7nehs, referencedTableName=bank_card		\N	4.22.0	\N	\N	7866401576
1687122810094-230	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.225487	230	EXECUTED	9:3177026ef86423cf5c1eddc1067ded3e	addForeignKeyConstraint baseTableName=workflow_action, constraintName=fkbvldf2gcw2fnr9flgnfr76i7i, referencedTableName=checklist		\N	4.22.0	\N	\N	7866401576
1687122810094-231	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.250345	231	EXECUTED	9:3c9939fc0bc4ad2d2075acc6ff61de5e	addForeignKeyConstraint baseTableName=part_consumption, constraintName=fkbx2tggt11xc2ofuwui2xsxkg0, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
1687122810094-232	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.275425	232	EXECUTED	9:6a519c33138777f32f9d5278c2beee12	addForeignKeyConstraint baseTableName=location, constraintName=fkbxoiqd2lmvk7c3r3qhfoou2py, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-233	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.300382	233	EXECUTED	9:6df99818c0a4d8e89f17e5fc06bca359	addForeignKeyConstraint baseTableName=workflow_action, constraintName=fkbxotj0ge7bcd66u0j46hscm0o, referencedTableName=workflow		\N	4.22.0	\N	\N	7866401576
1687122810094-234	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.317787	234	EXECUTED	9:0c97da8702949d32978d069760b873d1	addForeignKeyConstraint baseTableName=purchase_order_category, constraintName=fkc7wlc4jicpk0243alj8biab6v, referencedTableName=company_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-235	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.347897	235	EXECUTED	9:89fb59e217bbc1986b32fe8709173c4c	addForeignKeyConstraint baseTableName=customer, constraintName=fkcc6lvs1hfb70cc5rjbyq0m8is, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-236	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.375676	236	EXECUTED	9:7abafbae6a5762e401eed3e1956dc9cd	addForeignKeyConstraint baseTableName=work_order_files, constraintName=fkccol3khq2jntfddtvcfv8hk56, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-237	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.394895	237	EXECUTED	9:f4edb175763e6dd7cfe26041318a4e14	addForeignKeyConstraint baseTableName=part_preventive_maintenances, constraintName=fkcec0nx6ooubsuiwcwg23jod93, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
1687122810094-238	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.409986	238	EXECUTED	9:2cd624898de853e61891f4acb29802ea	addForeignKeyConstraint baseTableName=own_user_work_orders, constraintName=fkcgnpjx8ahn3ptxpl9ucot819u, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-239	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.425916	239	EXECUTED	9:b66407074b1fa41fe06105f5f032b5c5	addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fkcp1qytc19odw5ngu7y4lx79me, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
1687122810094-240	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.45111	240	EXECUTED	9:3693706750461f021a454527f9d4b42e	addForeignKeyConstraint baseTableName=own_user_preventive_maintenances, constraintName=fkcppm5srhdsuc9di027fiv62aa, referencedTableName=preventive_maintenance		\N	4.22.0	\N	\N	7866401576
1687122810094-241	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.475794	241	EXECUTED	9:d8e4420b2000219bff71fc39a7db8571	addForeignKeyConstraint baseTableName=t_meter_user_associations, constraintName=fkctimil7gh7ea6xa1n98kea0id, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-242	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.501038	242	EXECUTED	9:389d940ea473f344aa85d7790df45594	addForeignKeyConstraint baseTableName=custom_field, constraintName=fkcwi4mla1ubj888tvm6ex3k3hy, referencedTableName=vendor		\N	4.22.0	\N	\N	7866401576
1687122810094-243	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.527245	243	EXECUTED	9:e37cab5b09ec316ecd16766c05ce26e3	addForeignKeyConstraint baseTableName=workflow_action, constraintName=fkd1dqs6sf06v5i8jp26pax02dc, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-244	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.542918	244	EXECUTED	9:c85767d3030340f89a64da36d061d76a	addForeignKeyConstraint baseTableName=company, constraintName=fkd2u2jho0d84whs0ryeg9ixs5t, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-245	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.567583	245	EXECUTED	9:fbe5d439fbceaaca6ee93e4cd546900e	addForeignKeyConstraint baseTableName=checklist_task_bases, constraintName=fkd34phs94o7382otdgl82mcoua, referencedTableName=checklist		\N	4.22.0	\N	\N	7866401576
1687122810094-246	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.934729	246	EXECUTED	9:c80c9830c0c45b9cb303a52230930f4d	addForeignKeyConstraint baseTableName=request_files, constraintName=fkd3vswlusjseoo7lpwb0697w2o, referencedTableName=request		\N	4.22.0	\N	\N	7866401576
1687122810094-247	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.95072	247	EXECUTED	9:d6e9945096843051b6139af2eb8a5437	addForeignKeyConstraint baseTableName=task_base, constraintName=fkd4mq9o4l0yvmwa8n913k8xmei, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-248	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:14.975622	248	EXECUTED	9:9dd4d94e9e0e6a239db13c776212d932	addForeignKeyConstraint baseTableName=work_order, constraintName=fkdbtdl51i4yup1hs6ek3ecqros, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-249	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.00265	249	EXECUTED	9:c36b1d0ecade329a8f9a2e238074af9b	addForeignKeyConstraint baseTableName=role_view_permissions, constraintName=fkdcn9sty6hgjhdocywpdyqbl8s, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
1687122810094-250	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.026143	250	EXECUTED	9:e2a388f9fae94d02009a15b0a7c8d56c	addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkdkxi8xmqmo48y8xtml1860nbc, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-251	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.051221	251	EXECUTED	9:8bc7ed48aae573e60375afbaf0613424	addForeignKeyConstraint baseTableName=work_order_files, constraintName=fkdoggd73pxsy9naoq00g3epsg1, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-252	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.068403	252	EXECUTED	9:7f0d7a82df6a8734f3b2a423d7fc3d1d	addForeignKeyConstraint baseTableName=request_files, constraintName=fke28fh1hvbl1e8jww275n3b1w0, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-253	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.095374	253	EXECUTED	9:095b1fb4d7da9ba1a67c15a7b267fb0d	addForeignKeyConstraint baseTableName=t_location_user_associations, constraintName=fke43mw9vk8u1y3ugxjhwt19s0g, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-254	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.109385	254	EXECUTED	9:07c6c97905afce8d903b3499dbfb2428	addForeignKeyConstraint baseTableName=own_user, constraintName=fkedmmabpmsf25ut5ak07i1rban, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-255	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.127986	255	EXECUTED	9:ee346a6e51e2f02400ae694139e4bfc8	addForeignKeyConstraint baseTableName=t_asset_file_associations, constraintName=fkefr6a3an7giyclgfs4e2vqjp0, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-256	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.144434	256	EXECUTED	9:7f8851301033d2114bcd88b8ad603830	addForeignKeyConstraint baseTableName=request_assigned_to, constraintName=fkeg8mmectqp7vcxgxw7k64wt1h, referencedTableName=request		\N	4.22.0	\N	\N	7866401576
1687122810094-257	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.160348	257	EXECUTED	9:86693a0b28975088f2dd322b2bd4fc91	addForeignKeyConstraint baseTableName=part, constraintName=fkeh8vu21l8gci666ew34wnfgb9, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-258	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.184777	258	EXECUTED	9:330ff70159852a70706bd958f4630490	addForeignKeyConstraint baseTableName=task_option, constraintName=fkepxf7nnly1w2n7w9c4wj9w68m, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-259	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.201694	259	EXECUTED	9:0b7d374c15f7c65507fbc05f46621a3d	addForeignKeyConstraint baseTableName=workflow_condition, constraintName=fkexm8hsr4hficvbx66p66asyhs, referencedTableName=vendor		\N	4.22.0	\N	\N	7866401576
1687122810094-260	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.226638	260	EXECUTED	9:d4a80aa9d5f6364151f59926ab6f66c9	addForeignKeyConstraint baseTableName=user_invitation, constraintName=fkf77hi4ixclj9edbkfheps1sv9, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
1687122810094-261	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.242942	261	EXECUTED	9:f8c5b800b25f56353e980649bf0a62df	addForeignKeyConstraint baseTableName=deprecation, constraintName=fkfcqj01lp3ibnkgsmym76tx1hh, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-262	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.261609	262	EXECUTED	9:27b7f273d9dc8f44e112a90e4cf38fa7	addForeignKeyConstraint baseTableName=task_base, constraintName=fkfcyjas01bhns54mn9uxk3xqx8, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-263	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.28522	263	EXECUTED	9:c24aa84f1795a3643f5144f1da23a6db	addForeignKeyConstraint baseTableName=floor_plan, constraintName=fkfg2lm01gcc8gwo3kkm1l64vc0, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-264	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.31009	264	EXECUTED	9:4d32285711c6ee24ad91b239f8d007d3	addForeignKeyConstraint baseTableName=relation, constraintName=fkfi6xl41fol251r2391ypx9ga5, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-265	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.336648	265	EXECUTED	9:21612c647fe340c499accc376c860f11	addForeignKeyConstraint baseTableName=workflow_condition, constraintName=fkfmbloqmc60bpasgbnps5qvtps, referencedTableName=workflow		\N	4.22.0	\N	\N	7866401576
1687122810094-266	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.360279	266	EXECUTED	9:e38909c73f2cec73da3ed6385c10aa38	addForeignKeyConstraint baseTableName=labor, constraintName=fkfqjl9rhhuh45t4tyuo7i5qys9, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-267	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.376912	267	EXECUTED	9:d39bb4aa5bcb645e09c8b9f435741d0b	addForeignKeyConstraint baseTableName=company, constraintName=fkfv376ws8n2akfbxvagtxbkiu2, referencedTableName=company_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-268	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.401242	268	EXECUTED	9:5530ff57e8d81ad796ac97c4ac3a88a1	addForeignKeyConstraint baseTableName=request, constraintName=fkfweq9owhxrrcsowk9w12qgmrb, referencedTableName=work_order_category		\N	4.22.0	\N	\N	7866401576
1687122810094-269	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.426672	269	EXECUTED	9:1c02d083f16255d230861a4e11afa6df	addForeignKeyConstraint baseTableName=work_order_history, constraintName=fkggkgvrsfxoevabt4igrse99m3, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-270	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.452313	270	EXECUTED	9:be214e3e2c9efddd8462ceacceab628b	addForeignKeyConstraint baseTableName=t_work_order_file_associations, constraintName=fkghh8ggrdasrs4wij0xneb4qhj, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-271	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.476633	271	EXECUTED	9:6970fa6cd163aee28db012263637b279	addForeignKeyConstraint baseTableName=workflow_secondary_conditions, constraintName=fkghlfm1gckeadderktdefpo66s, referencedTableName=workflow		\N	4.22.0	\N	\N	7866401576
1687122810094-272	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.50143	272	EXECUTED	9:3acb0c2153a99df45032c1f31affbb7b	addForeignKeyConstraint baseTableName=t_work_order_file_associations, constraintName=fkgky3mpbw56uh8apli8ys6w4lv, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-273	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.517912	273	EXECUTED	9:29e58a92e808ee20d243804b9ef9c99d	addForeignKeyConstraint baseTableName=work_order_customers, constraintName=fkglrmndromgkolt5unqykpu45u, referencedTableName=customer		\N	4.22.0	\N	\N	7866401576
1687122810094-274	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.534711	274	EXECUTED	9:6ece0afe1c4f38ecf90894bee7ccdfad	addForeignKeyConstraint baseTableName=task_base, constraintName=fkgtij68ko3kykqk1od01ahoudg, referencedTableName=meter		\N	4.22.0	\N	\N	7866401576
1687122810094-275	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.551575	275	EXECUTED	9:b99207ce8d58795b13218ae3c48a9fd6	addForeignKeyConstraint baseTableName=t_multi_parts_part_associations, constraintName=fkh2jvrtqx4b25nfqafdlc92aek, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
1687122810094-276	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.568662	276	EXECUTED	9:4f58e24718a56b6e1613230929923662	addForeignKeyConstraint baseTableName=asset, constraintName=fkhh76eg71adtmdagspxgbnmjd5, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-277	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.593135	277	EXECUTED	9:756913c5f01e4777bb937ce5783fe3fb	addForeignKeyConstraint baseTableName=checklist_task_bases, constraintName=fkhk7924rrpw72xmw6xcnd04xtf, referencedTableName=task_base		\N	4.22.0	\N	\N	7866401576
1687122810094-278	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.611937	278	EXECUTED	9:329c59ed0beb77e084afd5286ff2d481	addForeignKeyConstraint baseTableName=subscription, constraintName=fkhn8hnxbdoi29nb4m7ojkocqfm, referencedTableName=subscription_plan		\N	4.22.0	\N	\N	7866401576
1687122810094-279	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.635631	279	EXECUTED	9:436c1f7c5e489a269e6174cda6b71e7c	addForeignKeyConstraint baseTableName=workflow_condition, constraintName=fkhsrmx7f4fbfh4g1jdo5vray90, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-280	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.651531	280	EXECUTED	9:f044481691bf439a981f972f614c29d5	addForeignKeyConstraint baseTableName=t_location_file_associations, constraintName=fkhtvits97qtdn3ocj1kgik44j, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-281	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.676587	281	EXECUTED	9:472bfd6be9e55ba739fb32ca937d8621	addForeignKeyConstraint baseTableName=additional_cost, constraintName=fkhw3t1120mikcf9ajl5tvqb4le, referencedTableName=cost_category		\N	4.22.0	\N	\N	7866401576
1687122810094-282	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.701767	282	EXECUTED	9:350c5e6d5fb09756292cf0c26feef931	addForeignKeyConstraint baseTableName=asset, constraintName=fkhw44q3ymkd329b8b6mvqxatsh, referencedTableName=asset_category		\N	4.22.0	\N	\N	7866401576
1687122810094-283	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.71834	283	EXECUTED	9:d8ed2b23defa132766e66c40d518c17b	addForeignKeyConstraint baseTableName=t_request_file_associations, constraintName=fki27xearjt3x6ralbb0of1jmmd, referencedTableName=request		\N	4.22.0	\N	\N	7866401576
1687122810094-284	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.73484	284	EXECUTED	9:b65a6ac401f81ded4db6b42d4e4f7cdf	addForeignKeyConstraint baseTableName=part_consumption, constraintName=fkib1h4krpiuuk1meixq7qf9g86, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-285	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.75157	285	EXECUTED	9:eae005e875ede4ac48c7d67c1005be53	addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fkibhc2hvq2hfbom3rwxu7pfxw0, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-286	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.768277	286	EXECUTED	9:5c79abd8de28b9161aa0775bc8025d0c	addForeignKeyConstraint baseTableName=floor_plan, constraintName=fkidx35wj5iwhfi5xrcs9jdsr2d, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-287	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.785681	287	EXECUTED	9:b477b464d75b6f63c907d14fed7c970d	addForeignKeyConstraint baseTableName=t_asset_customer_associations, constraintName=fkil356y7ax7m8tqfryd4p8pe6o, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-288	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.812014	288	EXECUTED	9:56b9f2d27841be663bd92361e4d98001	addForeignKeyConstraint baseTableName=file, constraintName=fkipblk8l80i440v7n7be1gnyet, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-289	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.827653	289	EXECUTED	9:df36e8f8ee4b69f3a9f76c33a4e07c80	addForeignKeyConstraint baseTableName=request, constraintName=fkj7y0rwrqngdydkkdcohwisqq6, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-290	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.845585	290	EXECUTED	9:323ade1827ea0d4681a5e329965f3f6d	addForeignKeyConstraint baseTableName=part_consumption, constraintName=fkj99sa2uououd6s977aqyc0yri, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-291	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.868368	291	EXECUTED	9:0e06bdea3d148fd2850d75b53c64f6f3	addForeignKeyConstraint baseTableName=t_asset_user_associations, constraintName=fkjgn04l4eish0drw94bb50lrk3, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-292	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:15.943804	292	EXECUTED	9:43b583b2980320e6f793e355aa322f70	addForeignKeyConstraint baseTableName=preventive_maintenance_customers, constraintName=fkjihm0pei7bll8d9oim1v4edjo, referencedTableName=preventive_maintenance		\N	4.22.0	\N	\N	7866401576
1687122810094-293	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.019058	293	EXECUTED	9:4ece57ca4c9953dfaf1d9afd20003920	addForeignKeyConstraint baseTableName=preventive_maintenance_assigned_to, constraintName=fkjqfkojt6e6my5qxjgirsg6v8, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-294	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.061458	294	EXECUTED	9:75d7219b7e1d21746736b9aca625f7a1	addForeignKeyConstraint baseTableName=location, constraintName=fkjuo4g2hd6k6g383v9jr6megvr, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-295	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.085339	295	EXECUTED	9:32c2ff3ba5416f2df7aa4485cf6d35e0	addForeignKeyConstraint baseTableName=workflow_condition, constraintName=fkjus3y7kh66dyo0ryefx02iqx3, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-296	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.101778	296	EXECUTED	9:b5e29da32564b58050c8edf3beb4788b	addForeignKeyConstraint baseTableName=task_base, constraintName=fkjuw0e6wckoo1tqast1m6baj9f, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-297	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.135456	297	EXECUTED	9:b9c945e7ab790c1385618e8fffb6243c	addForeignKeyConstraint baseTableName=workflow_action, constraintName=fkk62qy20rgsjmy2l8jvehrew58, referencedTableName=purchase_order_category		\N	4.22.0	\N	\N	7866401576
1687122810094-298	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.202264	298	EXECUTED	9:df0e7a9783e189c2221cfa64951ada8f	addForeignKeyConstraint baseTableName=t_asset_customer_associations, constraintName=fkk6oovqj8yvfaxueq7pdjm9rj6, referencedTableName=customer		\N	4.22.0	\N	\N	7866401576
1687122810094-299	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.268902	299	EXECUTED	9:6e240191b097401bd1d232bea337b011	addForeignKeyConstraint baseTableName=cost_category, constraintName=fkkbgeqfdaesfnsrbf0vxfdho6t, referencedTableName=company_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-300	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.318794	300	EXECUTED	9:a37dd3d84e0de7cbd8f01bbea145bebf	addForeignKeyConstraint baseTableName=checklist, constraintName=fkkffakgosiaa46j512a564wkpd, referencedTableName=company_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-301	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.336653	301	EXECUTED	9:61955b9a97b9900af9350d2872f5b8b6	addForeignKeyConstraint baseTableName=file, constraintName=fkkl8espv0gf1wcu82gvj2lccbm, referencedTableName=task		\N	4.22.0	\N	\N	7866401576
1687122810094-302	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.352885	302	EXECUTED	9:031cda8537cf0ebd5000493582e921bd	addForeignKeyConstraint baseTableName=task_option, constraintName=fkko048mkiejn0ikwy5t4rqwf7o, referencedTableName=task_base		\N	4.22.0	\N	\N	7866401576
1687122810094-303	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.368799	303	EXECUTED	9:0738be967b1929ba53bb2d84e6926557	addForeignKeyConstraint baseTableName=task, constraintName=fkkovhsjug063l45ggbgdfxp21s, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-304	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.3857	304	EXECUTED	9:2ca30c0067c82c185ae1142aa5a6740d	addForeignKeyConstraint baseTableName=work_order_meter_trigger_customers, constraintName=fkkvfp8se58k6wyyt8ctgv4r3f0, referencedTableName=work_order_meter_trigger		\N	4.22.0	\N	\N	7866401576
1687122810094-305	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.411353	305	EXECUTED	9:f62a6534bb337d497dac6d5987186a03	addForeignKeyConstraint baseTableName=request_customers, constraintName=fklbeh6vh70b2pqoj6lri2ua4fk, referencedTableName=request		\N	4.22.0	\N	\N	7866401576
1687122810094-306	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.427224	306	EXECUTED	9:82795034bf0428cfe93b1efbf3c6a85f	addForeignKeyConstraint baseTableName=t_part_vendor_associations, constraintName=fklhnjg0qhqks9ob72oybq4xk73, referencedTableName=vendor		\N	4.22.0	\N	\N	7866401576
1687122810094-307	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.445113	307	EXECUTED	9:46787f8233052dcb40d53b17b9f98150	addForeignKeyConstraint baseTableName=asset_category, constraintName=fklj3296bvmjcd0xlho5feip44a, referencedTableName=company_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-308	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.470747	308	EXECUTED	9:b15dc1de9fe5da25462e01e8b3f505be	addForeignKeyConstraint baseTableName=t_location_team_associations, constraintName=fkljl6bq0u1fc9qgyj3ry1pfu1n, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-309	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.48574	309	EXECUTED	9:75c6083ad49201401bf76d8f32e75b0e	addForeignKeyConstraint baseTableName=t_asset_part_associations, constraintName=fklok6yse9itekmdxni6i1f58ys, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-310	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.502291	310	EXECUTED	9:ccc05a799b792e50bb997857a4634369	addForeignKeyConstraint baseTableName=company_settings, constraintName=fklr3cfk7ltvoc41wylou0p9llc, referencedTableName=work_order_configuration		\N	4.22.0	\N	\N	7866401576
1687122810094-311	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.519522	311	EXECUTED	9:776c4425296a9a3f29e1a80b179b2532	addForeignKeyConstraint baseTableName=t_request_file_associations, constraintName=fklrujxbod3pgniljml93urvthe, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-312	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.535504	312	EXECUTED	9:9c63cc53079953098a8a139cecfacf2b	addForeignKeyConstraint baseTableName=workflow_action, constraintName=fklujtc6kod27c7hqhtuvfx5nx6, referencedTableName=work_order_category		\N	4.22.0	\N	\N	7866401576
1687122810094-313	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.560695	313	EXECUTED	9:8328a40ae678fa29aed14dff5be5662a	addForeignKeyConstraint baseTableName=preventive_maintenance_customers, constraintName=fkm4lsl8y9ttb1jvliu0af15mh3, referencedTableName=customer		\N	4.22.0	\N	\N	7866401576
1687122810094-314	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.577269	314	EXECUTED	9:f11e90eba8a421a863a37dbd3be08ae7	addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkmdb3avajahyo8mc6wi38ls8xi, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-315	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.593912	315	EXECUTED	9:c4181f8c53a3430c879146428b348ca0	addForeignKeyConstraint baseTableName=work_order_assigned_to, constraintName=fkmfhu1adi2mobtmdpsprmuo267, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-316	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.610906	316	EXECUTED	9:7598c5749822fe178b3633e03ff3784c	addForeignKeyConstraint baseTableName=t_part_file_associations, constraintName=fkmjt71i7hevju3uswyyumdgttb, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
1687122810094-317	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.627835	317	EXECUTED	9:ae1f5182fc1482a19d53f410f22e6727	addForeignKeyConstraint baseTableName=request, constraintName=fkml2rlcjiurmq5rjyw1gmsstf6, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-318	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.644084	318	EXECUTED	9:17daaabd44a7345d2842a8a4c20936b6	addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkmlswjhdj6yvdr0gxttjbivans, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-319	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.66909	319	EXECUTED	9:62d2aaa856cc52f78387f98daa5f91cf	addForeignKeyConstraint baseTableName=relation, constraintName=fkmn3265pc5poqrn82h1j75if3p, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-320	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.685785	320	EXECUTED	9:735bf32084da1c2db50f65f586f8aedb	addForeignKeyConstraint baseTableName=asset, constraintName=fkmq4as1d1exvm4mg3ayokdan30, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-321	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.702534	321	EXECUTED	9:99dc09a9be530c4bc55fef66efa991dd	addForeignKeyConstraint baseTableName=request, constraintName=fkn6hy6udqudy40u4cgtwvwtp9l, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-322	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.719306	322	EXECUTED	9:b5126fce59e1cddcfa9b853ccb5adc8a	addForeignKeyConstraint baseTableName=purchase_order, constraintName=fknhrkwmvmqly4yq8isdbsbs6mc, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-323	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.737034	323	EXECUTED	9:e25e495c63b5965754abb16ce599d301	addForeignKeyConstraint baseTableName=work_order, constraintName=fknixhvhyqdk11xntyainal50tf, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-324	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.753573	324	EXECUTED	9:3e130110d63f3bff262fe0abb350a5fb	addForeignKeyConstraint baseTableName=field_configuration, constraintName=fknm0jfo2of1li65idn1qvbbm00, referencedTableName=work_order_configuration		\N	4.22.0	\N	\N	7866401576
1687122810094-325	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.769323	325	EXECUTED	9:97cc98db87a631ea30770380519e8f25	addForeignKeyConstraint baseTableName=t_asset_part_associations, constraintName=fkno24a5qbnjjn9xl0x2goppspd, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
1687122810094-326	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.786375	326	EXECUTED	9:7a32bc19e52683795e1456d17908cf3a	addForeignKeyConstraint baseTableName=work_order, constraintName=fko87wf45c2qbyn4jhgjv8s4s5d, referencedTableName=request		\N	4.22.0	\N	\N	7866401576
1687122810094-327	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.812687	327	EXECUTED	9:c0826e5d89f2557c2e56a406d03f420c	addForeignKeyConstraint baseTableName=meter, constraintName=fkoid61jgpxbr04np7rop8pag13, referencedTableName=meter_category		\N	4.22.0	\N	\N	7866401576
1687122810094-328	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.837883	328	EXECUTED	9:75dacf169fa9011b61f75277ef2dd1eb	addForeignKeyConstraint baseTableName=company_settings, constraintName=fkokimhprb4eh1c0d48brd1fdaa, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-329	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.852744	329	EXECUTED	9:dc89d11f8b160466ed084e77aed0825f	addForeignKeyConstraint baseTableName=work_order_meter_trigger_files, constraintName=fkol2wwydmtktqbnc7lvv23r5jy, referencedTableName=work_order_meter_trigger		\N	4.22.0	\N	\N	7866401576
1687122810094-330	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.86946	330	EXECUTED	9:a29bbbe29cfb1ae9d5ca2fd63d84954c	addForeignKeyConstraint baseTableName=workflow_action, constraintName=fkonpcm48v2k8p83xkj6gf5wwip, referencedTableName=vendor		\N	4.22.0	\N	\N	7866401576
1687122810094-331	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.911422	331	EXECUTED	9:27b205be846aad27acfa97195b357f85	addForeignKeyConstraint baseTableName=asset, constraintName=fkoo11h2f4j12wv0axk6d8u1wy0, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-332	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.936754	332	EXECUTED	9:0a09e65759e459bf8dd4ff0eb4351bb2	addForeignKeyConstraint baseTableName=request, constraintName=fkoo6uxlauwwyxfohx3lver2t0x, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-333	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.952948	333	EXECUTED	9:1bc6cfc9bb3d069864152329607d6096	addForeignKeyConstraint baseTableName=part_quantity, constraintName=fkoosoyfli9uk7bitxrpkrthrnj, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-334	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.978651	334	EXECUTED	9:04621774e6d9dd94b75dee0351967a54	addForeignKeyConstraint baseTableName=workflow_condition, constraintName=fkoueqwngifye55uqf2pj5u0257, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-335	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:16.99485	335	EXECUTED	9:ef5ae1a85cb25e14211303d6a2d5920f	addForeignKeyConstraint baseTableName=additional_cost, constraintName=fkov7r0agrfyv2u9v67rd4e4hxf, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-336	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.020365	336	EXECUTED	9:01816dbdbf1bf5c3cf36e606f0f84947	addForeignKeyConstraint baseTableName=work_order_request_configuration, constraintName=fkow32v30lf3pnb8wnvp5lqst0w, referencedTableName=company_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-337	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.079503	337	EXECUTED	9:2a7ca24c055f82dce84b4ab3786a448a	addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fkp1wj9d43qdhi19swp3ab00r4e, referencedTableName=work_order_category		\N	4.22.0	\N	\N	7866401576
1687122810094-338	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.139897	338	EXECUTED	9:7442a0d7aca026276531b8a19616229d	addForeignKeyConstraint baseTableName=t_part_team_associations, constraintName=fkp3whk5onr642t9ts5p2jmuda9, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
1687122810094-339	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.163461	339	EXECUTED	9:9a4c69624eb1415131cd6c4ce9a11bbc	addForeignKeyConstraint baseTableName=work_order, constraintName=fkp4hbmaa9hcp6myymsfyxg6fo2, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-340	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.179317	340	EXECUTED	9:175bd5ec4d7efc8dce081cf3b037eb1e	addForeignKeyConstraint baseTableName=t_asset_vendor_associations, constraintName=fkpgtou9e97sr7cmfyxfp1hp9sb, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-341	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.204256	341	EXECUTED	9:fce4b73e3d7b69b8659d1045a9580bd2	addForeignKeyConstraint baseTableName=t_location_file_associations, constraintName=fkpxrshqnllftrn323eubyaqqhq, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-342	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.229437	342	EXECUTED	9:1461c7a340ed23fd50ca600d13bab73a	addForeignKeyConstraint baseTableName=team, constraintName=fkq7becd703i1w0ry1jxy15qxid, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-343	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.246508	343	EXECUTED	9:3f0eee468eec5394bcc1e2b96b8ab9c1	addForeignKeyConstraint baseTableName=preventive_maintenance_files, constraintName=fkqhoc4ma9gysgmv2445yitvs8f, referencedTableName=preventive_maintenance		\N	4.22.0	\N	\N	7866401576
1687122810094-344	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.262646	344	EXECUTED	9:89defdf08ac61ba7dfc3a5ccabc1e366	addForeignKeyConstraint baseTableName=part_quantity, constraintName=fkqipxpeva75fa76890xnl4u0fx, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-345	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.288129	345	EXECUTED	9:4e90be5fb207acd958eebc518905edd8	addForeignKeyConstraint baseTableName=request_assigned_to, constraintName=fkqlbo8p3wkhw4ddewc0cx4d28q, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-346	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.30437	346	EXECUTED	9:b74c4baf107181c7c12c1c458d4842d3	addForeignKeyConstraint baseTableName=t_part_file_associations, constraintName=fkqny8ad10cc9oam3yrfhenfthp, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-347	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.346676	347	EXECUTED	9:c531d5586132925a0d265b7b2c6d9e0f	addForeignKeyConstraint baseTableName=t_asset_team_associations, constraintName=fkqr34hfl16wsv4krhpdcatpeft, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-348	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.363533	348	EXECUTED	9:9586dd4611d592efe70da2c1fb6967c1	addForeignKeyConstraint baseTableName=field_configuration, constraintName=fkqrsw1egn2l8w4ve311io2fa5e, referencedTableName=work_order_request_configuration		\N	4.22.0	\N	\N	7866401576
1687122810094-349	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.379468	349	EXECUTED	9:f335d51a52068fab0d10d6a4d93169a2	addForeignKeyConstraint baseTableName=own_user, constraintName=fkqwalae8dm1n117q5p2k5xv8mk, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-350	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.39755	350	EXECUTED	9:a50cfe820511041b4ef6e86e0fc118af	addForeignKeyConstraint baseTableName=work_order_history, constraintName=fkqxdc4ix6tovtwyr0on2f59hh4, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
1687122810094-351	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.421554	351	EXECUTED	9:080215585109b2b1dbe25c125d607b27	addForeignKeyConstraint baseTableName=workflow_condition, constraintName=fkr0f6t6jua29he3jhq40ty7wkc, referencedTableName=purchase_order_category		\N	4.22.0	\N	\N	7866401576
1687122810094-352	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.438924	352	EXECUTED	9:93a4d9386ed28e9028b8d6013c6f945c	addForeignKeyConstraint baseTableName=company, constraintName=fkr5eqioud6jn02js440qjt6mxb, referencedTableName=subscription		\N	4.22.0	\N	\N	7866401576
1687122810094-353	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.463025	353	EXECUTED	9:ebeb315c4627fbaac547b9a105bf371d	addForeignKeyConstraint baseTableName=labor, constraintName=fkr5slomxbec1ob9k9npjcdad05, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-354	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.488329	354	EXECUTED	9:3b204e050ff4b598053e759fad1e8b27	addForeignKeyConstraint baseTableName=asset_downtime, constraintName=fkrbg55bho0cxaorbbt7jwskrpo, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-355	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.513975	355	EXECUTED	9:4e48fd812bbe9ba4184f91fe273da31e	addForeignKeyConstraint baseTableName=reading, constraintName=fkrk4bo4tq59pfymwvx2jnjvlae, referencedTableName=meter		\N	4.22.0	\N	\N	7866401576
1687122810094-356	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.555473	356	EXECUTED	9:79f8f5048114ef85205f2bd25eedfd44	addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkrle6bql4ubcd8vjmqb19aukwl, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-357	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.580046	357	EXECUTED	9:ad1e32bcb01ff485c104048e1d7100b9	addForeignKeyConstraint baseTableName=own_user, constraintName=fkrlvsrdrcmmbtbgeqr8y4j69p4, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
1687122810094-358	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.597731	358	EXECUTED	9:059f0f0efb85b8d9150bcb73c85b8780	addForeignKeyConstraint baseTableName=t_location_customer_associations, constraintName=fkrohs7o68xw77yvwvlo0prue70, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-359	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.61344	359	EXECUTED	9:b73a7f45f92db756c942b0ea1716455d	addForeignKeyConstraint baseTableName=t_asset_vendor_associations, constraintName=fkrqd179yspkkgkqn96oggb7lhp, referencedTableName=vendor		\N	4.22.0	\N	\N	7866401576
1687122810094-360	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.638377	360	EXECUTED	9:034705756e639dcbf78f6701022be8f5	addForeignKeyConstraint baseTableName=push_notification_token, constraintName=fkrv32gwhy1ktdvrlfeg2y1pcqo, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-361	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.654792	361	EXECUTED	9:f361623373debaead4c96e8af09d824f	addForeignKeyConstraint baseTableName=work_order_assigned_to, constraintName=fks2pjdwafjgekyxtwj4f82qn4q, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-362	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.671293	362	EXECUTED	9:e54de36ffe120260bd725d62643ae3b1	addForeignKeyConstraint baseTableName=workflow_action, constraintName=fks2ytj9hm7fm8w9uekixsq2vip, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-363	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.688202	363	EXECUTED	9:1a89461bbc7f1432547114d5aded8bd8	addForeignKeyConstraint baseTableName=work_order, constraintName=fks33w3o0htu3jkkj4r40w1plvs, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1687122810094-364	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.705485	364	EXECUTED	9:76a57bd092a48fc10b1e36a6c5f0f71d	addForeignKeyConstraint baseTableName=t_location_team_associations, constraintName=fks4ryynu0uwcxtffdq28y54bbr, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
1687122810094-365	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.721907	365	EXECUTED	9:b00380d5891012cf50c638c28b6b14da	addForeignKeyConstraint baseTableName=workflow_condition, constraintName=fks9hh8bjsvrt9f5od4uyyw0j6c, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-366	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.755888	366	EXECUTED	9:e637c3d5a75541302a8a2bca557e0757	addForeignKeyConstraint baseTableName=workflow_action, constraintName=fksc5wshd9hdy2gdfrgnh73r9n2, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
1687122810094-367	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.771617	367	EXECUTED	9:0d51a3297459496de5fde098c780e9a6	addForeignKeyConstraint baseTableName=vendor, constraintName=fksfx6gf0an0bo7kwscuhi1hoya, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-368	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.788206	368	EXECUTED	9:ab700dbcf8fcbbd33b459394e617a7c4	addForeignKeyConstraint baseTableName=workflow_secondary_conditions, constraintName=fkshydsqbgheutdqrqsol5h9e0p, referencedTableName=workflow_condition		\N	4.22.0	\N	\N	7866401576
1687122810094-369	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.813561	369	EXECUTED	9:d8f020d0f401aa2eeb466ecbd2016baa	addForeignKeyConstraint baseTableName=general_preferences, constraintName=fkskbryn4bunuqp0op70ogiu4ow, referencedTableName=currency		\N	4.22.0	\N	\N	7866401576
1687122810094-370	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.830436	370	EXECUTED	9:89383d1d5580709bffb571ce580484c8	addForeignKeyConstraint baseTableName=schedule, constraintName=fkslpq17o786xhp0jbk869hvdhy, referencedTableName=preventive_maintenance		\N	4.22.0	\N	\N	7866401576
1687122810094-371	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.855436	371	EXECUTED	9:b42ff31d63fd2aca48d899069abf5fdc	addForeignKeyConstraint baseTableName=own_user, constraintName=fkssx9vqtrk77wqmtsi1gokyi8l, referencedTableName=user_settings		\N	4.22.0	\N	\N	7866401576
1687122810094-372	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.87169	372	EXECUTED	9:f04d109d5603406f116b6260f34a6c0d	addForeignKeyConstraint baseTableName=meter, constraintName=fkswqod52v3556tp6obl9c8lvxi, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-373	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.896615	373	EXECUTED	9:fcfa58d81668ee9ac6bdd75550951e89	addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fkt6xom1a5ksujm9l99daervnjw, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1687122810094-374	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.92202	374	EXECUTED	9:33b2b330ec3f043469983e1b03c88cd3	addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkt8pkfck219uufrehqu9k8ekh5, referencedTableName=work_order_category		\N	4.22.0	\N	\N	7866401576
1687122810094-375	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.938441	375	EXECUTED	9:8d6db86d4f63be4092e39cb2b78a2b17	addForeignKeyConstraint baseTableName=subscription_plan_features, constraintName=fkt9uih9cwfu9enes7yueekd2rx, referencedTableName=subscription_plan		\N	4.22.0	\N	\N	7866401576
1687122810094-376	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.95504	376	EXECUTED	9:7e18c3f1bcd94f9598da8e589b7708ab	addForeignKeyConstraint baseTableName=request, constraintName=fktb79vm0l79yhsnqtllqgf97nl, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
1687122810094-377	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.972887	377	EXECUTED	9:00d11beb187bc9b8239529cd3f0ace23	addForeignKeyConstraint baseTableName=t_asset_user_associations, constraintName=fktelhjpyo61q5q6ex771eug6y, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687122810094-378	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:17.988508	378	EXECUTED	9:b0b33f35b3b26c3e5dd52139c3856919	addForeignKeyConstraint baseTableName=part, constraintName=fkthru5degka2ss0r44n7uphvoj, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-379	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:18.006192	379	EXECUTED	9:27862b6557cd0379fb9ccd490a1f506e	addForeignKeyConstraint baseTableName=relation, constraintName=fktka3m8kybt9riu4x4no4vwat0, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-380	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:18.031579	380	EXECUTED	9:20cd66dd2b866f9a0645e2efd76bbc34	addForeignKeyConstraint baseTableName=workflow_condition, constraintName=fktlup5sh0tdowr2n5cfxfamr6o, referencedTableName=work_order_category		\N	4.22.0	\N	\N	7866401576
1687122810094-381	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:18.048091	381	EXECUTED	9:aa56778542896b35e52999ac2317e7db	addForeignKeyConstraint baseTableName=asset_downtime, constraintName=fktm1akp965a93k4gdxg1st9rfi, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
1687122810094-382	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:18.063787	382	EXECUTED	9:5a31dfbe8a9140724fb40b59a63ee552	addForeignKeyConstraint baseTableName=own_user, constraintName=fktmprdfwe8axkp8cobywe2gc1d, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
1687122810094-383	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:18.080468	383	EXECUTED	9:1d2dcf22c7660b5f78b8ddbefb1042d9	addForeignKeyConstraint baseTableName=role_create_permissions, constraintName=fktncs84qs8gmbgb3qsula45o4r, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
1687122810094-384	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:18.098884	384	EXECUTED	9:3c98affed020d55b58f993bb0fd70fca	addForeignKeyConstraint baseTableName=workflow_condition, constraintName=fktqo77yorjst58d6j6rovs4yi7, referencedTableName=work_order_category		\N	4.22.0	\N	\N	7866401576
1687122810094-385	Ibrahima (generated)	db/changelog/liquibase-outputChangeLog.xml	2026-01-08 10:00:18.113729	385	EXECUTED	9:59e80cf6b0154f2a8ddce6ed986a6d3b	addForeignKeyConstraint baseTableName=workflow_action, constraintName=fkufu41twy3j9sfswo2tm7nkue, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
1687125787399-1	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.131679	386	EXECUTED	9:66e24caa9fa76774941670e7ed73f4e6	dropNotNullConstraint columnName=action_id, tableName=workflow		\N	4.22.0	\N	\N	7866401576
1687125787399-2	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.147011	387	EXECUTED	9:9d8cda2a61568a7e66dc5b1dc350f528	modifyDataType columnName=description, tableName=preventive_maintenance		\N	4.22.0	\N	\N	7866401576
1687125787399-3	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.163697	388	EXECUTED	9:3873bb3f32eac29210ab9c75ef66e5b5	modifyDataType columnName=description, tableName=request		\N	4.22.0	\N	\N	7866401576
1687125787399-4	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.180365	389	EXECUTED	9:648c9444c70b76410e89739d47a5e0ee	modifyDataType columnName=description, tableName=work_order		\N	4.22.0	\N	\N	7866401576
1687125787399-5	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.205533	390	EXECUTED	9:822032cd1226c109ca35079e515b06fe	modifyDataType columnName=description, tableName=work_order_meter_trigger		\N	4.22.0	\N	\N	7866401576
1687125787399-6	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.222067	391	EXECUTED	9:46252f3b7cf2deae5fba9f2fab684bdf	dropNotNullConstraint columnName=downgrade_needed, tableName=subscription		\N	4.22.0	\N	\N	7866401576
1687125787399-7	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.238877	392	EXECUTED	9:b8c621b343b9e7da616ffaa655187421	dropNotNullConstraint columnName=enabled_in_subscription, tableName=own_user		\N	4.22.0	\N	\N	7866401576
1687125787399-8	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.264411	393	EXECUTED	9:4103afd837f342c2f3109f0294f68f39	addDefaultValue columnName=hidden, tableName=file		\N	4.22.0	\N	\N	7866401576
1687125787399-9	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.280406	394	EXECUTED	9:d0713b6893e79df934c010cbd4dd98de	dropNotNullConstraint columnName=main_condition, tableName=workflow		\N	4.22.0	\N	\N	7866401576
1687125787399-10	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.297086	395	EXECUTED	9:d2930b407b1e3cfdc4a91484e406350f	modifyDataType columnName=preventive_maintenance_id, tableName=task		\N	4.22.0	\N	\N	7866401576
1687125787399-11	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.313622	396	EXECUTED	9:721c12108e3af0d387ead4f30356b62a	dropNotNullConstraint columnName=stats_for_assigned_work_orders, tableName=user_settings		\N	4.22.0	\N	\N	7866401576
1687125787399-12	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.330472	397	EXECUTED	9:37c8bc67e3290cec17fb1e34de1daf6d	dropNotNullConstraint columnName=upgrade_needed, tableName=subscription		\N	4.22.0	\N	\N	7866401576
1687126069342-13	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.421315	398	EXECUTED	9:d9fef159316d519555701659e910f364	addUniqueConstraint constraintName=uk_2dk2hi5mhsgjg2o9ial3peuqe, tableName=asset		\N	4.22.0	\N	\N	7866401576
1687126069343-14	Ibrahima	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.563809	399	EXECUTED	9:55bd1bc235899eb9cfbc6e0eff29e94b	modifyDataType columnName=preventive_maintenance_id, tableName=task		\N	4.22.0	\N	\N	7866401576
1687126069342-14	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.589004	400	EXECUTED	9:1d43724cc855e8f8325ad28f136299d0	addForeignKeyConstraint baseTableName=task, constraintName=fkqdyjp9iw7kxtukq2vlqrgtj16, referencedTableName=preventive_maintenance		\N	4.22.0	\N	\N	7866401576
1687126069342-15	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.614155	401	EXECUTED	9:fb591212079a22fa7dbdd5f5b60223c4	dropForeignKeyConstraint baseTableName=workflow_action, constraintName=fk65m0g1wolxboqe8yqq18ehysu		\N	4.22.0	\N	\N	7866401576
1687126069342-16	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.63928	402	EXECUTED	9:3f3c4aaa913f67a08e4e5634093f4447	dropForeignKeyConstraint baseTableName=company, constraintName=fkbsm5cfeu1upv2si83iye7nehs		\N	4.22.0	\N	\N	7866401576
1687126069342-17	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.655697	403	EXECUTED	9:142fcb95a3b17033236122330ef8a047	dropForeignKeyConstraint baseTableName=workflow_action, constraintName=fkbxotj0ge7bcd66u0j46hscm0o		\N	4.22.0	\N	\N	7866401576
1687126069342-18	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.672728	404	EXECUTED	9:499ed4fa57b8a23248984cdbd5e5e4cc	dropForeignKeyConstraint baseTableName=workflow_condition, constraintName=fkfmbloqmc60bpasgbnps5qvtps		\N	4.22.0	\N	\N	7866401576
1687126069342-19	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.689058	405	EXECUTED	9:9325195df574aac3828a7c4d38ec452a	dropForeignKeyConstraint baseTableName=workflow_condition, constraintName=fktlup5sh0tdowr2n5cfxfamr6o		\N	4.22.0	\N	\N	7866401576
1687126069342-20	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.707245	406	EXECUTED	9:4f0603606a3d09c6840727c04b50dfa2	dropTable tableName=bank_card		\N	4.22.0	\N	\N	7866401576
1687126069342-21	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.722328	407	EXECUTED	9:8b22b3830a9c972c30cf45665c67d316	dropColumn columnName=action, tableName=workflow		\N	4.22.0	\N	\N	7866401576
1687126069342-22	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.73889	408	EXECUTED	9:7f583d6da5e2c8af8cf03c76a98d836e	dropColumn columnName=bank_card_id, tableName=company		\N	4.22.0	\N	\N	7866401576
1687126069342-23	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.757638	409	EXECUTED	9:4febc9952f8e590d901d41bb8638796d	dropColumn columnName=bar_code_type, tableName=asset		\N	4.22.0	\N	\N	7866401576
1687126069342-24	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.77276	410	EXECUTED	9:adf6a7338216fdf7f092bbe126e649c4	dropColumn columnName=category_id, tableName=workflow_action		\N	4.22.0	\N	\N	7866401576
1687126069342-25	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.789439	411	EXECUTED	9:ab095a062cb9249c1cf1dfe1503c4d81	dropColumn columnName=category_id, tableName=workflow_condition		\N	4.22.0	\N	\N	7866401576
1687126069342-26	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.806374	412	EXECUTED	9:56f3a786326515b1a4e83a43abe18c3e	dropColumn columnName=created_time_end, tableName=workflow_action		\N	4.22.0	\N	\N	7866401576
1687126069342-27	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:18.822498	413	EXECUTED	9:0f936330dc8154af760570eb351bf0c6	dropColumn columnName=created_time_start, tableName=workflow_action		\N	4.22.0	\N	\N	7866401576
1687126069342-28	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.059589	414	EXECUTED	9:9697d7bd8e61d3eec83556ed4ac1763f	dropColumn columnName=due_date_end, tableName=workflow_action		\N	4.22.0	\N	\N	7866401576
1687126069342-29	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.088975	415	EXECUTED	9:82ee9ac05f289a9fce75a282988e16fa	dropColumn columnName=due_date_end, tableName=workflow_condition		\N	4.22.0	\N	\N	7866401576
1687126069342-30	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.1066	416	EXECUTED	9:7eb682eb7b14f57636a10edd77350376	dropColumn columnName=due_date_start, tableName=workflow_action		\N	4.22.0	\N	\N	7866401576
1687126069342-31	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.123329	417	EXECUTED	9:f5b3839f948424c8aa30942879387e58	dropColumn columnName=due_date_start, tableName=workflow_condition		\N	4.22.0	\N	\N	7866401576
1687126069342-32	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.138847	418	EXECUTED	9:d552e49b6b5e94e570ffd54135065847	dropColumn columnName=email, tableName=workflow_action		\N	4.22.0	\N	\N	7866401576
1687126069342-33	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.156512	419	EXECUTED	9:a65b51dc1378495c46cb6073f2624c84	dropColumn columnName=start, tableName=workflow_condition		\N	4.22.0	\N	\N	7866401576
1687126069342-34	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.172429	420	EXECUTED	9:f13a78196f18fe75377939dbf525350e	dropColumn columnName=wf_secondary_condition, tableName=workflow_condition		\N	4.22.0	\N	\N	7866401576
1687126069342-35	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.18912	421	EXECUTED	9:86c1bf32557db32cc64a50eee6d12b49	dropColumn columnName=workflow_action_enum, tableName=workflow_action		\N	4.22.0	\N	\N	7866401576
1687126069342-36	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.205511	422	EXECUTED	9:7f8ca0ac53300ca0e28393c753bc0531	dropColumn columnName=workflow_id, tableName=workflow_action		\N	4.22.0	\N	\N	7866401576
1687126069342-37	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.222671	423	EXECUTED	9:de5283ec97aabd66f34e285190a5ac17	dropColumn columnName=workflow_id, tableName=workflow_condition		\N	4.22.0	\N	\N	7866401576
1687126069342-1	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.239241	424	EXECUTED	9:bc0cabc72425f329f1c4ac38ddafcba2	addNotNullConstraint columnName=action_id, tableName=workflow		\N	4.22.0	\N	\N	7866401576
1687126069342-2	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.273527	425	EXECUTED	9:30dde7404dd09b91c776b4b76f585919	modifyDataType columnName=description, tableName=preventive_maintenance		\N	4.22.0	\N	\N	7866401576
1687126069342-3	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.289778	426	EXECUTED	9:fed27a9553a3d4a3f0228f0e7aff20c9	modifyDataType columnName=description, tableName=request		\N	4.22.0	\N	\N	7866401576
1687126069342-4	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.305865	427	EXECUTED	9:14ef3d8b9be7878103328465593e2e6e	modifyDataType columnName=description, tableName=work_order		\N	4.22.0	\N	\N	7866401576
1687126069342-5	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.322783	428	EXECUTED	9:f5b659aaee655f5e7206b00a98b4ae9b	modifyDataType columnName=description, tableName=work_order_meter_trigger		\N	4.22.0	\N	\N	7866401576
1687126069342-6	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.340402	429	EXECUTED	9:68e7a0174b592b2a6eac995ff2e0b247	addNotNullConstraint columnName=downgrade_needed, tableName=subscription		\N	4.22.0	\N	\N	7866401576
1687126069342-7	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.355792	430	EXECUTED	9:fda182144ffa3c8bb3790f0bc136715a	addNotNullConstraint columnName=enabled_in_subscription, tableName=own_user		\N	4.22.0	\N	\N	7866401576
1687126069342-8	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.372747	431	EXECUTED	9:fa3b2d02d2fbd2c8611ae6de29221f4d	dropDefaultValue columnName=hidden, tableName=file		\N	4.22.0	\N	\N	7866401576
1687126069342-9	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.390499	432	EXECUTED	9:a8a8c65b067b4437f3daf50832232efd	addNotNullConstraint columnName=main_condition, tableName=workflow		\N	4.22.0	\N	\N	7866401576
1687126069342-10	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.405876	433	EXECUTED	9:1226793ac2353f627cc93c5cbc5598dd	modifyDataType columnName=preventive_maintenance_id, tableName=task		\N	4.22.0	\N	\N	7866401576
1687126069342-11	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.423122	434	EXECUTED	9:a8126adf7516855c7e776713305d961e	addNotNullConstraint columnName=stats_for_assigned_work_orders, tableName=user_settings		\N	4.22.0	\N	\N	7866401576
1687126069342-12	Ibrahima (generated)	db/changelog/liquibase-diffChangeLog.xml	2026-01-08 10:00:19.439118	435	EXECUTED	9:779009384a5bf9dafa2e7721fe559b5f	addNotNullConstraint columnName=upgrade_needed, tableName=subscription		\N	4.22.0	\N	\N	7866401576
0113896621918	Ibrahima	db/changelog/ 2023_07_14_1689357579_add_simplifiedWorkOrder.xml	2026-01-08 10:00:19.47299	436	EXECUTED	9:7f04753daa89dd169beaeaa809094c20	addColumn tableName=general_preferences		\N	4.22.0	\N	\N	7866401576
0113896621919	Ibrahima	db/changelog/2023_07_16_1689459801_drop_barcode_nfcId_unique_constraints.xml	2026-01-08 10:00:19.490044	437	EXECUTED	9:46ba07b88a1c4f0abbc0a430a3bd0af0	dropUniqueConstraint constraintName=uk_2dk2hi5mhsgjg2o9ial3peuqe, tableName=asset; dropUniqueConstraint constraintName=uk_my7qulnyx67jmex8shpk4dwlo, tableName=asset		\N	4.22.0	\N	\N	7866401576
insertCurrencyData	Ibrahima	db/changelog/2024_02_02_1706819741_insert_currencies.xml	2026-01-08 10:00:19.524463	438	EXECUTED	9:b41ea7999ac01cb3e90ddb4fa343373c	sql		\N	4.22.0	\N	\N	7866401576
createSuperAccountRelation	Ibrahima	db/changelog/2024_02_22_1708610985_create_super_account_relation.xml	2026-01-08 10:00:19.615522	439	EXECUTED	9:f678f4a61a2ad56d2f1da8b075cd1211	createTable tableName=super_account_relation		\N	4.22.0	\N	\N	7866401576
insertTurkishCurrencyData	Ibrahima	db/changelog/2024_02_22_1708610986_insert_turkish_currency.xml	2026-01-08 10:00:19.658221	440	EXECUTED	9:76851535651658fa1752aa137d257c61	sql		\N	4.22.0	\N	\N	7866401576
addCategoryDescriptionColumn	Ibrahima	db/changelog/2024_02_22_1708610987_add_description_in_categories.xml	2026-01-08 10:00:19.932756	441	EXECUTED	9:96bac643f1f7619a96475e5d98385f34	addColumn tableName=asset_category; addColumn tableName=purchase_order_category; addColumn tableName=meter_category; addColumn tableName=time_category; addColumn tableName=cost_category		\N	4.22.0	\N	\N	7866401576
addWorkOrderCategoryDescriptionColumn	Ibrahima	db/changelog/2024_02_22_1708610988_add_work_order_category_description.xml	2026-01-08 10:00:20.025244	442	EXECUTED	9:e103c8701924bf12442c8945f8e2cfb5	addColumn tableName=work_order_category		\N	4.22.0	\N	\N	7866401576
locationsForeignKeysSetNull	Ibrahima	db/changelog/2024_02_26_1708902397_alter_location_foreign_keys.xml	2026-01-08 10:00:20.107638	443	EXECUTED	9:61f4da94eba3898e29399d5a9e1dfdbc	dropForeignKeyConstraint baseTableName=work_order, constraintName=fkdbtdl51i4yup1hs6ek3ecqros; addForeignKeyConstraint baseTableName=work_order, constraintName=fkdbtdl51i4yup1hs6ek3ecqros, referencedTableName=location; dropForeignKeyConstraint bas...		\N	4.22.0	\N	\N	7866401576
assetForeignKeysSetNull	Ibrahima	db/changelog/2024_02_27_1708989935_set_null.xml	2026-01-08 10:00:20.148904	444	EXECUTED	9:2589d2593adfc6dc55d48fef4d5f881f	dropForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk2r1291umxjxrddelq96v3pl4n; addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk2r1291umxjxrddelq96v3pl4n, referencedTableName=asset; dropFor...		\N	4.22.0	\N	\N	7866401576
create_table_part_category	Ibrahima	db/changelog/2024_02_28_1709064806_part_category.xml	2026-01-08 10:00:20.225451	445	EXECUTED	9:7deb4a69698c24abcac9dbe52d545d48	createTable tableName=part_category		\N	4.22.0	\N	\N	7866401576
alter_column_type_part_category	Ibrahima	db/changelog/2024_02_28_1709064806_part_category.xml	2026-01-08 10:00:20.327362	446	EXECUTED	9:f4e7191097be2712a0b8412890b28052	modifyDataType columnName=category, tableName=part		\N	4.22.0	\N	\N	7866401576
add_foreign_key_part_category	Ibrahima	db/changelog/2024_02_28_1709064806_part_category.xml	2026-01-08 10:00:20.364609	447	EXECUTED	9:0a15bd431f31434422db4f9e86be4960	addForeignKeyConstraint baseTableName=part, constraintName=fk_part_category, referencedTableName=part_category		\N	4.22.0	\N	\N	7866401576
rename_column_category_to_category_id	Ibrahima	db/changelog/2024_02_28_1709064806_part_category2.xml	2026-01-08 10:00:20.381127	448	EXECUTED	9:e988157fa8022fb024064f8021622158	renameColumn newColumnName=category_id, oldColumnName=category, tableName=part		\N	4.22.0	\N	\N	7866401576
add_description_to_part_category	Ibrahima	db/changelog/2024_02_28_1709064806_part_category3.xml	2026-01-08 10:00:20.440106	449	EXECUTED	9:bfd8b38bf334df3a9bf5c9b640bdf166	addColumn tableName=part_category		\N	4.22.0	\N	\N	7866401576
work_order_set_null	Ibrahima	db/changelog/2024_02_29_1709156223_work_order_set_null.xml	2026-01-08 10:00:20.465914	450	EXECUTED	9:d3fbb0f28ce9570adb098c9bd0af126c	dropForeignKeyConstraint baseTableName=request, constraintName=fkoo6uxlauwwyxfohx3lver2t0x; addForeignKeyConstraint baseTableName=request, constraintName=fkoo6uxlauwwyxfohx3lver2t0x, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
a2a3c688-6375-4124-82a4-5893f2f7f5f1	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.489591	451	EXECUTED	9:0f74f712c551728e417243286915b751	dropForeignKeyConstraint baseTableName=t_team_user_associations, constraintName=fk18sbate5bpyyxby399j40x7re; addForeignKeyConstraint baseTableName=t_team_user_associations, constraintName=fk18sbate5bpyyxby399j40x7re, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
7643264f-5a52-4128-a09d-f3f66cf313b4	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.514517	452	EXECUTED	9:7d410d2051bad9cce7d50ec177d45e40	dropForeignKeyConstraint baseTableName=t_part_customer_associations, constraintName=fk1lqox0hm74ii88ptyp0ks4hx6; addForeignKeyConstraint baseTableName=t_part_customer_associations, constraintName=fk1lqox0hm74ii88ptyp0ks4hx6, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
2025_05_02_populate_custom_id	Ibrahima G. Coulibaly	db/changelog/2025_04_11_1744385774_populate_custom_id.xml	2026-01-08 10:00:26.636962	653	EXECUTED	9:5c15722ab598750d7e8807c0e3dc0b85	sql; sql; sql; sql; sql; sql; sql		\N	4.22.0	\N	\N	7866401576
6feadfb4-80e2-4e48-9787-45073cf4afd8	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.539595	453	EXECUTED	9:7dbababc78318c1cc3b04341b3e8a4ea	dropForeignKeyConstraint baseTableName=t_part_customer_associations, constraintName=fk1uem77bfgvi2e1a5bd2c9juoc; addForeignKeyConstraint baseTableName=t_part_customer_associations, constraintName=fk1uem77bfgvi2e1a5bd2c9juoc, referencedTableName=cu...		\N	4.22.0	\N	\N	7866401576
afd0633b-c8a5-4905-bfbf-f61f943d2729	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.564616	454	EXECUTED	9:bbd33963354e11bdb9b36ff685a7ff12	dropForeignKeyConstraint baseTableName=t_asset_team_associations, constraintName=fk1wctjv9n7v7os67th2j241t0s; addForeignKeyConstraint baseTableName=t_asset_team_associations, constraintName=fk1wctjv9n7v7os67th2j241t0s, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
526d4ab1-8790-4870-82d3-da7fdffb4d94	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.581883	455	EXECUTED	9:4e5844f20927e2dfa0013d7d5e5f31d9	dropForeignKeyConstraint baseTableName=t_asset_file_associations, constraintName=fk20hrlr3c09srq7yt5ibdal2pv; addForeignKeyConstraint baseTableName=t_asset_file_associations, constraintName=fk20hrlr3c09srq7yt5ibdal2pv, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
f019c6d3-404c-4b7a-ba8f-c3b23a57f8d4	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.606936	456	EXECUTED	9:812329ec431f015ba60568f02ba881d1	dropForeignKeyConstraint baseTableName=purchase_order, constraintName=fk20jcn7pw6hvx0uo0sh4y1d9xv; addForeignKeyConstraint baseTableName=purchase_order, constraintName=fk20jcn7pw6hvx0uo0sh4y1d9xv, referencedTableName=vendor		\N	4.22.0	\N	\N	7866401576
6b265c90-683d-4648-a9a2-4f8488d810d8	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.631261	457	EXECUTED	9:eed167641072051347bed963cfd5a735	dropForeignKeyConstraint baseTableName=t_location_customer_associations, constraintName=fk26ljyp1uaoiw65qxqxtfr8i44; addForeignKeyConstraint baseTableName=t_location_customer_associations, constraintName=fk26ljyp1uaoiw65qxqxtfr8i44, referencedTabl...		\N	4.22.0	\N	\N	7866401576
fa9088b2-7ed4-4349-bf39-57efe9dcf5be	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.656381	458	EXECUTED	9:3e546f453a5d56cfb4aba76e788c785f	dropForeignKeyConstraint baseTableName=purchase_order, constraintName=fk29o4jh7n4ttmsfh50ulu11hjg; addForeignKeyConstraint baseTableName=purchase_order, constraintName=fk29o4jh7n4ttmsfh50ulu11hjg, referencedTableName=purchase_order_category		\N	4.22.0	\N	\N	7866401576
92bc2834-13e0-46d2-8a05-156172f7b75b	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.68183	459	EXECUTED	9:67329f76c1c95f2f7eaf4b71884bed21	dropForeignKeyConstraint baseTableName=role_view_other_permissions, constraintName=fk2o0cjn2xwd4jkb5bsukxlnod8; addForeignKeyConstraint baseTableName=role_view_other_permissions, constraintName=fk2o0cjn2xwd4jkb5bsukxlnod8, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
8ae3b1e5-ded4-494d-9903-d47b1d99b10b	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.708273	460	EXECUTED	9:26aa17aaeb8029eff1b4ddb8a1194f4a	dropForeignKeyConstraint baseTableName=t_team_user_associations, constraintName=fk2p1ho57toyn0pe8vq0cgtd10o; addForeignKeyConstraint baseTableName=t_team_user_associations, constraintName=fk2p1ho57toyn0pe8vq0cgtd10o, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
e4322031-7358-429e-b096-58f5855a685f	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.732219	461	EXECUTED	9:027428a8f86f2f99eac42339f5f43785	dropForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk2r1291umxjxrddelq96v3pl4n; addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk2r1291umxjxrddelq96v3pl4n, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
4f7ba234-5d7a-4bd4-b8b6-df389101ebed	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.756512	462	EXECUTED	9:b52d98245c4aa4649f9d95f2685ebdeb	dropForeignKeyConstraint baseTableName=t_location_user_associations, constraintName=fk2vp8mot9fhshwsh8flivg2e61; addForeignKeyConstraint baseTableName=t_location_user_associations, constraintName=fk2vp8mot9fhshwsh8flivg2e61, referencedTableName=lo...		\N	4.22.0	\N	\N	7866401576
e43d3293-b59a-4948-91c0-e5d5749d33f2	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.781654	463	EXECUTED	9:daa3159ecc53c13c3865f72313ef0c7b	dropForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk3a3u3u7kqwtapl3lskjayyyrl; addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk3a3u3u7kqwtapl3lskjayyyrl, referencedTableName=schedule		\N	4.22.0	\N	\N	7866401576
8cc402b4-ba93-4dae-8023-26bcee6ec83e	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.798784	464	EXECUTED	9:74c0edb04ea636e555ddd9eae84adebc	dropForeignKeyConstraint baseTableName=role_delete_other_permissions, constraintName=fk3cjdng98d8kdkyhqniaatb1nq; addForeignKeyConstraint baseTableName=role_delete_other_permissions, constraintName=fk3cjdng98d8kdkyhqniaatb1nq, referencedTableName=...		\N	4.22.0	\N	\N	7866401576
2c3a1e92-d6d0-4bd5-ad99-85d5f2981d7e	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.823725	465	EXECUTED	9:8e0ea1fc73690525a13c215f8120e8a2	dropForeignKeyConstraint baseTableName=request, constraintName=fk3j1uj2uh9af66u9jmfjtvraar; addForeignKeyConstraint baseTableName=request, constraintName=fk3j1uj2uh9af66u9jmfjtvraar, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1838a9fd-eeed-4737-8e6e-e8ba16c3fa98	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.848233	466	EXECUTED	9:8f7a66efd7588f1097e65e80f40d83d4	dropForeignKeyConstraint baseTableName=work_order, constraintName=fk3rui6pnm8in4f41ck17h595kg; addForeignKeyConstraint baseTableName=work_order, constraintName=fk3rui6pnm8in4f41ck17h595kg, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
a51cfe21-bafd-4bb9-94b5-ddf8bca58e08	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.864813	467	EXECUTED	9:05827a8ae4117ae9d314dbdb025c454f	dropForeignKeyConstraint baseTableName=task, constraintName=fk40yui5s4d1qatg5yv31py6fr2; addForeignKeyConstraint baseTableName=task, constraintName=fk40yui5s4d1qatg5yv31py6fr2, referencedTableName=task_base		\N	4.22.0	\N	\N	7866401576
0d410f79-f907-469e-b035-9bba0f48f972	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.891399	468	EXECUTED	9:153d926712cb25da0f8d94f7d998a141	dropForeignKeyConstraint baseTableName=work_order_meter_trigger_assigned_to, constraintName=fk42orqs7y05ghgkis54tathjv; addForeignKeyConstraint baseTableName=work_order_meter_trigger_assigned_to, constraintName=fk42orqs7y05ghgkis54tathjv, referenc...		\N	4.22.0	\N	\N	7866401576
renameColumns	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers20.xml	2026-01-08 10:00:25.163041	627	EXECUTED	9:28417d76292f47fa5bd448186cefa5ab	renameColumn newColumnName=asset_mod, oldColumnName=asset_id_mod, tableName=work_order_aud; renameColumn newColumnName=image_mod, oldColumnName=image_id_mod, tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
22b8c52c-784f-4575-a492-a66aa020d1e1	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.91555	469	EXECUTED	9:ef04fdf0d6760d06c6ac51070f6a3085	dropForeignKeyConstraint baseTableName=work_order_meter_trigger_files, constraintName=fk48ipt6j68d2prhkoeo6tv7toc; addForeignKeyConstraint baseTableName=work_order_meter_trigger_files, constraintName=fk48ipt6j68d2prhkoeo6tv7toc, referencedTableNam...		\N	4.22.0	\N	\N	7866401576
a22245bf-e1c3-4cd9-a965-6dcb2216cf76	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.940604	470	EXECUTED	9:c092eeff0a20b2ad34706598f2dd8587	dropForeignKeyConstraint baseTableName=work_order, constraintName=fk4b1ej5p5dfnnqb68te2pd9hx4; addForeignKeyConstraint baseTableName=work_order, constraintName=fk4b1ej5p5dfnnqb68te2pd9hx4, referencedTableName=work_order_category		\N	4.22.0	\N	\N	7866401576
ea40a033-ea21-462f-bbd5-83f336f5dce4	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.966746	471	EXECUTED	9:0248c69251ace70e92b51b9ebd48eff2	dropForeignKeyConstraint baseTableName=labor, constraintName=fk4p8pded3s0v3w690dfbv829im; addForeignKeyConstraint baseTableName=labor, constraintName=fk4p8pded3s0v3w690dfbv829im, referencedTableName=time_category		\N	4.22.0	\N	\N	7866401576
a1d444bb-84db-4b0f-88aa-35ecfc30c253	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:20.990081	472	EXECUTED	9:02134cec44ef60535217fc87e8e6e41b	dropForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk53hdmxmgd3fjb2fjsh43d1irf; addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk53hdmxmgd3fjb2fjsh43d1irf, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
6f80bc3d-f082-415a-a328-ff1bb242f413	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.015599	473	EXECUTED	9:4439fec64911775720de28d701e95945	dropForeignKeyConstraint baseTableName=company_settings, constraintName=fk5bl8j09pkd2jw3tpg4nlx8x9g; addForeignKeyConstraint baseTableName=company_settings, constraintName=fk5bl8j09pkd2jw3tpg4nlx8x9g, referencedTableName=work_order_request_configu...		\N	4.22.0	\N	\N	7866401576
f4585f6f-a4ef-4a05-822f-c5fa5a480865	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.03985	474	EXECUTED	9:c14296f268878e1063813002622fcc93	dropForeignKeyConstraint baseTableName=workflow, constraintName=fk5bqe81hkk7jfmavn55a8yvca7; addForeignKeyConstraint baseTableName=workflow, constraintName=fk5bqe81hkk7jfmavn55a8yvca7, referencedTableName=workflow_action		\N	4.22.0	\N	\N	7866401576
a414db3e-3363-485b-8740-0f8211c2b4ca	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.06518	475	EXECUTED	9:6069236554d0754c857b67965465b2cf	dropForeignKeyConstraint baseTableName=work_order_customers, constraintName=fk5c0105hu4penp7v2u9tmjg50w; addForeignKeyConstraint baseTableName=work_order_customers, constraintName=fk5c0105hu4penp7v2u9tmjg50w, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
d0a77049-d9ca-486c-865e-d33e224fbf62	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.106714	476	EXECUTED	9:58a8431a55c8aa7238cf15367f9515e2	dropForeignKeyConstraint baseTableName=part_preventive_maintenances, constraintName=fk5cmcx8pexxynebufh9lh49vl6; addForeignKeyConstraint baseTableName=part_preventive_maintenances, constraintName=fk5cmcx8pexxynebufh9lh49vl6, referencedTableName=pr...		\N	4.22.0	\N	\N	7866401576
912b8ed9-0617-4744-bde4-9b2d9e9634b8	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.132934	477	EXECUTED	9:9199959dd3977de43d3cc51c8911ef57	dropForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk5uad3bfd5192xkt6u5lx1lhjw; addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fk5uad3bfd5192xkt6u5lx1lhjw, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
7be0550e-b103-488f-a72f-8453cdf0be4e	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.156975	478	EXECUTED	9:dca6a10813467c58aef00461133802d3	dropForeignKeyConstraint baseTableName=request_customers, constraintName=fk676vq0swlk6qsrpecgud7rdww; addForeignKeyConstraint baseTableName=request_customers, constraintName=fk676vq0swlk6qsrpecgud7rdww, referencedTableName=customer		\N	4.22.0	\N	\N	7866401576
5d771eea-b3fa-4ec6-bd38-97ff2e104d9b	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.181737	479	EXECUTED	9:92b3d91cafc72ab2c5c35e763a187f91	dropForeignKeyConstraint baseTableName=t_multi_parts_part_associations, constraintName=fk68kd07kt2lpb0oach23f1spmm; addForeignKeyConstraint baseTableName=t_multi_parts_part_associations, constraintName=fk68kd07kt2lpb0oach23f1spmm, referencedTableN...		\N	4.22.0	\N	\N	7866401576
2b54bea1-d7a8-4ec8-b484-879582975fc2	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.207135	480	EXECUTED	9:42046cfdd6cae1293a2d9ef6fe0cbff9	dropForeignKeyConstraint baseTableName=t_part_user_associations, constraintName=fk690l6jljarx0xx5mq51qhgq64; addForeignKeyConstraint baseTableName=t_part_user_associations, constraintName=fk690l6jljarx0xx5mq51qhgq64, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
9a0d2276-c0bd-4b89-8381-5f7aec8e5b01	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.232482	481	EXECUTED	9:ee7b58b9323e7299b1337b5c37b1e898	dropForeignKeyConstraint baseTableName=work_order_meter_trigger_customers, constraintName=fk6tm1ncq9jkxakgv2imdbwnntj; addForeignKeyConstraint baseTableName=work_order_meter_trigger_customers, constraintName=fk6tm1ncq9jkxakgv2imdbwnntj, referenced...		\N	4.22.0	\N	\N	7866401576
7b99e59c-7477-4c6c-bab8-3098a4b53fb6	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.25724	482	EXECUTED	9:9d56f1603a1694048e7b8150f8de6ba1	dropForeignKeyConstraint baseTableName=t_part_vendor_associations, constraintName=fk7d9ha6pxi5gajdqeds5ekdcw5; addForeignKeyConstraint baseTableName=t_part_vendor_associations, constraintName=fk7d9ha6pxi5gajdqeds5ekdcw5, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
f87e7ffd-396a-4dcd-8ab9-e1fbf5a11036	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.282584	483	EXECUTED	9:208a2ddd3aacd2a6986831ab8c713a67	dropForeignKeyConstraint baseTableName=role_edit_other_permissions, constraintName=fk7rf93e2irl5320ogujwr8wcgt; addForeignKeyConstraint baseTableName=role_edit_other_permissions, constraintName=fk7rf93e2irl5320ogujwr8wcgt, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
fb346efa-2ddc-4fc0-8265-f43db00a1297	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.315408	484	EXECUTED	9:88420223d0bfaf0911f6beb63a0fbf43	dropForeignKeyConstraint baseTableName=meter, constraintName=fk7sr43v36jpwvqhwvuk0o8ob0w; addForeignKeyConstraint baseTableName=meter, constraintName=fk7sr43v36jpwvqhwvuk0o8ob0w, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
fixenvers	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers21.xml	2026-01-08 10:00:25.264031	628	EXECUTED	9:717ea17a30f3c9248af0d25464298090	modifyDataType columnName=revtype, tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
fef246b2-d2b1-4712-9aaa-6e9a59fc0615	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.340317	485	EXECUTED	9:8d426a85b14a113d681b7835552de089	dropForeignKeyConstraint baseTableName=t_part_user_associations, constraintName=fk82khjnm7mtmukbbuwnm5okidn; addForeignKeyConstraint baseTableName=t_part_user_associations, constraintName=fk82khjnm7mtmukbbuwnm5okidn, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
fa2e3f01-e8ae-4f9e-bcfb-226eb9a4f950	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.35696	486	EXECUTED	9:be0e0fc4eccdcb000720e3d29ffcd4b7	dropForeignKeyConstraint baseTableName=customer, constraintName=fk86m32arbbnl01mtk7qjeqi0mu; addForeignKeyConstraint baseTableName=customer, constraintName=fk86m32arbbnl01mtk7qjeqi0mu, referencedTableName=currency		\N	4.22.0	\N	\N	7866401576
1fb7e7b1-4974-449a-9349-facdd39817f9	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.382081	487	EXECUTED	9:f7442b2a5c6056e1171968b5fa34057f	dropForeignKeyConstraint baseTableName=t_meter_user_associations, constraintName=fk8ikpoqiwcc3i40wdfjl2dynv7; addForeignKeyConstraint baseTableName=t_meter_user_associations, constraintName=fk8ikpoqiwcc3i40wdfjl2dynv7, referencedTableName=meter		\N	4.22.0	\N	\N	7866401576
d28e79fc-dde9-435b-8403-8fe50d613da5	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.447152	488	EXECUTED	9:abdd8e45ebe0b2b476420f58e7e9cae8	dropForeignKeyConstraint baseTableName=meter, constraintName=fk8jgoj4oi6b9sjqeuh9v592a6q; addForeignKeyConstraint baseTableName=meter, constraintName=fk8jgoj4oi6b9sjqeuh9v592a6q, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
f95fdf3d-d48b-4293-a07c-a4a6a8ad3962	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.47538	489	EXECUTED	9:2323e50d26879146fcb8bb8475db6f94	dropForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fk8ldob1vt7bg8dexi3p6x86sfo; addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fk8ldob1vt7bg8dexi3p6x86sfo, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
39975ff4-de9c-4594-a77e-11c9896128f3	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.499887	490	EXECUTED	9:5de61f1bfa34a3f53e11af49b573dc01	dropForeignKeyConstraint baseTableName=preventive_maintenance_files, constraintName=fk8mtccux67q9rtp914y4n7jvom; addForeignKeyConstraint baseTableName=preventive_maintenance_files, constraintName=fk8mtccux67q9rtp914y4n7jvom, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
ca7b6cc6-fefb-40a4-86fe-9e8b3b501f75	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.525195	491	EXECUTED	9:8331144f45be5a723382790fc6ba5a3c	dropForeignKeyConstraint baseTableName=t_location_vendor_associations, constraintName=fk8qdsmekvft0a8cjricw0fyjeq; addForeignKeyConstraint baseTableName=t_location_vendor_associations, constraintName=fk8qdsmekvft0a8cjricw0fyjeq, referencedTableNam...		\N	4.22.0	\N	\N	7866401576
0f78e4f7-80b1-40b9-9d1f-e2b30396a3b6	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.55139	492	EXECUTED	9:3d717a6937c47eadfa857afc3a04ad3e	dropForeignKeyConstraint baseTableName=preventive_maintenance_assigned_to, constraintName=fk8s7h4xe4shx1myrlnum9wj23h; addForeignKeyConstraint baseTableName=preventive_maintenance_assigned_to, constraintName=fk8s7h4xe4shx1myrlnum9wj23h, referenced...		\N	4.22.0	\N	\N	7866401576
2068a290-2cd5-4e15-b1d5-2e7cfb1be405	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.57544	493	EXECUTED	9:98d7aa0fa43be9ff435634cb81d22acf	dropForeignKeyConstraint baseTableName=t_part_team_associations, constraintName=fk8xln4ekdxsmga312jsw9lqxg8; addForeignKeyConstraint baseTableName=t_part_team_associations, constraintName=fk8xln4ekdxsmga312jsw9lqxg8, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
d3a18adc-e83a-4082-9cf4-40adc6d9bf22	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.600441	494	EXECUTED	9:7fab24ae499d5dd71ec6f3e062304c95	dropForeignKeyConstraint baseTableName=notification, constraintName=fk99ahq0v75lcyyue9jk2jx01xh; addForeignKeyConstraint baseTableName=notification, constraintName=fk99ahq0v75lcyyue9jk2jx01xh, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
d6c304a6-0826-4d7d-958d-25fb96c466ad	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.626576	495	EXECUTED	9:fd135c40418437693b7d27bb731dcbdd	dropForeignKeyConstraint baseTableName=company_settings, constraintName=fk9lv45cb6urv0o8r8sq1exw2rt; addForeignKeyConstraint baseTableName=company_settings, constraintName=fk9lv45cb6urv0o8r8sq1exw2rt, referencedTableName=general_preferences		\N	4.22.0	\N	\N	7866401576
62fa7a9c-d9f9-40c5-82f6-da2da64fb18e	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.650086	496	EXECUTED	9:5fa0e46e4afc2d3097e6936e2f6ad422	dropForeignKeyConstraint baseTableName=verification_token, constraintName=fk9sh6q5nyk1pmm19t235i67sxk; addForeignKeyConstraint baseTableName=verification_token, constraintName=fk9sh6q5nyk1pmm19t235i67sxk, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
fa4f6dea-0103-4eac-9e61-97692f6738f8	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.676093	497	EXECUTED	9:2082da69ccec0470bffd508eb920694c	dropForeignKeyConstraint baseTableName=own_user_work_orders, constraintName=fk9shb970menrny3c08rd8hqwd5; addForeignKeyConstraint baseTableName=own_user_work_orders, constraintName=fk9shb970menrny3c08rd8hqwd5, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
a1176d1f-3f40-4682-90dd-c4b5e260d34a	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.700923	498	EXECUTED	9:b686244fb059c108829453466ca6eed4	dropForeignKeyConstraint baseTableName=own_user_preventive_maintenances, constraintName=fk9ttebk37s6yxteght7367u6hl; addForeignKeyConstraint baseTableName=own_user_preventive_maintenances, constraintName=fk9ttebk37s6yxteght7367u6hl, referencedTabl...		\N	4.22.0	\N	\N	7866401576
cc8cc987-99c6-4053-952e-ef8bce30e851	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.725347	499	EXECUTED	9:8afcec136aac077d03573c2777eb9421	dropForeignKeyConstraint baseTableName=work_order, constraintName=fkac4vsg728gaycwq1w9o77uw3c; addForeignKeyConstraint baseTableName=work_order, constraintName=fkac4vsg728gaycwq1w9o77uw3c, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
805d7b06-4402-41e2-80f9-e31a9b7f7bdc	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.752032	500	EXECUTED	9:a785ef5b98acb91f4f99f7bc6ad54e4d	dropForeignKeyConstraint baseTableName=work_order, constraintName=fkajaqh96l0dquvxdfw8fj77241; addForeignKeyConstraint baseTableName=work_order, constraintName=fkajaqh96l0dquvxdfw8fj77241, referencedTableName=preventive_maintenance		\N	4.22.0	\N	\N	7866401576
727de0be-07d4-4426-ba9d-b60995c07f3a	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.775296	501	EXECUTED	9:11e8837fec61d39f19f44333853614d7	dropForeignKeyConstraint baseTableName=asset, constraintName=fkas2sx5fk8xkk8l6mppu2tmlvc; addForeignKeyConstraint baseTableName=asset, constraintName=fkas2sx5fk8xkk8l6mppu2tmlvc, referencedTableName=deprecation		\N	4.22.0	\N	\N	7866401576
79799fbd-0bc3-45e9-95a8-687cddbca2ce	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.801263	502	EXECUTED	9:7466d50247b37c0def2438ad574b0a2f	dropForeignKeyConstraint baseTableName=work_order, constraintName=fkauql9ts1kbmwftgtrjbdys6a3; addForeignKeyConstraint baseTableName=work_order, constraintName=fkauql9ts1kbmwftgtrjbdys6a3, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
6a6de3ee-ade5-45a8-a4e3-6cf3bb88b77f	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.825433	503	EXECUTED	9:aced424efdef63dbd8a65683bef87e97	dropForeignKeyConstraint baseTableName=t_location_vendor_associations, constraintName=fkb6alk3ojlofcs76q4hnce764b; addForeignKeyConstraint baseTableName=t_location_vendor_associations, constraintName=fkb6alk3ojlofcs76q4hnce764b, referencedTableNam...		\N	4.22.0	\N	\N	7866401576
ca2c7e0e-f317-4f2d-9861-dbfcee042c84	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.850553	504	EXECUTED	9:793cff73b4a1f6dd1d5ea4caae81e482	dropForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkbdhu8fagmbqqtyf07h10lap9o; addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkbdhu8fagmbqqtyf07h10lap9o, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
90052739-7158-46d0-9f26-11c689afbc6a	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.877824	505	EXECUTED	9:117dcefe2eb8e5cfb5a391809279d570	dropForeignKeyConstraint baseTableName=work_order_meter_trigger_assigned_to, constraintName=fkbjgihoivnrlo4tnjf3mlb93e8; addForeignKeyConstraint baseTableName=work_order_meter_trigger_assigned_to, constraintName=fkbjgihoivnrlo4tnjf3mlb93e8, refere...		\N	4.22.0	\N	\N	7866401576
1146263a-430b-426c-b8ea-a1a06a9f81b7	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.908953	506	EXECUTED	9:e2f02e2e974e4809dc4afe7f2b4f7e1f	dropForeignKeyConstraint baseTableName=work_order_files, constraintName=fkccol3khq2jntfddtvcfv8hk56; addForeignKeyConstraint baseTableName=work_order_files, constraintName=fkccol3khq2jntfddtvcfv8hk56, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
abbc6b17-ac0b-4865-bc78-fa843e1cf567	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.942259	507	EXECUTED	9:b024ebcc26236a58d62832d09b14fac7	dropForeignKeyConstraint baseTableName=part_preventive_maintenances, constraintName=fkcec0nx6ooubsuiwcwg23jod93; addForeignKeyConstraint baseTableName=part_preventive_maintenances, constraintName=fkcec0nx6ooubsuiwcwg23jod93, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
66ce41c6-f682-487c-8581-61c0fb2715a8	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.967236	508	EXECUTED	9:1ae889424b3c9ee9828f9809559e38b5	dropForeignKeyConstraint baseTableName=own_user_work_orders, constraintName=fkcgnpjx8ahn3ptxpl9ucot819u; addForeignKeyConstraint baseTableName=own_user_work_orders, constraintName=fkcgnpjx8ahn3ptxpl9ucot819u, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
54d57cae-70e8-4414-9b50-1dbcab0cd0c0	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:21.992289	509	EXECUTED	9:9a4db4fa1af8c02e689758ea7a1a0fce	dropForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fkcp1qytc19odw5ngu7y4lx79me; addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fkcp1qytc19odw5ngu7y4lx79me, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
52c2518f-49b4-4592-9ab3-af955801c487	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.017337	510	EXECUTED	9:d6a579653bd61ccdd8202d6d21957fd1	dropForeignKeyConstraint baseTableName=own_user_preventive_maintenances, constraintName=fkcppm5srhdsuc9di027fiv62aa; addForeignKeyConstraint baseTableName=own_user_preventive_maintenances, constraintName=fkcppm5srhdsuc9di027fiv62aa, referencedTabl...		\N	4.22.0	\N	\N	7866401576
c489e7dc-c9cf-4d21-982e-1bf9389a8a2e	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.04314	511	EXECUTED	9:a8ee2121a6dfdb159585ae1c9f8cd06a	dropForeignKeyConstraint baseTableName=t_meter_user_associations, constraintName=fkctimil7gh7ea6xa1n98kea0id; addForeignKeyConstraint baseTableName=t_meter_user_associations, constraintName=fkctimil7gh7ea6xa1n98kea0id, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
7a5a8d05-87b9-40cb-b4a4-fe76de0bfec7	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.077605	512	EXECUTED	9:e86d9f1a905c59e1c7f2329c535eb12e	dropForeignKeyConstraint baseTableName=company, constraintName=fkd2u2jho0d84whs0ryeg9ixs5t; addForeignKeyConstraint baseTableName=company, constraintName=fkd2u2jho0d84whs0ryeg9ixs5t, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
8de05515-7788-48de-bc3c-51512d20e415	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.102226	513	EXECUTED	9:b99f12a320ec10ecd87248207d1dab55	dropForeignKeyConstraint baseTableName=checklist_task_bases, constraintName=fkd34phs94o7382otdgl82mcoua; addForeignKeyConstraint baseTableName=checklist_task_bases, constraintName=fkd34phs94o7382otdgl82mcoua, referencedTableName=checklist		\N	4.22.0	\N	\N	7866401576
4bb5455e-e40f-4bc4-b04f-b94c9fbe4dac	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.125866	514	EXECUTED	9:dc7ed313feac5cf25e3ceb2c29b82832	dropForeignKeyConstraint baseTableName=request_files, constraintName=fkd3vswlusjseoo7lpwb0697w2o; addForeignKeyConstraint baseTableName=request_files, constraintName=fkd3vswlusjseoo7lpwb0697w2o, referencedTableName=request		\N	4.22.0	\N	\N	7866401576
7c568018-d45e-4b91-b3ae-890671116f62	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.150877	515	EXECUTED	9:4ac7e3889c1a0ac6215035570eb88e35	dropForeignKeyConstraint baseTableName=work_order, constraintName=fkdbtdl51i4yup1hs6ek3ecqros; addForeignKeyConstraint baseTableName=work_order, constraintName=fkdbtdl51i4yup1hs6ek3ecqros, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
4a9ab8a8-20be-4684-9cc3-cafa2090de57	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.176188	516	EXECUTED	9:80200cbcaa6a6ded4c243c603ab66123	dropForeignKeyConstraint baseTableName=role_view_permissions, constraintName=fkdcn9sty6hgjhdocywpdyqbl8s; addForeignKeyConstraint baseTableName=role_view_permissions, constraintName=fkdcn9sty6hgjhdocywpdyqbl8s, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
43842e5f-1273-412e-b931-ac8ab75a74dc	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.192421	517	EXECUTED	9:98d481120f13932d6ba40245f549ba79	dropForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkdkxi8xmqmo48y8xtml1860nbc; addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkdkxi8xmqmo48y8xtml1860nbc, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
renameColumns	your_name	db/changelog/2024_03_15_1710478604_fix_envers16.xml	2026-01-08 10:00:25.087889	623	EXECUTED	9:1bff369e173163206379ebf3f90323b5	renameColumn newColumnName=due_date, oldColumnName=dueDate, tableName=work_order_aud; renameColumn newColumnName=due_date_mod, oldColumnName=dueDate_mod, tableName=work_order_aud; renameColumn newColumnName=estimated_duration, oldColumnName=estima...		\N	4.22.0	\N	\N	7866401576
2175bf31-b8d6-4a86-bb98-0f0c0f27709c	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.21768	518	EXECUTED	9:5a51f7c3fdf978fedf57481d66bd963f	dropForeignKeyConstraint baseTableName=work_order_files, constraintName=fkdoggd73pxsy9naoq00g3epsg1; addForeignKeyConstraint baseTableName=work_order_files, constraintName=fkdoggd73pxsy9naoq00g3epsg1, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
5e9ef195-e5d1-427d-8641-6926edcb39e7	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.243905	519	EXECUTED	9:321d2c2f432202b8a816315ef16f194d	dropForeignKeyConstraint baseTableName=request_files, constraintName=fke28fh1hvbl1e8jww275n3b1w0; addForeignKeyConstraint baseTableName=request_files, constraintName=fke28fh1hvbl1e8jww275n3b1w0, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
f4f31da1-c344-41dd-952b-8d4d1282d50b	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.268664	520	EXECUTED	9:53b5e217959084e2d209abd2645995ab	dropForeignKeyConstraint baseTableName=t_location_user_associations, constraintName=fke43mw9vk8u1y3ugxjhwt19s0g; addForeignKeyConstraint baseTableName=t_location_user_associations, constraintName=fke43mw9vk8u1y3ugxjhwt19s0g, referencedTableName=ow...		\N	4.22.0	\N	\N	7866401576
5e9b1c6e-3f5f-4566-a1bf-bff9466012a2	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.284158	521	EXECUTED	9:a36bd7dacadc6e69928d9af25ac41bb5	dropForeignKeyConstraint baseTableName=t_asset_file_associations, constraintName=fkefr6a3an7giyclgfs4e2vqjp0; addForeignKeyConstraint baseTableName=t_asset_file_associations, constraintName=fkefr6a3an7giyclgfs4e2vqjp0, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
75527b65-6c34-4bf5-aeed-3a2c036c11a5	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.300791	522	EXECUTED	9:cfcf7f421005ebe910e92317c7b9657a	dropForeignKeyConstraint baseTableName=request_assigned_to, constraintName=fkeg8mmectqp7vcxgxw7k64wt1h; addForeignKeyConstraint baseTableName=request_assigned_to, constraintName=fkeg8mmectqp7vcxgxw7k64wt1h, referencedTableName=request		\N	4.22.0	\N	\N	7866401576
c463a092-1fef-4bdf-8de4-761ba1e319e7	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.317483	523	EXECUTED	9:10ebd05fe8a20fc6f2918fe5a118b0b1	dropForeignKeyConstraint baseTableName=part, constraintName=fkeh8vu21l8gci666ew34wnfgb9; addForeignKeyConstraint baseTableName=part, constraintName=fkeh8vu21l8gci666ew34wnfgb9, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
d599cba1-93cd-4013-a15d-967b33cd2ecb	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.334194	524	EXECUTED	9:e9753f0846a02cc4201c1116ea73ce6e	dropForeignKeyConstraint baseTableName=user_invitation, constraintName=fkf77hi4ixclj9edbkfheps1sv9; addForeignKeyConstraint baseTableName=user_invitation, constraintName=fkf77hi4ixclj9edbkfheps1sv9, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
75b5a754-a939-423b-82e7-594014ab9926	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.350957	525	EXECUTED	9:a3d9aedcf93e02799cc938f7d831a90a	dropForeignKeyConstraint baseTableName=floor_plan, constraintName=fkfg2lm01gcc8gwo3kkm1l64vc0; addForeignKeyConstraint baseTableName=floor_plan, constraintName=fkfg2lm01gcc8gwo3kkm1l64vc0, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
885e9720-6549-48ae-98f7-4ea27922565f	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.367552	526	EXECUTED	9:e9ae215da881e602585b6e97528dfed7	dropForeignKeyConstraint baseTableName=relation, constraintName=fkfi6xl41fol251r2391ypx9ga5; addForeignKeyConstraint baseTableName=relation, constraintName=fkfi6xl41fol251r2391ypx9ga5, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
3a627614-0757-4c1d-a412-edc05f9e0843	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.384327	527	EXECUTED	9:584e468177425aacf9ede5daf15aa217	dropForeignKeyConstraint baseTableName=request, constraintName=fkfweq9owhxrrcsowk9w12qgmrb; addForeignKeyConstraint baseTableName=request, constraintName=fkfweq9owhxrrcsowk9w12qgmrb, referencedTableName=work_order_category		\N	4.22.0	\N	\N	7866401576
a76b7e49-28aa-4bc8-b76b-da44cc9a531f	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.410398	528	EXECUTED	9:760f638f7cac12780974ca47f26a61ef	dropForeignKeyConstraint baseTableName=work_order_history, constraintName=fkggkgvrsfxoevabt4igrse99m3; addForeignKeyConstraint baseTableName=work_order_history, constraintName=fkggkgvrsfxoevabt4igrse99m3, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
172342a8-de74-483f-a34f-837b95fa8064	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.426371	529	EXECUTED	9:623242fa3e7027ef77fb5f0c788e4d49	dropForeignKeyConstraint baseTableName=t_work_order_file_associations, constraintName=fkghh8ggrdasrs4wij0xneb4qhj; addForeignKeyConstraint baseTableName=t_work_order_file_associations, constraintName=fkghh8ggrdasrs4wij0xneb4qhj, referencedTableNam...		\N	4.22.0	\N	\N	7866401576
eecb8a51-7f6c-446a-b2fc-a96d74c8ce54	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.44296	530	EXECUTED	9:324ffe6fc08f6472b35d6e91fd2ab3ce	dropForeignKeyConstraint baseTableName=workflow_secondary_conditions, constraintName=fkghlfm1gckeadderktdefpo66s; addForeignKeyConstraint baseTableName=workflow_secondary_conditions, constraintName=fkghlfm1gckeadderktdefpo66s, referencedTableName=...		\N	4.22.0	\N	\N	7866401576
f7c6e7f5-987b-41f9-bec9-ffef6f37e04c	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.460248	531	EXECUTED	9:6dbcc621177b82fe0350383ad4a2697f	dropForeignKeyConstraint baseTableName=t_work_order_file_associations, constraintName=fkgky3mpbw56uh8apli8ys6w4lv; addForeignKeyConstraint baseTableName=t_work_order_file_associations, constraintName=fkgky3mpbw56uh8apli8ys6w4lv, referencedTableNam...		\N	4.22.0	\N	\N	7866401576
b9e39a28-159e-4de0-b098-b6dda972e4e2	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.485441	532	EXECUTED	9:a817a83032a00056a566a2853ba99656	dropForeignKeyConstraint baseTableName=work_order_customers, constraintName=fkglrmndromgkolt5unqykpu45u; addForeignKeyConstraint baseTableName=work_order_customers, constraintName=fkglrmndromgkolt5unqykpu45u, referencedTableName=customer		\N	4.22.0	\N	\N	7866401576
014da9b3-0ac3-40bd-88db-1c8947130689	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.509427	533	EXECUTED	9:465fc3459736adc413ce7d2533f3cda7	dropForeignKeyConstraint baseTableName=t_multi_parts_part_associations, constraintName=fkh2jvrtqx4b25nfqafdlc92aek; addForeignKeyConstraint baseTableName=t_multi_parts_part_associations, constraintName=fkh2jvrtqx4b25nfqafdlc92aek, referencedTableN...		\N	4.22.0	\N	\N	7866401576
97ffee55-6909-49c7-9862-c53ef7889f15	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.534798	534	EXECUTED	9:ae9066f22febaee91f57aac3cff80f6f	dropForeignKeyConstraint baseTableName=asset, constraintName=fkhh76eg71adtmdagspxgbnmjd5; addForeignKeyConstraint baseTableName=asset, constraintName=fkhh76eg71adtmdagspxgbnmjd5, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
991ba0cb-5bf3-41d1-9b26-d6adb322fed4	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.55228	535	EXECUTED	9:26ed961a5319d103c57681b3cd589d59	dropForeignKeyConstraint baseTableName=checklist_task_bases, constraintName=fkhk7924rrpw72xmw6xcnd04xtf; addForeignKeyConstraint baseTableName=checklist_task_bases, constraintName=fkhk7924rrpw72xmw6xcnd04xtf, referencedTableName=task_base		\N	4.22.0	\N	\N	7866401576
6cec10bf-b464-4904-b197-6d5542579ed6	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.576341	536	EXECUTED	9:fa3937ba7419f0b46cad6dea901a10f4	dropForeignKeyConstraint baseTableName=subscription, constraintName=fkhn8hnxbdoi29nb4m7ojkocqfm; addForeignKeyConstraint baseTableName=subscription, constraintName=fkhn8hnxbdoi29nb4m7ojkocqfm, referencedTableName=subscription_plan		\N	4.22.0	\N	\N	7866401576
7a992349-d7a5-4ad1-a52d-6e253154bc4c	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.602426	537	EXECUTED	9:4ae2b4003bd797f96b58d7e50ccc14ad	dropForeignKeyConstraint baseTableName=t_location_file_associations, constraintName=fkhtvits97qtdn3ocj1kgik44j; addForeignKeyConstraint baseTableName=t_location_file_associations, constraintName=fkhtvits97qtdn3ocj1kgik44j, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
a5fa1ca6-6088-4c13-8779-0b54b1683008	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.629801	538	EXECUTED	9:aad9cf567c32e03a28eeb882d4f1572d	dropForeignKeyConstraint baseTableName=additional_cost, constraintName=fkhw3t1120mikcf9ajl5tvqb4le; addForeignKeyConstraint baseTableName=additional_cost, constraintName=fkhw3t1120mikcf9ajl5tvqb4le, referencedTableName=cost_category		\N	4.22.0	\N	\N	7866401576
0f624c6a-7c46-4fe9-947d-2adc6cb5b0d3	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.65208	539	EXECUTED	9:02e8f3c72763cd7576487f55c48d5a6e	dropForeignKeyConstraint baseTableName=asset, constraintName=fkhw44q3ymkd329b8b6mvqxatsh; addForeignKeyConstraint baseTableName=asset, constraintName=fkhw44q3ymkd329b8b6mvqxatsh, referencedTableName=asset_category		\N	4.22.0	\N	\N	7866401576
6c71cd30-6636-49b9-95b5-4a827dec5625	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.677739	540	EXECUTED	9:0b74cae5a69d576d59513437fa8e5753	dropForeignKeyConstraint baseTableName=t_request_file_associations, constraintName=fki27xearjt3x6ralbb0of1jmmd; addForeignKeyConstraint baseTableName=t_request_file_associations, constraintName=fki27xearjt3x6ralbb0of1jmmd, referencedTableName=request		\N	4.22.0	\N	\N	7866401576
7145886f-0a17-4674-a2b5-14e1c5f0a52b	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.701499	541	EXECUTED	9:fe8503e87d46a85272ee72fa1fd7fd18	dropForeignKeyConstraint baseTableName=t_asset_customer_associations, constraintName=fkil356y7ax7m8tqfryd4p8pe6o; addForeignKeyConstraint baseTableName=t_asset_customer_associations, constraintName=fkil356y7ax7m8tqfryd4p8pe6o, referencedTableName=...		\N	4.22.0	\N	\N	7866401576
b9f84390-180e-46bb-8e7b-c20edf386a83	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.718419	542	EXECUTED	9:590b9f43b359dd388157a2ae254c961e	dropForeignKeyConstraint baseTableName=request, constraintName=fkj7y0rwrqngdydkkdcohwisqq6; addForeignKeyConstraint baseTableName=request, constraintName=fkj7y0rwrqngdydkkdcohwisqq6, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
6ed6732f-c539-4683-92ac-ddc92999e7fe	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.743236	543	EXECUTED	9:316ba39092a96e0f01c0d8c6eb5ddd81	dropForeignKeyConstraint baseTableName=t_asset_user_associations, constraintName=fkjgn04l4eish0drw94bb50lrk3; addForeignKeyConstraint baseTableName=t_asset_user_associations, constraintName=fkjgn04l4eish0drw94bb50lrk3, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
e9c7d7ef-bbb8-42cf-9473-548e10e6f93e	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.760013	544	EXECUTED	9:c86090719b8c50bbacfa8918543876f3	dropForeignKeyConstraint baseTableName=preventive_maintenance_customers, constraintName=fkjihm0pei7bll8d9oim1v4edjo; addForeignKeyConstraint baseTableName=preventive_maintenance_customers, constraintName=fkjihm0pei7bll8d9oim1v4edjo, referencedTabl...		\N	4.22.0	\N	\N	7866401576
af3505b9-45cd-4945-a5c2-963d697a0365	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.776475	545	EXECUTED	9:e5393168a2edd2939d66223051f62d16	dropForeignKeyConstraint baseTableName=preventive_maintenance_assigned_to, constraintName=fkjqfkojt6e6my5qxjgirsg6v8; addForeignKeyConstraint baseTableName=preventive_maintenance_assigned_to, constraintName=fkjqfkojt6e6my5qxjgirsg6v8, referencedTa...		\N	4.22.0	\N	\N	7866401576
596b9f4c-90cd-495c-b5c5-4c54f84eae61	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.801535	546	EXECUTED	9:30837920de5afd51f3e7697913d034a3	dropForeignKeyConstraint baseTableName=location, constraintName=fkjuo4g2hd6k6g383v9jr6megvr; addForeignKeyConstraint baseTableName=location, constraintName=fkjuo4g2hd6k6g383v9jr6megvr, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
298600b6-1d40-4bbc-9540-0f6a9c8280bc	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.81825	547	EXECUTED	9:6239433375898d988cc6c76d5e050077	dropForeignKeyConstraint baseTableName=task_base, constraintName=fkjuw0e6wckoo1tqast1m6baj9f; addForeignKeyConstraint baseTableName=task_base, constraintName=fkjuw0e6wckoo1tqast1m6baj9f, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
8297ef77-7e4a-4111-910e-15e89fa0ef74	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.844406	548	EXECUTED	9:a7ad00e1cf23553910708dc7d15b2a25	dropForeignKeyConstraint baseTableName=t_asset_customer_associations, constraintName=fkk6oovqj8yvfaxueq7pdjm9rj6; addForeignKeyConstraint baseTableName=t_asset_customer_associations, constraintName=fkk6oovqj8yvfaxueq7pdjm9rj6, referencedTableName=...		\N	4.22.0	\N	\N	7866401576
12c3adba-b0ff-40d2-a627-72ce4f284c5b	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.869196	549	EXECUTED	9:477ecec03351af5b6714b271f149df21	dropForeignKeyConstraint baseTableName=task_option, constraintName=fkko048mkiejn0ikwy5t4rqwf7o; addForeignKeyConstraint baseTableName=task_option, constraintName=fkko048mkiejn0ikwy5t4rqwf7o, referencedTableName=task_base		\N	4.22.0	\N	\N	7866401576
d9646674-3951-4c4f-afbb-7161ff304ed1	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.893886	550	EXECUTED	9:152fd2b40a0375f4545e218b6c1f3440	dropForeignKeyConstraint baseTableName=work_order_meter_trigger_customers, constraintName=fkkvfp8se58k6wyyt8ctgv4r3f0; addForeignKeyConstraint baseTableName=work_order_meter_trigger_customers, constraintName=fkkvfp8se58k6wyyt8ctgv4r3f0, referenced...		\N	4.22.0	\N	\N	7866401576
renameColumns	your_name	db/changelog/2024_03_15_1710478604_fix_envers17.xml	2026-01-08 10:00:25.104567	624	EXECUTED	9:19b703b137e48d96f83a465f0a7a5d59	renameColumn newColumnName=required_signature, oldColumnName=requiredSignature, tableName=work_order_aud; renameColumn newColumnName=required_signature_mod, oldColumnName=requiredSignature_mod, tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
0fe03b52-dbfe-44f2-8be7-5a857919e361	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.910052	551	EXECUTED	9:09d2ad65d0118696e2f97155ea4e4269	dropForeignKeyConstraint baseTableName=request_customers, constraintName=fklbeh6vh70b2pqoj6lri2ua4fk; addForeignKeyConstraint baseTableName=request_customers, constraintName=fklbeh6vh70b2pqoj6lri2ua4fk, referencedTableName=request		\N	4.22.0	\N	\N	7866401576
71467db1-13c0-4b2b-b906-7b6eb6de85c2	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.935909	552	EXECUTED	9:edc471459d2a0da8413885a08643e3b4	dropForeignKeyConstraint baseTableName=t_part_vendor_associations, constraintName=fklhnjg0qhqks9ob72oybq4xk73; addForeignKeyConstraint baseTableName=t_part_vendor_associations, constraintName=fklhnjg0qhqks9ob72oybq4xk73, referencedTableName=vendor		\N	4.22.0	\N	\N	7866401576
258c7162-c6b4-4847-8670-b61c93868d0d	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.951901	553	EXECUTED	9:123943c6f954c8efa47b260e6a32f401	dropForeignKeyConstraint baseTableName=t_location_team_associations, constraintName=fkljl6bq0u1fc9qgyj3ry1pfu1n; addForeignKeyConstraint baseTableName=t_location_team_associations, constraintName=fkljl6bq0u1fc9qgyj3ry1pfu1n, referencedTableName=lo...		\N	4.22.0	\N	\N	7866401576
6b0981b2-9e13-4704-96fa-4d5b8e950aa4	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:22.977011	554	EXECUTED	9:1c2e5f1e8607799ac1b129f8e9a8f085	dropForeignKeyConstraint baseTableName=t_asset_part_associations, constraintName=fklok6yse9itekmdxni6i1f58ys; addForeignKeyConstraint baseTableName=t_asset_part_associations, constraintName=fklok6yse9itekmdxni6i1f58ys, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
90762e24-9e0a-4886-bcaf-2ec627525fb5	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.001884	555	EXECUTED	9:9caf281d11142b3eb51f62cffb02ecd5	dropForeignKeyConstraint baseTableName=company_settings, constraintName=fklr3cfk7ltvoc41wylou0p9llc; addForeignKeyConstraint baseTableName=company_settings, constraintName=fklr3cfk7ltvoc41wylou0p9llc, referencedTableName=work_order_configuration		\N	4.22.0	\N	\N	7866401576
627424e9-3af9-4667-803a-fe072d8eff8d	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.019091	556	EXECUTED	9:e38fe33b9b744256e3b29a5596a23931	dropForeignKeyConstraint baseTableName=t_request_file_associations, constraintName=fklrujxbod3pgniljml93urvthe; addForeignKeyConstraint baseTableName=t_request_file_associations, constraintName=fklrujxbod3pgniljml93urvthe, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
b54b6422-9b14-4c43-8453-7dddea779921	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.043437	557	EXECUTED	9:df4da798c5f592b4ae4cf6e7c7fa1be3	dropForeignKeyConstraint baseTableName=preventive_maintenance_customers, constraintName=fkm4lsl8y9ttb1jvliu0af15mh3; addForeignKeyConstraint baseTableName=preventive_maintenance_customers, constraintName=fkm4lsl8y9ttb1jvliu0af15mh3, referencedTabl...		\N	4.22.0	\N	\N	7866401576
c825e3b6-42e9-430e-9255-57a625b215da	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.068629	558	EXECUTED	9:da1c569ef42ec2876c4324b7bc0a1191	dropForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkmdb3avajahyo8mc6wi38ls8xi; addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkmdb3avajahyo8mc6wi38ls8xi, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
69c6a466-ef86-4086-9a22-bf16ac8a3af9	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.09379	559	EXECUTED	9:8dfc85a93ae6a22a4ee1418d11c0ee49	dropForeignKeyConstraint baseTableName=work_order_assigned_to, constraintName=fkmfhu1adi2mobtmdpsprmuo267; addForeignKeyConstraint baseTableName=work_order_assigned_to, constraintName=fkmfhu1adi2mobtmdpsprmuo267, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
44a07ae0-47ca-4bae-8619-6472fc28faec	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.110397	560	EXECUTED	9:66132a58312c231205da7b352046d581	dropForeignKeyConstraint baseTableName=t_part_file_associations, constraintName=fkmjt71i7hevju3uswyyumdgttb; addForeignKeyConstraint baseTableName=t_part_file_associations, constraintName=fkmjt71i7hevju3uswyyumdgttb, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
a75069e3-0b4f-44de-ba74-0e95f34d74c4	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.1355	561	EXECUTED	9:48ffb59208445c79d8a6ce80b1bbc300	dropForeignKeyConstraint baseTableName=request, constraintName=fkml2rlcjiurmq5rjyw1gmsstf6; addForeignKeyConstraint baseTableName=request, constraintName=fkml2rlcjiurmq5rjyw1gmsstf6, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
10f33ffd-5aaf-4383-bece-4ab4bd9a3c96	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.160702	562	EXECUTED	9:fa1222220a200fe43ed73121fc504f15	dropForeignKeyConstraint baseTableName=relation, constraintName=fkmn3265pc5poqrn82h1j75if3p; addForeignKeyConstraint baseTableName=relation, constraintName=fkmn3265pc5poqrn82h1j75if3p, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
611db4c8-4abe-445e-bf8b-3beca6aab47d	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.18643	563	EXECUTED	9:377401deb2368c89941a64536a9c91f2	dropForeignKeyConstraint baseTableName=asset, constraintName=fkmq4as1d1exvm4mg3ayokdan30; addForeignKeyConstraint baseTableName=asset, constraintName=fkmq4as1d1exvm4mg3ayokdan30, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
5bea9418-3782-4e71-bc28-58de0b1313f2	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.21044	564	EXECUTED	9:4e3269515380630e148a4c17089ba553	dropForeignKeyConstraint baseTableName=request, constraintName=fkn6hy6udqudy40u4cgtwvwtp9l; addForeignKeyConstraint baseTableName=request, constraintName=fkn6hy6udqudy40u4cgtwvwtp9l, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
fddcd203-523a-441f-8d21-0994c704f035	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.236444	565	EXECUTED	9:61a0725946d56457d2544da7f4d959a7	dropForeignKeyConstraint baseTableName=work_order, constraintName=fknixhvhyqdk11xntyainal50tf; addForeignKeyConstraint baseTableName=work_order, constraintName=fknixhvhyqdk11xntyainal50tf, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
cb1809d6-6432-4ae8-bb7a-b834b38dd700	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.261033	566	EXECUTED	9:3de7b8040c3f231a032046cc324135cc	dropForeignKeyConstraint baseTableName=field_configuration, constraintName=fknm0jfo2of1li65idn1qvbbm00; addForeignKeyConstraint baseTableName=field_configuration, constraintName=fknm0jfo2of1li65idn1qvbbm00, referencedTableName=work_order_configura...		\N	4.22.0	\N	\N	7866401576
fixEnvers	your_name	db/changelog/2024_03_15_1710478604_fix_envers18.xml	2026-01-08 10:00:25.121303	625	EXECUTED	9:76cb3d8c65f40a9163da92a669a1ba61	dropForeignKeyConstraint baseTableName=work_order_aud, constraintName=fk_wo_aud_id		\N	4.22.0	\N	\N	7866401576
3538523b-cffb-4b0c-9b11-21d213897298	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.285429	567	EXECUTED	9:daef78e751fc1647315f834a9ba66d04	dropForeignKeyConstraint baseTableName=t_asset_part_associations, constraintName=fkno24a5qbnjjn9xl0x2goppspd; addForeignKeyConstraint baseTableName=t_asset_part_associations, constraintName=fkno24a5qbnjjn9xl0x2goppspd, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
baf89e3d-cebe-4f30-9165-d08791e2b257	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.310677	568	EXECUTED	9:a85dd3469b79d66cbf76d2e39d30fe85	dropForeignKeyConstraint baseTableName=work_order, constraintName=fko87wf45c2qbyn4jhgjv8s4s5d; addForeignKeyConstraint baseTableName=work_order, constraintName=fko87wf45c2qbyn4jhgjv8s4s5d, referencedTableName=request		\N	4.22.0	\N	\N	7866401576
a984de7f-34d6-4093-b6cd-a1dc0d85cd25	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.335821	569	EXECUTED	9:8940f42cb47c3c55db70fa182fc5911f	dropForeignKeyConstraint baseTableName=meter, constraintName=fkoid61jgpxbr04np7rop8pag13; addForeignKeyConstraint baseTableName=meter, constraintName=fkoid61jgpxbr04np7rop8pag13, referencedTableName=meter_category		\N	4.22.0	\N	\N	7866401576
f732be6c-5ea3-4495-8136-e701263adec7	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.362431	570	EXECUTED	9:d60302e5bff9eeb83abfe577bee6a58a	dropForeignKeyConstraint baseTableName=work_order_meter_trigger_files, constraintName=fkol2wwydmtktqbnc7lvv23r5jy; addForeignKeyConstraint baseTableName=work_order_meter_trigger_files, constraintName=fkol2wwydmtktqbnc7lvv23r5jy, referencedTableNam...		\N	4.22.0	\N	\N	7866401576
f223712a-adcd-4404-9408-ca0eae3ebdcc	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.38659	571	EXECUTED	9:80f46ee56809e41353cdcb5fcddf322b	dropForeignKeyConstraint baseTableName=asset, constraintName=fkoo11h2f4j12wv0axk6d8u1wy0; addForeignKeyConstraint baseTableName=asset, constraintName=fkoo11h2f4j12wv0axk6d8u1wy0, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
807e52b4-e035-416c-900e-9490219617b0	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.411454	572	EXECUTED	9:d3fbb0f28ce9570adb098c9bd0af126c	dropForeignKeyConstraint baseTableName=request, constraintName=fkoo6uxlauwwyxfohx3lver2t0x; addForeignKeyConstraint baseTableName=request, constraintName=fkoo6uxlauwwyxfohx3lver2t0x, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
a53e2c83-7936-4729-9ad4-8a95d1ac731a	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.436527	573	EXECUTED	9:db60ed99b9b238638ef6aec4830343e1	dropForeignKeyConstraint baseTableName=additional_cost, constraintName=fkov7r0agrfyv2u9v67rd4e4hxf; addForeignKeyConstraint baseTableName=additional_cost, constraintName=fkov7r0agrfyv2u9v67rd4e4hxf, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
0c46104e-f0c4-4cc2-93ba-da7e929221a6	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.460835	574	EXECUTED	9:90fc4dadd16b878e562d20c2cad59c87	dropForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fkp1wj9d43qdhi19swp3ab00r4e; addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fkp1wj9d43qdhi19swp3ab00r4e, referencedTableName=work_order_cat...		\N	4.22.0	\N	\N	7866401576
297ce944-c6f8-4d17-90cb-ba7f85ddf8e4	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.485796	575	EXECUTED	9:4679afd3ba9b85408039ef1f0e9c4024	dropForeignKeyConstraint baseTableName=t_part_team_associations, constraintName=fkp3whk5onr642t9ts5p2jmuda9; addForeignKeyConstraint baseTableName=t_part_team_associations, constraintName=fkp3whk5onr642t9ts5p2jmuda9, referencedTableName=part		\N	4.22.0	\N	\N	7866401576
1678dc86-cfb6-4e79-87ae-f7333711cf98	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.51066	576	EXECUTED	9:2c240159acca96f210a79b935bcca30d	dropForeignKeyConstraint baseTableName=work_order, constraintName=fkp4hbmaa9hcp6myymsfyxg6fo2; addForeignKeyConstraint baseTableName=work_order, constraintName=fkp4hbmaa9hcp6myymsfyxg6fo2, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
129e5b50-11b9-4287-aa42-269d0942ac0c	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.535927	577	EXECUTED	9:58b39293cec5a8d106c126b71bc20604	dropForeignKeyConstraint baseTableName=t_asset_vendor_associations, constraintName=fkpgtou9e97sr7cmfyxfp1hp9sb; addForeignKeyConstraint baseTableName=t_asset_vendor_associations, constraintName=fkpgtou9e97sr7cmfyxfp1hp9sb, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
a1eb7fbb-c012-42cf-94c0-262ce2178779	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.560835	578	EXECUTED	9:27c6389a699ad19bb9d4eadedc434591	dropForeignKeyConstraint baseTableName=t_location_file_associations, constraintName=fkpxrshqnllftrn323eubyaqqhq; addForeignKeyConstraint baseTableName=t_location_file_associations, constraintName=fkpxrshqnllftrn323eubyaqqhq, referencedTableName=lo...		\N	4.22.0	\N	\N	7866401576
6554e0b5-6641-4114-85c5-15edc64cfca9	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.577477	579	EXECUTED	9:268424cce2d1a1b2c2742c5b8577879a	dropForeignKeyConstraint baseTableName=preventive_maintenance_files, constraintName=fkqhoc4ma9gysgmv2445yitvs8f; addForeignKeyConstraint baseTableName=preventive_maintenance_files, constraintName=fkqhoc4ma9gysgmv2445yitvs8f, referencedTableName=pr...		\N	4.22.0	\N	\N	7866401576
8ed48cf8-8fb7-4038-800a-f385a980f0b7	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.594042	580	EXECUTED	9:ccebe85223e24a2cb9e94908f566a81b	dropForeignKeyConstraint baseTableName=request_assigned_to, constraintName=fkqlbo8p3wkhw4ddewc0cx4d28q; addForeignKeyConstraint baseTableName=request_assigned_to, constraintName=fkqlbo8p3wkhw4ddewc0cx4d28q, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
10f1e081-22fd-471d-b6a4-bc7be79ba012	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.610919	581	EXECUTED	9:f4193d8656adaaa1c9ef386f32fae345	dropForeignKeyConstraint baseTableName=t_part_file_associations, constraintName=fkqny8ad10cc9oam3yrfhenfthp; addForeignKeyConstraint baseTableName=t_part_file_associations, constraintName=fkqny8ad10cc9oam3yrfhenfthp, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
127c3141-8f41-4205-8704-c73e5ae3513f	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.627456	582	EXECUTED	9:922458df4f020c996a88255035f4a8d5	dropForeignKeyConstraint baseTableName=t_asset_team_associations, constraintName=fkqr34hfl16wsv4krhpdcatpeft; addForeignKeyConstraint baseTableName=t_asset_team_associations, constraintName=fkqr34hfl16wsv4krhpdcatpeft, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
renameColumns	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers19.xml	2026-01-08 10:00:25.146409	626	EXECUTED	9:edb5259d8060cf63773123ae030b8e46	renameColumn newColumnName=location_mod, oldColumnName=location_id_mod, tableName=work_order_aud; renameColumn newColumnName=team_mod, oldColumnName=team_id_mod, tableName=work_order_aud; renameColumn newColumnName=category_mod, oldColumnName=cate...		\N	4.22.0	\N	\N	7866401576
0d4fb972-a30b-424d-ac7e-feafcba9059e	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.652618	583	EXECUTED	9:cac64cb32b1f1a82d156a5df0f8649d0	dropForeignKeyConstraint baseTableName=field_configuration, constraintName=fkqrsw1egn2l8w4ve311io2fa5e; addForeignKeyConstraint baseTableName=field_configuration, constraintName=fkqrsw1egn2l8w4ve311io2fa5e, referencedTableName=work_order_request_c...		\N	4.22.0	\N	\N	7866401576
a8e0f3f4-0f89-4f11-8003-caf3bcc8a424	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.677718	584	EXECUTED	9:43cddc1a4f7b8b848efaca114ad845d0	dropForeignKeyConstraint baseTableName=own_user, constraintName=fkqwalae8dm1n117q5p2k5xv8mk; addForeignKeyConstraint baseTableName=own_user, constraintName=fkqwalae8dm1n117q5p2k5xv8mk, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
d055aa8f-6989-4b50-8717-e146545668d2	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.702709	585	EXECUTED	9:65f5aab023600dfaaea7b9df61fb9619	dropForeignKeyConstraint baseTableName=company, constraintName=fkr5eqioud6jn02js440qjt6mxb; addForeignKeyConstraint baseTableName=company, constraintName=fkr5eqioud6jn02js440qjt6mxb, referencedTableName=subscription		\N	4.22.0	\N	\N	7866401576
63ac61a6-0f9c-4ded-ba21-c6e7c5dd10b4	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.727732	586	EXECUTED	9:91bc22a3a038ba3c292ce1945c15cbdc	dropForeignKeyConstraint baseTableName=labor, constraintName=fkr5slomxbec1ob9k9npjcdad05; addForeignKeyConstraint baseTableName=labor, constraintName=fkr5slomxbec1ob9k9npjcdad05, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
8a21f859-65cb-4600-8095-ce6978ac9fc9	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.75264	587	EXECUTED	9:1b6995626f41d12b429a407c55927a3b	dropForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkrle6bql4ubcd8vjmqb19aukwl; addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkrle6bql4ubcd8vjmqb19aukwl, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
1dacdebe-277f-43c5-bccb-e116a96a5d25	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.777677	588	EXECUTED	9:0eb2f12c05d02223bd4b2108dd3e45f3	dropForeignKeyConstraint baseTableName=own_user, constraintName=fkrlvsrdrcmmbtbgeqr8y4j69p4; addForeignKeyConstraint baseTableName=own_user, constraintName=fkrlvsrdrcmmbtbgeqr8y4j69p4, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
a11c9d89-6b71-4b88-8228-de0c568bb87f	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.80353	589	EXECUTED	9:17ba7595436be96d0a0deb962c5d22fe	dropForeignKeyConstraint baseTableName=t_location_customer_associations, constraintName=fkrohs7o68xw77yvwvlo0prue70; addForeignKeyConstraint baseTableName=t_location_customer_associations, constraintName=fkrohs7o68xw77yvwvlo0prue70, referencedTabl...		\N	4.22.0	\N	\N	7866401576
bc3bf999-d2b9-46d0-b470-962c474b517a	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.828693	590	EXECUTED	9:3b0b681612908856332ddc9b7fa29f2d	dropForeignKeyConstraint baseTableName=t_asset_vendor_associations, constraintName=fkrqd179yspkkgkqn96oggb7lhp; addForeignKeyConstraint baseTableName=t_asset_vendor_associations, constraintName=fkrqd179yspkkgkqn96oggb7lhp, referencedTableName=vendor		\N	4.22.0	\N	\N	7866401576
3a27edbd-9fcb-4a8f-ad19-1e58040d9a24	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.852984	591	EXECUTED	9:1b6f12e450abef15552daae498000fc4	dropForeignKeyConstraint baseTableName=push_notification_token, constraintName=fkrv32gwhy1ktdvrlfeg2y1pcqo; addForeignKeyConstraint baseTableName=push_notification_token, constraintName=fkrv32gwhy1ktdvrlfeg2y1pcqo, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
d9959440-8f85-49f5-afd2-4a9c51b354c4	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.879647	592	EXECUTED	9:a3aaafec0a2fd934dbce4947a8ed06a2	dropForeignKeyConstraint baseTableName=work_order_assigned_to, constraintName=fks2pjdwafjgekyxtwj4f82qn4q; addForeignKeyConstraint baseTableName=work_order_assigned_to, constraintName=fks2pjdwafjgekyxtwj4f82qn4q, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
211d77b5-12c9-43bb-b53a-896dbf45a362	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.903326	593	EXECUTED	9:198e03097075ad93dfd92f9264ad6dbf	dropForeignKeyConstraint baseTableName=work_order, constraintName=fks33w3o0htu3jkkj4r40w1plvs; addForeignKeyConstraint baseTableName=work_order, constraintName=fks33w3o0htu3jkkj4r40w1plvs, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
3f111383-44c2-4b6b-8b33-e5b7ab0a52ca	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.929266	594	EXECUTED	9:b7202896396ff520ab0debcb36b554cb	dropForeignKeyConstraint baseTableName=t_location_team_associations, constraintName=fks4ryynu0uwcxtffdq28y54bbr; addForeignKeyConstraint baseTableName=t_location_team_associations, constraintName=fks4ryynu0uwcxtffdq28y54bbr, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
d4c009b9-06f5-4edf-9094-498d1b87d1d0	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.952815	595	EXECUTED	9:cf2386218d97135d779e854794dfcae7	dropForeignKeyConstraint baseTableName=workflow_secondary_conditions, constraintName=fkshydsqbgheutdqrqsol5h9e0p; addForeignKeyConstraint baseTableName=workflow_secondary_conditions, constraintName=fkshydsqbgheutdqrqsol5h9e0p, referencedTableName=...		\N	4.22.0	\N	\N	7866401576
bcecc180-55c6-423e-918c-8c2517510405	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:23.986373	596	EXECUTED	9:f730e55674d999de185488d546bff3e3	dropForeignKeyConstraint baseTableName=general_preferences, constraintName=fkskbryn4bunuqp0op70ogiu4ow; addForeignKeyConstraint baseTableName=general_preferences, constraintName=fkskbryn4bunuqp0op70ogiu4ow, referencedTableName=currency		\N	4.22.0	\N	\N	7866401576
8060601a-14f6-4ee5-a1a3-57b59a6c262c	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:24.011552	597	EXECUTED	9:d4aa50238075860dd69c1dc19b01664e	dropForeignKeyConstraint baseTableName=own_user, constraintName=fkssx9vqtrk77wqmtsi1gokyi8l; addForeignKeyConstraint baseTableName=own_user, constraintName=fkssx9vqtrk77wqmtsi1gokyi8l, referencedTableName=user_settings		\N	4.22.0	\N	\N	7866401576
846d7b26-ca48-4abf-95eb-35e58d64a638	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:24.039185	598	EXECUTED	9:463d70cf087e6bc7693afcc215b4c76f	dropForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fkt6xom1a5ksujm9l99daervnjw; addForeignKeyConstraint baseTableName=preventive_maintenance, constraintName=fkt6xom1a5ksujm9l99daervnjw, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
32c4fb93-05b3-4254-aa0b-4ed2a07cc91f	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:24.0623	599	EXECUTED	9:3aab77e2322db17b445924ede5c01288	dropForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkt8pkfck219uufrehqu9k8ekh5; addForeignKeyConstraint baseTableName=work_order_meter_trigger, constraintName=fkt8pkfck219uufrehqu9k8ekh5, referencedTableName=work_order...		\N	4.22.0	\N	\N	7866401576
562b878f-8380-4ae0-b87c-b604c7c8bde4	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:24.086703	600	EXECUTED	9:363295c9b92eaa7574df29a0dc6bba6c	dropForeignKeyConstraint baseTableName=subscription_plan_features, constraintName=fkt9uih9cwfu9enes7yueekd2rx; addForeignKeyConstraint baseTableName=subscription_plan_features, constraintName=fkt9uih9cwfu9enes7yueekd2rx, referencedTableName=subscr...		\N	4.22.0	\N	\N	7866401576
5fd0e82c-37f4-4476-b404-7cf45106dfa7	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:24.111832	601	EXECUTED	9:6794ddb94ed07ec483159e85ad174182	dropForeignKeyConstraint baseTableName=request, constraintName=fktb79vm0l79yhsnqtllqgf97nl; addForeignKeyConstraint baseTableName=request, constraintName=fktb79vm0l79yhsnqtllqgf97nl, referencedTableName=team		\N	4.22.0	\N	\N	7866401576
ca043a38-5019-4fea-acc6-de2938fe1c28	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:24.136872	602	EXECUTED	9:d0cd635d0407d08a0f98514a52b6ab84	dropForeignKeyConstraint baseTableName=t_asset_user_associations, constraintName=fktelhjpyo61q5q6ex771eug6y; addForeignKeyConstraint baseTableName=t_asset_user_associations, constraintName=fktelhjpyo61q5q6ex771eug6y, referencedTableName=asset		\N	4.22.0	\N	\N	7866401576
2fee3bf1-8ade-4592-955a-63831361d0ee	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:24.1617	603	EXECUTED	9:92b97e9e5369b9fdc98a5a1769ae2593	dropForeignKeyConstraint baseTableName=own_user, constraintName=fktmprdfwe8axkp8cobywe2gc1d; addForeignKeyConstraint baseTableName=own_user, constraintName=fktmprdfwe8axkp8cobywe2gc1d, referencedTableName=location		\N	4.22.0	\N	\N	7866401576
5eede869-3b82-4c0d-b120-058a113af2cf	Ibrahima (script)	db/changelog/2024_03_01_1709243481_set_null_and_cascade_from_script.xml	2026-01-08 10:00:24.186917	604	EXECUTED	9:b0efa0884b5236519c27b9726280c867	dropForeignKeyConstraint baseTableName=role_create_permissions, constraintName=fktncs84qs8gmbgb3qsula45o4r; addForeignKeyConstraint baseTableName=role_create_permissions, constraintName=fktncs84qs8gmbgb3qsula45o4r, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
addCancellationReason	Ibrahima	db/changelog/2024_03_02_1709332440_cancellation_reason.xml	2026-01-08 10:00:24.204903	605	EXECUTED	9:0a75491023f8828185991eb08ddaf773	addColumn tableName=request		\N	4.22.0	\N	\N	7866401576
addAsset Manufacturer and power	Ibrahima	db/changelog/2024_03_07_1709756137_create_asset_columns.xml	2026-01-08 10:00:24.21973	606	EXECUTED	9:9f9824a9bbea647a1c69a22f5ef00d76	addColumn tableName=asset		\N	4.22.0	\N	\N	7866401576
create_work_order_audit_table	Ibrahima	db/changelog/2024_03_15_1710478604_create_wo_aud_table.xml	2026-01-08 10:00:24.33494	607	EXECUTED	9:cc7c2183d2d2102eee473d8fd24e8179	createTable tableName=work_order_AUD; addForeignKeyConstraint baseTableName=work_order_AUD, constraintName=FK_work_order_AUD_image_id, referencedTableName=file; addForeignKeyConstraint baseTableName=work_order_AUD, constraintName=FK_work_order_AUD...		\N	4.22.0	\N	\N	7866401576
fixEnvers1	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers1.xml	2026-01-08 10:00:24.426676	608	EXECUTED	9:f2d25edee4033956a8e73375dd336484	createTable tableName=revinfo; addColumn tableName=work_order_AUD		\N	4.22.0	\N	\N	7866401576
fixEnvers2	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers2.xml	2026-01-08 10:00:24.453715	609	EXECUTED	9:c13368c714445ec4089035ac043ddaae	renameColumn newColumnName=rev, oldColumnName=revision_id, tableName=revinfo; renameColumn newColumnName=REVTSTMP, oldColumnName=rev_timestamp, tableName=revinfo; dropColumn columnName=revision_id, tableName=work_order_AUD; addColumn tableName=wor...		\N	4.22.0	\N	\N	7866401576
fixEnvers2	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers3.xml	2026-01-08 10:00:24.521876	610	EXECUTED	9:0cfa1682607bff6cda9f5380e86fef30	modifyDataType columnName=rev, tableName=revinfo		\N	4.22.0	\N	\N	7866401576
fixEnvers4	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers4.xml	2026-01-08 10:00:24.537263	611	EXECUTED	9:2f4b85d20c9e4a8e3de3435c51299bae	renameTable newTableName=work_order_aud, oldTableName=work_order_AUD		\N	4.22.0	\N	\N	7866401576
fixEnvers5	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers5.xml	2026-01-08 10:00:24.553962	612	EXECUTED	9:171f7211495233ddbcde54ff51c47ed7	addColumn tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
fixEnvers6	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers6.xml	2026-01-08 10:00:24.653077	613	EXECUTED	9:162375b00a5fbbd497dce76c37783162	modifyDataType columnName=rev, tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
rename_columns_to_snake_case	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers7.xml	2026-01-08 10:00:24.687478	614	EXECUTED	9:845a1bab19b5f528fc67a2bc94ac7371	renameColumn newColumnName=completed_on, oldColumnName=completedOn, tableName=work_order_aud; renameColumn newColumnName=primary_user_id, oldColumnName=primaryUser_id, tableName=work_order_aud; renameColumn newColumnName=completed_by_id, oldColumn...		\N	4.22.0	\N	\N	7866401576
rename_columns_to_snake_case	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers8.xml	2026-01-08 10:00:24.838762	615	EXECUTED	9:bd8c19271abece123c23d7b427fc11f1	modifyDataType columnName=status, tableName=work_order_aud; modifyDataType columnName=priority, tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
missingAssetcols	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers9.xml	2026-01-08 10:00:24.85446	616	EXECUTED	9:1cf36a5c7127b9102131306a8173c034	addColumn tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
envers_user_column	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers10.xml	2026-01-08 10:00:24.871447	617	EXECUTED	9:7b01fe590f96d3c838ffc7d1f59d05b5	dropColumn columnName=username, tableName=revinfo; addColumn tableName=revinfo		\N	4.22.0	\N	\N	7866401576
dropNotNull_wo_aud	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers11.xml	2026-01-08 10:00:24.887626	618	EXECUTED	9:7a51b3ecb9175ff28545f33c3f312e1e	dropNotNullConstraint columnName=title, tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
dropNotNull_wo_aud	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers12.xml	2026-01-08 10:00:24.904963	619	EXECUTED	9:244b24a52e48c1b4ba30f454f89dcb07	dropColumn columnName=revision_id, tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
dropNotNull_wo_aud	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers13.xml	2026-01-08 10:00:24.980198	620	EXECUTED	9:6d72abcabf13f3b2416e1b8686bc75a1	dropPrimaryKey tableName=work_order_aud; addPrimaryKey constraintName=PK_work_order_aud, tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
drop_id_wo_aud	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers14.xml	2026-01-08 10:00:25.046568	621	EXECUTED	9:bcbce2835a87a22ed558e367248590fe	delete tableName=work_order_aud; dropColumn columnName=id, tableName=work_order_aud; addColumn tableName=work_order_aud; addPrimaryKey constraintName=PK_work_order_aud, tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
drop_id_wo_aud	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers15.xml	2026-01-08 10:00:25.063068	622	EXECUTED	9:a40105201c67476746786c33b4b10695	dropColumn columnName=work_order_id, tableName=work_order_aud; addForeignKeyConstraint baseTableName=work_order_aud, constraintName=fk_wo_aud_id, referencedTableName=work_order		\N	4.22.0	\N	\N	7866401576
fixenvers	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers22.xml	2026-01-08 10:00:25.279806	629	EXECUTED	9:86c849551d931b064e9e9dddc6e4c244	renameColumn newColumnName=dueDate_MOD, oldColumnName=due_date_mod, tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
fixenvers	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers23.xml	2026-01-08 10:00:25.298291	630	EXECUTED	9:43d504c00c507cd079ed9963c4c53ba7	renameColumn newColumnName=requiredSignature_MOD, oldColumnName=required_signature_mod, tableName=work_order_aud; renameColumn newColumnName=estimatedDuration_MOD, oldColumnName=estimated_duration_mod, tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
fixenvers	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers24.xml	2026-01-08 10:00:25.322327	631	EXECUTED	9:6f1e1a00b2c5ea005e3402b7ec52a90b	renameColumn newColumnName=primaryUser_MOD, oldColumnName=primary_user_mod, tableName=work_order_aud; renameColumn newColumnName=completedBy_MOD, oldColumnName=completed_by_mod, tableName=work_order_aud; renameColumn newColumnName=completedOn_MOD,...		\N	4.22.0	\N	\N	7866401576
rollbackFixEnvers	Ibrahima	db/changelog/2024_03_15_1710478604_fix_envers25.xml	2026-01-08 10:00:25.354979	632	EXECUTED	9:109aa1c7691215fc831ef06f3c470b5f	renameColumn newColumnName=due_date_mod, oldColumnName=dueDate_MOD, tableName=work_order_aud; renameColumn newColumnName=required_signature_mod, oldColumnName=requiredSignature_MOD, tableName=work_order_aud; renameColumn newColumnName=estimated_du...		\N	4.22.0	\N	\N	7866401576
2024_03_22_1711051874-1	Ibrahima	db/changelog/2024_03_22_1711051874_drop_not_null_revinfo_user.xml	2026-01-08 10:00:25.37288	633	EXECUTED	9:2c5a1a838fd1e7174f7a441faf66ccc1	dropNotNullConstraint columnName=user_id, tableName=revinfo		\N	4.22.0	\N	\N	7866401576
2024_03_27_1711476574-1	Ibrahima	db/changelog/2024_03_27_1711476574_create_subscription_change_request.xml	2026-01-08 10:00:25.439521	634	EXECUTED	9:87773fb47c2f8cb7a596d2ac0d8d2ad1	createTable tableName=subscription_change_request; addForeignKeyConstraint baseTableName=subscription_change_request, constraintName=fk_subscription_change_request_company, referencedTableName=company		\N	4.22.0	\N	\N	7866401576
2024_04_10_1712708883_first_time_to_react-1	Ibrahima	db/changelog/2024_04_10_1712708883_first_time_to_react.xml	2026-01-08 10:00:25.455175	635	EXECUTED	9:3c35ebf5165c7377850afb0c062ee40a	addColumn tableName=work_order		\N	4.22.0	\N	\N	7866401576
2024_04_10_1712708883_first_time_to_react-2	Ibrahima	db/changelog/2024_04_10_1712708883_first_time_to_react2.xml	2026-01-08 10:00:25.471553	636	EXECUTED	9:5c89a78ebe8e085aa72b7b49131ede43	dropColumn columnName=first_time_to_react, tableName=work_order; addColumn tableName=work_order		\N	4.22.0	\N	\N	7866401576
insertCurrencyData	Ibrahima	db/changelog/2024_04_11_1712849519_insert_cfa.xml	2026-01-08 10:00:25.488236	637	EXECUTED	9:57198d6ea2673bb196cab269b62dc3b2	sql		\N	4.22.0	\N	\N	7866401576
2024_04_15_1713196441_daysBeforePrevMaintNotification-1	Ibrahima	db/changelog/2024_04_15_1713196441_daysBeforePrevMaintNotification.xml	2026-01-08 10:00:25.504874	638	EXECUTED	9:dbc102753af329b950f93c44567e1fb0	addColumn tableName=general_preferences		\N	4.22.0	\N	\N	7866401576
2024_04_15_1713203858_estimatedStartDate-1	Ibrahima	db/changelog/2024_04_15_1713203858_estimatedStartDate.xml	2026-01-08 10:00:25.521493	639	EXECUTED	9:6f8ef378187ff590c7eaeb2b86185b87	addColumn tableName=work_order; addColumn tableName=work_order_aud; addColumn tableName=preventive_maintenance; addColumn tableName=request; addColumn tableName=work_order_meter_trigger		\N	4.22.0	\N	\N	7866401576
2024_04_16_1713265842_userscount-1	Ibrahima	db/changelog/2024_04_16_1713265842_userscount.xml	2026-01-08 10:00:25.54016	640	EXECUTED	9:6dd3da55ae232e2a945f2d83b00adcb5	addColumn tableName=subscription_change_request		\N	4.22.0	\N	\N	7866401576
2024_05_09_1715209567_subscription_plans_pricing.xml-1	Ibrahima	db/changelog/2024_05_09_1715209567_subscription_plans_pricing.xml	2026-01-08 10:00:25.555441	641	EXECUTED	9:32619ad915ae74e7be11b4eff97618e2	sql		\N	4.22.0	\N	\N	7866401576
audio_description	Ibrahima	db/changelog/2024_05_27_1716831906_audio_description.xml	2026-01-08 10:00:25.571791	642	EXECUTED	9:b4c5ce1200ab48c85c7338e363e1fac6	addColumn tableName=request; addForeignKeyConstraint baseTableName=request, constraintName=fk_request_audio_description, referencedTableName=file		\N	4.22.0	\N	\N	7866401576
1740708183921-1	Ibrahima G. Coulibaly	db/changelog/2025_02_28_1740708149_file_url.xml	2026-01-08 10:00:25.588186	643	EXECUTED	9:447676d06138d86d0d12b4f6fef50437	modifyDataType columnName=url, tableName=file		\N	4.22.0	\N	\N	7866401576
1740796779539-1	Ibrahima G. Coulibaly	db/changelog/2025_03_01_1740796739_file_path.xml	2026-01-08 10:00:25.605718	644	EXECUTED	9:effb2f6f2f57146bfeac75c082ff897d	renameColumn newColumnName=path, oldColumnName=url, tableName=file		\N	4.22.0	\N	\N	7866401576
1741998172638-1	Ibrahima G. Coulibaly	db/changelog/2025_03_15_1741998148_ui_configuration.xml	2026-01-08 10:00:25.688623	645	EXECUTED	9:26134613b7c1884b5ac623ab331013f2	createTable tableName=ui_configuration; addForeignKeyConstraint baseTableName=ui_configuration, constraintName=fk_ui_configuration_company_settings, referencedTableName=company_settings		\N	4.22.0	\N	\N	7866401576
1741999354129-1	Ibrahima G. Coulibaly	db/changelog/2025_03_15_1741998148_ui_configuration.xml	2026-01-08 10:00:25.739766	646	EXECUTED	9:08c7539667fc5530b52316fd7c46f0f5	dropColumn columnName=company_settings_id, tableName=ui_configuration; addColumn tableName=company_settings		\N	4.22.0	\N	\N	7866401576
1742004671049-1	Ibrahima G. Coulibaly	db/changelog/2025_03_15_1741998148_ui_configuration.xml	2026-01-08 10:00:25.763946	647	EXECUTED	9:1c2f22e7cdb9959d2bfe8174af8b87aa	delete tableName=ui_configuration; addColumn tableName=ui_configuration		\N	4.22.0	\N	\N	7866401576
work_order_aud_set_null	Ibrahima G. Coulibaly	db/changelog/2025_04_06_work_order_aud_set_null.xml	2026-01-08 10:00:25.82269	648	EXECUTED	9:9d309a50b9579b6981812a88fa669384	dropForeignKeyConstraint baseTableName=work_order_aud, constraintName=FK_work_order_AUD_image_id; addForeignKeyConstraint baseTableName=work_order_aud, constraintName=FK_work_order_AUD_image_id, referencedTableName=file; dropForeignKeyConstraint b...		\N	4.22.0	\N	\N	7866401576
1744226483564-1	Ibrahima G. Coulibaly	db/changelog/2025_04_10_1744226393_update_location.xml	2026-01-08 10:00:25.989808	649	EXECUTED	9:5b8e31ba1f8bebec6f2f4a547e860b7e	modifyDataType columnName=latitude, tableName=location; modifyDataType columnName=longitude, tableName=location		\N	4.22.0	\N	\N	7866401576
1744226708344-1	Ibrahima G. Coulibaly	db/changelog/2025_04_10_1744226393_update_location.xml	2026-01-08 10:00:26.157412	650	EXECUTED	9:ea6082eb6b4f0ce739953b91aa2a5452	modifyDataType columnName=latitude, tableName=location; modifyDataType columnName=longitude, tableName=location		\N	4.22.0	\N	\N	7866401576
1744385817950-1	Ibrahima G. Coulibaly	db/changelog/2025_04_11_1744385772_estimated_duration_double.xml	2026-01-08 10:00:26.466534	651	EXECUTED	9:77e06584c9df17e74218a354632fa918	modifyDataType columnName=estimated_duration, tableName=work_order; modifyDataType columnName=estimated_duration, tableName=preventive_maintenance; modifyDataType columnName=estimated_duration, tableName=request; modifyDataType columnName=estimate...		\N	4.22.0	\N	\N	7866401576
2025_05_01_create_custom_sequence	Ibrahima G. Coulibaly	db/changelog/2025_04_11_1744385773_create_custom_sequence.xml	2026-01-08 10:00:26.560563	652	EXECUTED	9:9fe170c046d79c1d9ba7e8896a491af5	createTable tableName=custom_sequence; createIndex indexName=idx_custom_sequence_company_id, tableName=custom_sequence; addColumn tableName=work_order; addColumn tableName=asset; addColumn tableName=preventive_maintenance; addColumn tableName=loca...		\N	4.22.0	\N	\N	7866401576
1744428898611-1	Ibrahima G. Coulibaly	db/changelog/2025_04_11_1744385774_populate_custom_id.xml	2026-01-08 10:00:26.656697	654	EXECUTED	9:1948cc56b61909a3a6d339f5a76718d8	renameColumn newColumnName=custom_id_mod, oldColumnName=custom_id_MOD, tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
1745037535350-1	Ibrahima G. Coulibaly	db/changelog/2025_04_19_1745037504_sso.xml	2026-01-08 10:00:26.681673	655	EXECUTED	9:4218e3d50d36e0b49dc260094f3ad74c	addColumn tableName=own_user		\N	4.22.0	\N	\N	7866401576
1745877831299-1	Ibrahima G. Coulibaly	db/changelog/2025_04_28_1745037504_part_quantity.xml	2026-01-08 10:00:26.832673	656	EXECUTED	9:52fcc3b40ad5602c52bd2327b78b74e7	modifyDataType columnName=quantity, tableName=part; modifyDataType columnName=min_quantity, tableName=part; addColumn tableName=part		\N	4.22.0	\N	\N	7866401576
1745879013106-1	Ibrahima G. Coulibaly	db/changelog/2025_04_28_1745037504_part_quantity.xml	2026-01-08 10:00:27.13989	657	EXECUTED	9:3df3642b6778bc1908ff4ec5675f9c29	modifyDataType columnName=quantity, tableName=part_quantity; modifyDataType columnName=quantity, tableName=part_consumption; modifyDataType columnName=acquisition_cost, tableName=asset; modifyDataType columnName=cost, tableName=part; modifyDataTyp...		\N	4.22.0	\N	\N	7866401576
1745880652225-1	Ibrahima G. Coulibaly	db/changelog/2025_04_28_1745037504_part_quantity.xml	2026-01-08 10:00:27.21652	658	EXECUTED	9:02c459921a0ca031c4994e8ae3810e86	modifyDataType columnName=cost, tableName=additional_cost		\N	4.22.0	\N	\N	7866401576
1745890119695-1	Ibrahima G. Coulibaly	db/changelog/2025_04_29_0045037504_verification_token_payload.xml	2026-01-08 10:00:27.28304	659	EXECUTED	9:51f8877b21dafbd03831ae390a1d1c67	addColumn tableName=verification_token		\N	4.22.0	\N	\N	7866401576
1745945109013-1	Ibrahima G. Coulibaly	db/changelog/2025_04_29_1745944996_currencies.xml	2026-01-08 10:00:27.368474	660	EXECUTED	9:53be0b556ba5cd8838f5907c75a482aa	sql		\N	4.22.0	\N	\N	7866401576
1745948725179-1	Ibrahima G. Coulibaly	db/changelog/2025_04_29_1745944996_currencies.xml	2026-01-08 10:00:27.393348	661	EXECUTED	9:ed790b2bfa45d9033395f24fdc695e91	sql		\N	4.22.0	\N	\N	7866401576
1745950051352-1	Ibrahima G. Coulibaly	db/changelog/2025_04_29_1745944996_currencies.xml	2026-01-08 10:00:27.418153	662	EXECUTED	9:a740b2e4e4b951436fe8c1774cde6c7b	sql		\N	4.22.0	\N	\N	7866401576
1745950206601-1	Ibrahima G. Coulibaly	db/changelog/2025_04_29_1745944996_currencies.xml	2026-01-08 10:00:27.434815	663	EXECUTED	9:cb53a8c997ba0e41ad5c71af260d7bb4	sql		\N	4.22.0	\N	\N	7866401576
1746974605060-1	Ibrahima G. Coulibaly	db/changelog/2025_05_11_1746974527_description_type.xml	2026-01-08 10:00:27.510348	664	EXECUTED	9:ef1c1c2ea25b1d234bca06b619986f85	modifyDataType columnName=description, tableName=vendor; modifyDataType columnName=description, tableName=additional_cost; modifyDataType columnName=description, tableName=asset; modifyDataType columnName=description, tableName=checklist; modifyDa...		\N	4.22.0	\N	\N	7866401576
1749052818375-1	Ibrahima G. Coulibaly	db/changelog/2025_06_04_1749052788_drop_has_children.xml	2026-01-08 10:00:27.526769	665	EXECUTED	9:953af1546a426f63e86f2f86eb9b57d0	dropColumn columnName=has_children, tableName=asset; dropColumn columnName=has_children, tableName=location		\N	4.22.0	\N	\N	7866401576
1754010709151-1	Ibrahima G. Coulibaly	db/changelog/2025_08_01_1754010675_prevent_cycle.xml	2026-01-08 10:00:27.543483	666	EXECUTED	9:7b8b985b1bcab7e1705e0f3efb421e42	sql		\N	4.22.0	\N	\N	7866401576
1754011928051-1	Ibrahima G. Coulibaly	db/changelog/2025_08_01_1754010675_prevent_cycle.xml	2026-01-08 10:00:27.560032	667	EXECUTED	9:0f13e8e7fd8a3104d4c274e078a25852	sql		\N	4.22.0	\N	\N	7866401576
1754017351824-1	Ibrahima G. Coulibaly	db/changelog/2025_08_01_1754010675_prevent_cycle.xml	2026-01-08 10:00:27.576951	668	EXECUTED	9:602e6f5eca3ac4c38920172917e2033e	sql; sql; sql		\N	4.22.0	\N	\N	7866401576
1757733791698-1	Ibrahima G. Coulibaly	db/changelog/2025_09_13_1757719340_demo.xml	2026-01-08 10:00:27.594631	669	EXECUTED	9:bd5cd2f0205025eee31d6136fdf63ac1	addColumn tableName=company		\N	4.22.0	\N	\N	7866401576
add-cascade-delete-to-foreign-keys-1	Ibrahima	db/changelog/2025_09_13_1757723543_cascade_delete.xml	2026-01-08 10:00:27.745845	670	EXECUTED	9:f0d880b36ef00d568944eb6cd0c2bedb	dropForeignKeyConstraint baseTableName=meter_category, constraintName=fk26q7jqesxesg8d65hj8c9f1gv; dropForeignKeyConstraint baseTableName=work_order_category, constraintName=fk29i1j8j23y946usq1eth5qf6a; dropForeignKeyConstraint baseTableName=workf...	Drop existing foreign key constraints and recreate them with CASCADE delete	\N	4.22.0	\N	\N	7866401576
add-cascade-delete-to-foreign-keys-2	Ibrahima	db/changelog/2025_09_13_1757723543_cascade_delete.xml	2026-01-08 10:00:27.950208	671	EXECUTED	9:6167864c1a114cc2354a40b7869bac8b	addForeignKeyConstraint baseTableName=meter_category, constraintName=fk26q7jqesxesg8d65hj8c9f1gv, referencedTableName=company_settings; addForeignKeyConstraint baseTableName=work_order_category, constraintName=fk29i1j8j23y946usq1eth5qf6a, referenc...	Recreate foreign key constraints with CASCADE delete	\N	4.22.0	\N	\N	7866401576
1757950622429-1	Ibrahima G. Coulibaly	db/changelog/2025_09_15_1757950584_cad.xml	2026-01-08 10:00:27.970032	672	EXECUTED	9:d473b4f727644a1b5b1c57ecc53defa6	sql		\N	4.22.0	\N	\N	7866401576
1758107623188-1	Ibrahima G. Coulibaly	db/changelog/2025_09_17_1758107551_delete_demo_companies.xml	2026-01-08 10:00:27.996979	673	EXECUTED	9:36e1147439cd6226c9ecaae10533bf47	dropForeignKeyConstraint baseTableName=verification_token, constraintName=fk9sh6q5nyk1pmm19t235i67sxk; addForeignKeyConstraint baseTableName=verification_token, constraintName=fk9sh6q5nyk1pmm19t235i67sxk, referencedTableName=own_user		\N	4.22.0	\N	\N	7866401576
20250926-01-fk-work_order_files	Ibrahima G. Coulibaly	db/changelog/2025_09_26_1700000000_cascade_delete_not_null.xml	2026-01-08 10:00:28.029419	674	EXECUTED	9:e14a334a7f2485bba81b26e1fd947c44	dropForeignKeyConstraint baseTableName=work_order_files, constraintName=fkdoggd73pxsy9naoq00g3epsg1; dropForeignKeyConstraint baseTableName=work_order_files, constraintName=fkccol3khq2jntfddtvcfv8hk56; addForeignKeyConstraint baseTableName=work_or...		\N	4.22.0	\N	\N	7866401576
20250926-02-fk-work_order_assigned_to	Ibrahima G. Coulibaly	db/changelog/2025_09_26_1700000000_cascade_delete_not_null.xml	2026-01-08 10:00:28.061904	675	EXECUTED	9:5d5696b3c9eeb50d05c0b5cf26ca4501	dropForeignKeyConstraint baseTableName=work_order_assigned_to, constraintName=fkmfhu1adi2mobtmdpsprmuo267; dropForeignKeyConstraint baseTableName=work_order_assigned_to, constraintName=fks2pjdwafjgekyxtwj4f82qn4q; addForeignKeyConstraint baseTable...		\N	4.22.0	\N	\N	7866401576
1764796622-1	Ibrahima G. Coulibaly	db/changelog/2025_12_03_1764796622_gclid.xml	2026-01-08 10:00:28.078528	676	EXECUTED	9:84ad01ae7b661ff107655e4fea689f09	addColumn tableName=own_user		\N	4.22.0	\N	\N	7866401576
add-utm-fields-to-user-20251203	Ibrahima G. Coulibaly	db/changelog/2025_12_03_1764797305_utm.xml	2026-01-08 10:00:28.103587	677	EXECUTED	9:6014b34b451f74fd4c200f9c707a357e	addColumn tableName=own_user		\N	4.22.0	\N	\N	7866401576
1764862112662-1	Ibrahima G. Coulibaly	db/changelog/2025_12_03_1764797305_utm.xml	2026-01-08 10:00:28.12015	678	EXECUTED	9:72c5d1f637ea24a41d91553d8f11fd67	addColumn tableName=own_user		\N	4.22.0	\N	\N	7866401576
1765053020-1	gemini	db/changelog/2025_12_06_1765053020_add_schedule_recurrence.xml	2026-01-08 10:00:28.136646	679	EXECUTED	9:76ae17f02ad99f3211d22c5fd1143967	addColumn tableName=schedule		\N	4.22.0	\N	\N	7866401576
1765053020-3	gemini	db/changelog/2025_12_06_1765053020_add_schedule_recurrence.xml	2026-01-08 10:00:28.21195	681	EXECUTED	9:72d78e4988b4707deb1dca655a5c006d	createTable tableName=schedule_days_of_week; addForeignKeyConstraint baseTableName=schedule_days_of_week, constraintName=fk_schedule_days_of_week_schedule, referencedTableName=schedule		\N	4.22.0	\N	\N	7866401576
1765054843038-1	Ibrahima G. Coulibaly	db/changelog/2025_12_06_1765053020_add_schedule_recurrence.xml	2026-01-08 10:00:28.237641	682	EXECUTED	9:8c8f9c36a8b33d2b4878f8b084cb0ff8	sql; addNotNullConstraint columnName=recurrence_type, tableName=schedule; addNotNullConstraint columnName=recurrence_based_on, tableName=schedule		\N	4.22.0	\N	\N	7866401576
1765045582-1	Ibrahima	db/changelog/2025_12_06_1765045582_signature.xml	2026-01-08 10:00:28.25359	683	EXECUTED	9:d115c063102af559d91ea2d50c657b1e	addColumn tableName=work_order		\N	4.22.0	\N	\N	7866401576
1765045919612-1	Ibrahima G. Coulibaly	db/changelog/2025_12_06_1765045582_signature.xml	2026-01-08 10:00:28.270252	684	EXECUTED	9:b459eed64042132cf0449806ee657951	addColumn tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
1765115673-1	Ibrahima G. Coulibaly	db/changelog/2025_12_07_1765115673_role_company_settings_null.xml	2026-01-08 10:00:28.286942	685	EXECUTED	9:4db3883a66a9c51a0d45714c2883c12f	dropNotNullConstraint columnName=company_settings_id, tableName=role		\N	4.22.0	\N	\N	7866401576
1765301322587-1	Ibrahima G. Coulibaly	db/changelog/2025_12_07_1765117872_delete_default_roles.xml	2026-01-08 10:00:28.301876	686	EXECUTED	9:2a13c446676f4a67388c9ceefdc03882	sql		\N	4.22.0	\N	\N	7866401576
1765117872-1	Ibrahima G. Coulibaly	db/changelog/2025_12_07_1765117872_delete_default_roles.xml	2026-01-08 10:00:28.328639	687	EXECUTED	9:989041bee16de14c11166b604edefd44	addColumn tableName=own_user; sql; sql		\N	4.22.0	\N	\N	7866401576
update-role-permissions-fk-cascade	Ibrahima G. Coulibaly	db/changelog/2025_12_07_1765117872_delete_default_roles.xml	2026-01-08 10:00:28.380168	688	EXECUTED	9:06b395b0f508418412f16d89accacaad	dropForeignKeyConstraint baseTableName=role_view_other_permissions, constraintName=fk2o0cjn2xwd4jkb5bsukxlnod8; addForeignKeyConstraint baseTableName=role_view_other_permissions, constraintName=fk2o0cjn2xwd4jkb5bsukxlnod8, referencedTableName=role...		\N	4.22.0	\N	\N	7866401576
update-user-invitation-role-fk-cascade	Ibrahima G. Coulibaly	db/changelog/2025_12_07_1765117872_delete_default_roles.xml	2026-01-08 10:00:28.406024	689	EXECUTED	9:557b8761bd712729f1df2d1d1274ad92	dropForeignKeyConstraint baseTableName=user_invitation, constraintName=fkf77hi4ixclj9edbkfheps1sv9; addForeignKeyConstraint baseTableName=user_invitation, constraintName=fkf77hi4ixclj9edbkfheps1sv9, referencedTableName=role		\N	4.22.0	\N	\N	7866401576
1765118942092-1	Ibrahima G. Coulibaly	db/changelog/2025_12_07_1765117872_delete_default_roles.xml	2026-01-08 10:00:28.416464	690	EXECUTED	9:3528e49c6e02fc76d86663ef90fee211	sql		\N	4.22.0	\N	\N	7866401576
1765120833958-1	Ibrahima G. Coulibaly	db/changelog/2025_12_07_1765117872_delete_default_roles.xml	2026-01-08 10:00:28.437172	691	EXECUTED	9:6e634e10c0d8945adfde69707d1540e3	dropColumn columnName=role_code, tableName=own_user; dropColumn columnName=role_type, tableName=own_user		\N	4.22.0	\N	\N	7866401576
1765155752-1	Ibrahima G. Coulibaly	db/changelog/2025_12_08_1765155752_reading_value.xml	2026-01-08 10:00:28.504747	692	EXECUTED	9:d7abca772677ce44732483133aa62bd9	modifyDataType columnName=value, tableName=reading		\N	4.22.0	\N	\N	7866401576
2025_12_09_1765200000_add_is_demo_column	gemini	db/changelog/2025_12_09_1765200000_add_is_demo_column.xml	2026-01-08 10:00:28.562891	693	EXECUTED	9:f116b3ab111568440f652c380bd140c2	addColumn tableName=cost_category; addColumn tableName=time_category; addColumn tableName=asset_category; addColumn tableName=work_order_category; addColumn tableName=purchase_order_category; addColumn tableName=part_category; addColumn tableName=...		\N	4.22.0	\N	\N	7866401576
1765247317837-1	Ibrahima G. Coulibaly	db/changelog/2025_12_09_1765200000_add_is_demo_column.xml	2026-01-08 10:00:28.595686	694	EXECUTED	9:6719336cc8737aa60a6d8fc1e5bf6979	addColumn tableName=additional_cost; addColumn tableName=part_quantity; addColumn tableName=labor		\N	4.22.0	\N	\N	7866401576
1765247337897-1	Ibrahima G. Coulibaly	db/changelog/2025_12_09_1765200000_add_is_demo_column.xml	2026-01-08 10:00:28.612214	695	EXECUTED	9:b567ede3baa21abca1d811de7102f4f4	addColumn tableName=meter_category		\N	4.22.0	\N	\N	7866401576
1765247426996-1	Ibrahima G. Coulibaly	db/changelog/2025_12_09_1765200000_add_is_demo_column.xml	2026-01-08 10:00:28.632438	696	EXECUTED	9:e65dbfec32c71b0d547927e7f9bf8e51	addColumn tableName=work_order_aud		\N	4.22.0	\N	\N	7866401576
\.


--
-- Data for Name: databasechangeloglock; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.databasechangeloglock (id, locked, lockgranted, lockedby) FROM stdin;
1	f	\N	\N
\.


--
-- Data for Name: deprecation; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.deprecation (id, created_at, updated_at, created_by, updated_by, current_value, purchase_date, purchase_price, rate, residual_value, usefullife, company_id) FROM stdin;
\.


--
-- Data for Name: field_configuration; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.field_configuration (id, field_name, field_type, work_order_configuration_id, work_order_request_configuration_id) FROM stdin;
4	asset	0	\N	3
5	category	0	\N	3
6	team	0	\N	3
7	location	0	\N	3
8	primaryUser	0	\N	3
9	dueDate	0	\N	3
12	asset	0	11	\N
13	signature	0	11	\N
14	completeTasks	0	11	\N
15	completeParts	0	11	\N
16	images	0	11	\N
17	priority	0	11	\N
18	completeFiles	0	11	\N
19	completeTime	0	11	\N
20	completeCost	0	11	\N
21	category	0	11	\N
22	files	0	11	\N
23	assignedTo	0	11	\N
24	purchaseOrder	0	11	\N
25	team	0	11	\N
26	description	0	11	\N
27	primaryUser	0	11	\N
28	location	0	11	\N
29	dueDate	0	11	\N
51	team	0	\N	48
61	images	0	56	\N
65	completeCost	0	56	\N
67	files	0	56	\N
68	assignedTo	0	56	\N
69	purchaseOrder	0	56	\N
70	team	0	56	\N
71	description	1	56	\N
62	priority	1	56	\N
57	asset	1	56	\N
72	primaryUser	1	56	\N
73	location	1	56	\N
74	dueDate	1	56	\N
66	category	1	56	\N
58	signature	1	56	\N
59	completeTasks	1	56	\N
64	completeTime	1	56	\N
60	completeParts	1	56	\N
49	asset	1	\N	48
52	location	1	\N	48
53	primaryUser	1	\N	48
54	dueDate	1	\N	48
50	category	1	\N	48
63	completeFiles	1	56	\N
\.


--
-- Data for Name: file; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.file (id, created_at, updated_at, created_by, updated_by, name, type, path, company_id, task_id, hidden) FROM stdin;
208	2026-02-03 09:47:57.198	2026-02-03 09:47:57.198	86	86	Nirani-Sugars-Unit1.jpg	0	company 46/aafaf59b-1b98-443a-98a7-695e1b5eaebe Nirani-Sugars-Unit1.jpg	46	\N	f
216	2026-02-03 09:49:57.346	2026-02-03 09:49:57.346	86	86	Unit2-Sripriya_Sugars.webp	0	company 46/c604dc5b-5dde-4ca4-b147-9613f150764a Unit2-Sripriya_Sugars.webp	46	\N	f
225	2026-02-03 10:51:46.941	2026-02-03 10:51:46.941	86	86	Glentec-Logo.jpg	0	company 46/b153f491-ead5-4e4e-85d2-e7cf3fdfe492 Glentec-Logo.jpg	46	\N	f
226	2026-02-03 10:52:06.397	2026-02-03 10:52:06.397	86	86	Glentec-Logo.jpg	0	company 46/12991615-baa6-4cbe-a849-21a491fee5ef Glentec-Logo.jpg	46	\N	f
261	2026-02-07 07:43:21.075	2026-02-07 07:43:21.075	86	86	limit-switch-roller_huba3531e57ac176135309d71fbdbac814_37499_1000x1000_resize_q85_box.jpg	0	company 46/2837ced1-399d-41bc-abfa-d81ffd8e9110 limit-switch-roller_huba3531e57ac176135309d71fbdbac814_37499_1000x1000_resize_q85_box.jpg	46	\N	f
262	2026-02-07 07:47:58.564	2026-02-07 07:47:58.564	86	86	limit-switch-Limit-Switch.jpg	0	company 46/91e081dc-4751-47ef-aec1-1e80fcfdf90c limit-switch-Limit-Switch.jpg	46	\N	f
263	2026-02-07 07:49:59.195	2026-02-07 07:49:59.195	86	86	coupling-bolt-1000x1000.webp	0	company 46/e1cab0be-8317-4176-bf8f-97e3b76c551a coupling-bolt-1000x1000.webp	46	\N	f
264	2026-02-07 07:51:27.533	2026-02-07 07:51:27.533	86	86	BrakePads.jpg	0	company 46/7ac25b45-c116-49d4-88ad-6039ef18b55d BrakePads.jpg	46	\N	f
348	2026-02-10 12:59:55.83	2026-02-10 12:59:55.83	95	95	b07f728a-f6d3-4804-940d-dbb932e34c9c.jpeg	0	company 46/018b3e48-8c39-4297-891c-3929f69db495 b07f728a-f6d3-4804-940d-dbb932e34c9c.jpeg	46	\N	f
349	2026-02-10 12:59:55.996	2026-02-10 12:59:55.996	95	95	audio_description.m4a	1	company 46/b5ac3001-db63-4bcc-860a-a408756eff23 audio_description.m4a	46	\N	f
364	2026-02-11 08:10:00.444	2026-02-11 08:10:00.444	86	86	completed.webp	1	company 46/cee1d0d8-57b1-40b3-9d4e-cd19e1b279ae completed.webp	46	\N	f
573	2026-02-11 12:17:30.794	2026-02-11 12:17:30.794	95	95	6db4bf54-16a3-4375-bd1e-f537eff2757d.jpeg	0	company 46/2c654200-3783-46af-9c6a-6aa8ac135024 6db4bf54-16a3-4375-bd1e-f537eff2757d.jpeg	46	565	f
639	2026-02-12 11:02:54.13	2026-02-12 11:02:54.13	95	95	311ea5be-ed53-44a2-9bbe-2f026fd4823d.jpeg	0	company 46/882cd3f9-0e52-4dc8-b451-694bd30af457 311ea5be-ed53-44a2-9bbe-2f026fd4823d.jpeg	46	\N	f
640	2026-02-12 11:04:11.7	2026-02-12 11:04:11.7	86	86	Nirani-Sugars-Unit1.jpg	1	company 46/e1340944-2d85-42a4-af61-00599965309a Nirani-Sugars-Unit1.jpg	46	\N	f
645	2026-02-12 11:07:33.304	2026-02-12 11:07:33.304	95	95	a3368254-3e76-4aab-949c-7d6094291482.jpeg	0	company 46/03da20b2-316e-4a4c-8193-114e4a5f0d4f a3368254-3e76-4aab-949c-7d6094291482.jpeg	46	322	f
648	2026-02-12 11:10:04.386	2026-02-12 11:10:04.386	86	86	completed.webp	1	company 46/92279fcb-0231-44c9-a86d-ac8a2f671ac3 completed.webp	46	\N	f
681	2026-02-12 12:50:22.491	2026-02-12 12:50:22.491	86	86	Nirani-Sugars-Unit1.jpg	1	company 46/9080f44e-289a-40dd-a163-a883a26b5239 Nirani-Sugars-Unit1.jpg	46	\N	f
692	2026-02-13 06:28:34.141	2026-02-13 06:28:34.141	95	95	a89e6cee-fec9-440e-b1ca-42a642ed99e4.jpeg	0	company 46/ed9f80e7-0303-4b88-81f8-eae349af00eb a89e6cee-fec9-440e-b1ca-42a642ed99e4.jpeg	46	658	f
\.


--
-- Data for Name: floor_plan; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.floor_plan (id, area, name, image_id, location_id) FROM stdin;
\.


--
-- Data for Name: general_preferences; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.general_preferences (id, ask_feed_back_onwoclosed, auto_assign_requests, auto_assign_work_orders, business_type, date_format, disable_closed_work_orders_notif, labor_cost_in_total_cost, language, time_zone, wo_update_for_requesters, company_settings_id, currency_id, simplified_work_order, days_before_prev_maint_notification) FROM stdin;
10	t	f	f	7	0	f	t	0	\N	t	2	\N	f	1
55	t	f	f	7	0	f	t	0	\N	t	47	20	f	1
\.


--
-- Data for Name: labor; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.labor (id, created_at, updated_at, created_by, updated_by, duration, hourly_rate, include_to_total_time, logged, started_at, status, company_id, assigned_to_id, time_category_id, work_order_id, is_demo) FROM stdin;
366	2026-02-11 08:13:08.722	2026-02-11 08:13:08.722	86	86	10800	0	t	f	2026-02-11 05:30:00	0	46	86	191	336	f
337	2026-02-10 12:46:46.241	2026-02-11 08:53:56.892	93	86	142674	0	t	t	2026-02-10 12:46:46.239	0	46	93	\N	336	f
365	2026-02-11 08:11:52.125	2026-02-11 08:53:56.894	86	86	13662	0	t	t	2026-02-11 08:11:52.122	0	46	86	\N	336	f
367	2026-02-11 08:16:06.424	2026-02-11 08:53:56.896	95	86	2265	0	t	t	2026-02-11 08:17:03.797	0	46	95	\N	336	f
574	2026-02-11 12:19:30.745	2026-02-11 12:19:30.745	95	95	240	0	t	f	2026-02-11 12:19:00	0	46	\N	\N	556	f
575	2026-02-11 12:21:20.841	2026-02-11 12:21:20.841	95	95	3840	0	t	f	2026-02-11 12:15:00	0	46	\N	\N	556	f
630	2026-02-12 11:00:37.672	2026-02-12 11:00:37.672	95	95	3600	0	t	f	2026-02-12 10:00:00	0	46	\N	\N	556	f
647	2026-02-12 11:08:50.895	2026-02-12 11:08:50.895	95	95	1200	0	t	f	2026-02-12 11:08:00	0	46	\N	\N	272	f
335	2026-02-10 11:17:51.83	2026-02-12 11:12:20.828	86	86	724	0	t	t	2026-02-12 11:10:16.575	0	46	86	\N	272	f
646	2026-02-12 11:08:31.384	2026-02-12 11:12:20.83	95	86	412	0	t	t	2026-02-12 11:08:31.373	0	46	95	\N	272	f
679	2026-02-12 12:48:45.403	2026-02-12 12:48:45.403	95	95	900	0	t	f	2026-02-12 12:41:00	0	46	\N	\N	656	f
680	2026-02-12 12:49:50.357	2026-02-12 12:51:14.093	86	86	125	0	t	t	2026-02-12 12:49:50.355	0	46	86	\N	656	f
495	2026-02-11 12:06:39.087	2026-02-13 06:22:40.029	95	95	152021	0	t	t	2026-02-13 06:22:40.026	1	46	95	\N	361	f
693	2026-02-13 06:29:02.136	2026-02-13 06:29:10.641	95	95	8	0	t	t	2026-02-13 06:29:02.133	0	46	95	\N	656	f
691	2026-02-13 06:19:26.468	2026-02-20 14:36:53.809	86	86	634647	0	t	t	2026-02-13 06:19:26.447	0	46	86	\N	361	f
\.


--
-- Data for Name: location; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.location (id, created_at, updated_at, created_by, updated_by, address, latitude, longitude, name, company_id, image_id, parent_location_id, custom_id, is_demo) FROM stdin;
210	2026-02-03 09:47:57.693	2026-02-03 09:47:57.693	86	86	Kulali Cross, Jamkhandi Road, Mudhol, Bagalkot district, Karnataka	\N	\N	Unit-1 (Mudhol)	46	208	\N	L000001	f
217	2026-02-03 09:49:57.51	2026-02-03 09:49:57.51	86	86	Shri Saipriya Sugars Ltd, Jamkhandi, Karnataka	\N	\N	Unit-2 (Sripriya)	46	216	\N	L000002	f
223	2026-02-03 09:50:28.552	2026-02-03 09:50:28.552	86	86	Mudhol	\N	\N	Line 1	46	\N	210	L000003	f
224	2026-02-03 09:50:44.854	2026-02-03 09:50:44.854	86	86	Mudhol	\N	\N	Line 2	46	\N	210	L000004	f
238	2026-02-06 10:16:01.598	2026-02-06 10:16:01.598	86	86	Mudhol	\N	\N	Storage & Handling (SnH-01)	46	\N	223	L000005	f
239	2026-02-06 10:16:02.11	2026-02-06 10:16:02.11	86	86	Mudhol	\N	\N	Process House (PwH-01)	46	\N	223	L000006	f
240	2026-02-06 10:16:02.121	2026-02-06 10:16:02.121	86	86	Mudhol	\N	\N	Utilities (UT-01)	46	\N	223	L000007	f
241	2026-02-06 10:16:02.129	2026-02-06 10:16:02.129	86	86	Mudhol	\N	\N	Power House (PH-01)	46	\N	223	L000008	f
242	2026-02-06 10:16:02.138	2026-02-06 10:16:02.138	86	86	Mudhol	\N	\N	Sugar House (SH-01)	46	\N	223	L000009	f
243	2026-02-06 10:16:02.145	2026-02-06 10:16:02.145	86	86	Mudhol	\N	\N	Mill House (MH-01)	46	\N	223	L000010	f
244	2026-02-06 10:16:02.155	2026-02-06 10:16:02.155	86	86	Mudhol	\N	\N	Cane Yard (CY-01)	46	\N	223	L000011	f
245	2026-02-06 10:16:02.161	2026-02-06 10:16:02.161	86	86	Mudhol	\N	\N	Boiler House (BH-01)	46	\N	223	L000012	f
246	2026-02-06 10:36:29.745	2026-02-06 10:36:29.745	86	86	Mudhol	\N	\N	Auxiliary Cane Carrier (CC-01)	46	\N	244	L000013	f
247	2026-02-06 10:36:29.851	2026-02-06 10:36:29.851	86	86	Mudhol	\N	\N	Feeder Table (FT-01)	46	\N	244	L000014	f
248	2026-02-06 10:36:29.861	2026-02-06 10:36:29.861	86	86	Mudhol	\N	\N	Fibrizer (FB-01)	46	\N	244	L000015	f
249	2026-02-06 10:36:29.868	2026-02-06 10:36:29.868	86	86	Mudhol	\N	\N	Cane Leveller (CL-01)	46	\N	244	L000016	f
250	2026-02-06 10:36:29.877	2026-02-06 10:36:29.877	86	86	Mudhol	\N	\N	Main Cane Carrier (CC-02)	46	\N	244	L000017	f
251	2026-02-06 10:36:29.882	2026-02-06 10:36:29.882	86	86	Mudhol	\N	\N	Pre Chopper (CH-01)	46	\N	244	L000018	f
252	2026-02-06 10:36:29.887	2026-02-06 10:36:29.887	86	86	Mudhol	\N	\N	Cane Unloader (LU-01)	46	\N	244	L000019	f
\.


--
-- Data for Name: meter; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.meter (id, created_at, updated_at, created_by, updated_by, name, unit, update_frequency, company_id, asset_id, image_id, location_id, meter_category_id, is_demo) FROM stdin;
576	2026-02-12 10:47:19.419	2026-02-12 10:47:19.419	86	86	Temperature	Centigrade	1	46	265	\N	223	185	f
\.


--
-- Data for Name: meter_category; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.meter_category (id, created_at, updated_at, created_by, updated_by, name, company_settings_id, description, is_demo) FROM stdin;
185	2026-02-02 06:04:17.25	2026-02-02 06:04:17.25	86	86	Temperature Meters	47	Thermometers, thermal imaging cameras, etc.	f
186	2026-02-02 06:04:35.166	2026-02-02 06:04:35.166	86	86	Pressure Meters	47	Pressure gauges, manometers, etc.	f
187	2026-02-02 06:04:51.089	2026-02-02 06:04:51.089	86	86	Flow Meters	47	Flowmeters for liquids, gases, or solids.	f
188	2026-02-02 06:06:10.979	2026-02-02 06:06:10.979	86	86	Vibration Meters	47	Vibration analyzers, accelerometers, etc.	f
189	2026-02-02 06:06:27.816	2026-02-02 06:06:27.816	86	86	Electrical Meters	47	Voltmeters, ammeters, power meters, etc.	f
\.


--
-- Data for Name: multi_parts; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.multi_parts (id, created_at, updated_at, created_by, updated_by, name, company_id) FROM stdin;
\.


--
-- Data for Name: notification; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.notification (id, created_at, updated_at, created_by, updated_by, message, notification_type, resource_id, seen, user_id) FROM stdin;
212	2026-02-03 09:47:58.112	2026-02-03 09:47:58.112	\N	\N	Location Unit-1 (Mudhol) has been assigned to you	5	210	f	89
213	2026-02-03 09:47:58.114	2026-02-03 09:47:58.114	\N	\N	Location Unit-1 (Mudhol) has been assigned to you	5	210	f	91
219	2026-02-03 09:49:57.543	2026-02-03 09:49:57.543	\N	\N	Location Unit-2 (Sripriya) has been assigned to you	5	217	f	89
220	2026-02-03 09:49:57.545	2026-02-03 09:49:57.545	\N	\N	Location Unit-2 (Sripriya) has been assigned to you	5	217	f	91
218	2026-02-03 09:49:57.542	2026-02-06 10:48:58.301	\N	86	Location Unit-2 (Sripriya) has been assigned to you	5	217	t	86
211	2026-02-03 09:47:58.103	2026-02-03 09:47:58.103	\N	\N	Location Unit-1 (Mudhol) has been assigned to you	5	210	t	86
214	2026-02-03 09:47:58.115	2026-02-03 09:47:58.115	\N	\N	Location Unit-1 (Mudhol) has been assigned to you	5	210	t	93
221	2026-02-03 09:49:57.546	2026-02-03 09:49:57.546	\N	\N	Location Unit-2 (Sripriya) has been assigned to you	5	217	t	93
273	2026-02-10 09:41:08.278	2026-02-10 09:41:08.278	\N	\N	Work order PM for Cane Unloader has been assigned to you	2	272	f	91
274	2026-02-10 09:41:08.297	2026-02-10 09:41:08.297	\N	\N	Work order PM for Cane Unloader has been assigned to you	2	272	f	93
351	2026-02-10 12:59:56.144	2026-02-10 12:59:56.144	\N	\N	A new Work Order has been requested	7	350	f	76
352	2026-02-10 12:59:56.145	2026-02-10 12:59:56.145	\N	\N	A new Work Order has been requested	7	350	f	80
353	2026-02-10 12:59:56.146	2026-02-10 12:59:56.146	\N	\N	A new Work Order has been requested	7	350	f	91
215	2026-02-03 09:47:58.117	2026-02-03 09:47:58.117	\N	\N	Location Unit-1 (Mudhol) has been assigned to you	5	210	t	95
222	2026-02-03 09:49:57.546	2026-02-03 09:49:57.546	\N	\N	Location Unit-2 (Sripriya) has been assigned to you	5	217	t	95
338	2026-02-10 12:49:11.76	2026-02-10 12:49:11.76	\N	\N	Work order PM for Cane Unloader Shift - II has been assigned to you	2	336	t	95
354	2026-02-10 12:59:56.149	2026-02-11 08:07:30.621	\N	86	A new Work Order has been requested	7	350	t	86
362	2026-02-11 08:07:59.155	2026-02-11 08:07:59.155	\N	\N	Work order Urgent electrical issue in Cane Unloader has been assigned to you	2	361	f	93
368	2026-02-11 08:53:56.92	2026-02-11 08:53:56.92	\N	\N	The work order "PM for Cane Unloader Shift - II" has been completed by Amit Kanshide	2	336	f	76
369	2026-02-11 08:53:56.921	2026-02-11 08:53:56.921	\N	\N	The work order "PM for Cane Unloader Shift - II" has been completed by Amit Kanshide	2	336	f	80
370	2026-02-11 08:53:56.922	2026-02-11 08:53:56.922	\N	\N	The work order "PM for Cane Unloader Shift - II" has been completed by Amit Kanshide	2	336	f	91
363	2026-02-11 08:07:59.167	2026-02-11 12:06:28.906	\N	95	The work request "Urgent electrical issue in Cane Unloader" has been approved	2	361	t	95
494	2026-02-11 12:06:37.229	2026-02-11 12:06:37.229	\N	\N	The Work Order you requested, Urgent electrical issue in Cane Unloader, is now In Progress	2	361	t	95
371	2026-02-11 08:53:56.923	2026-02-11 12:12:23.933	\N	86	The work order "PM for Cane Unloader Shift - II" has been completed by Amit Kanshide	2	336	t	86
641	2026-02-12 11:04:29.103	2026-02-12 11:04:29.103	\N	\N	The work order "Cane Unloader Daily Inspection" has been completed by Amit Kanshide	2	556	f	76
642	2026-02-12 11:04:29.125	2026-02-12 11:04:29.125	\N	\N	The work order "Cane Unloader Daily Inspection" has been completed by Amit Kanshide	2	556	f	80
644	2026-02-12 11:04:29.136	2026-02-12 11:04:29.136	\N	\N	The work order "Cane Unloader Daily Inspection" has been completed by Amit Kanshide	2	556	f	91
643	2026-02-12 11:04:29.126	2026-02-12 11:05:27.769	\N	86	The work order "Cane Unloader Daily Inspection" has been completed by Amit Kanshide	2	556	t	86
558	2026-02-11 12:15:13.049	2026-02-12 11:05:53.47	\N	95	Work order Cane Unloader Daily Inspection has been assigned to you	2	556	t	95
649	2026-02-12 11:12:20.845	2026-02-12 11:12:20.845	\N	\N	The work order "PM for Cane Unloader Shift - I" has been completed by Amit Kanshide	2	272	f	76
650	2026-02-12 11:12:20.846	2026-02-12 11:12:20.846	\N	\N	The work order "PM for Cane Unloader Shift - I" has been completed by Amit Kanshide	2	272	f	80
652	2026-02-12 11:12:20.847	2026-02-12 11:12:20.847	\N	\N	The work order "PM for Cane Unloader Shift - I" has been completed by Amit Kanshide	2	272	f	91
651	2026-02-12 11:12:20.846	2026-02-12 11:12:20.846	\N	\N	The work order "PM for Cane Unloader Shift - I" has been completed by Amit Kanshide	2	272	t	86
657	2026-02-12 12:15:13.291	2026-02-12 12:44:27.655	\N	95	Work order Cane Unloader Daily Inspection has been assigned to you	2	656	t	95
684	2026-02-12 12:51:14.107	2026-02-12 12:51:14.107	\N	\N	The work order "Cane Unloader Daily Inspection" has been completed by Amit Kanshide	2	656	f	76
685	2026-02-12 12:51:14.108	2026-02-12 12:51:14.108	\N	\N	The work order "Cane Unloader Daily Inspection" has been completed by Amit Kanshide	2	656	f	80
687	2026-02-12 12:51:14.11	2026-02-12 12:51:14.11	\N	\N	The work order "Cane Unloader Daily Inspection" has been completed by Amit Kanshide	2	656	f	91
686	2026-02-12 12:51:14.11	2026-02-12 12:51:14.11	\N	\N	The work order "Cane Unloader Daily Inspection" has been completed by Amit Kanshide	2	656	t	86
695	2026-02-13 12:15:13.355	2026-02-13 12:15:13.355	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	694	t	95
713	2026-02-14 12:15:13.127	2026-02-14 12:15:13.127	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	711	t	95
729	2026-02-15 12:15:13.377	2026-02-15 12:15:13.377	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	728	t	95
746	2026-02-16 12:15:13.179	2026-02-16 12:15:13.179	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	745	t	95
763	2026-02-17 12:15:13.112	2026-02-17 12:15:13.112	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	762	t	95
780	2026-02-19 12:15:13.6	2026-02-19 12:15:13.6	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	779	t	95
797	2026-02-20 12:15:13.11	2026-02-20 12:15:13.11	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	796	t	95
814	2026-02-23 12:15:13.768	2026-02-23 12:15:13.768	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	813	f	95
831	2026-02-24 12:15:13.133	2026-02-24 12:15:13.133	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	830	f	95
848	2026-02-25 12:15:13.106	2026-02-25 12:15:13.106	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	847	f	95
865	2026-02-26 12:15:13.117	2026-02-26 12:15:13.117	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	864	f	95
882	2026-02-27 12:15:13.1	2026-02-27 12:15:13.1	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	881	f	95
899	2026-02-28 12:15:13.106	2026-02-28 12:15:13.106	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	898	f	95
916	2026-03-01 12:15:13.105	2026-03-01 12:15:13.105	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	915	f	95
933	2026-03-02 12:15:13.099	2026-03-02 12:15:13.099	\N	\N	Work order Cane Unloader Daily Inspection has been assigned to you	2	932	f	95
\.


--
-- Data for Name: own_user; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.own_user (id, created_at, updated_at, created_by, updated_by, email, enabled, first_name, job_title, last_name, owns_company, password, phone, rate, username, company_id, image_id, location_id, role_id, user_settings_id, enabled_in_subscription, last_login, created_via_sso, sso_provider, sso_provider_id, gclid, utm_source, utm_medium, utm_campaign, utm_term, utm_content, fbclid, referrer) FROM stdin;
33	2026-01-08 10:00:43.159	2026-01-08 10:00:43.159	\N	\N	superadmin@test.com	t	Super	\N	Admin	f	$2a$12$sB/Z/h.ES7x5OCaFutxqeeQOv1WGwfxhREwnFJ2AllKklnfUnNq1O		0	WXS996ZX	1	\N	\N	31	34	t	\N	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
76	2026-01-08 10:04:08.458	2026-01-08 10:04:08.458	\N	\N	admin@glentec.com	t	Admin	\N	admin	t	$2a$12$N/7dfzzTImSQrPfntgZEC.CV3oIBL/DynbTQlIo.dqc89cYK3b5Sy	+3769999999999	0	7RIIZB4L	46	\N	\N	39	77	t	\N	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
80	2026-01-08 11:32:15.205	2026-01-08 11:32:15.205	\N	\N	test@glentec.com	t	test	\N	t	f	$2a$12$wTlIE4uora56m4h8u8dx8.MFbjyDmNPEzOCdc5X7A/dtvXchnEZpC	+1-2649986723638	0	335X9TUF	46	\N	\N	79	81	t	\N	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
89	2026-01-29 11:04:19.032	2026-02-02 10:42:05.155	\N	86	maintenance_mgr@glentec-digital.com	t	Maintenance	\N	Mgr	f	$2a$12$n4Ljer/36kSXIg2dbtZ2Tuyul4Kmm5UVvW7TFpdxlU6/TQaDFIyqK		0	VICWM7TC	46	\N	\N	88	90	t	\N	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
91	2026-02-01 07:18:01.878	2026-02-10 05:39:01.716	\N	86	maint_supervisor@glentec-digital.com	t	Maintenance	\N	Supervisor	f	$2a$12$8rnb9b1UGwudERPjnv2nZOh71io3wi2zfZjsHRM5KZVcwCMsMSPRu		0	FWBOS6QJ	46	\N	\N	83	92	t	2026-02-10 05:39:01.712	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
86	2026-01-12 09:50:06.425	2026-03-03 07:35:47.853	\N	\N	amit.kanshide@glentec-digital.com	t	Amit	\N	Kanshide	f	$2a$12$K5KLcGiIxYybSIBf9zxE4eVaJOPO7niYhw5k2gzUfIIoWuT6ssQV6	+919845512731	0	ZM9SURZ0	46	\N	\N	82	87	t	2026-03-03 07:35:47.588	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
93	2026-02-01 07:20:04.386	2026-03-04 04:08:33.288	\N	86	technician@glentec-digital.com	t	Technician	\N	GD	f	$2a$12$KKXVunxHmcvvlowrCRQZNe36OF.rr1TKe.dIIYzjjYnr431ruU5f6		0	RE7AIQKS	46	\N	\N	84	94	t	2026-03-04 04:08:33.284	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
95	2026-02-01 07:29:21.202	2026-03-04 04:47:10.497	\N	86	operator@glentec-digital.com	t	Operator	\N	GD	f	$2a$12$42BKFJE1t3eyGfmOk3HcBeV7QnaAhbUtLYCC7hk/iJ/NfBQs2qOI6		0	TXODL8C0	46	\N	\N	85	96	t	2026-03-04 04:47:10.494	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
\.


--
-- Data for Name: own_user_preventive_maintenances; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.own_user_preventive_maintenances (own_user_id, preventive_maintenances_id) FROM stdin;
\.


--
-- Data for Name: own_user_work_orders; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.own_user_work_orders (own_user_id, work_orders_id) FROM stdin;
\.


--
-- Data for Name: part; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.part (id, created_at, updated_at, created_by, updated_by, additional_infos, area, barcode, category_id, cost, description, min_quantity, name, non_stock, quantity, company_id, image_id, unit, is_demo) FROM stdin;
257	2026-02-07 07:40:13.172	2026-02-10 12:54:24.788	86	95	see datasheet	Shelf 1, Bin B	71108328	\N	50	\N	1	Gear oil	f	1.5	46	\N	\N	f
258	2026-02-07 07:40:13.207	2026-02-11 08:04:50.132	86	95	see datasheet	Shelf 1, Bin C	80388303.9	\N	100	\N	25	Bearings	f	29	46	\N	\N	f
255	2026-02-07 07:40:12.938	2026-02-12 11:01:15.137	86	95	see datasheet	Ground Floor, Section C	82168288	\N	5	\N	3	Brake pads	f	2	46	264	\N	f
254	2026-02-07 07:40:12.913	2026-02-12 11:01:15.238	86	95	see datasheet	Shelf 1, Bin C	77061229	\N	200	\N	10	Hydraulic seals kit	f	15	46	\N	\N	f
259	2026-02-07 07:40:13.231	2026-02-12 11:01:15.298	86	95	see datasheet	Ground Floor, Section C	89668279.8	\N	100	\N	50	Coupling bolts	f	98	46	263	\N	f
260	2026-02-07 07:40:13.24	2026-02-12 11:01:15.328	86	95	see datasheet	Shelf 1, Bin C	98948255.7	\N	50	\N	25	Limit switches	f	78	46	262	\N	f
256	2026-02-07 07:40:12.954	2026-02-12 12:50:57.089	86	86	see datasheet	Shelf 1, Bin C	30817468	\N	200	\N	9	Wire rope sling	f	9	46	\N	\N	f
253	2026-02-07 07:40:12.638	2026-02-13 06:18:37.838	86	86	see datasheet	Shelf 1, Bin B	1586568	\N	20	\N	19	Hydraulic oil	f	10	46	\N	\N	f
\.


--
-- Data for Name: part_category; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.part_category (id, created_at, updated_at, created_by, updated_by, name, company_settings_id, description, is_demo) FROM stdin;
196	2026-02-02 10:12:07.615	2026-02-02 10:12:07.615	86	86	Mechanical Spares	47	Bearings, gearboxes, shafts, couplings, fasteners	f
197	2026-02-02 10:12:22.647	2026-02-02 10:12:22.647	86	86	Electrical Spares	47	Motors, MCC, VFDs, cables, switches	f
198	2026-02-02 10:12:35.765	2026-02-02 10:12:35.765	86	86	Instrumentation & Automation	47	Sensors, PLC, transmitters, control valves	f
199	2026-02-02 10:12:49.894	2026-02-02 10:12:49.894	86	86	Hydraulic Spares	47	Pumps, cylinders, hoses, valves	f
200	2026-02-02 10:13:05.287	2026-02-02 10:13:05.287	86	86	Pneumatic Spares	47	Cylinders, solenoids, FRL units	f
201	2026-02-02 10:13:19.903	2026-02-02 10:13:19.903	86	86	Boiler & Power Plant	47	Boiler tubes, fans, safety valves, turbine parts	f
202	2026-02-02 10:13:33.837	2026-02-02 10:13:33.837	86	86	Mill Spares	47	Rollers, scrapers, trash plates, top caps	f
203	2026-02-02 10:13:49.305	2026-02-02 10:13:49.305	86	86	Centrifugal Spares	47	Basket, brake, motor related spares	f
204	2026-02-02 10:14:02.476	2026-02-02 10:14:02.476	86	86	Consumables	47	Oil, grease, chemicals, welding rods	f
205	2026-02-02 10:14:15.545	2026-02-02 10:14:15.545	86	86	Safety & PPE	47	Helmets, gloves, extinguishers	f
206	2026-02-02 10:14:29.017	2026-02-02 10:14:29.017	86	86	Fabrication Items	47	MS plates, pipes, rubber sheets	f
207	2026-02-02 10:14:41.832	2026-02-02 10:14:41.832	86	86	Chemicals & Process	47	Lime, sulphur, clarifier parts	f
\.


--
-- Data for Name: part_consumption; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.part_consumption (id, created_at, updated_at, created_by, updated_by, quantity, company_id, part_id, work_order_id) FROM stdin;
339	2026-02-10 12:54:24.636	2026-02-10 12:54:24.636	95	95	1	46	253	272
341	2026-02-10 12:54:24.736	2026-02-10 12:54:24.736	95	95	1	46	254	272
343	2026-02-10 12:54:24.761	2026-02-10 12:54:24.761	95	95	1	46	256	272
345	2026-02-10 12:54:24.786	2026-02-10 12:54:24.786	95	95	1	46	257	272
347	2026-02-10 12:54:53.823	2026-02-10 12:54:53.823	95	95	4	46	253	272
355	2026-02-11 08:04:50.129	2026-02-11 08:04:50.129	95	95	1	46	258	336
357	2026-02-11 08:04:50.185	2026-02-11 08:04:50.185	95	95	1	46	260	336
359	2026-02-11 08:04:50.208	2026-02-11 08:04:50.208	95	95	1	46	259	336
631	2026-02-12 11:01:15.128	2026-02-12 11:01:15.128	95	95	1	46	255	556
633	2026-02-12 11:01:15.234	2026-02-12 11:01:15.234	95	95	1	46	254	556
635	2026-02-12 11:01:15.293	2026-02-12 11:01:15.293	95	95	1	46	259	556
637	2026-02-12 11:01:15.325	2026-02-12 11:01:15.325	95	95	1	46	260	556
682	2026-02-12 12:50:57.078	2026-02-12 12:50:57.078	86	86	1	46	256	656
688	2026-02-13 06:18:27.249	2026-02-13 06:18:27.249	86	86	1	46	253	361
690	2026-02-13 06:18:37.834	2026-02-13 06:18:37.834	86	86	4	46	253	361
\.


--
-- Data for Name: part_preventive_maintenances; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.part_preventive_maintenances (part_id, preventive_maintenances_id) FROM stdin;
\.


--
-- Data for Name: part_quantity; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.part_quantity (id, created_at, updated_at, created_by, updated_by, quantity, company_id, part_id, purchase_order_id, work_order_id, is_demo) FROM stdin;
342	2026-02-10 12:54:24.752	2026-02-10 12:54:24.752	95	95	1	46	254	\N	272	f
344	2026-02-10 12:54:24.777	2026-02-10 12:54:24.777	95	95	1	46	256	\N	272	f
346	2026-02-10 12:54:24.802	2026-02-10 12:54:24.802	95	95	1	46	257	\N	272	f
340	2026-02-10 12:54:24.711	2026-02-10 12:54:53.895	95	95	5	46	253	\N	272	f
356	2026-02-11 08:04:50.174	2026-02-11 08:04:50.174	95	95	1	46	258	\N	336	f
358	2026-02-11 08:04:50.199	2026-02-11 08:04:50.199	95	95	1	46	260	\N	336	f
360	2026-02-11 08:04:50.224	2026-02-11 08:04:50.224	95	95	1	46	259	\N	336	f
632	2026-02-12 11:01:15.199	2026-02-12 11:01:15.199	95	95	1	46	255	\N	556	f
634	2026-02-12 11:01:15.263	2026-02-12 11:01:15.263	95	95	1	46	254	\N	556	f
636	2026-02-12 11:01:15.31	2026-02-12 11:01:15.31	95	95	1	46	259	\N	556	f
638	2026-02-12 11:01:15.341	2026-02-12 11:01:15.341	95	95	1	46	260	\N	556	f
683	2026-02-12 12:50:57.142	2026-02-12 12:50:57.142	86	86	1	46	256	\N	656	f
689	2026-02-13 06:18:27.385	2026-02-13 06:18:37.879	86	86	5	46	253	\N	361	f
\.


--
-- Data for Name: preventive_maintenance; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.preventive_maintenance (id, created_at, updated_at, created_by, updated_by, description, due_date, estimated_duration, priority, required_signature, title, name, company_id, asset_id, category_id, image_id, location_id, primary_user_id, team_id, schedule_id, estimated_start_date, custom_id, is_demo) FROM stdin;
372	2026-02-11 10:50:09.474	2026-02-11 11:54:00.388	86	86	Cane Unloader Daily Inspection	\N	3	3	f	Cane Unloader Daily Inspection	Inspection	46	265	165	\N	223	95	229	373	2026-02-10 23:30:04	PM000001	f
\.


--
-- Data for Name: preventive_maintenance_assigned_to; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.preventive_maintenance_assigned_to (preventive_maintenance_id, assigned_to_id) FROM stdin;
\.


--
-- Data for Name: preventive_maintenance_customers; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.preventive_maintenance_customers (preventive_maintenance_id, customers_id) FROM stdin;
\.


--
-- Data for Name: preventive_maintenance_files; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.preventive_maintenance_files (preventive_maintenance_id, files_id) FROM stdin;
\.


--
-- Data for Name: purchase_order; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.purchase_order (id, created_at, updated_at, created_by, updated_by, additional_info_date, additional_info_notes, additional_info_requisitioned_name, additional_info_shipping_order_category, additional_info_term, name, shipping_additional_detail, shipping_address, shipping_city, shipping_company_name, shipping_due_date, shipping_fax, shipping_phone, shipping_ship_to_name, shipping_state, shipping_zip_code, status, company_id, category_id, vendor_id, is_demo) FROM stdin;
\.


--
-- Data for Name: purchase_order_category; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.purchase_order_category (id, created_at, updated_at, created_by, updated_by, name, company_settings_id, description, is_demo) FROM stdin;
\.


--
-- Data for Name: push_notification_token; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.push_notification_token (id, token, user_id) FROM stdin;
\.


--
-- Data for Name: reading; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.reading (id, created_at, updated_at, created_by, updated_by, value, meter_id) FROM stdin;
\.


--
-- Data for Name: relation; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.relation (id, created_at, updated_at, created_by, updated_by, relation_type, company_id, child_id, parent_id) FROM stdin;
\.


--
-- Data for Name: request; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.request (id, created_at, updated_at, created_by, updated_by, description, due_date, estimated_duration, priority, required_signature, title, cancelled, company_id, asset_id, category_id, image_id, location_id, primary_user_id, team_id, work_order_id, cancellation_reason, estimated_start_date, audio_description_id, custom_id, is_demo) FROM stdin;
350	2026-02-10 12:59:56.121	2026-02-11 08:07:59.242	95	86	Urgent electrical issue in Cane Unloader	2026-02-11 18:57:00	0	3	f	Urgent electrical issue in Cane Unloader	f	46	266	166	348	223	93	227	361	\N	\N	349	R000001	f
\.


--
-- Data for Name: request_assigned_to; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.request_assigned_to (request_id, assigned_to_id) FROM stdin;
\.


--
-- Data for Name: request_customers; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.request_customers (request_id, customers_id) FROM stdin;
\.


--
-- Data for Name: request_files; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.request_files (request_id, files_id) FROM stdin;
\.


--
-- Data for Name: revinfo; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.revinfo (rev, revtstmp, user_id) FROM stdin;
1	1770716468307	86
2	1770722271787	86
3	1770722978239	86
4	1770727286139	86
5	1770727606222	93
6	1770727751762	86
7	1770797279408	86
8	1770797851023	95
9	1770800036938	86
10	1770811597238	95
11	1770812113100	\N
12	1770812175362	95
13	1770812433503	95
14	1770894175760	95
15	1770894269129	86
16	1770894740865	86
17	1770898513415	\N
18	1770900590310	86
19	1770900674129	86
20	1770964142092	95
21	1770984913536	\N
22	1771071313216	\N
23	1771157713507	\N
24	1771244113295	\N
25	1771330513167	\N
26	1771503313912	\N
27	1771589713199	\N
28	1771848914026	\N
29	1771935313209	\N
30	1772021713190	\N
31	1772108113211	\N
32	1772194513164	\N
33	1772280913168	\N
34	1772367313178	\N
35	1772453713171	\N
\.


--
-- Data for Name: role; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.role (id, code, description, external_id, name, paid, role_type, company_settings_id) FROM stdin;
31	0	\N	\N	SuperAdministratorGrash@p;l	f	0	2
39	0	\N	\N	Administrator	t	1	\N
40	1	\N	\N	Limited Administrator	t	1	\N
41	2	\N	\N	Technician	t	1	\N
42	3	\N	\N	Limited Technician	t	1	\N
43	4	\N	\N	View Only	f	1	\N
44	5	\N	\N	Requester	f	1	\N
79	6			testRole	t	1	47
83	6			Limited Admin GD	t	1	47
82	6	This role has complete access		Admin GD	t	1	47
84	6			Technician GD	t	1	47
85	6			Limited Technician GD	t	1	47
88	6	Approves Work Orders		Maintenance Manager	t	1	47
\.


--
-- Data for Name: role_create_permissions; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.role_create_permissions (role_id, create_permissions) FROM stdin;
39	0
39	11
39	3
39	1
39	4
39	7
39	9
39	5
39	8
39	6
39	10
39	13
39	14
39	2
39	12
40	11
40	3
40	1
40	4
40	7
40	9
40	5
40	8
40	6
40	10
40	14
40	2
40	12
41	5
41	11
41	3
41	10
42	10
44	13
44	10
79	10
79	0
79	1
79	11
79	14
79	3
79	12
79	4
79	8
79	2
79	6
79	7
79	9
79	5
79	13
82	10
82	0
82	1
82	11
82	14
82	3
82	12
82	4
82	8
82	2
82	6
82	7
82	9
82	5
82	13
83	10
83	1
83	11
83	14
83	3
83	12
83	4
83	8
83	2
83	6
83	7
83	9
83	5
83	13
84	10
84	11
84	14
84	3
84	12
84	4
84	8
84	2
84	6
84	7
84	9
84	5
84	13
85	10
85	11
85	14
85	3
85	12
85	4
85	8
85	2
85	6
85	7
85	9
85	5
85	13
88	10
88	11
88	14
88	3
88	12
88	4
88	8
88	2
88	6
88	7
88	9
88	5
88	13
\.


--
-- Data for Name: role_delete_other_permissions; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.role_delete_other_permissions (role_id, delete_other_permissions) FROM stdin;
39	0
39	11
39	3
39	1
39	4
39	7
39	9
39	5
39	8
39	6
39	10
39	13
39	14
39	2
39	12
79	2
79	14
79	12
79	3
79	13
82	10
82	1
82	0
82	11
82	14
82	12
82	3
82	4
82	8
82	2
82	6
82	7
82	9
82	5
82	13
83	2
83	14
83	12
83	13
84	2
84	14
84	12
84	13
85	2
85	14
85	12
85	13
88	2
88	14
88	12
88	3
88	13
\.


--
-- Data for Name: role_edit_other_permissions; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.role_edit_other_permissions (role_id, edit_other_permissions) FROM stdin;
39	0
39	11
39	3
39	1
39	4
39	7
39	9
39	5
39	8
39	6
39	10
39	13
39	14
39	2
39	12
40	11
40	3
40	1
40	4
40	7
40	9
40	5
40	8
40	6
40	10
40	13
40	14
40	2
40	12
79	10
79	0
79	1
79	11
79	14
79	3
79	12
79	4
79	8
79	2
79	6
79	7
79	9
79	5
79	13
82	10
82	0
82	1
82	11
82	14
82	3
82	12
82	4
82	8
82	2
82	6
82	7
82	9
82	5
82	13
83	10
83	1
83	11
83	14
83	3
83	12
83	4
83	8
83	2
83	6
83	7
83	9
83	5
83	13
84	10
84	11
84	14
84	3
84	12
84	4
84	8
84	2
84	6
84	7
84	9
84	5
84	13
85	10
85	11
85	14
85	3
85	12
85	4
85	8
85	2
85	6
85	7
85	9
85	5
85	13
88	10
88	11
88	14
88	3
88	12
88	4
88	8
88	2
88	6
88	7
88	9
88	5
88	13
\.


--
-- Data for Name: role_view_other_permissions; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.role_view_other_permissions (role_id, view_other_permissions) FROM stdin;
39	0
39	11
39	3
39	1
39	4
39	7
39	9
39	5
39	8
39	6
39	10
39	13
39	14
39	2
39	12
40	0
40	11
40	3
40	1
40	4
40	7
40	9
40	5
40	8
40	6
40	10
40	13
40	14
40	2
40	12
41	5
41	11
41	3
41	6
42	5
42	11
42	6
43	0
43	11
43	3
43	1
43	4
43	7
43	9
43	5
43	8
43	6
43	10
43	13
43	14
43	2
43	12
79	10
79	0
79	1
79	11
79	14
79	3
79	12
79	4
79	8
79	2
79	6
79	7
79	9
79	5
79	13
82	10
82	0
82	1
82	11
82	14
82	3
82	12
82	4
82	8
82	2
82	6
82	7
82	9
82	5
82	13
83	10
83	0
83	1
83	11
83	14
83	3
83	12
83	4
83	8
83	2
83	6
83	7
83	9
83	5
83	13
84	10
84	0
84	1
84	11
84	14
84	3
84	12
84	4
84	8
84	2
84	6
84	7
84	9
84	5
84	13
85	10
85	0
85	1
85	11
85	14
85	3
85	12
85	4
85	8
85	2
85	6
85	7
85	9
85	5
85	13
88	10
88	0
88	1
88	11
88	14
88	3
88	12
88	4
88	8
88	2
88	6
88	7
88	9
88	5
88	13
\.


--
-- Data for Name: role_view_permissions; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.role_view_permissions (role_id, view_permissions) FROM stdin;
39	0
39	11
39	3
39	1
39	4
39	7
39	9
39	5
39	8
39	6
39	10
39	13
39	14
39	2
39	12
40	0
40	11
40	3
40	1
40	4
40	7
40	9
40	5
40	8
40	6
40	10
40	13
40	14
40	2
41	5
41	11
41	8
41	3
41	1
41	4
42	5
42	11
42	8
42	3
42	1
42	6
42	4
43	0
43	11
43	3
43	1
43	4
43	7
43	9
43	5
43	8
43	6
43	10
43	13
43	14
43	2
44	1
44	13
79	10
79	0
79	1
79	11
79	14
79	3
79	12
79	4
79	8
79	2
79	6
79	7
79	9
79	5
79	13
82	10
82	0
82	1
82	11
82	14
82	3
82	12
82	4
82	8
82	2
82	6
82	7
82	9
82	5
82	13
83	10
83	0
83	1
83	11
83	14
83	3
83	12
83	4
83	8
83	2
83	6
83	7
83	9
83	5
83	13
84	10
84	0
84	1
84	11
84	14
84	3
84	4
84	8
84	2
84	6
84	7
84	9
84	5
84	13
85	10
85	0
85	1
85	11
85	14
85	3
85	4
85	8
85	2
85	6
85	7
85	9
85	5
85	13
88	10
88	0
88	1
88	11
88	14
88	3
88	4
88	8
88	2
88	6
88	7
88	9
88	5
88	13
\.


--
-- Data for Name: schedule; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.schedule (id, created_at, updated_at, created_by, updated_by, disabled, ends_on, frequency, starts_on, preventive_maintenance_id, due_date_delay, recurrence_type, recurrence_based_on, is_demo) FROM stdin;
373	2026-02-11 10:50:09.487	2026-03-03 09:36:18.775	86	95	t	\N	1	2026-02-11 12:15:13	372	30	DAILY	SCHEDULED_DATE	f
\.


--
-- Data for Name: schedule_days_of_week; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.schedule_days_of_week (schedule_id, days_of_week) FROM stdin;
\.


--
-- Data for Name: subscription; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.subscription (id, created_at, updated_at, created_by, updated_by, activated, cancelled, ends_on, fast_spring_id, monthly, starts_on, users_count, subscription_plan_id, downgrade_needed, upgrade_needed) FROM stdin;
45	2026-01-08 10:04:08.406	2026-01-08 10:04:08.406	\N	\N	f	f	\N	\N	f	2026-01-08 10:04:08.394	100	38	f	f
\.


--
-- Data for Name: subscription_change_request; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.subscription_change_request (id, created_at, updated_at, created_by, updated_by, code, monthly, company_id, users_count) FROM stdin;
\.


--
-- Data for Name: subscription_plan; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.subscription_plan (id, code, monthly_cost_per_user, name, yearly_cost_per_user) FROM stdin;
35	FREE	0	Free	0
36	STARTER	10	Starter	100
37	PROFESSIONAL	15	Professional	150
38	BUSINESS	80	Business	800
\.


--
-- Data for Name: subscription_plan_features; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.subscription_plan_features (subscription_plan_id, features) FROM stdin;
36	4
36	2
36	1
36	7
36	6
36	0
37	4
37	2
37	5
37	1
37	7
37	6
37	15
37	0
37	10
37	8
38	3
38	11
38	4
38	2
38	14
38	1
38	12
38	9
38	0
38	8
38	10
38	13
38	5
38	7
38	6
38	15
\.


--
-- Data for Name: super_account_relation; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.super_account_relation (id, super_user_id, child_user_id) FROM stdin;
\.


--
-- Data for Name: t_asset_customer_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_asset_customer_associations (id_customer, id_asset) FROM stdin;
\.


--
-- Data for Name: t_asset_file_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_asset_file_associations (id_asset, id_file) FROM stdin;
\.


--
-- Data for Name: t_asset_part_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_asset_part_associations (id_part, id_asset) FROM stdin;
\.


--
-- Data for Name: t_asset_team_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_asset_team_associations (id_asset, id_team) FROM stdin;
\.


--
-- Data for Name: t_asset_user_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_asset_user_associations (id_user, id_asset) FROM stdin;
\.


--
-- Data for Name: t_asset_vendor_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_asset_vendor_associations (id_vendor, id_asset) FROM stdin;
\.


--
-- Data for Name: t_location_customer_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_location_customer_associations (id_location, id_customer) FROM stdin;
\.


--
-- Data for Name: t_location_file_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_location_file_associations (id_location, id_file) FROM stdin;
\.


--
-- Data for Name: t_location_team_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_location_team_associations (id_location, id_team) FROM stdin;
\.


--
-- Data for Name: t_location_user_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_location_user_associations (id_location, id_user) FROM stdin;
210	95
210	93
210	89
210	91
210	86
217	86
217	95
217	93
217	89
217	91
\.


--
-- Data for Name: t_location_vendor_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_location_vendor_associations (id_location, id_vendor) FROM stdin;
\.


--
-- Data for Name: t_meter_user_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_meter_user_associations (id_meter, id_user) FROM stdin;
\.


--
-- Data for Name: t_multi_parts_part_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_multi_parts_part_associations (id_part, id_multi_parts) FROM stdin;
\.


--
-- Data for Name: t_part_customer_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_part_customer_associations (id_part, id_customer) FROM stdin;
\.


--
-- Data for Name: t_part_file_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_part_file_associations (id_part, id_file) FROM stdin;
\.


--
-- Data for Name: t_part_team_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_part_team_associations (id_part, id_team) FROM stdin;
\.


--
-- Data for Name: t_part_user_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_part_user_associations (id_part, id_user) FROM stdin;
\.


--
-- Data for Name: t_part_vendor_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_part_vendor_associations (id_part, id_vendor) FROM stdin;
\.


--
-- Data for Name: t_request_file_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_request_file_associations (id_file, id_request) FROM stdin;
\.


--
-- Data for Name: t_team_user_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_team_user_associations (id_user, id_team) FROM stdin;
\.


--
-- Data for Name: t_work_order_file_associations; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.t_work_order_file_associations (id_file, id_work_order) FROM stdin;
\.


--
-- Data for Name: task; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.task (id, created_at, updated_at, created_by, updated_by, notes, value, company_id, task_base_id, work_order_id, preventive_maintenance_id) FROM stdin;
557	2026-02-11 12:15:13.049	2026-02-11 12:16:27.222	\N	95	\N	Low	46	496	556	\N
559	2026-02-11 12:15:13.054	2026-02-11 12:16:34.266	\N	95	\N	45	46	500	556	\N
560	2026-02-11 12:15:13.057	2026-02-11 12:16:50.753	\N	95	\N	Loose	46	501	556	\N
561	2026-02-11 12:15:13.059	2026-02-11 12:16:55.627	\N	95	\N	Ok	46	504	556	\N
562	2026-02-11 12:15:13.061	2026-02-11 12:16:59.23	\N	95	\N	Worn	46	507	556	\N
563	2026-02-11 12:15:13.062	2026-02-11 12:17:04.145	\N	95	\N	Normal	46	511	556	\N
326	2026-02-10 09:41:09.103	2026-02-12 11:07:52.641	86	95	\N	60	46	294	272	\N
564	2026-02-11 12:15:13.07	2026-02-11 12:17:07.782	\N	95	\N	45	46	515	556	\N
565	2026-02-11 12:15:13.075	2026-02-11 12:17:16.898	\N	95	\N	Loose	46	516	556	\N
566	2026-02-11 12:15:13.082	2026-02-11 12:17:39.03	\N	95	\N	Not Ok	46	519	556	\N
567	2026-02-11 12:15:13.085	2026-02-11 12:17:41.038	\N	95	\N	Damaged	46	522	556	\N
568	2026-02-11 12:15:13.088	2026-02-11 12:17:43.55	\N	95	\N	High	46	526	556	\N
570	2026-02-11 12:15:13.092	2026-02-11 12:17:50.354	\N	95	\N	Tight	46	531	556	\N
327	2026-02-10 09:41:09.109	2026-02-12 11:07:57.262	86	95	\N	Tight	46	295	272	\N
572	2026-02-11 12:15:13.097	2026-02-11 12:17:58.159	\N	95	\N	Good	46	537	556	\N
569	2026-02-11 12:15:13.09	2026-02-11 12:18:28.979	\N	95	\N	90	46	530	556	\N
571	2026-02-11 12:15:13.096	2026-02-12 10:59:19.884	\N	95	\N	Not Ok	46	534	556	\N
320	2026-02-10 09:41:09.06	2026-02-12 11:07:04.989	86	95	\N	Normal	46	275	272	\N
328	2026-02-10 09:41:09.115	2026-02-12 11:08:02.875	86	95	\N	Not Ok	46	298	272	\N
321	2026-02-10 09:41:09.069	2026-02-12 11:07:08.622	86	95	\N	30	46	279	272	\N
322	2026-02-10 09:41:09.077	2026-02-12 11:07:12.624	86	95	\N	Tight	46	280	272	\N
323	2026-02-10 09:41:09.085	2026-02-12 11:07:38.631	86	95	\N	Not Ok	46	283	272	\N
324	2026-02-10 09:41:09.091	2026-02-12 11:07:43.778	86	95	\N	Damaged	46	286	272	\N
325	2026-02-10 09:41:09.098	2026-02-12 11:07:45.69	86	95	\N	Low	46	290	272	\N
329	2026-02-10 09:41:09.122	2026-02-12 11:08:05.449	86	95	\N	Good	46	301	272	\N
330	2026-02-10 09:41:09.129	2026-02-12 11:08:08.614	86	95	\N	High	46	305	272	\N
331	2026-02-10 09:41:09.133	2026-02-12 11:08:12.485	86	95	\N	20	46	309	272	\N
332	2026-02-10 09:41:09.137	2026-02-12 11:08:17.237	86	95	\N	Tight	46	310	272	\N
333	2026-02-10 09:41:09.141	2026-02-12 11:08:21.662	86	95	\N	Ok	46	313	272	\N
334	2026-02-10 09:41:09.145	2026-02-12 11:08:24.284	86	95	\N	Good	46	316	272	\N
658	2026-02-12 12:15:13.314	2026-02-12 12:44:47.045	\N	95	\N	Normal	46	496	656	\N
668	2026-02-12 12:15:13.388	2026-02-12 12:45:22.769	\N	95	\N	High	46	526	656	\N
700	2026-02-13 12:15:13.44	2026-02-13 12:15:13.44	\N	\N	\N		46	507	694	\N
660	2026-02-12 12:15:13.334	2026-02-12 12:44:54.053	\N	95	\N	Loose	46	501	656	\N
661	2026-02-12 12:15:13.338	2026-02-12 12:44:56.771	\N	95	\N	Not Ok	46	504	656	\N
669	2026-02-12 12:15:13.392	2026-02-12 12:47:06.984	\N	95	\N	90	46	530	656	\N
663	2026-02-12 12:15:13.344	2026-02-12 12:45:06.347	\N	95	\N	High	46	511	656	\N
665	2026-02-12 12:15:13.378	2026-02-12 12:45:10.933	\N	95	\N	Loose	46	516	656	\N
666	2026-02-12 12:15:13.381	2026-02-12 12:45:15.181	\N	95	\N	Not Ok	46	519	656	\N
667	2026-02-12 12:15:13.385	2026-02-12 12:45:18.778	\N	95	\N	Worn	46	522	656	\N
670	2026-02-12 12:15:13.397	2026-02-12 12:45:25.036	\N	95	\N	Loose	46	531	656	\N
671	2026-02-12 12:15:13.405	2026-02-12 12:47:14.271	\N	95	\N	Not Ok	46	534	656	\N
659	2026-02-12 12:15:13.331	2026-02-12 12:46:36.645	\N	95	\N	33	46	500	656	\N
672	2026-02-12 12:15:13.41	2026-02-12 12:47:17.46	\N	95	\N	Damaged	46	537	656	\N
662	2026-02-12 12:15:13.341	2026-02-12 12:46:45.702	\N	95	\N	Damaged	46	507	656	\N
701	2026-02-13 12:15:13.454	2026-02-13 12:15:13.454	\N	\N	\N		46	511	694	\N
664	2026-02-12 12:15:13.359	2026-02-12 12:46:55.061	\N	95	\N	22	46	515	656	\N
696	2026-02-13 12:15:13.376	2026-02-13 12:15:13.376	\N	\N	\N		46	496	694	\N
697	2026-02-13 12:15:13.404	2026-02-13 12:15:13.404	\N	\N	\N		46	500	694	\N
698	2026-02-13 12:15:13.416	2026-02-13 12:15:13.416	\N	\N	\N		46	501	694	\N
699	2026-02-13 12:15:13.426	2026-02-13 12:15:13.426	\N	\N	\N		46	504	694	\N
702	2026-02-13 12:15:13.464	2026-02-13 12:15:13.464	\N	\N	\N		46	515	694	\N
703	2026-02-13 12:15:13.468	2026-02-13 12:15:13.468	\N	\N	\N		46	516	694	\N
704	2026-02-13 12:15:13.477	2026-02-13 12:15:13.477	\N	\N	\N		46	519	694	\N
705	2026-02-13 12:15:13.484	2026-02-13 12:15:13.484	\N	\N	\N		46	522	694	\N
706	2026-02-13 12:15:13.493	2026-02-13 12:15:13.493	\N	\N	\N		46	526	694	\N
707	2026-02-13 12:15:13.5	2026-02-13 12:15:13.5	\N	\N	\N		46	530	694	\N
708	2026-02-13 12:15:13.509	2026-02-13 12:15:13.509	\N	\N	\N		46	531	694	\N
709	2026-02-13 12:15:13.516	2026-02-13 12:15:13.516	\N	\N	\N		46	534	694	\N
710	2026-02-13 12:15:13.524	2026-02-13 12:15:13.524	\N	\N	\N		46	537	694	\N
712	2026-02-14 12:15:13.129	2026-02-14 12:15:13.129	\N	\N	\N		46	496	711	\N
714	2026-02-14 12:15:13.138	2026-02-14 12:15:13.138	\N	\N	\N		46	500	711	\N
715	2026-02-14 12:15:13.144	2026-02-14 12:15:13.144	\N	\N	\N		46	501	711	\N
716	2026-02-14 12:15:13.158	2026-02-14 12:15:13.158	\N	\N	\N		46	504	711	\N
717	2026-02-14 12:15:13.163	2026-02-14 12:15:13.163	\N	\N	\N		46	507	711	\N
718	2026-02-14 12:15:13.169	2026-02-14 12:15:13.169	\N	\N	\N		46	511	711	\N
719	2026-02-14 12:15:13.175	2026-02-14 12:15:13.175	\N	\N	\N		46	515	711	\N
720	2026-02-14 12:15:13.18	2026-02-14 12:15:13.18	\N	\N	\N		46	516	711	\N
721	2026-02-14 12:15:13.186	2026-02-14 12:15:13.186	\N	\N	\N		46	519	711	\N
722	2026-02-14 12:15:13.193	2026-02-14 12:15:13.193	\N	\N	\N		46	522	711	\N
723	2026-02-14 12:15:13.197	2026-02-14 12:15:13.197	\N	\N	\N		46	526	711	\N
724	2026-02-14 12:15:13.201	2026-02-14 12:15:13.201	\N	\N	\N		46	530	711	\N
725	2026-02-14 12:15:13.207	2026-02-14 12:15:13.207	\N	\N	\N		46	531	711	\N
726	2026-02-14 12:15:13.21	2026-02-14 12:15:13.21	\N	\N	\N		46	534	711	\N
727	2026-02-14 12:15:13.213	2026-02-14 12:15:13.213	\N	\N	\N		46	537	711	\N
730	2026-02-15 12:15:13.406	2026-02-15 12:15:13.406	\N	\N	\N		46	496	728	\N
731	2026-02-15 12:15:13.443	2026-02-15 12:15:13.443	\N	\N	\N		46	500	728	\N
732	2026-02-15 12:15:13.45	2026-02-15 12:15:13.45	\N	\N	\N		46	501	728	\N
733	2026-02-15 12:15:13.455	2026-02-15 12:15:13.455	\N	\N	\N		46	504	728	\N
734	2026-02-15 12:15:13.464	2026-02-15 12:15:13.464	\N	\N	\N		46	507	728	\N
735	2026-02-15 12:15:13.471	2026-02-15 12:15:13.471	\N	\N	\N		46	511	728	\N
736	2026-02-15 12:15:13.475	2026-02-15 12:15:13.475	\N	\N	\N		46	515	728	\N
737	2026-02-15 12:15:13.478	2026-02-15 12:15:13.478	\N	\N	\N		46	516	728	\N
738	2026-02-15 12:15:13.481	2026-02-15 12:15:13.481	\N	\N	\N		46	519	728	\N
739	2026-02-15 12:15:13.484	2026-02-15 12:15:13.484	\N	\N	\N		46	522	728	\N
740	2026-02-15 12:15:13.487	2026-02-15 12:15:13.487	\N	\N	\N		46	526	728	\N
741	2026-02-15 12:15:13.49	2026-02-15 12:15:13.49	\N	\N	\N		46	530	728	\N
742	2026-02-15 12:15:13.493	2026-02-15 12:15:13.493	\N	\N	\N		46	531	728	\N
743	2026-02-15 12:15:13.496	2026-02-15 12:15:13.496	\N	\N	\N		46	534	728	\N
744	2026-02-15 12:15:13.5	2026-02-15 12:15:13.5	\N	\N	\N		46	537	728	\N
747	2026-02-16 12:15:13.183	2026-02-16 12:15:13.183	\N	\N	\N		46	496	745	\N
748	2026-02-16 12:15:13.202	2026-02-16 12:15:13.202	\N	\N	\N		46	500	745	\N
749	2026-02-16 12:15:13.211	2026-02-16 12:15:13.211	\N	\N	\N		46	501	745	\N
750	2026-02-16 12:15:13.225	2026-02-16 12:15:13.225	\N	\N	\N		46	504	745	\N
751	2026-02-16 12:15:13.236	2026-02-16 12:15:13.236	\N	\N	\N		46	507	745	\N
752	2026-02-16 12:15:13.246	2026-02-16 12:15:13.246	\N	\N	\N		46	511	745	\N
753	2026-02-16 12:15:13.254	2026-02-16 12:15:13.254	\N	\N	\N		46	515	745	\N
754	2026-02-16 12:15:13.26	2026-02-16 12:15:13.26	\N	\N	\N		46	516	745	\N
755	2026-02-16 12:15:13.264	2026-02-16 12:15:13.264	\N	\N	\N		46	519	745	\N
756	2026-02-16 12:15:13.27	2026-02-16 12:15:13.27	\N	\N	\N		46	522	745	\N
757	2026-02-16 12:15:13.274	2026-02-16 12:15:13.274	\N	\N	\N		46	526	745	\N
758	2026-02-16 12:15:13.276	2026-02-16 12:15:13.276	\N	\N	\N		46	530	745	\N
759	2026-02-16 12:15:13.281	2026-02-16 12:15:13.281	\N	\N	\N		46	531	745	\N
760	2026-02-16 12:15:13.285	2026-02-16 12:15:13.285	\N	\N	\N		46	534	745	\N
761	2026-02-16 12:15:13.289	2026-02-16 12:15:13.289	\N	\N	\N		46	537	745	\N
764	2026-02-17 12:15:13.117	2026-02-17 12:15:13.117	\N	\N	\N		46	496	762	\N
765	2026-02-17 12:15:13.121	2026-02-17 12:15:13.121	\N	\N	\N		46	500	762	\N
766	2026-02-17 12:15:13.125	2026-02-17 12:15:13.125	\N	\N	\N		46	501	762	\N
767	2026-02-17 12:15:13.13	2026-02-17 12:15:13.13	\N	\N	\N		46	504	762	\N
768	2026-02-17 12:15:13.134	2026-02-17 12:15:13.134	\N	\N	\N		46	507	762	\N
769	2026-02-17 12:15:13.137	2026-02-17 12:15:13.137	\N	\N	\N		46	511	762	\N
770	2026-02-17 12:15:13.14	2026-02-17 12:15:13.14	\N	\N	\N		46	515	762	\N
771	2026-02-17 12:15:13.142	2026-02-17 12:15:13.142	\N	\N	\N		46	516	762	\N
772	2026-02-17 12:15:13.144	2026-02-17 12:15:13.144	\N	\N	\N		46	519	762	\N
773	2026-02-17 12:15:13.147	2026-02-17 12:15:13.147	\N	\N	\N		46	522	762	\N
774	2026-02-17 12:15:13.15	2026-02-17 12:15:13.15	\N	\N	\N		46	526	762	\N
775	2026-02-17 12:15:13.158	2026-02-17 12:15:13.158	\N	\N	\N		46	530	762	\N
776	2026-02-17 12:15:13.161	2026-02-17 12:15:13.161	\N	\N	\N		46	531	762	\N
777	2026-02-17 12:15:13.163	2026-02-17 12:15:13.163	\N	\N	\N		46	534	762	\N
778	2026-02-17 12:15:13.165	2026-02-17 12:15:13.165	\N	\N	\N		46	537	762	\N
781	2026-02-19 12:15:13.729	2026-02-19 12:15:13.729	\N	\N	\N		46	496	779	\N
782	2026-02-19 12:15:13.819	2026-02-19 12:15:13.819	\N	\N	\N		46	500	779	\N
783	2026-02-19 12:15:13.826	2026-02-19 12:15:13.826	\N	\N	\N		46	501	779	\N
784	2026-02-19 12:15:13.833	2026-02-19 12:15:13.833	\N	\N	\N		46	504	779	\N
785	2026-02-19 12:15:13.84	2026-02-19 12:15:13.84	\N	\N	\N		46	507	779	\N
786	2026-02-19 12:15:13.848	2026-02-19 12:15:13.848	\N	\N	\N		46	511	779	\N
787	2026-02-19 12:15:13.855	2026-02-19 12:15:13.855	\N	\N	\N		46	515	779	\N
788	2026-02-19 12:15:13.862	2026-02-19 12:15:13.862	\N	\N	\N		46	516	779	\N
789	2026-02-19 12:15:13.868	2026-02-19 12:15:13.868	\N	\N	\N		46	519	779	\N
790	2026-02-19 12:15:13.874	2026-02-19 12:15:13.874	\N	\N	\N		46	522	779	\N
791	2026-02-19 12:15:13.879	2026-02-19 12:15:13.879	\N	\N	\N		46	526	779	\N
792	2026-02-19 12:15:13.885	2026-02-19 12:15:13.885	\N	\N	\N		46	530	779	\N
793	2026-02-19 12:15:13.89	2026-02-19 12:15:13.89	\N	\N	\N		46	531	779	\N
794	2026-02-19 12:15:13.897	2026-02-19 12:15:13.897	\N	\N	\N		46	534	779	\N
795	2026-02-19 12:15:13.904	2026-02-19 12:15:13.904	\N	\N	\N		46	537	779	\N
798	2026-02-20 12:15:13.112	2026-02-20 12:15:13.112	\N	\N	\N		46	496	796	\N
799	2026-02-20 12:15:13.116	2026-02-20 12:15:13.116	\N	\N	\N		46	500	796	\N
800	2026-02-20 12:15:13.125	2026-02-20 12:15:13.125	\N	\N	\N		46	501	796	\N
801	2026-02-20 12:15:13.13	2026-02-20 12:15:13.13	\N	\N	\N		46	504	796	\N
802	2026-02-20 12:15:13.135	2026-02-20 12:15:13.135	\N	\N	\N		46	507	796	\N
803	2026-02-20 12:15:13.14	2026-02-20 12:15:13.14	\N	\N	\N		46	511	796	\N
804	2026-02-20 12:15:13.143	2026-02-20 12:15:13.143	\N	\N	\N		46	515	796	\N
805	2026-02-20 12:15:13.148	2026-02-20 12:15:13.148	\N	\N	\N		46	516	796	\N
806	2026-02-20 12:15:13.154	2026-02-20 12:15:13.154	\N	\N	\N		46	519	796	\N
807	2026-02-20 12:15:13.163	2026-02-20 12:15:13.163	\N	\N	\N		46	522	796	\N
808	2026-02-20 12:15:13.168	2026-02-20 12:15:13.168	\N	\N	\N		46	526	796	\N
809	2026-02-20 12:15:13.173	2026-02-20 12:15:13.173	\N	\N	\N		46	530	796	\N
810	2026-02-20 12:15:13.179	2026-02-20 12:15:13.179	\N	\N	\N		46	531	796	\N
811	2026-02-20 12:15:13.187	2026-02-20 12:15:13.187	\N	\N	\N		46	534	796	\N
812	2026-02-20 12:15:13.194	2026-02-20 12:15:13.194	\N	\N	\N		46	537	796	\N
815	2026-02-23 12:15:13.854	2026-02-23 12:15:13.854	\N	\N	\N		46	496	813	\N
816	2026-02-23 12:15:13.893	2026-02-23 12:15:13.893	\N	\N	\N		46	500	813	\N
817	2026-02-23 12:15:13.904	2026-02-23 12:15:13.904	\N	\N	\N		46	501	813	\N
818	2026-02-23 12:15:13.914	2026-02-23 12:15:13.914	\N	\N	\N		46	504	813	\N
819	2026-02-23 12:15:13.923	2026-02-23 12:15:13.923	\N	\N	\N		46	507	813	\N
820	2026-02-23 12:15:13.937	2026-02-23 12:15:13.937	\N	\N	\N		46	511	813	\N
821	2026-02-23 12:15:13.949	2026-02-23 12:15:13.949	\N	\N	\N		46	515	813	\N
822	2026-02-23 12:15:13.96	2026-02-23 12:15:13.96	\N	\N	\N		46	516	813	\N
823	2026-02-23 12:15:13.969	2026-02-23 12:15:13.969	\N	\N	\N		46	519	813	\N
824	2026-02-23 12:15:13.978	2026-02-23 12:15:13.978	\N	\N	\N		46	522	813	\N
825	2026-02-23 12:15:13.987	2026-02-23 12:15:13.987	\N	\N	\N		46	526	813	\N
826	2026-02-23 12:15:13.995	2026-02-23 12:15:13.995	\N	\N	\N		46	530	813	\N
827	2026-02-23 12:15:14.005	2026-02-23 12:15:14.005	\N	\N	\N		46	531	813	\N
828	2026-02-23 12:15:14.011	2026-02-23 12:15:14.011	\N	\N	\N		46	534	813	\N
829	2026-02-23 12:15:14.017	2026-02-23 12:15:14.017	\N	\N	\N		46	537	813	\N
832	2026-02-24 12:15:13.138	2026-02-24 12:15:13.138	\N	\N	\N		46	496	830	\N
833	2026-02-24 12:15:13.143	2026-02-24 12:15:13.143	\N	\N	\N		46	500	830	\N
834	2026-02-24 12:15:13.149	2026-02-24 12:15:13.149	\N	\N	\N		46	501	830	\N
835	2026-02-24 12:15:13.159	2026-02-24 12:15:13.159	\N	\N	\N		46	504	830	\N
836	2026-02-24 12:15:13.169	2026-02-24 12:15:13.169	\N	\N	\N		46	507	830	\N
837	2026-02-24 12:15:13.174	2026-02-24 12:15:13.174	\N	\N	\N		46	511	830	\N
838	2026-02-24 12:15:13.177	2026-02-24 12:15:13.177	\N	\N	\N		46	515	830	\N
839	2026-02-24 12:15:13.184	2026-02-24 12:15:13.184	\N	\N	\N		46	516	830	\N
840	2026-02-24 12:15:13.189	2026-02-24 12:15:13.189	\N	\N	\N		46	519	830	\N
841	2026-02-24 12:15:13.191	2026-02-24 12:15:13.191	\N	\N	\N		46	522	830	\N
842	2026-02-24 12:15:13.194	2026-02-24 12:15:13.194	\N	\N	\N		46	526	830	\N
843	2026-02-24 12:15:13.197	2026-02-24 12:15:13.197	\N	\N	\N		46	530	830	\N
844	2026-02-24 12:15:13.2	2026-02-24 12:15:13.2	\N	\N	\N		46	531	830	\N
845	2026-02-24 12:15:13.202	2026-02-24 12:15:13.202	\N	\N	\N		46	534	830	\N
846	2026-02-24 12:15:13.205	2026-02-24 12:15:13.205	\N	\N	\N		46	537	830	\N
849	2026-02-25 12:15:13.108	2026-02-25 12:15:13.108	\N	\N	\N		46	496	847	\N
850	2026-02-25 12:15:13.115	2026-02-25 12:15:13.115	\N	\N	\N		46	500	847	\N
851	2026-02-25 12:15:13.119	2026-02-25 12:15:13.119	\N	\N	\N		46	501	847	\N
852	2026-02-25 12:15:13.131	2026-02-25 12:15:13.131	\N	\N	\N		46	504	847	\N
853	2026-02-25 12:15:13.139	2026-02-25 12:15:13.139	\N	\N	\N		46	507	847	\N
854	2026-02-25 12:15:13.148	2026-02-25 12:15:13.148	\N	\N	\N		46	511	847	\N
855	2026-02-25 12:15:13.155	2026-02-25 12:15:13.155	\N	\N	\N		46	515	847	\N
856	2026-02-25 12:15:13.16	2026-02-25 12:15:13.16	\N	\N	\N		46	516	847	\N
857	2026-02-25 12:15:13.166	2026-02-25 12:15:13.166	\N	\N	\N		46	519	847	\N
858	2026-02-25 12:15:13.171	2026-02-25 12:15:13.171	\N	\N	\N		46	522	847	\N
859	2026-02-25 12:15:13.174	2026-02-25 12:15:13.174	\N	\N	\N		46	526	847	\N
860	2026-02-25 12:15:13.177	2026-02-25 12:15:13.177	\N	\N	\N		46	530	847	\N
861	2026-02-25 12:15:13.18	2026-02-25 12:15:13.18	\N	\N	\N		46	531	847	\N
862	2026-02-25 12:15:13.183	2026-02-25 12:15:13.183	\N	\N	\N		46	534	847	\N
863	2026-02-25 12:15:13.186	2026-02-25 12:15:13.186	\N	\N	\N		46	537	847	\N
866	2026-02-26 12:15:13.121	2026-02-26 12:15:13.121	\N	\N	\N		46	496	864	\N
867	2026-02-26 12:15:13.129	2026-02-26 12:15:13.129	\N	\N	\N		46	500	864	\N
868	2026-02-26 12:15:13.144	2026-02-26 12:15:13.144	\N	\N	\N		46	501	864	\N
869	2026-02-26 12:15:13.154	2026-02-26 12:15:13.154	\N	\N	\N		46	504	864	\N
870	2026-02-26 12:15:13.164	2026-02-26 12:15:13.164	\N	\N	\N		46	507	864	\N
871	2026-02-26 12:15:13.17	2026-02-26 12:15:13.17	\N	\N	\N		46	511	864	\N
872	2026-02-26 12:15:13.176	2026-02-26 12:15:13.176	\N	\N	\N		46	515	864	\N
873	2026-02-26 12:15:13.18	2026-02-26 12:15:13.18	\N	\N	\N		46	516	864	\N
874	2026-02-26 12:15:13.184	2026-02-26 12:15:13.184	\N	\N	\N		46	519	864	\N
875	2026-02-26 12:15:13.188	2026-02-26 12:15:13.188	\N	\N	\N		46	522	864	\N
876	2026-02-26 12:15:13.192	2026-02-26 12:15:13.192	\N	\N	\N		46	526	864	\N
877	2026-02-26 12:15:13.196	2026-02-26 12:15:13.196	\N	\N	\N		46	530	864	\N
878	2026-02-26 12:15:13.2	2026-02-26 12:15:13.2	\N	\N	\N		46	531	864	\N
879	2026-02-26 12:15:13.204	2026-02-26 12:15:13.204	\N	\N	\N		46	534	864	\N
880	2026-02-26 12:15:13.207	2026-02-26 12:15:13.207	\N	\N	\N		46	537	864	\N
883	2026-02-27 12:15:13.103	2026-02-27 12:15:13.103	\N	\N	\N		46	496	881	\N
884	2026-02-27 12:15:13.106	2026-02-27 12:15:13.106	\N	\N	\N		46	500	881	\N
885	2026-02-27 12:15:13.109	2026-02-27 12:15:13.109	\N	\N	\N		46	501	881	\N
886	2026-02-27 12:15:13.111	2026-02-27 12:15:13.111	\N	\N	\N		46	504	881	\N
887	2026-02-27 12:15:13.114	2026-02-27 12:15:13.114	\N	\N	\N		46	507	881	\N
888	2026-02-27 12:15:13.117	2026-02-27 12:15:13.117	\N	\N	\N		46	511	881	\N
889	2026-02-27 12:15:13.121	2026-02-27 12:15:13.121	\N	\N	\N		46	515	881	\N
890	2026-02-27 12:15:13.128	2026-02-27 12:15:13.128	\N	\N	\N		46	516	881	\N
891	2026-02-27 12:15:13.136	2026-02-27 12:15:13.136	\N	\N	\N		46	519	881	\N
892	2026-02-27 12:15:13.142	2026-02-27 12:15:13.142	\N	\N	\N		46	522	881	\N
893	2026-02-27 12:15:13.147	2026-02-27 12:15:13.147	\N	\N	\N		46	526	881	\N
894	2026-02-27 12:15:13.149	2026-02-27 12:15:13.149	\N	\N	\N		46	530	881	\N
895	2026-02-27 12:15:13.151	2026-02-27 12:15:13.151	\N	\N	\N		46	531	881	\N
896	2026-02-27 12:15:13.155	2026-02-27 12:15:13.155	\N	\N	\N		46	534	881	\N
897	2026-02-27 12:15:13.161	2026-02-27 12:15:13.161	\N	\N	\N		46	537	881	\N
900	2026-02-28 12:15:13.112	2026-02-28 12:15:13.112	\N	\N	\N		46	496	898	\N
901	2026-02-28 12:15:13.118	2026-02-28 12:15:13.118	\N	\N	\N		46	500	898	\N
902	2026-02-28 12:15:13.123	2026-02-28 12:15:13.123	\N	\N	\N		46	501	898	\N
903	2026-02-28 12:15:13.126	2026-02-28 12:15:13.126	\N	\N	\N		46	504	898	\N
904	2026-02-28 12:15:13.129	2026-02-28 12:15:13.129	\N	\N	\N		46	507	898	\N
905	2026-02-28 12:15:13.133	2026-02-28 12:15:13.133	\N	\N	\N		46	511	898	\N
906	2026-02-28 12:15:13.136	2026-02-28 12:15:13.136	\N	\N	\N		46	515	898	\N
907	2026-02-28 12:15:13.14	2026-02-28 12:15:13.14	\N	\N	\N		46	516	898	\N
908	2026-02-28 12:15:13.142	2026-02-28 12:15:13.142	\N	\N	\N		46	519	898	\N
909	2026-02-28 12:15:13.147	2026-02-28 12:15:13.147	\N	\N	\N		46	522	898	\N
910	2026-02-28 12:15:13.15	2026-02-28 12:15:13.15	\N	\N	\N		46	526	898	\N
911	2026-02-28 12:15:13.155	2026-02-28 12:15:13.155	\N	\N	\N		46	530	898	\N
912	2026-02-28 12:15:13.158	2026-02-28 12:15:13.158	\N	\N	\N		46	531	898	\N
913	2026-02-28 12:15:13.161	2026-02-28 12:15:13.161	\N	\N	\N		46	534	898	\N
914	2026-02-28 12:15:13.164	2026-02-28 12:15:13.164	\N	\N	\N		46	537	898	\N
917	2026-03-01 12:15:13.111	2026-03-01 12:15:13.111	\N	\N	\N		46	496	915	\N
918	2026-03-01 12:15:13.114	2026-03-01 12:15:13.114	\N	\N	\N		46	500	915	\N
919	2026-03-01 12:15:13.118	2026-03-01 12:15:13.118	\N	\N	\N		46	501	915	\N
920	2026-03-01 12:15:13.121	2026-03-01 12:15:13.121	\N	\N	\N		46	504	915	\N
921	2026-03-01 12:15:13.127	2026-03-01 12:15:13.127	\N	\N	\N		46	507	915	\N
922	2026-03-01 12:15:13.133	2026-03-01 12:15:13.133	\N	\N	\N		46	511	915	\N
923	2026-03-01 12:15:13.139	2026-03-01 12:15:13.139	\N	\N	\N		46	515	915	\N
924	2026-03-01 12:15:13.143	2026-03-01 12:15:13.143	\N	\N	\N		46	516	915	\N
925	2026-03-01 12:15:13.149	2026-03-01 12:15:13.149	\N	\N	\N		46	519	915	\N
926	2026-03-01 12:15:13.152	2026-03-01 12:15:13.152	\N	\N	\N		46	522	915	\N
927	2026-03-01 12:15:13.155	2026-03-01 12:15:13.155	\N	\N	\N		46	526	915	\N
928	2026-03-01 12:15:13.158	2026-03-01 12:15:13.158	\N	\N	\N		46	530	915	\N
929	2026-03-01 12:15:13.162	2026-03-01 12:15:13.162	\N	\N	\N		46	531	915	\N
930	2026-03-01 12:15:13.167	2026-03-01 12:15:13.167	\N	\N	\N		46	534	915	\N
931	2026-03-01 12:15:13.176	2026-03-01 12:15:13.176	\N	\N	\N		46	537	915	\N
938	2026-03-02 12:15:13.121	2026-03-02 12:15:13.121	\N	\N	\N		46	507	932	\N
994	2026-03-03 09:36:18.254	2026-03-03 09:36:18.254	95	95	\N		46	949	\N	372
995	2026-03-03 09:36:18.273	2026-03-03 09:36:18.273	95	95	\N		46	953	\N	372
996	2026-03-03 09:36:18.277	2026-03-03 09:36:18.277	95	95	\N		46	954	\N	372
997	2026-03-03 09:36:18.281	2026-03-03 09:36:18.281	95	95	\N		46	957	\N	372
998	2026-03-03 09:36:18.285	2026-03-03 09:36:18.285	95	95	\N		46	960	\N	372
999	2026-03-03 09:36:18.289	2026-03-03 09:36:18.289	95	95	\N		46	964	\N	372
1000	2026-03-03 09:36:18.293	2026-03-03 09:36:18.293	95	95	\N		46	968	\N	372
1001	2026-03-03 09:36:18.297	2026-03-03 09:36:18.297	95	95	\N		46	969	\N	372
1002	2026-03-03 09:36:18.301	2026-03-03 09:36:18.301	95	95	\N		46	972	\N	372
1003	2026-03-03 09:36:18.305	2026-03-03 09:36:18.305	95	95	\N		46	975	\N	372
1004	2026-03-03 09:36:18.309	2026-03-03 09:36:18.309	95	95	\N		46	979	\N	372
1005	2026-03-03 09:36:18.313	2026-03-03 09:36:18.313	95	95	\N		46	983	\N	372
1006	2026-03-03 09:36:18.316	2026-03-03 09:36:18.316	95	95	\N		46	984	\N	372
1007	2026-03-03 09:36:18.322	2026-03-03 09:36:18.322	95	95	\N		46	987	\N	372
1008	2026-03-03 09:36:18.328	2026-03-03 09:36:18.328	95	95	\N		46	990	\N	372
948	2026-03-02 12:15:13.166	2026-03-04 05:23:30.91	\N	95	\N	Damaged	46	537	932	\N
934	2026-03-02 12:15:13.103	2026-03-04 05:44:43.773	\N	95	\N	High	46	496	932	\N
936	2026-03-02 12:15:13.112	2026-03-04 05:44:48.194	\N	95	\N	Loose	46	501	932	\N
937	2026-03-02 12:15:13.117	2026-03-04 05:44:50.914	\N	95	\N	Not Ok	46	504	932	\N
940	2026-03-02 12:15:13.13	2026-03-04 05:44:58.89	\N	95	\N	6	46	515	932	\N
941	2026-03-02 12:15:13.137	2026-03-04 05:45:01.454	\N	95	\N	Tight	46	516	932	\N
942	2026-03-02 12:15:13.139	2026-03-04 05:45:04.177	\N	95	\N	Not Ok	46	519	932	\N
944	2026-03-02 12:15:13.148	2026-03-04 05:45:07.99	\N	95	\N	Normal	46	526	932	\N
945	2026-03-02 12:15:13.151	2026-03-04 05:45:12.735	\N	95	\N	5	46	530	932	\N
946	2026-03-02 12:15:13.156	2026-03-04 05:45:13.876	\N	95	\N	Loose	46	531	932	\N
947	2026-03-02 12:15:13.16	2026-03-04 05:45:16.612	\N	95	\N	Not Ok	46	534	932	\N
935	2026-03-02 12:15:13.107	2026-03-04 06:09:16.402	\N	95	\N	2	46	500	932	\N
939	2026-03-02 12:15:13.125	2026-03-04 06:09:21.83	\N	95	\N	High	46	511	932	\N
943	2026-03-02 12:15:13.143	2026-03-04 06:09:30.914	\N	95	\N	Damaged	46	522	932	\N
\.


--
-- Data for Name: task_base; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.task_base (id, created_at, updated_at, created_by, updated_by, label, task_type, company_id, asset_id, meter_id, user_id) FROM stdin;
97	2026-02-01 09:52:01.603	2026-02-01 09:52:01.603	86	86	Cross travelling gearbox & motor	3	46	\N	\N	\N
104	2026-02-02 05:31:49.158	2026-02-02 05:31:49.158	86	86	Cross Travelling Gearbox & Motor – Oil Level	4	46	\N	\N	\N
108	2026-02-02 05:31:49.186	2026-02-02 05:31:49.186	86	86	Cross Travelling Gearbox & Motor – Temperature (°C)	1	46	\N	\N	\N
109	2026-02-02 05:31:49.198	2026-02-02 05:31:49.198	86	86	Cross Travelling Gearbox & Motor – Coupling Bolt	4	46	\N	\N	\N
112	2026-02-02 05:31:49.209	2026-02-02 05:31:49.209	86	86	Cross Travelling Gearbox & Motor – Condition	4	46	\N	\N	\N
115	2026-02-02 05:31:49.3	2026-02-02 05:31:49.3	86	86	Cross Travelling Gearbox & Motor – Sling Condition	4	46	\N	\N	\N
120	2026-02-02 05:36:26.305	2026-02-02 05:36:26.305	86	86	Cross Travelling Gearbox & Motor – Oil Level	4	46	\N	\N	\N
124	2026-02-02 05:36:26.417	2026-02-02 05:36:26.417	86	86	Cross Travelling Gearbox & Motor – Temperature (°C)	1	46	\N	\N	\N
125	2026-02-02 05:36:26.424	2026-02-02 05:36:26.424	86	86	Cross Travelling Gearbox & Motor – Coupling Bolt	4	46	\N	\N	\N
128	2026-02-02 05:36:26.432	2026-02-02 05:36:26.432	86	86	Cross Travelling Gearbox & Motor – Condition	4	46	\N	\N	\N
131	2026-02-02 05:36:26.441	2026-02-02 05:36:26.441	86	86	Cross Travelling Gearbox & Motor – Sling Condition	4	46	\N	\N	\N
135	2026-02-02 05:36:26.452	2026-02-02 05:36:26.452	86	86	CT Gearbox – Oil Level	4	46	\N	\N	\N
139	2026-02-02 05:36:26.463	2026-02-02 05:36:26.463	86	86	CT Gearbox – Temperature (°C)	1	46	\N	\N	\N
140	2026-02-02 05:36:26.469	2026-02-02 05:36:26.469	86	86	CT Gearbox – Coupling Bolt	4	46	\N	\N	\N
143	2026-02-02 05:36:26.476	2026-02-02 05:36:26.476	86	86	CT Gearbox – Condition	4	46	\N	\N	\N
146	2026-02-02 05:36:26.484	2026-02-02 05:36:26.484	86	86	CT Gearbox – Sling Condition	4	46	\N	\N	\N
150	2026-02-02 05:36:26.493	2026-02-02 05:36:26.493	86	86	Loading & Unloading Gearbox – Oil Level	4	46	\N	\N	\N
154	2026-02-02 05:36:26.503	2026-02-02 05:36:26.503	86	86	Loading & Unloading Gearbox – Temperature (°C)	1	46	\N	\N	\N
155	2026-02-02 05:36:26.508	2026-02-02 05:36:26.508	86	86	Loading & Unloading Gearbox – Coupling Bolt	4	46	\N	\N	\N
158	2026-02-02 05:36:26.581	2026-02-02 05:36:26.581	86	86	Loading & Unloading Gearbox – Condition	4	46	\N	\N	\N
161	2026-02-02 05:36:26.588	2026-02-02 05:36:26.588	86	86	Loading & Unloading Gearbox – Sling Condition	4	46	\N	\N	\N
275	2026-02-10 09:41:08.863	2026-02-10 09:41:08.863	86	86	Cross Travelling Gearbox & Motor – Oil Level	4	46	\N	\N	\N
279	2026-02-10 09:41:08.897	2026-02-10 09:41:08.897	86	86	Cross Travelling Gearbox & Motor – Temperature (°C)	1	46	\N	\N	\N
280	2026-02-10 09:41:08.907	2026-02-10 09:41:08.907	86	86	Cross Travelling Gearbox & Motor – Coupling Bolt	4	46	\N	\N	\N
283	2026-02-10 09:41:08.917	2026-02-10 09:41:08.917	86	86	Cross Travelling Gearbox & Motor – Condition	4	46	\N	\N	\N
286	2026-02-10 09:41:08.927	2026-02-10 09:41:08.927	86	86	Cross Travelling Gearbox & Motor – Sling Condition	4	46	\N	\N	\N
290	2026-02-10 09:41:08.941	2026-02-10 09:41:08.941	86	86	CT Gearbox – Oil Level	4	46	\N	\N	\N
294	2026-02-10 09:41:08.962	2026-02-10 09:41:08.962	86	86	CT Gearbox – Temperature (°C)	1	46	\N	\N	\N
295	2026-02-10 09:41:08.973	2026-02-10 09:41:08.973	86	86	CT Gearbox – Coupling Bolt	4	46	\N	\N	\N
298	2026-02-10 09:41:08.983	2026-02-10 09:41:08.983	86	86	CT Gearbox – Condition	4	46	\N	\N	\N
301	2026-02-10 09:41:08.996	2026-02-10 09:41:08.996	86	86	CT Gearbox – Sling Condition	4	46	\N	\N	\N
305	2026-02-10 09:41:09.006	2026-02-10 09:41:09.006	86	86	Loading & Unloading Gearbox – Oil Level	4	46	\N	\N	\N
309	2026-02-10 09:41:09.017	2026-02-10 09:41:09.017	86	86	Loading & Unloading Gearbox – Temperature (°C)	1	46	\N	\N	\N
310	2026-02-10 09:41:09.023	2026-02-10 09:41:09.023	86	86	Loading & Unloading Gearbox – Coupling Bolt	4	46	\N	\N	\N
313	2026-02-10 09:41:09.03	2026-02-10 09:41:09.03	86	86	Loading & Unloading Gearbox – Condition	4	46	\N	\N	\N
316	2026-02-10 09:41:09.039	2026-02-10 09:41:09.039	86	86	Loading & Unloading Gearbox – Sling Condition	4	46	\N	\N	\N
374	2026-02-11 10:50:09.901	2026-02-11 10:50:09.901	86	86	Cross Travelling Gearbox & Motor – Oil Level	4	46	\N	\N	\N
378	2026-02-11 10:50:09.92	2026-02-11 10:50:09.92	86	86	Cross Travelling Gearbox & Motor – Temperature (°C)	1	46	\N	\N	\N
379	2026-02-11 10:50:09.926	2026-02-11 10:50:09.926	86	86	Cross Travelling Gearbox & Motor – Coupling Bolt	4	46	\N	\N	\N
382	2026-02-11 10:50:09.933	2026-02-11 10:50:09.933	86	86	Cross Travelling Gearbox & Motor – Condition	4	46	\N	\N	\N
385	2026-02-11 10:50:09.944	2026-02-11 10:50:09.944	86	86	Cross Travelling Gearbox & Motor – Sling Condition	4	46	\N	\N	\N
389	2026-02-11 10:50:09.953	2026-02-11 10:50:09.953	86	86	CT Gearbox – Oil Level	4	46	\N	\N	\N
393	2026-02-11 10:50:09.961	2026-02-11 10:50:09.961	86	86	CT Gearbox – Temperature (°C)	1	46	\N	\N	\N
394	2026-02-11 10:50:09.966	2026-02-11 10:50:09.966	86	86	CT Gearbox – Coupling Bolt	4	46	\N	\N	\N
397	2026-02-11 10:50:09.971	2026-02-11 10:50:09.971	86	86	CT Gearbox – Condition	4	46	\N	\N	\N
400	2026-02-11 10:50:09.978	2026-02-11 10:50:09.978	86	86	CT Gearbox – Sling Condition	4	46	\N	\N	\N
404	2026-02-11 10:50:09.987	2026-02-11 10:50:09.987	86	86	Loading & Unloading Gearbox – Oil Level	4	46	\N	\N	\N
408	2026-02-11 10:50:09.995	2026-02-11 10:50:09.995	86	86	Loading & Unloading Gearbox – Temperature (°C)	1	46	\N	\N	\N
409	2026-02-11 10:50:09.999	2026-02-11 10:50:09.999	86	86	Loading & Unloading Gearbox – Coupling Bolt	4	46	\N	\N	\N
412	2026-02-11 10:50:10.008	2026-02-11 10:50:10.008	86	86	Loading & Unloading Gearbox – Condition	4	46	\N	\N	\N
415	2026-02-11 10:50:10.017	2026-02-11 10:50:10.017	86	86	Loading & Unloading Gearbox – Sling Condition	4	46	\N	\N	\N
434	2026-02-11 11:53:59.449	2026-02-11 11:53:59.449	86	86	Cross Travelling Gearbox & Motor – Oil Level	4	46	\N	\N	\N
438	2026-02-11 11:53:59.466	2026-02-11 11:53:59.466	86	86	Cross Travelling Gearbox & Motor – Temperature (°C)	1	46	\N	\N	\N
439	2026-02-11 11:53:59.471	2026-02-11 11:53:59.471	86	86	Cross Travelling Gearbox & Motor – Coupling Bolt	4	46	\N	\N	\N
442	2026-02-11 11:53:59.477	2026-02-11 11:53:59.477	86	86	Cross Travelling Gearbox & Motor – Condition	4	46	\N	\N	\N
445	2026-02-11 11:53:59.484	2026-02-11 11:53:59.484	86	86	Cross Travelling Gearbox & Motor – Sling Condition	4	46	\N	\N	\N
449	2026-02-11 11:53:59.494	2026-02-11 11:53:59.494	86	86	CT Gearbox – Oil Level	4	46	\N	\N	\N
453	2026-02-11 11:53:59.502	2026-02-11 11:53:59.502	86	86	CT Gearbox – Temperature (°C)	1	46	\N	\N	\N
454	2026-02-11 11:53:59.507	2026-02-11 11:53:59.507	86	86	CT Gearbox – Coupling Bolt	4	46	\N	\N	\N
457	2026-02-11 11:53:59.512	2026-02-11 11:53:59.512	86	86	CT Gearbox – Condition	4	46	\N	\N	\N
460	2026-02-11 11:53:59.519	2026-02-11 11:53:59.519	86	86	CT Gearbox – Sling Condition	4	46	\N	\N	\N
464	2026-02-11 11:53:59.529	2026-02-11 11:53:59.529	86	86	Loading & Unloading Gearbox – Oil Level	4	46	\N	\N	\N
468	2026-02-11 11:53:59.539	2026-02-11 11:53:59.539	86	86	Loading & Unloading Gearbox – Temperature (°C)	1	46	\N	\N	\N
469	2026-02-11 11:53:59.544	2026-02-11 11:53:59.544	86	86	Loading & Unloading Gearbox – Coupling Bolt	4	46	\N	\N	\N
472	2026-02-11 11:53:59.549	2026-02-11 11:53:59.549	86	86	Loading & Unloading Gearbox – Condition	4	46	\N	\N	\N
475	2026-02-11 11:53:59.556	2026-02-11 11:53:59.556	86	86	Loading & Unloading Gearbox – Sling Condition	4	46	\N	\N	\N
496	2026-02-11 12:10:47.881	2026-02-11 12:10:47.881	95	95	Cross Travelling Gearbox & Motor – Oil Level	4	46	\N	\N	\N
500	2026-02-11 12:10:47.899	2026-02-11 12:10:47.899	95	95	Cross Travelling Gearbox & Motor – Temperature (°C)	1	46	\N	\N	\N
501	2026-02-11 12:10:47.904	2026-02-11 12:10:47.904	95	95	Cross Travelling Gearbox & Motor – Coupling Bolt	4	46	\N	\N	\N
504	2026-02-11 12:10:47.91	2026-02-11 12:10:47.91	95	95	Cross Travelling Gearbox & Motor – Condition	4	46	\N	\N	\N
507	2026-02-11 12:10:47.917	2026-02-11 12:10:47.917	95	95	Cross Travelling Gearbox & Motor – Sling Condition	4	46	\N	\N	\N
511	2026-02-11 12:10:47.926	2026-02-11 12:10:47.926	95	95	CT Gearbox – Oil Level	4	46	\N	\N	\N
515	2026-02-11 12:10:47.934	2026-02-11 12:10:47.934	95	95	CT Gearbox – Temperature (°C)	1	46	\N	\N	\N
516	2026-02-11 12:10:47.938	2026-02-11 12:10:47.938	95	95	CT Gearbox – Coupling Bolt	4	46	\N	\N	\N
519	2026-02-11 12:10:47.945	2026-02-11 12:10:47.945	95	95	CT Gearbox – Condition	4	46	\N	\N	\N
522	2026-02-11 12:10:47.954	2026-02-11 12:10:47.954	95	95	CT Gearbox – Sling Condition	4	46	\N	\N	\N
526	2026-02-11 12:10:47.962	2026-02-11 12:10:47.962	95	95	Loading & Unloading Gearbox – Oil Level	4	46	\N	\N	\N
530	2026-02-11 12:10:47.972	2026-02-11 12:10:47.972	95	95	Loading & Unloading Gearbox – Temperature (°C)	1	46	\N	\N	\N
531	2026-02-11 12:10:47.975	2026-02-11 12:10:47.975	95	95	Loading & Unloading Gearbox – Coupling Bolt	4	46	\N	\N	\N
534	2026-02-11 12:10:47.98	2026-02-11 12:10:47.98	95	95	Loading & Unloading Gearbox – Condition	4	46	\N	\N	\N
537	2026-02-11 12:10:47.986	2026-02-11 12:10:47.986	95	95	Loading & Unloading Gearbox – Sling Condition	4	46	\N	\N	\N
577	2026-02-12 10:49:34.562	2026-02-12 10:49:34.562	86	86	Cross Travelling Gearbox & Motor – Oil Level	4	46	\N	\N	\N
581	2026-02-12 10:49:34.692	2026-02-12 10:49:34.692	86	86	Cross Travelling Gearbox & Motor – Temperature (°C)	5	46	265	576	\N
582	2026-02-12 10:49:34.761	2026-02-12 10:49:34.761	86	86	Cross Travelling Gearbox & Motor – Coupling Bolt	4	46	\N	\N	\N
585	2026-02-12 10:49:34.789	2026-02-12 10:49:34.789	86	86	Cross Travelling Gearbox & Motor – Condition	4	46	\N	\N	\N
588	2026-02-12 10:49:34.81	2026-02-12 10:49:34.81	86	86	Cross Travelling Gearbox & Motor – Sling Condition	4	46	\N	\N	\N
592	2026-02-12 10:49:34.835	2026-02-12 10:49:34.835	86	86	CT Gearbox – Oil Level	4	46	\N	\N	\N
596	2026-02-12 10:49:34.87	2026-02-12 10:49:34.87	86	86	CT Gearbox – Temperature (°C)	1	46	\N	\N	\N
597	2026-02-12 10:49:34.886	2026-02-12 10:49:34.886	86	86	CT Gearbox – Coupling Bolt	4	46	\N	\N	\N
600	2026-02-12 10:49:34.907	2026-02-12 10:49:34.907	86	86	CT Gearbox – Condition	4	46	\N	\N	\N
603	2026-02-12 10:49:34.931	2026-02-12 10:49:34.931	86	86	CT Gearbox – Sling Condition	4	46	\N	\N	\N
607	2026-02-12 10:49:34.95	2026-02-12 10:49:34.95	86	86	Loading & Unloading Gearbox – Oil Level	4	46	\N	\N	\N
611	2026-02-12 10:49:34.969	2026-02-12 10:49:34.969	86	86	Loading & Unloading Gearbox – Temperature (°C)	1	46	\N	\N	\N
612	2026-02-12 10:49:34.976	2026-02-12 10:49:34.976	86	86	Loading & Unloading Gearbox – Coupling Bolt	4	46	\N	\N	\N
615	2026-02-12 10:49:34.988	2026-02-12 10:49:34.988	86	86	Loading & Unloading Gearbox – Condition	4	46	\N	\N	\N
618	2026-02-12 10:49:35.002	2026-02-12 10:49:35.002	86	86	Loading & Unloading Gearbox – Sling Condition	4	46	\N	\N	\N
949	2026-03-03 09:36:17.925	2026-03-03 09:36:17.925	95	95	Cross Travelling Gearbox & Motor – Oil Level	4	46	\N	\N	\N
953	2026-03-03 09:36:17.969	2026-03-03 09:36:17.969	95	95	Cross Travelling Gearbox & Motor – Temperature (°C)	1	46	\N	\N	\N
954	2026-03-03 09:36:18.047	2026-03-03 09:36:18.047	95	95	Cross Travelling Gearbox & Motor – Coupling Bolt	4	46	\N	\N	\N
957	2026-03-03 09:36:18.068	2026-03-03 09:36:18.068	95	95	Cross Travelling Gearbox & Motor – Condition	4	46	\N	\N	\N
960	2026-03-03 09:36:18.087	2026-03-03 09:36:18.087	95	95	Cross Travelling Gearbox & Motor – Sling Condition	4	46	\N	\N	\N
964	2026-03-03 09:36:18.106	2026-03-03 09:36:18.106	95	95	CT Gearbox – Oil Level	4	46	\N	\N	\N
968	2026-03-03 09:36:18.126	2026-03-03 09:36:18.126	95	95	CT Gearbox – Temperature (°C)	1	46	\N	\N	\N
969	2026-03-03 09:36:18.135	2026-03-03 09:36:18.135	95	95	CT Gearbox – Coupling Bolt	4	46	\N	\N	\N
972	2026-03-03 09:36:18.148	2026-03-03 09:36:18.148	95	95	CT Gearbox – Condition	4	46	\N	\N	\N
975	2026-03-03 09:36:18.161	2026-03-03 09:36:18.161	95	95	CT Gearbox – Sling Condition	4	46	\N	\N	\N
979	2026-03-03 09:36:18.179	2026-03-03 09:36:18.179	95	95	Loading & Unloading Gearbox – Oil Level	4	46	\N	\N	\N
983	2026-03-03 09:36:18.197	2026-03-03 09:36:18.197	95	95	Loading & Unloading Gearbox – Temperature (°C)	1	46	\N	\N	\N
984	2026-03-03 09:36:18.203	2026-03-03 09:36:18.203	95	95	Loading & Unloading Gearbox – Coupling Bolt	4	46	\N	\N	\N
987	2026-03-03 09:36:18.217	2026-03-03 09:36:18.217	95	95	Loading & Unloading Gearbox – Condition	4	46	\N	\N	\N
990	2026-03-03 09:36:18.236	2026-03-03 09:36:18.236	95	95	Loading & Unloading Gearbox – Sling Condition	4	46	\N	\N	\N
\.


--
-- Data for Name: task_option; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.task_option (id, created_at, updated_at, created_by, updated_by, label, company_id, task_base_id) FROM stdin;
105	2026-02-02 05:31:49.176	2026-02-02 05:31:49.176	86	86	Low	46	104
106	2026-02-02 05:31:49.179	2026-02-02 05:31:49.179	86	86	Normal	46	104
107	2026-02-02 05:31:49.184	2026-02-02 05:31:49.184	86	86	High	46	104
110	2026-02-02 05:31:49.204	2026-02-02 05:31:49.204	86	86	Tight	46	109
111	2026-02-02 05:31:49.206	2026-02-02 05:31:49.206	86	86	Loose	46	109
113	2026-02-02 05:31:49.296	2026-02-02 05:31:49.296	86	86	Ok	46	112
114	2026-02-02 05:31:49.298	2026-02-02 05:31:49.298	86	86	Not Ok	46	112
116	2026-02-02 05:31:49.305	2026-02-02 05:31:49.305	86	86	Good	46	115
117	2026-02-02 05:31:49.306	2026-02-02 05:31:49.306	86	86	Worn	46	115
118	2026-02-02 05:31:49.308	2026-02-02 05:31:49.308	86	86	Damaged	46	115
121	2026-02-02 05:36:26.407	2026-02-02 05:36:26.407	86	86	Low	46	120
122	2026-02-02 05:36:26.413	2026-02-02 05:36:26.413	86	86	Normal	46	120
123	2026-02-02 05:36:26.415	2026-02-02 05:36:26.415	86	86	High	46	120
126	2026-02-02 05:36:26.428	2026-02-02 05:36:26.428	86	86	Tight	46	125
127	2026-02-02 05:36:26.43	2026-02-02 05:36:26.43	86	86	Loose	46	125
129	2026-02-02 05:36:26.437	2026-02-02 05:36:26.437	86	86	Ok	46	128
130	2026-02-02 05:36:26.439	2026-02-02 05:36:26.439	86	86	Not Ok	46	128
132	2026-02-02 05:36:26.446	2026-02-02 05:36:26.446	86	86	Good	46	131
133	2026-02-02 05:36:26.448	2026-02-02 05:36:26.448	86	86	Worn	46	131
134	2026-02-02 05:36:26.45	2026-02-02 05:36:26.45	86	86	Damaged	46	131
136	2026-02-02 05:36:26.457	2026-02-02 05:36:26.457	86	86	Low	46	135
137	2026-02-02 05:36:26.46	2026-02-02 05:36:26.46	86	86	Normal	46	135
138	2026-02-02 05:36:26.461	2026-02-02 05:36:26.461	86	86	High	46	135
141	2026-02-02 05:36:26.473	2026-02-02 05:36:26.473	86	86	Tight	46	140
142	2026-02-02 05:36:26.475	2026-02-02 05:36:26.475	86	86	Loose	46	140
144	2026-02-02 05:36:26.481	2026-02-02 05:36:26.481	86	86	Ok	46	143
145	2026-02-02 05:36:26.482	2026-02-02 05:36:26.482	86	86	Not Ok	46	143
147	2026-02-02 05:36:26.488	2026-02-02 05:36:26.488	86	86	Good	46	146
148	2026-02-02 05:36:26.49	2026-02-02 05:36:26.49	86	86	Worn	46	146
149	2026-02-02 05:36:26.492	2026-02-02 05:36:26.492	86	86	Damaged	46	146
151	2026-02-02 05:36:26.498	2026-02-02 05:36:26.498	86	86	Low	46	150
152	2026-02-02 05:36:26.5	2026-02-02 05:36:26.5	86	86	Normal	46	150
153	2026-02-02 05:36:26.501	2026-02-02 05:36:26.501	86	86	High	46	150
156	2026-02-02 05:36:26.511	2026-02-02 05:36:26.511	86	86	Tight	46	155
157	2026-02-02 05:36:26.513	2026-02-02 05:36:26.513	86	86	Loose	46	155
159	2026-02-02 05:36:26.585	2026-02-02 05:36:26.585	86	86	Ok	46	158
160	2026-02-02 05:36:26.587	2026-02-02 05:36:26.587	86	86	Not Ok	46	158
162	2026-02-02 05:36:26.594	2026-02-02 05:36:26.594	86	86	Good	46	161
163	2026-02-02 05:36:26.597	2026-02-02 05:36:26.597	86	86	Worn	46	161
164	2026-02-02 05:36:26.598	2026-02-02 05:36:26.598	86	86	Damaged	46	161
276	2026-02-10 09:41:08.887	2026-02-10 09:41:08.887	86	86	Low	46	275
277	2026-02-10 09:41:08.892	2026-02-10 09:41:08.892	86	86	Normal	46	275
278	2026-02-10 09:41:08.895	2026-02-10 09:41:08.895	86	86	High	46	275
281	2026-02-10 09:41:08.912	2026-02-10 09:41:08.912	86	86	Tight	46	280
282	2026-02-10 09:41:08.915	2026-02-10 09:41:08.915	86	86	Loose	46	280
284	2026-02-10 09:41:08.923	2026-02-10 09:41:08.923	86	86	Ok	46	283
285	2026-02-10 09:41:08.925	2026-02-10 09:41:08.925	86	86	Not Ok	46	283
287	2026-02-10 09:41:08.934	2026-02-10 09:41:08.934	86	86	Good	46	286
288	2026-02-10 09:41:08.936	2026-02-10 09:41:08.936	86	86	Worn	46	286
289	2026-02-10 09:41:08.939	2026-02-10 09:41:08.939	86	86	Damaged	46	286
291	2026-02-10 09:41:08.951	2026-02-10 09:41:08.951	86	86	Low	46	290
292	2026-02-10 09:41:08.954	2026-02-10 09:41:08.954	86	86	Normal	46	290
293	2026-02-10 09:41:08.959	2026-02-10 09:41:08.959	86	86	High	46	290
296	2026-02-10 09:41:08.977	2026-02-10 09:41:08.977	86	86	Tight	46	295
297	2026-02-10 09:41:08.981	2026-02-10 09:41:08.981	86	86	Loose	46	295
299	2026-02-10 09:41:08.991	2026-02-10 09:41:08.991	86	86	Ok	46	298
300	2026-02-10 09:41:08.994	2026-02-10 09:41:08.994	86	86	Not Ok	46	298
302	2026-02-10 09:41:09.001	2026-02-10 09:41:09.001	86	86	Good	46	301
303	2026-02-10 09:41:09.003	2026-02-10 09:41:09.003	86	86	Worn	46	301
304	2026-02-10 09:41:09.004	2026-02-10 09:41:09.004	86	86	Damaged	46	301
306	2026-02-10 09:41:09.012	2026-02-10 09:41:09.012	86	86	Low	46	305
307	2026-02-10 09:41:09.014	2026-02-10 09:41:09.014	86	86	Normal	46	305
308	2026-02-10 09:41:09.016	2026-02-10 09:41:09.016	86	86	High	46	305
311	2026-02-10 09:41:09.026	2026-02-10 09:41:09.026	86	86	Tight	46	310
312	2026-02-10 09:41:09.028	2026-02-10 09:41:09.028	86	86	Loose	46	310
314	2026-02-10 09:41:09.035	2026-02-10 09:41:09.035	86	86	Ok	46	313
315	2026-02-10 09:41:09.037	2026-02-10 09:41:09.037	86	86	Not Ok	46	313
317	2026-02-10 09:41:09.044	2026-02-10 09:41:09.044	86	86	Good	46	316
318	2026-02-10 09:41:09.046	2026-02-10 09:41:09.046	86	86	Worn	46	316
319	2026-02-10 09:41:09.048	2026-02-10 09:41:09.048	86	86	Damaged	46	316
375	2026-02-11 10:50:09.91	2026-02-11 10:50:09.91	86	86	Low	46	374
376	2026-02-11 10:50:09.916	2026-02-11 10:50:09.916	86	86	Normal	46	374
377	2026-02-11 10:50:09.918	2026-02-11 10:50:09.918	86	86	High	46	374
380	2026-02-11 10:50:09.93	2026-02-11 10:50:09.93	86	86	Tight	46	379
381	2026-02-11 10:50:09.932	2026-02-11 10:50:09.932	86	86	Loose	46	379
383	2026-02-11 10:50:09.941	2026-02-11 10:50:09.941	86	86	Ok	46	382
384	2026-02-11 10:50:09.942	2026-02-11 10:50:09.942	86	86	Not Ok	46	382
386	2026-02-11 10:50:09.948	2026-02-11 10:50:09.948	86	86	Good	46	385
387	2026-02-11 10:50:09.95	2026-02-11 10:50:09.95	86	86	Worn	46	385
388	2026-02-11 10:50:09.951	2026-02-11 10:50:09.951	86	86	Damaged	46	385
390	2026-02-11 10:50:09.957	2026-02-11 10:50:09.957	86	86	Low	46	389
391	2026-02-11 10:50:09.958	2026-02-11 10:50:09.958	86	86	Normal	46	389
392	2026-02-11 10:50:09.96	2026-02-11 10:50:09.96	86	86	High	46	389
395	2026-02-11 10:50:09.969	2026-02-11 10:50:09.969	86	86	Tight	46	394
396	2026-02-11 10:50:09.97	2026-02-11 10:50:09.97	86	86	Loose	46	394
398	2026-02-11 10:50:09.975	2026-02-11 10:50:09.975	86	86	Ok	46	397
399	2026-02-11 10:50:09.977	2026-02-11 10:50:09.977	86	86	Not Ok	46	397
401	2026-02-11 10:50:09.982	2026-02-11 10:50:09.982	86	86	Good	46	400
402	2026-02-11 10:50:09.984	2026-02-11 10:50:09.984	86	86	Worn	46	400
403	2026-02-11 10:50:09.985	2026-02-11 10:50:09.985	86	86	Damaged	46	400
405	2026-02-11 10:50:09.991	2026-02-11 10:50:09.991	86	86	Low	46	404
406	2026-02-11 10:50:09.992	2026-02-11 10:50:09.992	86	86	Normal	46	404
407	2026-02-11 10:50:09.993	2026-02-11 10:50:09.993	86	86	High	46	404
410	2026-02-11 10:50:10.005	2026-02-11 10:50:10.005	86	86	Tight	46	409
411	2026-02-11 10:50:10.007	2026-02-11 10:50:10.007	86	86	Loose	46	409
413	2026-02-11 10:50:10.014	2026-02-11 10:50:10.014	86	86	Ok	46	412
414	2026-02-11 10:50:10.016	2026-02-11 10:50:10.016	86	86	Not Ok	46	412
416	2026-02-11 10:50:10.021	2026-02-11 10:50:10.021	86	86	Good	46	415
417	2026-02-11 10:50:10.022	2026-02-11 10:50:10.022	86	86	Worn	46	415
418	2026-02-11 10:50:10.024	2026-02-11 10:50:10.024	86	86	Damaged	46	415
435	2026-02-11 11:53:59.462	2026-02-11 11:53:59.462	86	86	High	46	434
436	2026-02-11 11:53:59.463	2026-02-11 11:53:59.463	86	86	Normal	46	434
437	2026-02-11 11:53:59.465	2026-02-11 11:53:59.465	86	86	Low	46	434
440	2026-02-11 11:53:59.474	2026-02-11 11:53:59.474	86	86	Loose	46	439
441	2026-02-11 11:53:59.476	2026-02-11 11:53:59.476	86	86	Tight	46	439
443	2026-02-11 11:53:59.482	2026-02-11 11:53:59.482	86	86	Not Ok	46	442
444	2026-02-11 11:53:59.483	2026-02-11 11:53:59.483	86	86	Ok	46	442
446	2026-02-11 11:53:59.489	2026-02-11 11:53:59.489	86	86	Damaged	46	445
447	2026-02-11 11:53:59.491	2026-02-11 11:53:59.491	86	86	Worn	46	445
448	2026-02-11 11:53:59.492	2026-02-11 11:53:59.492	86	86	Good	46	445
450	2026-02-11 11:53:59.498	2026-02-11 11:53:59.498	86	86	High	46	449
451	2026-02-11 11:53:59.499	2026-02-11 11:53:59.499	86	86	Normal	46	449
452	2026-02-11 11:53:59.501	2026-02-11 11:53:59.501	86	86	Low	46	449
455	2026-02-11 11:53:59.509	2026-02-11 11:53:59.509	86	86	Loose	46	454
456	2026-02-11 11:53:59.511	2026-02-11 11:53:59.511	86	86	Tight	46	454
458	2026-02-11 11:53:59.516	2026-02-11 11:53:59.516	86	86	Not Ok	46	457
459	2026-02-11 11:53:59.517	2026-02-11 11:53:59.517	86	86	Ok	46	457
461	2026-02-11 11:53:59.524	2026-02-11 11:53:59.524	86	86	Damaged	46	460
462	2026-02-11 11:53:59.526	2026-02-11 11:53:59.526	86	86	Worn	46	460
463	2026-02-11 11:53:59.528	2026-02-11 11:53:59.528	86	86	Good	46	460
465	2026-02-11 11:53:59.533	2026-02-11 11:53:59.533	86	86	High	46	464
466	2026-02-11 11:53:59.536	2026-02-11 11:53:59.536	86	86	Normal	46	464
467	2026-02-11 11:53:59.537	2026-02-11 11:53:59.537	86	86	Low	46	464
470	2026-02-11 11:53:59.546	2026-02-11 11:53:59.546	86	86	Loose	46	469
471	2026-02-11 11:53:59.548	2026-02-11 11:53:59.548	86	86	Tight	46	469
473	2026-02-11 11:53:59.553	2026-02-11 11:53:59.553	86	86	Not Ok	46	472
474	2026-02-11 11:53:59.555	2026-02-11 11:53:59.555	86	86	Ok	46	472
476	2026-02-11 11:53:59.56	2026-02-11 11:53:59.56	86	86	Damaged	46	475
477	2026-02-11 11:53:59.561	2026-02-11 11:53:59.561	86	86	Worn	46	475
478	2026-02-11 11:53:59.563	2026-02-11 11:53:59.563	86	86	Good	46	475
497	2026-02-11 12:10:47.894	2026-02-11 12:10:47.894	95	95	Low	46	496
498	2026-02-11 12:10:47.896	2026-02-11 12:10:47.896	95	95	Normal	46	496
499	2026-02-11 12:10:47.897	2026-02-11 12:10:47.897	95	95	High	46	496
502	2026-02-11 12:10:47.907	2026-02-11 12:10:47.907	95	95	Tight	46	501
503	2026-02-11 12:10:47.909	2026-02-11 12:10:47.909	95	95	Loose	46	501
505	2026-02-11 12:10:47.915	2026-02-11 12:10:47.915	95	95	Ok	46	504
506	2026-02-11 12:10:47.916	2026-02-11 12:10:47.916	95	95	Not Ok	46	504
508	2026-02-11 12:10:47.922	2026-02-11 12:10:47.922	95	95	Good	46	507
509	2026-02-11 12:10:47.923	2026-02-11 12:10:47.923	95	95	Worn	46	507
510	2026-02-11 12:10:47.924	2026-02-11 12:10:47.924	95	95	Damaged	46	507
512	2026-02-11 12:10:47.929	2026-02-11 12:10:47.929	95	95	Low	46	511
513	2026-02-11 12:10:47.931	2026-02-11 12:10:47.931	95	95	Normal	46	511
514	2026-02-11 12:10:47.933	2026-02-11 12:10:47.933	95	95	High	46	511
517	2026-02-11 12:10:47.941	2026-02-11 12:10:47.941	95	95	Tight	46	516
518	2026-02-11 12:10:47.944	2026-02-11 12:10:47.944	95	95	Loose	46	516
520	2026-02-11 12:10:47.952	2026-02-11 12:10:47.952	95	95	Ok	46	519
521	2026-02-11 12:10:47.953	2026-02-11 12:10:47.953	95	95	Not Ok	46	519
523	2026-02-11 12:10:47.958	2026-02-11 12:10:47.958	95	95	Good	46	522
524	2026-02-11 12:10:47.959	2026-02-11 12:10:47.959	95	95	Worn	46	522
525	2026-02-11 12:10:47.961	2026-02-11 12:10:47.961	95	95	Damaged	46	522
527	2026-02-11 12:10:47.967	2026-02-11 12:10:47.967	95	95	Low	46	526
528	2026-02-11 12:10:47.969	2026-02-11 12:10:47.969	95	95	Normal	46	526
529	2026-02-11 12:10:47.97	2026-02-11 12:10:47.97	95	95	High	46	526
532	2026-02-11 12:10:47.978	2026-02-11 12:10:47.978	95	95	Tight	46	531
533	2026-02-11 12:10:47.979	2026-02-11 12:10:47.979	95	95	Loose	46	531
535	2026-02-11 12:10:47.984	2026-02-11 12:10:47.984	95	95	Ok	46	534
536	2026-02-11 12:10:47.985	2026-02-11 12:10:47.985	95	95	Not Ok	46	534
538	2026-02-11 12:10:47.989	2026-02-11 12:10:47.989	95	95	Good	46	537
539	2026-02-11 12:10:47.99	2026-02-11 12:10:47.99	95	95	Worn	46	537
540	2026-02-11 12:10:47.992	2026-02-11 12:10:47.992	95	95	Damaged	46	537
578	2026-02-12 10:49:34.67	2026-02-12 10:49:34.67	86	86	High	46	577
579	2026-02-12 10:49:34.675	2026-02-12 10:49:34.675	86	86	Normal	46	577
580	2026-02-12 10:49:34.681	2026-02-12 10:49:34.681	86	86	Low	46	577
583	2026-02-12 10:49:34.777	2026-02-12 10:49:34.777	86	86	Loose	46	582
584	2026-02-12 10:49:34.783	2026-02-12 10:49:34.783	86	86	Tight	46	582
586	2026-02-12 10:49:34.803	2026-02-12 10:49:34.803	86	86	Not Ok	46	585
587	2026-02-12 10:49:34.806	2026-02-12 10:49:34.806	86	86	Ok	46	585
589	2026-02-12 10:49:34.822	2026-02-12 10:49:34.822	86	86	Damaged	46	588
590	2026-02-12 10:49:34.825	2026-02-12 10:49:34.825	86	86	Worn	46	588
591	2026-02-12 10:49:34.831	2026-02-12 10:49:34.831	86	86	Good	46	588
593	2026-02-12 10:49:34.852	2026-02-12 10:49:34.852	86	86	High	46	592
594	2026-02-12 10:49:34.857	2026-02-12 10:49:34.857	86	86	Normal	46	592
595	2026-02-12 10:49:34.863	2026-02-12 10:49:34.863	86	86	Low	46	592
598	2026-02-12 10:49:34.897	2026-02-12 10:49:34.897	86	86	Loose	46	597
599	2026-02-12 10:49:34.904	2026-02-12 10:49:34.904	86	86	Tight	46	597
601	2026-02-12 10:49:34.92	2026-02-12 10:49:34.92	86	86	Not Ok	46	600
602	2026-02-12 10:49:34.927	2026-02-12 10:49:34.927	86	86	Ok	46	600
604	2026-02-12 10:49:34.94	2026-02-12 10:49:34.94	86	86	Damaged	46	603
605	2026-02-12 10:49:34.942	2026-02-12 10:49:34.942	86	86	Worn	46	603
606	2026-02-12 10:49:34.947	2026-02-12 10:49:34.947	86	86	Good	46	603
608	2026-02-12 10:49:34.959	2026-02-12 10:49:34.959	86	86	High	46	607
609	2026-02-12 10:49:34.963	2026-02-12 10:49:34.963	86	86	Normal	46	607
610	2026-02-12 10:49:34.967	2026-02-12 10:49:34.967	86	86	Low	46	607
613	2026-02-12 10:49:34.982	2026-02-12 10:49:34.982	86	86	Loose	46	612
614	2026-02-12 10:49:34.985	2026-02-12 10:49:34.985	86	86	Tight	46	612
616	2026-02-12 10:49:34.997	2026-02-12 10:49:34.997	86	86	Not Ok	46	615
617	2026-02-12 10:49:34.999	2026-02-12 10:49:34.999	86	86	Ok	46	615
619	2026-02-12 10:49:35.008	2026-02-12 10:49:35.008	86	86	Damaged	46	618
620	2026-02-12 10:49:35.01	2026-02-12 10:49:35.01	86	86	Worn	46	618
621	2026-02-12 10:49:35.013	2026-02-12 10:49:35.013	86	86	Good	46	618
950	2026-03-03 09:36:17.961	2026-03-03 09:36:17.961	95	95	Low	46	949
951	2026-03-03 09:36:17.964	2026-03-03 09:36:17.964	95	95	Normal	46	949
952	2026-03-03 09:36:17.966	2026-03-03 09:36:17.966	95	95	High	46	949
955	2026-03-03 09:36:18.057	2026-03-03 09:36:18.057	95	95	Tight	46	954
956	2026-03-03 09:36:18.064	2026-03-03 09:36:18.064	95	95	Loose	46	954
958	2026-03-03 09:36:18.079	2026-03-03 09:36:18.079	95	95	Ok	46	957
959	2026-03-03 09:36:18.085	2026-03-03 09:36:18.085	95	95	Not Ok	46	957
961	2026-03-03 09:36:18.096	2026-03-03 09:36:18.096	95	95	Good	46	960
962	2026-03-03 09:36:18.1	2026-03-03 09:36:18.1	95	95	Worn	46	960
963	2026-03-03 09:36:18.102	2026-03-03 09:36:18.102	95	95	Damaged	46	960
965	2026-03-03 09:36:18.115	2026-03-03 09:36:18.115	95	95	Low	46	964
966	2026-03-03 09:36:18.12	2026-03-03 09:36:18.12	95	95	Normal	46	964
967	2026-03-03 09:36:18.122	2026-03-03 09:36:18.122	95	95	High	46	964
970	2026-03-03 09:36:18.142	2026-03-03 09:36:18.142	95	95	Tight	46	969
971	2026-03-03 09:36:18.144	2026-03-03 09:36:18.144	95	95	Loose	46	969
973	2026-03-03 09:36:18.155	2026-03-03 09:36:18.155	95	95	Ok	46	972
974	2026-03-03 09:36:18.159	2026-03-03 09:36:18.159	95	95	Not Ok	46	972
976	2026-03-03 09:36:18.169	2026-03-03 09:36:18.169	95	95	Damaged	46	975
977	2026-03-03 09:36:18.173	2026-03-03 09:36:18.173	95	95	Worn	46	975
978	2026-03-03 09:36:18.176	2026-03-03 09:36:18.176	95	95	Good	46	975
980	2026-03-03 09:36:18.188	2026-03-03 09:36:18.188	95	95	High	46	979
981	2026-03-03 09:36:18.192	2026-03-03 09:36:18.192	95	95	Normal	46	979
982	2026-03-03 09:36:18.194	2026-03-03 09:36:18.194	95	95	Low	46	979
985	2026-03-03 09:36:18.207	2026-03-03 09:36:18.207	95	95	Loose	46	984
986	2026-03-03 09:36:18.21	2026-03-03 09:36:18.21	95	95	Tight	46	984
988	2026-03-03 09:36:18.226	2026-03-03 09:36:18.226	95	95	Not Ok	46	987
989	2026-03-03 09:36:18.231	2026-03-03 09:36:18.231	95	95	Ok	46	987
991	2026-03-03 09:36:18.242	2026-03-03 09:36:18.242	95	95	Damaged	46	990
992	2026-03-03 09:36:18.246	2026-03-03 09:36:18.246	95	95	Worn	46	990
993	2026-03-03 09:36:18.249	2026-03-03 09:36:18.249	95	95	Good	46	990
\.


--
-- Data for Name: team; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.team (id, created_at, updated_at, created_by, updated_by, description, name, company_id) FROM stdin;
78	2026-01-08 10:37:00.331	2026-01-08 10:37:00.331	76	76	\N	test	46
228	2026-02-06 09:15:49.754	2026-02-06 09:15:49.754	86	86	\N	Mechanical Maintenance	46
227	2026-02-06 09:07:27.733	2026-02-06 09:18:30.404	86	86	\N	Electrical Maintenance	46
229	2026-02-06 09:19:54.199	2026-02-06 09:19:54.199	86	86	\N	Instrumentation Maintenance	46
\.


--
-- Data for Name: time_category; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.time_category (id, created_at, updated_at, created_by, updated_by, name, company_settings_id, description, is_demo) FROM stdin;
190	2026-02-02 09:59:28.408	2026-02-02 10:00:59.352	86	86	Response Time	47	Time elapsed from when a Work Order is assigned to a technician until the technician starts attending the equipment at site.\n\nPurpose\nMeasures maintenance readiness and response efficiency during breakdowns.\nUsed For\nBreakdown SLAs\nShift-wise response analysis\nSeason downtime control	f
191	2026-02-02 10:01:23.911	2026-02-02 10:01:23.911	86	86	Inspection / Diagnosis Time	47	Time spent inspecting equipment, analyzing symptoms, troubleshooting, and identifying the root cause of failure before starting physical repair work.	f
192	2026-02-02 10:01:37.984	2026-02-02 10:01:37.984	86	86	Wrench Time	47	Actual hands-on time spent performing physical maintenance or repair activities on the equipment, excluding waiting or delay periods.	f
193	2026-02-02 10:02:01.332	2026-02-02 10:02:01.332	86	86	Quality Control Time	47	Time spent verifying, testing, trial-running, and confirming that maintenance or repair work has been completed correctly and equipment is operating as intended.	f
194	2026-02-02 10:02:18.523	2026-02-02 10:02:18.523	86	86	Calibration Time	47	Time spent calibrating instruments, sensors, meters, and control devices to ensure accuracy and compliance with operational standards.	f
\.


--
-- Data for Name: ui_configuration; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.ui_configuration (id, requests, locations, meters, vendors_and_customers, company_settings_id) FROM stdin;
30	t	t	t	t	2
75	t	t	t	t	47
\.


--
-- Data for Name: user_invitation; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.user_invitation (id, created_at, updated_at, created_by, updated_by, email, role_id) FROM stdin;
32	2026-01-08 10:00:42.565	2026-01-08 10:00:42.565	\N	\N	superadmin@test.com	31
25	2026-01-08 11:18:27.407526	2026-01-08 11:18:27.407526	\N	\N	test@glentec.com	44
\.


--
-- Data for Name: user_settings; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.user_settings (id, email_notified, email_updates_for_purchase_orders, email_updates_for_requests, email_updates_for_work_orders, stats_for_assigned_work_orders) FROM stdin;
34	t	t	t	t	t
77	t	t	t	t	t
81	t	t	t	t	t
90	t	t	t	t	t
92	t	t	t	t	t
94	t	t	t	t	t
96	t	t	t	t	t
87	t	t	t	t	t
\.


--
-- Data for Name: vendor; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.vendor (id, created_at, updated_at, created_by, updated_by, address, email, name, phone, website, company_name, description, rate, vendor_type, company_id, is_demo) FROM stdin;
230	2026-02-06 09:21:45.575	2026-02-06 09:21:45.575	86	86	\N	\N	Electrical Spares Vendor	\N	\N	Electrical Spares	\N	0	Electrical	46	f
231	2026-02-06 09:22:24.483	2026-02-06 09:22:24.483	86	86	\N	\N	Instrumentation Vendor	\N	\N	Instrumentation Vendor	\N	0	\N	46	f
232	2026-02-06 09:22:52.858	2026-02-06 09:22:52.858	86	86	\N	\N	Electrical Repair Vendor	\N	\N	Electrical Repair Vendor	\N	0	\N	46	f
233	2026-02-06 09:23:07.767	2026-02-06 09:23:07.767	86	86	\N	\N	Civil Vendor	\N	\N	Civil Vendor	\N	0	\N	46	f
234	2026-02-06 09:23:27.133	2026-02-06 09:23:27.133	86	86	\N	\N	Mechanical Vendor	\N	\N	Mechanical Vendor	\N	0	\N	46	f
\.


--
-- Data for Name: verification_token; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.verification_token (id, created_at, expiry_date, token, user_id, payload) FROM stdin;
\.


--
-- Data for Name: work_order; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.work_order (id, created_at, updated_at, created_by, updated_by, description, due_date, estimated_duration, priority, required_signature, title, archived, completed_on, feedback, status, company_id, asset_id, category_id, image_id, location_id, primary_user_id, team_id, completed_by_id, parent_preventive_maintenance_id, parent_request_id, signature_id, first_time_to_react, estimated_start_date, custom_id, signature, is_demo) FROM stdin;
847	2026-02-25 12:15:13.085	2026-02-25 12:15:13.085	\N	\N	Cane Unloader Daily Inspection	2026-03-27 12:15:13.082	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000015	\N	f
864	2026-02-26 12:15:13.092	2026-02-26 12:15:13.092	\N	\N	Cane Unloader Daily Inspection	2026-03-28 12:15:13.087	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000016	\N	f
881	2026-02-27 12:15:13.084	2026-02-27 12:15:13.084	\N	\N	Cane Unloader Daily Inspection	2026-03-29 12:15:13.081	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000017	\N	f
898	2026-02-28 12:15:13.084	2026-02-28 12:15:13.084	\N	\N	Cane Unloader Daily Inspection	2026-03-30 12:15:13.08	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000018	\N	f
915	2026-03-01 12:15:13.088	2026-03-01 12:15:13.088	\N	\N	Cane Unloader Daily Inspection	2026-03-31 12:15:13.085	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000019	\N	f
336	2026-02-10 12:41:26.132	2026-02-11 08:53:56.829	86	86	Preventive Maintenance for Cane Unloader	2026-02-11 00:00:00	1	3	t	PM for Cane Unloader Shift - II	f	2026-02-11 08:53:56.826	Done	3	46	265	165	\N	223	95	\N	86	\N	\N	\N	2026-02-10 12:46:46.215	\N	WO000002	data:image/png;base64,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	f
361	2026-02-11 08:07:59.145	2026-02-11 12:06:37.212	86	95	Urgent electrical issue in Cane Unloader	\N	0	3	f	Urgent electrical issue in Cane Unloader	f	\N	\N	1	46	266	166	\N	223	93	227	\N	\N	350	\N	2026-02-11 12:06:37.209	\N	WO000003	\N	f
932	2026-03-02 12:15:13.084	2026-03-02 12:15:13.084	\N	\N	Cane Unloader Daily Inspection	2026-04-01 12:15:13.081	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000020	\N	f
556	2026-02-11 12:15:13.037	2026-02-12 11:04:28.943	\N	86	Cane Unloader Daily Inspection	2026-03-13 12:15:13.035	1	3	f	Cane Unloader Daily Inspection	f	2026-02-12 11:04:28.918	Done with few issues	3	46	265	165	639	223	95	229	86	372	\N	\N	2026-02-11 12:16:15.34	\N	WO000004	\N	f
272	2026-02-10 09:41:08.171	2026-02-12 11:12:20.687	86	86	Preventive Maintenance for Cane Unloader	2026-02-11 03:30:17	2	3	t	PM for Cane Unloader Shift - I	f	2026-02-12 11:12:20.685	Done Inspection	3	46	265	165	\N	223	93	228	86	\N	\N	\N	2026-02-10 11:17:51.78	2026-02-11 03:30:00	WO000001	data:image/png;base64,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CGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSkAQM6vDpbEECBAgQIAAAQIECAhinAMECBAgQIAAAQIECMxKQBAzq8OlsQQIECBAgAABAgQICGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSkAQM6vDpbEECBAgQIAAAQIECAhinAMECBAgQIAAAQIECMxKQBAzq8OlsQQIECBAgAABAgQICGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSkAQM6vDpbEECBAgQIAAAQIECAhinAMECBAgQIAAAQIECMxKQBAzq8OlsQQIECBAgAABAgQICGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSkAQM6vDpbEECBAgQIAAAQIECAhinAMECBAgQIAAAQIECMxKQBAzq8OlsQQIECBAgAABAgQICGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSkAQM6vDpbEECBAgQIAAAQIECAhinAMECBAgQIAAAQIECMxKQBAzq8OlsQQIECBAgAABAgQICGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSkAQM6vDpbEECBAgQIAAAQIECAhinAMECBAgQIAAAQIECMxKQBAzq8OlsQQIECBAgAABAgQICGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSuD/AXFagoU8K8bkAAAAAElFTkSuQmCC	f
656	2026-02-12 12:15:13.173	2026-02-13 06:29:02.044	\N	95	Cane Unloader Daily Inspection	2026-03-14 12:15:13.103	0	3	f	Cane Unloader Daily Inspection	f	2026-02-12 12:51:14.025	Check for the Workflow	1	46	265	165	\N	223	95	229	86	372	\N	\N	2026-02-12 12:48:45.309	\N	WO000005	\N	f
694	2026-02-13 12:15:13.174	2026-02-13 12:15:13.174	\N	\N	Cane Unloader Daily Inspection	2026-03-15 12:15:13.109	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000006	\N	f
711	2026-02-14 12:15:13.102	2026-02-14 12:15:13.102	\N	\N	Cane Unloader Daily Inspection	2026-03-16 12:15:13.092	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000007	\N	f
728	2026-02-15 12:15:13.233	2026-02-15 12:15:13.233	\N	\N	Cane Unloader Daily Inspection	2026-03-17 12:15:13.113	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000008	\N	f
745	2026-02-16 12:15:13.121	2026-02-16 12:15:13.121	\N	\N	Cane Unloader Daily Inspection	2026-03-18 12:15:13.106	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000009	\N	f
762	2026-02-17 12:15:13.089	2026-02-17 12:15:13.089	\N	\N	Cane Unloader Daily Inspection	2026-03-19 12:15:13.084	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000010	\N	f
779	2026-02-19 12:15:13.45	2026-02-19 12:15:13.45	\N	\N	Cane Unloader Daily Inspection	2026-03-21 12:15:13.3	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000011	\N	f
796	2026-02-20 12:15:13.088	2026-02-20 12:15:13.088	\N	\N	Cane Unloader Daily Inspection	2026-03-22 12:15:13.084	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000012	\N	f
813	2026-02-23 12:15:13.6	2026-02-23 12:15:13.6	\N	\N	Cane Unloader Daily Inspection	2026-03-25 12:15:13.388	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000013	\N	f
830	2026-02-24 12:15:13.101	2026-02-24 12:15:13.101	\N	\N	Cane Unloader Daily Inspection	2026-03-26 12:15:13.09	0	3	f	Cane Unloader Daily Inspection	f	\N	\N	0	46	265	165	\N	223	95	229	\N	372	\N	\N	\N	\N	WO000014	\N	f
\.


--
-- Data for Name: work_order_assigned_to; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.work_order_assigned_to (work_order_id, assigned_to_id) FROM stdin;
272	91
\.


--
-- Data for Name: work_order_aud; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.work_order_aud (rev, revtype, due_date, priority, estimated_duration, description, title, required_signature, image_id, category_id, location_id, team_id, primary_user_id, completed_by_id, completed_on, status, signature_id, archived, parent_request_id, feedback, parent_preventive_maintenance_id, due_date_mod, priority_mod, estimated_duration_mod, description_mod, title_mod, required_signature_mod, image_mod, category_mod, location_mod, team_mod, primary_user_mod, completed_by_mod, completed_on_mod, status_mod, signature_mod, archived_mod, parent_request_mod, feedback_mod, parent_preventive_maintenance_mod, asset_id, asset_mod, id, estimated_start_date, estimated_start_date_mod, custom_id, custom_id_mod, signature, is_demo, is_demo_mod) FROM stdin;
1	0	2026-02-11 03:30:17	3	2	Preventive Maintenance for Cane Unloader	PM for Cane Unloader	t	\N	165	223	228	93	\N	\N	0	\N	f	\N	\N	\N	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	f	265	t	272	2026-02-11 03:30:00	t	WO000001	t	\N	f	t
2	1	2026-02-11 03:30:17	3	2	Preventive Maintenance for Cane Unloader	PM for Cane Unloader	t	\N	165	223	228	93	\N	\N	1	\N	f	\N	\N	\N	f	f	f	f	f	f	f	f	f	f	f	f	f	t	f	f	f	f	f	265	f	272	2026-02-11 03:30:00	f	WO000001	f	\N	f	f
3	1	2026-02-11 03:30:17	3	2	Preventive Maintenance for Cane Unloader	PM for Cane Unloader Shift - I	t	\N	165	223	228	93	\N	\N	1	\N	f	\N	\N	\N	f	f	f	f	t	f	f	f	f	f	f	f	f	f	f	f	f	f	f	265	f	272	2026-02-11 03:30:00	f	WO000001	f	\N	f	f
4	0	2026-02-11 00:00:00	3	1	Preventive Maintenance for Cane Unloader	PM for Cane Unloader Shift - II	t	\N	165	223	\N	\N	\N	\N	0	\N	f	\N	\N	\N	t	t	t	t	t	t	f	t	t	f	f	f	f	t	f	t	f	f	f	265	t	336	\N	f	WO000002	t	\N	f	t
5	1	2026-02-11 00:00:00	3	1	Preventive Maintenance for Cane Unloader	PM for Cane Unloader Shift - II	t	\N	165	223	\N	\N	\N	\N	1	\N	f	\N	\N	\N	f	f	f	f	f	f	f	f	f	f	f	f	f	t	f	f	f	f	f	265	f	336	\N	f	WO000002	f	\N	f	f
6	1	2026-02-11 00:00:00	3	1	Preventive Maintenance for Cane Unloader	PM for Cane Unloader Shift - II	t	\N	165	223	\N	95	\N	\N	1	\N	f	\N	\N	\N	f	f	f	f	f	f	f	f	f	f	t	f	f	f	f	f	f	f	f	265	f	336	\N	f	WO000002	f	\N	f	f
7	0	\N	3	0	Urgent electrical issue in Cane Unloader	Urgent electrical issue in Cane Unloader	f	\N	166	223	227	93	\N	\N	0	\N	f	350	\N	\N	f	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	t	f	f	266	t	361	\N	f	WO000003	t	\N	f	t
8	1	2026-02-11 00:00:00	3	1	Preventive Maintenance for Cane Unloader	PM for Cane Unloader Shift - II	t	\N	165	223	\N	95	\N	\N	2	\N	f	\N	\N	\N	f	f	f	f	f	f	f	f	f	f	f	f	f	t	f	f	f	f	f	265	f	336	\N	f	WO000002	f	\N	f	f
9	1	2026-02-11 00:00:00	3	1	Preventive Maintenance for Cane Unloader	PM for Cane Unloader Shift - II	t	\N	165	223	\N	95	86	2026-02-11 08:53:56.826	3	\N	f	\N	Done	\N	f	f	f	f	f	f	f	f	f	f	f	t	t	t	t	f	f	t	f	265	f	336	\N	f	WO000002	f	data:image/png;base64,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	f	f
10	1	\N	3	0	Urgent electrical issue in Cane Unloader	Urgent electrical issue in Cane Unloader	f	\N	166	223	227	93	\N	\N	1	\N	f	350	\N	\N	f	f	f	f	f	f	f	f	f	f	f	f	f	t	f	f	f	f	f	266	f	361	\N	f	WO000003	f	\N	f	f
11	0	2026-03-13 12:15:13.035	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	556	\N	f	WO000004	t	\N	f	t
12	1	2026-03-13 12:15:13.035	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	1	\N	f	\N	\N	372	f	f	f	f	f	f	f	f	f	f	f	f	f	t	f	f	f	f	f	265	f	556	\N	f	WO000004	f	\N	f	f
13	1	2026-03-13 12:15:13.035	3	1	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	1	\N	f	\N	\N	372	f	f	t	f	f	f	f	f	f	f	f	f	f	f	f	f	f	f	f	265	f	556	\N	f	WO000004	f	\N	f	f
14	1	2026-03-13 12:15:13.035	3	1	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	639	165	223	229	95	\N	\N	1	\N	f	\N	\N	372	f	f	f	f	f	f	t	f	f	f	f	f	f	f	f	f	f	f	f	265	f	556	\N	f	WO000004	f	\N	f	f
15	1	2026-03-13 12:15:13.035	3	1	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	639	165	223	229	95	86	2026-02-12 11:04:28.918	3	\N	f	\N	Done with few issues	372	f	f	f	f	f	f	f	f	f	f	f	t	t	t	f	f	f	t	f	265	f	556	\N	f	WO000004	f	\N	f	f
16	1	2026-02-11 03:30:17	3	2	Preventive Maintenance for Cane Unloader	PM for Cane Unloader Shift - I	t	\N	165	223	228	93	86	2026-02-12 11:12:20.685	3	\N	f	\N	Done Inspection	\N	f	f	f	f	f	f	f	f	f	f	f	t	t	t	t	f	f	t	f	265	f	272	2026-02-11 03:30:00	f	WO000001	f	data:image/png;base64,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CGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSkAQM6vDpbEECBAgQIAAAQIECAhinAMECBAgQIAAAQIECMxKQBAzq8OlsQQIECBAgAABAgQICGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSkAQM6vDpbEECBAgQIAAAQIECAhinAMECBAgQIAAAQIECMxKQBAzq8OlsQQIECBAgAABAgQICGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSkAQM6vDpbEECBAgQIAAAQIECAhinAMECBAgQIAAAQIECMxKQBAzq8OlsQQIECBAgAABAgQICGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSkAQM6vDpbEECBAgQIAAAQIECAhinAMECBAgQIAAAQIECMxKQBAzq8OlsQQIECBAgAABAgQICGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSkAQM6vDpbEECBAgQIAAAQIECAhinAMECBAgQIAAAQIECMxKQBAzq8OlsQQIECBAgAABAgQICGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSkAQM6vDpbEECBAgQIAAAQIECAhinAMECBAgQIAAAQIECMxKQBAzq8OlsQQIECBAgAABAgQICGKcAwQIECBAgAABAgQIzEpAEDOrw6WxBAgQIECAAAECBAgIYpwDBAgQIECAAAECBAjMSuD/AXFagoU8K8bkAAAAAElFTkSuQmCC	f	f
17	0	2026-03-14 12:15:13.103	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	656	\N	f	WO000005	t	\N	f	t
18	1	2026-03-14 12:15:13.103	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	1	\N	f	\N	\N	372	f	f	f	f	f	f	f	f	f	f	f	f	f	t	f	f	f	f	f	265	f	656	\N	f	WO000005	f	\N	f	f
19	1	2026-03-14 12:15:13.103	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	86	2026-02-12 12:51:14.025	3	\N	f	\N	Check for the Workflow	372	f	f	f	f	f	f	f	f	f	f	f	t	t	t	f	f	f	t	f	265	f	656	\N	f	WO000005	f	\N	f	f
20	1	2026-03-14 12:15:13.103	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	86	2026-02-12 12:51:14.025	1	\N	f	\N	Check for the Workflow	372	f	f	f	f	f	f	f	f	f	f	f	f	f	t	f	f	f	f	f	265	f	656	\N	f	WO000005	f	\N	f	f
21	0	2026-03-15 12:15:13.109	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	694	\N	f	WO000006	t	\N	f	t
22	0	2026-03-16 12:15:13.092	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	711	\N	f	WO000007	t	\N	f	t
23	0	2026-03-17 12:15:13.113	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	728	\N	f	WO000008	t	\N	f	t
24	0	2026-03-18 12:15:13.106	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	745	\N	f	WO000009	t	\N	f	t
25	0	2026-03-19 12:15:13.084	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	762	\N	f	WO000010	t	\N	f	t
26	0	2026-03-21 12:15:13.3	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	779	\N	f	WO000011	t	\N	f	t
27	0	2026-03-22 12:15:13.084	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	796	\N	f	WO000012	t	\N	f	t
28	0	2026-03-25 12:15:13.388	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	813	\N	f	WO000013	t	\N	f	t
29	0	2026-03-26 12:15:13.09	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	830	\N	f	WO000014	t	\N	f	t
30	0	2026-03-27 12:15:13.082	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	847	\N	f	WO000015	t	\N	f	t
31	0	2026-03-28 12:15:13.087	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	864	\N	f	WO000016	t	\N	f	t
32	0	2026-03-29 12:15:13.081	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	881	\N	f	WO000017	t	\N	f	t
33	0	2026-03-30 12:15:13.08	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	898	\N	f	WO000018	t	\N	f	t
34	0	2026-03-31 12:15:13.085	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	915	\N	f	WO000019	t	\N	f	t
35	0	2026-04-01 12:15:13.081	3	0	Cane Unloader Daily Inspection	Cane Unloader Daily Inspection	f	\N	165	223	229	95	\N	\N	0	\N	f	\N	\N	372	t	t	t	t	t	t	f	t	t	t	t	f	f	t	f	t	f	f	t	265	t	932	\N	f	WO000020	t	\N	f	t
\.


--
-- Data for Name: work_order_category; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.work_order_category (id, created_at, updated_at, created_by, updated_by, name, company_settings_id, description, is_demo) FROM stdin;
165	2026-02-02 05:38:00.148	2026-02-02 05:39:12.792	86	86	Preventive	47	Scheduled maintenance activities performed to prevent equipment failures.	f
166	2026-02-02 05:38:08.226	2026-02-02 05:39:27.31	86	86	Corrective	47	Unplanned repairs or actions taken to restore equipment to working condition after a failure.	f
167	2026-02-02 05:38:15.981	2026-02-02 05:39:38.864	86	86	Predictive	47	Maintenance tasks based on condition monitoring and data analysis to predict potential issues.	f
168	2026-02-02 05:38:23.107	2026-02-02 05:39:48.986	86	86	Inspection	47	Routine checks and assessments of equipment condition.	f
169	2026-02-02 05:38:29.963	2026-02-02 05:40:00.114	86	86	Calibration	47	Activities to ensure equipment operates within specified parameters.	f
\.


--
-- Data for Name: work_order_configuration; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.work_order_configuration (id, company_settings_id) FROM stdin;
11	2
56	47
\.


--
-- Data for Name: work_order_customers; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.work_order_customers (work_order_id, customers_id) FROM stdin;
272	235
272	236
\.


--
-- Data for Name: work_order_files; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.work_order_files (work_order_id, files_id) FROM stdin;
336	364
556	640
272	648
656	681
\.


--
-- Data for Name: work_order_history; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.work_order_history (id, created_at, updated_at, created_by, updated_by, name, user_id, work_order_id) FROM stdin;
\.


--
-- Data for Name: work_order_meter_trigger; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.work_order_meter_trigger (id, created_at, updated_at, created_by, updated_by, description, due_date, estimated_duration, priority, required_signature, title, name, recurrent, trigger_condition, value, wait_before, company_id, asset_id, category_id, image_id, location_id, primary_user_id, team_id, meter_id, estimated_start_date) FROM stdin;
\.


--
-- Data for Name: work_order_meter_trigger_assigned_to; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.work_order_meter_trigger_assigned_to (work_order_meter_trigger_id, assigned_to_id) FROM stdin;
\.


--
-- Data for Name: work_order_meter_trigger_customers; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.work_order_meter_trigger_customers (work_order_meter_trigger_id, customers_id) FROM stdin;
\.


--
-- Data for Name: work_order_meter_trigger_files; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.work_order_meter_trigger_files (work_order_meter_trigger_id, files_id) FROM stdin;
\.


--
-- Data for Name: work_order_request_configuration; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.work_order_request_configuration (id, company_settings_id) FROM stdin;
3	2
48	47
\.


--
-- Data for Name: workflow; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.workflow (id, created_at, updated_at, created_by, updated_by, main_condition, company_id, action_id, title, enabled) FROM stdin;
1018	2026-03-04 07:02:51.163	2026-03-04 07:02:51.163	95	95	8	46	1017	Task_Bad	t
\.


--
-- Data for Name: workflow_action; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.workflow_action (id, created_at, updated_at, created_by, updated_by, priority, company_id, asset_id, checklist_id, location_id, team_id, user_id, asset_status, part_action, purchase_order_action, request_action, task_action, work_order_action, purchase_order_category_id, vendor_id, work_order_category_id, number_value, value) FROM stdin;
1017	2026-03-04 07:02:51.155	2026-03-04 07:02:51.155	95	95	\N	46	\N	\N	\N	\N	\N	1	\N	\N	\N	2	\N	\N	\N	\N	\N	\N
\.


--
-- Data for Name: workflow_condition; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.workflow_condition (id, created_at, updated_at, created_by, updated_by, created_time_end, created_time_start, priority, company_id, asset_id, location_id, team_id, user_id, label, number_value, part_condition, purchase_order_condition, purchase_order_status, request_condition, task_condition, value, work_order_condition, work_order_status, part_id, purchase_order_category_id, vendor_id, work_order_category_id, end_date, start_date) FROM stdin;
1016	2026-03-04 07:02:51.127	2026-03-04 07:02:51.127	95	95	\N	\N	\N	46	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	3	Damaged	\N	\N	\N	\N	\N	\N	\N	\N
\.


--
-- Data for Name: workflow_secondary_conditions; Type: TABLE DATA; Schema: public; Owner: rootUser
--

COPY public.workflow_secondary_conditions (workflow_id, secondary_conditions_id) FROM stdin;
1018	1016
\.


--
-- Name: custom_sequence_id_seq; Type: SEQUENCE SET; Schema: public; Owner: rootUser
--

SELECT pg_catalog.setval('public.custom_sequence_id_seq', 1, false);


--
-- Name: hibernate_sequence; Type: SEQUENCE SET; Schema: public; Owner: rootUser
--

SELECT pg_catalog.setval('public.hibernate_sequence', 1018, true);


--
-- Name: push_notification_token_id_seq; Type: SEQUENCE SET; Schema: public; Owner: rootUser
--

SELECT pg_catalog.setval('public.push_notification_token_id_seq', 11, false);


--
-- Name: revinfo_revision_id_seq; Type: SEQUENCE SET; Schema: public; Owner: rootUser
--

SELECT pg_catalog.setval('public.revinfo_revision_id_seq', 35, true);


--
-- Name: ui_configuration_id_seq; Type: SEQUENCE SET; Schema: public; Owner: rootUser
--

SELECT pg_catalog.setval('public.ui_configuration_id_seq', 1, false);


--
-- Name: verification_token_id_seq; Type: SEQUENCE SET; Schema: public; Owner: rootUser
--

SELECT pg_catalog.setval('public.verification_token_id_seq', 67, false);


--
-- Name: work_order_AUD_rev_seq; Type: SEQUENCE SET; Schema: public; Owner: rootUser
--

SELECT pg_catalog.setval('public."work_order_AUD_rev_seq"', 1, false);


--
-- Name: revinfo PK_revinfo; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.revinfo
    ADD CONSTRAINT "PK_revinfo" PRIMARY KEY (rev);


--
-- Name: work_order_aud PK_work_order_aud; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_aud
    ADD CONSTRAINT "PK_work_order_aud" PRIMARY KEY (id, rev);


--
-- Name: additional_cost additional_cost_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.additional_cost
    ADD CONSTRAINT additional_cost_pkey PRIMARY KEY (id);


--
-- Name: asset_category asset_category_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.asset_category
    ADD CONSTRAINT asset_category_pkey PRIMARY KEY (id);


--
-- Name: asset_downtime asset_downtime_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.asset_downtime
    ADD CONSTRAINT asset_downtime_pkey PRIMARY KEY (id);


--
-- Name: asset asset_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.asset
    ADD CONSTRAINT asset_pkey PRIMARY KEY (id);


--
-- Name: checklist checklist_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.checklist
    ADD CONSTRAINT checklist_pkey PRIMARY KEY (id);


--
-- Name: company company_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.company
    ADD CONSTRAINT company_pkey PRIMARY KEY (id);


--
-- Name: company_settings company_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.company_settings
    ADD CONSTRAINT company_settings_pkey PRIMARY KEY (id);


--
-- Name: cost_category cost_category_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.cost_category
    ADD CONSTRAINT cost_category_pkey PRIMARY KEY (id);


--
-- Name: currency currency_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.currency
    ADD CONSTRAINT currency_pkey PRIMARY KEY (id);


--
-- Name: custom_field custom_field_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.custom_field
    ADD CONSTRAINT custom_field_pkey PRIMARY KEY (id);


--
-- Name: custom_sequence custom_sequence_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.custom_sequence
    ADD CONSTRAINT custom_sequence_pkey PRIMARY KEY (id);


--
-- Name: customer customer_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT customer_pkey PRIMARY KEY (id);


--
-- Name: databasechangeloglock databasechangeloglock_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.databasechangeloglock
    ADD CONSTRAINT databasechangeloglock_pkey PRIMARY KEY (id);


--
-- Name: deprecation deprecation_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.deprecation
    ADD CONSTRAINT deprecation_pkey PRIMARY KEY (id);


--
-- Name: field_configuration field_configuration_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.field_configuration
    ADD CONSTRAINT field_configuration_pkey PRIMARY KEY (id);


--
-- Name: file file_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.file
    ADD CONSTRAINT file_pkey PRIMARY KEY (id);


--
-- Name: floor_plan floor_plan_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.floor_plan
    ADD CONSTRAINT floor_plan_pkey PRIMARY KEY (id);


--
-- Name: general_preferences general_preferences_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.general_preferences
    ADD CONSTRAINT general_preferences_pkey PRIMARY KEY (id);


--
-- Name: labor labor_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.labor
    ADD CONSTRAINT labor_pkey PRIMARY KEY (id);


--
-- Name: location location_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.location
    ADD CONSTRAINT location_pkey PRIMARY KEY (id);


--
-- Name: meter_category meter_category_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.meter_category
    ADD CONSTRAINT meter_category_pkey PRIMARY KEY (id);


--
-- Name: meter meter_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.meter
    ADD CONSTRAINT meter_pkey PRIMARY KEY (id);


--
-- Name: multi_parts multi_parts_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.multi_parts
    ADD CONSTRAINT multi_parts_pkey PRIMARY KEY (id);


--
-- Name: notification notification_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.notification
    ADD CONSTRAINT notification_pkey PRIMARY KEY (id);


--
-- Name: own_user own_user_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.own_user
    ADD CONSTRAINT own_user_pkey PRIMARY KEY (id);


--
-- Name: part_category part_category_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part_category
    ADD CONSTRAINT part_category_pkey PRIMARY KEY (id);


--
-- Name: part_consumption part_consumption_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part_consumption
    ADD CONSTRAINT part_consumption_pkey PRIMARY KEY (id);


--
-- Name: part part_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part
    ADD CONSTRAINT part_pkey PRIMARY KEY (id);


--
-- Name: part_quantity part_quantity_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part_quantity
    ADD CONSTRAINT part_quantity_pkey PRIMARY KEY (id);


--
-- Name: preventive_maintenance preventive_maintenance_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance
    ADD CONSTRAINT preventive_maintenance_pkey PRIMARY KEY (id);


--
-- Name: purchase_order_category purchase_order_category_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.purchase_order_category
    ADD CONSTRAINT purchase_order_category_pkey PRIMARY KEY (id);


--
-- Name: purchase_order purchase_order_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.purchase_order
    ADD CONSTRAINT purchase_order_pkey PRIMARY KEY (id);


--
-- Name: push_notification_token push_notification_token_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.push_notification_token
    ADD CONSTRAINT push_notification_token_pkey PRIMARY KEY (id);


--
-- Name: reading reading_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.reading
    ADD CONSTRAINT reading_pkey PRIMARY KEY (id);


--
-- Name: relation relation_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.relation
    ADD CONSTRAINT relation_pkey PRIMARY KEY (id);


--
-- Name: request request_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request
    ADD CONSTRAINT request_pkey PRIMARY KEY (id);


--
-- Name: role role_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.role
    ADD CONSTRAINT role_pkey PRIMARY KEY (id);


--
-- Name: schedule schedule_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.schedule
    ADD CONSTRAINT schedule_pkey PRIMARY KEY (id);


--
-- Name: subscription_change_request subscription_change_request_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.subscription_change_request
    ADD CONSTRAINT subscription_change_request_pkey PRIMARY KEY (id);


--
-- Name: subscription subscription_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.subscription
    ADD CONSTRAINT subscription_pkey PRIMARY KEY (id);


--
-- Name: subscription_plan subscription_plan_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.subscription_plan
    ADD CONSTRAINT subscription_plan_pkey PRIMARY KEY (id);


--
-- Name: super_account_relation super_account_relation_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.super_account_relation
    ADD CONSTRAINT super_account_relation_pkey PRIMARY KEY (id);


--
-- Name: task_base task_base_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.task_base
    ADD CONSTRAINT task_base_pkey PRIMARY KEY (id);


--
-- Name: task_option task_option_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.task_option
    ADD CONSTRAINT task_option_pkey PRIMARY KEY (id);


--
-- Name: task task_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.task
    ADD CONSTRAINT task_pkey PRIMARY KEY (id);


--
-- Name: team team_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.team
    ADD CONSTRAINT team_pkey PRIMARY KEY (id);


--
-- Name: time_category time_category_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.time_category
    ADD CONSTRAINT time_category_pkey PRIMARY KEY (id);


--
-- Name: ui_configuration ui_configuration_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.ui_configuration
    ADD CONSTRAINT ui_configuration_pkey PRIMARY KEY (id);


--
-- Name: checklist_task_bases uk_h7shuxfq9i72379fte8od4pdm; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.checklist_task_bases
    ADD CONSTRAINT uk_h7shuxfq9i72379fte8od4pdm UNIQUE (task_bases_id);


--
-- Name: currency uk_h84pd2rtr12isnifnj655rkra; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.currency
    ADD CONSTRAINT uk_h84pd2rtr12isnifnj655rkra UNIQUE (code);


--
-- Name: own_user uk_hw660abbm8lkw2m1ty1hhlkd7; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.own_user
    ADD CONSTRAINT uk_hw660abbm8lkw2m1ty1hhlkd7 UNIQUE (email);


--
-- Name: currency uk_ou8q9939fa4k88wjh17qwcmre; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.currency
    ADD CONSTRAINT uk_ou8q9939fa4k88wjh17qwcmre UNIQUE (name);


--
-- Name: workflow_secondary_conditions uk_qpmhueid5ujh87ujsfu30bq3e; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_secondary_conditions
    ADD CONSTRAINT uk_qpmhueid5ujh87ujsfu30bq3e UNIQUE (secondary_conditions_id);


--
-- Name: user_invitation user_invitation_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.user_invitation
    ADD CONSTRAINT user_invitation_pkey PRIMARY KEY (id);


--
-- Name: user_settings user_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.user_settings
    ADD CONSTRAINT user_settings_pkey PRIMARY KEY (id);


--
-- Name: vendor vendor_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.vendor
    ADD CONSTRAINT vendor_pkey PRIMARY KEY (id);


--
-- Name: verification_token verification_token_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.verification_token
    ADD CONSTRAINT verification_token_pkey PRIMARY KEY (id);


--
-- Name: work_order_category work_order_category_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_category
    ADD CONSTRAINT work_order_category_pkey PRIMARY KEY (id);


--
-- Name: work_order_configuration work_order_configuration_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_configuration
    ADD CONSTRAINT work_order_configuration_pkey PRIMARY KEY (id);


--
-- Name: work_order_history work_order_history_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_history
    ADD CONSTRAINT work_order_history_pkey PRIMARY KEY (id);


--
-- Name: work_order_meter_trigger work_order_meter_trigger_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger
    ADD CONSTRAINT work_order_meter_trigger_pkey PRIMARY KEY (id);


--
-- Name: work_order work_order_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order
    ADD CONSTRAINT work_order_pkey PRIMARY KEY (id);


--
-- Name: work_order_request_configuration work_order_request_configuration_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_request_configuration
    ADD CONSTRAINT work_order_request_configuration_pkey PRIMARY KEY (id);


--
-- Name: workflow_action workflow_action_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_action
    ADD CONSTRAINT workflow_action_pkey PRIMARY KEY (id);


--
-- Name: workflow_condition workflow_condition_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_condition
    ADD CONSTRAINT workflow_condition_pkey PRIMARY KEY (id);


--
-- Name: workflow workflow_pkey; Type: CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow
    ADD CONSTRAINT workflow_pkey PRIMARY KEY (id);


--
-- Name: idx_asset_part_asset_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_asset_part_asset_id ON public.t_asset_part_associations USING btree (id_asset);


--
-- Name: idx_asset_part_part_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_asset_part_part_id ON public.t_asset_part_associations USING btree (id_part);


--
-- Name: idx_asset_team_asset_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_asset_team_asset_id ON public.t_asset_team_associations USING btree (id_asset);


--
-- Name: idx_asset_user_user_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_asset_user_user_id ON public.t_asset_user_associations USING btree (id_user);


--
-- Name: idx_custom_sequence_company_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_custom_sequence_company_id ON public.custom_sequence USING btree (company_id);


--
-- Name: idx_customer_asset_asset_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_customer_asset_asset_id ON public.t_asset_customer_associations USING btree (id_asset);


--
-- Name: idx_customer_asset_customer_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_customer_asset_customer_id ON public.t_asset_customer_associations USING btree (id_customer);


--
-- Name: idx_customer_location_location_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_customer_location_location_id ON public.t_location_customer_associations USING btree (id_location);


--
-- Name: idx_customer_part_customer_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_customer_part_customer_id ON public.t_part_customer_associations USING btree (id_customer);


--
-- Name: idx_file_asset_asset_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_file_asset_asset_id ON public.t_asset_file_associations USING btree (id_asset);


--
-- Name: idx_file_asset_file_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_file_asset_file_id ON public.t_asset_file_associations USING btree (id_file);


--
-- Name: idx_file_location_file_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_file_location_file_id ON public.t_location_file_associations USING btree (id_file);


--
-- Name: idx_file_part_file_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_file_part_file_id ON public.t_part_file_associations USING btree (id_file);


--
-- Name: idx_file_request_file_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_file_request_file_id ON public.t_request_file_associations USING btree (id_file);


--
-- Name: idx_file_request_request_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_file_request_request_id ON public.t_request_file_associations USING btree (id_request);


--
-- Name: idx_file_work_order_file_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_file_work_order_file_id ON public.t_work_order_file_associations USING btree (id_file);


--
-- Name: idx_file_work_order_work_order_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_file_work_order_work_order_id ON public.t_work_order_file_associations USING btree (id_work_order);


--
-- Name: idx_location_customer_customer_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_location_customer_customer_id ON public.t_location_customer_associations USING btree (id_customer);


--
-- Name: idx_location_file_location_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_location_file_location_id ON public.t_location_file_associations USING btree (id_location);


--
-- Name: idx_location_team_location_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_location_team_location_id ON public.t_location_team_associations USING btree (id_location);


--
-- Name: idx_meter_user_meter_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_meter_user_meter_id ON public.t_meter_user_associations USING btree (id_meter);


--
-- Name: idx_meter_user_user_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_meter_user_user_id ON public.t_meter_user_associations USING btree (id_user);


--
-- Name: idx_part_customer_part_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_part_customer_part_id ON public.t_part_customer_associations USING btree (id_part);


--
-- Name: idx_part_file_part_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_part_file_part_id ON public.t_part_file_associations USING btree (id_part);


--
-- Name: idx_part_multi_parts_multi_parts_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_part_multi_parts_multi_parts_id ON public.t_multi_parts_part_associations USING btree (id_multi_parts);


--
-- Name: idx_part_multi_parts_part_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_part_multi_parts_part_id ON public.t_multi_parts_part_associations USING btree (id_part);


--
-- Name: idx_part_team_part_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_part_team_part_id ON public.t_part_team_associations USING btree (id_part);


--
-- Name: idx_part_team_team_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_part_team_team_id ON public.t_part_team_associations USING btree (id_team);


--
-- Name: idx_part_user_part_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_part_user_part_id ON public.t_part_user_associations USING btree (id_part);


--
-- Name: idx_part_vendor_part_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_part_vendor_part_id ON public.t_part_vendor_associations USING btree (id_part);


--
-- Name: idx_team_asset_team_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_team_asset_team_id ON public.t_asset_team_associations USING btree (id_team);


--
-- Name: idx_team_location_team_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_team_location_team_id ON public.t_location_team_associations USING btree (id_team);


--
-- Name: idx_user_asset_asset_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_user_asset_asset_id ON public.t_asset_user_associations USING btree (id_asset);


--
-- Name: idx_user_location_location_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_user_location_location_id ON public.t_location_user_associations USING btree (id_location);


--
-- Name: idx_user_location_user_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_user_location_user_id ON public.t_location_user_associations USING btree (id_user);


--
-- Name: idx_user_part_user_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_user_part_user_id ON public.t_part_user_associations USING btree (id_user);


--
-- Name: idx_user_team_team_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_user_team_team_id ON public.t_team_user_associations USING btree (id_team);


--
-- Name: idx_user_team_user_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_user_team_user_id ON public.t_team_user_associations USING btree (id_user);


--
-- Name: idx_vendor_asset_asset_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_vendor_asset_asset_id ON public.t_asset_vendor_associations USING btree (id_asset);


--
-- Name: idx_vendor_asset_vendor_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_vendor_asset_vendor_id ON public.t_asset_vendor_associations USING btree (id_vendor);


--
-- Name: idx_vendor_location_location_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_vendor_location_location_id ON public.t_location_vendor_associations USING btree (id_location);


--
-- Name: idx_vendor_location_vendor_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_vendor_location_vendor_id ON public.t_location_vendor_associations USING btree (id_vendor);


--
-- Name: idx_vendor_part_vendor_id; Type: INDEX; Schema: public; Owner: rootUser
--

CREATE INDEX idx_vendor_part_vendor_id ON public.t_part_vendor_associations USING btree (id_vendor);


--
-- Name: asset asset_no_cycle; Type: TRIGGER; Schema: public; Owner: rootUser
--

CREATE TRIGGER asset_no_cycle BEFORE INSERT OR UPDATE ON public.asset FOR EACH ROW WHEN ((new.parent_asset_id IS NOT NULL)) EXECUTE FUNCTION public.prevent_asset_cycle();


--
-- Name: location location_no_cycle; Type: TRIGGER; Schema: public; Owner: rootUser
--

CREATE TRIGGER location_no_cycle BEFORE INSERT OR UPDATE ON public.location FOR EACH ROW WHEN ((new.parent_location_id IS NOT NULL)) EXECUTE FUNCTION public.prevent_location_cycle();


--
-- Name: work_order_aud FK_work_order_AUD_category_id; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_aud
    ADD CONSTRAINT "FK_work_order_AUD_category_id" FOREIGN KEY (category_id) REFERENCES public.work_order_category(id) ON DELETE SET NULL;


--
-- Name: work_order_aud FK_work_order_AUD_completedBy_id; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_aud
    ADD CONSTRAINT "FK_work_order_AUD_completedBy_id" FOREIGN KEY (completed_by_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: work_order_aud FK_work_order_AUD_image_id; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_aud
    ADD CONSTRAINT "FK_work_order_AUD_image_id" FOREIGN KEY (image_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: work_order_aud FK_work_order_AUD_location_id; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_aud
    ADD CONSTRAINT "FK_work_order_AUD_location_id" FOREIGN KEY (location_id) REFERENCES public.location(id) ON DELETE SET NULL;


--
-- Name: work_order_aud FK_work_order_AUD_parentPreventiveMaintenance_id; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_aud
    ADD CONSTRAINT "FK_work_order_AUD_parentPreventiveMaintenance_id" FOREIGN KEY (parent_preventive_maintenance_id) REFERENCES public.preventive_maintenance(id) ON DELETE SET NULL;


--
-- Name: work_order_aud FK_work_order_AUD_parentRequest_id; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_aud
    ADD CONSTRAINT "FK_work_order_AUD_parentRequest_id" FOREIGN KEY (parent_request_id) REFERENCES public.request(id) ON DELETE SET NULL;


--
-- Name: work_order_aud FK_work_order_AUD_primaryUser_id; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_aud
    ADD CONSTRAINT "FK_work_order_AUD_primaryUser_id" FOREIGN KEY (primary_user_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: work_order_aud FK_work_order_AUD_signature_id; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_aud
    ADD CONSTRAINT "FK_work_order_AUD_signature_id" FOREIGN KEY (signature_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: work_order_aud FK_work_order_AUD_team_id; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_aud
    ADD CONSTRAINT "FK_work_order_AUD_team_id" FOREIGN KEY (team_id) REFERENCES public.team(id) ON DELETE SET NULL;


--
-- Name: t_team_user_associations fk18sbate5bpyyxby399j40x7re; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_team_user_associations
    ADD CONSTRAINT fk18sbate5bpyyxby399j40x7re FOREIGN KEY (id_user) REFERENCES public.own_user(id) ON DELETE CASCADE;


--
-- Name: t_part_customer_associations fk1lqox0hm74ii88ptyp0ks4hx6; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_part_customer_associations
    ADD CONSTRAINT fk1lqox0hm74ii88ptyp0ks4hx6 FOREIGN KEY (id_part) REFERENCES public.part(id) ON DELETE CASCADE;


--
-- Name: t_part_customer_associations fk1uem77bfgvi2e1a5bd2c9juoc; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_part_customer_associations
    ADD CONSTRAINT fk1uem77bfgvi2e1a5bd2c9juoc FOREIGN KEY (id_customer) REFERENCES public.customer(id) ON DELETE CASCADE;


--
-- Name: t_asset_team_associations fk1wctjv9n7v7os67th2j241t0s; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_asset_team_associations
    ADD CONSTRAINT fk1wctjv9n7v7os67th2j241t0s FOREIGN KEY (id_team) REFERENCES public.team(id) ON DELETE CASCADE;


--
-- Name: t_asset_file_associations fk20hrlr3c09srq7yt5ibdal2pv; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_asset_file_associations
    ADD CONSTRAINT fk20hrlr3c09srq7yt5ibdal2pv FOREIGN KEY (id_asset) REFERENCES public.asset(id) ON DELETE CASCADE;


--
-- Name: purchase_order fk20jcn7pw6hvx0uo0sh4y1d9xv; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.purchase_order
    ADD CONSTRAINT fk20jcn7pw6hvx0uo0sh4y1d9xv FOREIGN KEY (vendor_id) REFERENCES public.vendor(id) ON DELETE SET NULL;


--
-- Name: part_quantity fk21q7kq7mtnvshipi5oym9t2b3; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part_quantity
    ADD CONSTRAINT fk21q7kq7mtnvshipi5oym9t2b3 FOREIGN KEY (part_id) REFERENCES public.part(id) ON DELETE CASCADE;


--
-- Name: t_location_customer_associations fk26ljyp1uaoiw65qxqxtfr8i44; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_location_customer_associations
    ADD CONSTRAINT fk26ljyp1uaoiw65qxqxtfr8i44 FOREIGN KEY (id_customer) REFERENCES public.customer(id) ON DELETE CASCADE;


--
-- Name: meter_category fk26q7jqesxesg8d65hj8c9f1gv; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.meter_category
    ADD CONSTRAINT fk26q7jqesxesg8d65hj8c9f1gv FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: work_order_category fk29i1j8j23y946usq1eth5qf6a; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_category
    ADD CONSTRAINT fk29i1j8j23y946usq1eth5qf6a FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: purchase_order fk29o4jh7n4ttmsfh50ulu11hjg; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.purchase_order
    ADD CONSTRAINT fk29o4jh7n4ttmsfh50ulu11hjg FOREIGN KEY (category_id) REFERENCES public.purchase_order_category(id) ON DELETE SET NULL;


--
-- Name: role_view_other_permissions fk2o0cjn2xwd4jkb5bsukxlnod8; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.role_view_other_permissions
    ADD CONSTRAINT fk2o0cjn2xwd4jkb5bsukxlnod8 FOREIGN KEY (role_id) REFERENCES public.role(id) ON DELETE CASCADE;


--
-- Name: t_team_user_associations fk2p1ho57toyn0pe8vq0cgtd10o; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_team_user_associations
    ADD CONSTRAINT fk2p1ho57toyn0pe8vq0cgtd10o FOREIGN KEY (id_team) REFERENCES public.team(id) ON DELETE CASCADE;


--
-- Name: preventive_maintenance fk2r1291umxjxrddelq96v3pl4n; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance
    ADD CONSTRAINT fk2r1291umxjxrddelq96v3pl4n FOREIGN KEY (asset_id) REFERENCES public.asset(id) ON DELETE SET NULL;


--
-- Name: t_location_user_associations fk2vp8mot9fhshwsh8flivg2e61; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_location_user_associations
    ADD CONSTRAINT fk2vp8mot9fhshwsh8flivg2e61 FOREIGN KEY (id_location) REFERENCES public.location(id) ON DELETE CASCADE;


--
-- Name: workflow fk2yopr6sxpui8gj22yt1qlot2g; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow
    ADD CONSTRAINT fk2yopr6sxpui8gj22yt1qlot2g FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: preventive_maintenance fk3a3u3u7kqwtapl3lskjayyyrl; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance
    ADD CONSTRAINT fk3a3u3u7kqwtapl3lskjayyyrl FOREIGN KEY (schedule_id) REFERENCES public.schedule(id) ON DELETE SET NULL;


--
-- Name: role_delete_other_permissions fk3cjdng98d8kdkyhqniaatb1nq; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.role_delete_other_permissions
    ADD CONSTRAINT fk3cjdng98d8kdkyhqniaatb1nq FOREIGN KEY (role_id) REFERENCES public.role(id) ON DELETE CASCADE;


--
-- Name: request fk3j1uj2uh9af66u9jmfjtvraar; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request
    ADD CONSTRAINT fk3j1uj2uh9af66u9jmfjtvraar FOREIGN KEY (image_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: work_order_configuration fk3kl0h9w3re1oi0vl5k8rx1ojh; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_configuration
    ADD CONSTRAINT fk3kl0h9w3re1oi0vl5k8rx1ojh FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: work_order fk3rui6pnm8in4f41ck17h595kg; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order
    ADD CONSTRAINT fk3rui6pnm8in4f41ck17h595kg FOREIGN KEY (image_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: additional_cost fk3tboe213wgtlwl476ci6ue5ia; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.additional_cost
    ADD CONSTRAINT fk3tboe213wgtlwl476ci6ue5ia FOREIGN KEY (work_order_id) REFERENCES public.work_order(id) ON DELETE CASCADE;


--
-- Name: task fk40yui5s4d1qatg5yv31py6fr2; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.task
    ADD CONSTRAINT fk40yui5s4d1qatg5yv31py6fr2 FOREIGN KEY (task_base_id) REFERENCES public.task_base(id) ON DELETE SET NULL;


--
-- Name: work_order_meter_trigger_assigned_to fk42orqs7y05ghgkis54tathjv; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger_assigned_to
    ADD CONSTRAINT fk42orqs7y05ghgkis54tathjv FOREIGN KEY (work_order_meter_trigger_id) REFERENCES public.work_order_meter_trigger(id) ON DELETE SET NULL;


--
-- Name: work_order_meter_trigger_files fk48ipt6j68d2prhkoeo6tv7toc; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger_files
    ADD CONSTRAINT fk48ipt6j68d2prhkoeo6tv7toc FOREIGN KEY (files_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: work_order fk4b1ej5p5dfnnqb68te2pd9hx4; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order
    ADD CONSTRAINT fk4b1ej5p5dfnnqb68te2pd9hx4 FOREIGN KEY (category_id) REFERENCES public.work_order_category(id) ON DELETE SET NULL;


--
-- Name: labor fk4p8pded3s0v3w690dfbv829im; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.labor
    ADD CONSTRAINT fk4p8pded3s0v3w690dfbv829im FOREIGN KEY (time_category_id) REFERENCES public.time_category(id) ON DELETE SET NULL;


--
-- Name: preventive_maintenance fk53hdmxmgd3fjb2fjsh43d1irf; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance
    ADD CONSTRAINT fk53hdmxmgd3fjb2fjsh43d1irf FOREIGN KEY (location_id) REFERENCES public.location(id) ON DELETE SET NULL;


--
-- Name: meter fk578asjaixmqs7pn07tho2i1pc; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.meter
    ADD CONSTRAINT fk578asjaixmqs7pn07tho2i1pc FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: company_settings fk5bl8j09pkd2jw3tpg4nlx8x9g; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.company_settings
    ADD CONSTRAINT fk5bl8j09pkd2jw3tpg4nlx8x9g FOREIGN KEY (work_order_request_configuration_id) REFERENCES public.work_order_request_configuration(id) ON DELETE SET NULL;


--
-- Name: workflow fk5bqe81hkk7jfmavn55a8yvca7; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow
    ADD CONSTRAINT fk5bqe81hkk7jfmavn55a8yvca7 FOREIGN KEY (action_id) REFERENCES public.workflow_action(id) ON DELETE SET NULL;


--
-- Name: work_order_customers fk5c0105hu4penp7v2u9tmjg50w; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_customers
    ADD CONSTRAINT fk5c0105hu4penp7v2u9tmjg50w FOREIGN KEY (work_order_id) REFERENCES public.work_order(id) ON DELETE SET NULL;


--
-- Name: part_preventive_maintenances fk5cmcx8pexxynebufh9lh49vl6; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part_preventive_maintenances
    ADD CONSTRAINT fk5cmcx8pexxynebufh9lh49vl6 FOREIGN KEY (preventive_maintenances_id) REFERENCES public.preventive_maintenance(id) ON DELETE SET NULL;


--
-- Name: preventive_maintenance fk5uad3bfd5192xkt6u5lx1lhjw; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance
    ADD CONSTRAINT fk5uad3bfd5192xkt6u5lx1lhjw FOREIGN KEY (image_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: role fk5vkif568seghq1gpej2f64dne; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.role
    ADD CONSTRAINT fk5vkif568seghq1gpej2f64dne FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: request fk5w6no964jn5lpg4tpeugv8xx7; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request
    ADD CONSTRAINT fk5w6no964jn5lpg4tpeugv8xx7 FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: request_customers fk676vq0swlk6qsrpecgud7rdww; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request_customers
    ADD CONSTRAINT fk676vq0swlk6qsrpecgud7rdww FOREIGN KEY (customers_id) REFERENCES public.customer(id) ON DELETE SET NULL;


--
-- Name: t_multi_parts_part_associations fk68kd07kt2lpb0oach23f1spmm; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_multi_parts_part_associations
    ADD CONSTRAINT fk68kd07kt2lpb0oach23f1spmm FOREIGN KEY (id_multi_parts) REFERENCES public.multi_parts(id) ON DELETE CASCADE;


--
-- Name: t_part_user_associations fk690l6jljarx0xx5mq51qhgq64; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_part_user_associations
    ADD CONSTRAINT fk690l6jljarx0xx5mq51qhgq64 FOREIGN KEY (id_part) REFERENCES public.part(id) ON DELETE CASCADE;


--
-- Name: workflow_action fk6nkenbmcv4vyxw23kwm4ftgaq; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_action
    ADD CONSTRAINT fk6nkenbmcv4vyxw23kwm4ftgaq FOREIGN KEY (location_id) REFERENCES public.location(id) ON DELETE CASCADE;


--
-- Name: asset fk6qu6wqhpppa2w4y09l3tt4q56; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.asset
    ADD CONSTRAINT fk6qu6wqhpppa2w4y09l3tt4q56 FOREIGN KEY (parent_asset_id) REFERENCES public.asset(id) ON DELETE CASCADE;


--
-- Name: work_order_meter_trigger_customers fk6tm1ncq9jkxakgv2imdbwnntj; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger_customers
    ADD CONSTRAINT fk6tm1ncq9jkxakgv2imdbwnntj FOREIGN KEY (customers_id) REFERENCES public.customer(id) ON DELETE SET NULL;


--
-- Name: t_part_vendor_associations fk7d9ha6pxi5gajdqeds5ekdcw5; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_part_vendor_associations
    ADD CONSTRAINT fk7d9ha6pxi5gajdqeds5ekdcw5 FOREIGN KEY (id_part) REFERENCES public.part(id) ON DELETE CASCADE;


--
-- Name: workflow_condition fk7mrdl03tbxy73louegqmtff5y; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_condition
    ADD CONSTRAINT fk7mrdl03tbxy73louegqmtff5y FOREIGN KEY (team_id) REFERENCES public.team(id) ON DELETE CASCADE;


--
-- Name: role_edit_other_permissions fk7rf93e2irl5320ogujwr8wcgt; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.role_edit_other_permissions
    ADD CONSTRAINT fk7rf93e2irl5320ogujwr8wcgt FOREIGN KEY (role_id) REFERENCES public.role(id) ON DELETE CASCADE;


--
-- Name: meter fk7sr43v36jpwvqhwvuk0o8ob0w; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.meter
    ADD CONSTRAINT fk7sr43v36jpwvqhwvuk0o8ob0w FOREIGN KEY (image_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: t_part_user_associations fk82khjnm7mtmukbbuwnm5okidn; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_part_user_associations
    ADD CONSTRAINT fk82khjnm7mtmukbbuwnm5okidn FOREIGN KEY (id_user) REFERENCES public.own_user(id) ON DELETE CASCADE;


--
-- Name: customer fk86m32arbbnl01mtk7qjeqi0mu; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT fk86m32arbbnl01mtk7qjeqi0mu FOREIGN KEY (billing_currency_id) REFERENCES public.currency(id) ON DELETE SET NULL;


--
-- Name: work_order_meter_trigger fk87doqr843tj4vmxarqujm3sgy; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger
    ADD CONSTRAINT fk87doqr843tj4vmxarqujm3sgy FOREIGN KEY (meter_id) REFERENCES public.meter(id) ON DELETE CASCADE;


--
-- Name: time_category fk87e9ddkvokl4g0d787clik15c; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.time_category
    ADD CONSTRAINT fk87e9ddkvokl4g0d787clik15c FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: labor fk88ovjan75lbo5xk7k7omt0xb6; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.labor
    ADD CONSTRAINT fk88ovjan75lbo5xk7k7omt0xb6 FOREIGN KEY (work_order_id) REFERENCES public.work_order(id) ON DELETE CASCADE;


--
-- Name: work_order fk89batrcg5n0tvewqhad27e8oa; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order
    ADD CONSTRAINT fk89batrcg5n0tvewqhad27e8oa FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: t_meter_user_associations fk8ikpoqiwcc3i40wdfjl2dynv7; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_meter_user_associations
    ADD CONSTRAINT fk8ikpoqiwcc3i40wdfjl2dynv7 FOREIGN KEY (id_meter) REFERENCES public.meter(id) ON DELETE CASCADE;


--
-- Name: meter fk8jgoj4oi6b9sjqeuh9v592a6q; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.meter
    ADD CONSTRAINT fk8jgoj4oi6b9sjqeuh9v592a6q FOREIGN KEY (location_id) REFERENCES public.location(id) ON DELETE SET NULL;


--
-- Name: work_order_meter_trigger fk8ldob1vt7bg8dexi3p6x86sfo; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger
    ADD CONSTRAINT fk8ldob1vt7bg8dexi3p6x86sfo FOREIGN KEY (team_id) REFERENCES public.team(id) ON DELETE SET NULL;


--
-- Name: preventive_maintenance_files fk8mtccux67q9rtp914y4n7jvom; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance_files
    ADD CONSTRAINT fk8mtccux67q9rtp914y4n7jvom FOREIGN KEY (files_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: t_location_vendor_associations fk8qdsmekvft0a8cjricw0fyjeq; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_location_vendor_associations
    ADD CONSTRAINT fk8qdsmekvft0a8cjricw0fyjeq FOREIGN KEY (id_vendor) REFERENCES public.vendor(id) ON DELETE CASCADE;


--
-- Name: preventive_maintenance_assigned_to fk8s7h4xe4shx1myrlnum9wj23h; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance_assigned_to
    ADD CONSTRAINT fk8s7h4xe4shx1myrlnum9wj23h FOREIGN KEY (preventive_maintenance_id) REFERENCES public.preventive_maintenance(id) ON DELETE SET NULL;


--
-- Name: t_part_team_associations fk8xln4ekdxsmga312jsw9lqxg8; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_part_team_associations
    ADD CONSTRAINT fk8xln4ekdxsmga312jsw9lqxg8 FOREIGN KEY (id_team) REFERENCES public.team(id) ON DELETE CASCADE;


--
-- Name: notification fk99ahq0v75lcyyue9jk2jx01xh; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.notification
    ADD CONSTRAINT fk99ahq0v75lcyyue9jk2jx01xh FOREIGN KEY (user_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: company_settings fk9lv45cb6urv0o8r8sq1exw2rt; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.company_settings
    ADD CONSTRAINT fk9lv45cb6urv0o8r8sq1exw2rt FOREIGN KEY (general_preferences_id) REFERENCES public.general_preferences(id) ON DELETE SET NULL;


--
-- Name: general_preferences fk9of1ivg6k1wtws25cck4x7t50; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.general_preferences
    ADD CONSTRAINT fk9of1ivg6k1wtws25cck4x7t50 FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: location fk9s1sco601u8l6ptdxf432h4kb; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.location
    ADD CONSTRAINT fk9s1sco601u8l6ptdxf432h4kb FOREIGN KEY (parent_location_id) REFERENCES public.location(id) ON DELETE CASCADE;


--
-- Name: verification_token fk9sh6q5nyk1pmm19t235i67sxk; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.verification_token
    ADD CONSTRAINT fk9sh6q5nyk1pmm19t235i67sxk FOREIGN KEY (user_id) REFERENCES public.own_user(id) ON DELETE CASCADE;


--
-- Name: own_user_work_orders fk9shb970menrny3c08rd8hqwd5; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.own_user_work_orders
    ADD CONSTRAINT fk9shb970menrny3c08rd8hqwd5 FOREIGN KEY (own_user_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: own_user_preventive_maintenances fk9ttebk37s6yxteght7367u6hl; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.own_user_preventive_maintenances
    ADD CONSTRAINT fk9ttebk37s6yxteght7367u6hl FOREIGN KEY (own_user_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: company_settings fk_company_settings_ui_configuration; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.company_settings
    ADD CONSTRAINT fk_company_settings_ui_configuration FOREIGN KEY (ui_configuration_id) REFERENCES public.ui_configuration(id) ON DELETE CASCADE;


--
-- Name: custom_sequence fk_custom_sequence_company; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.custom_sequence
    ADD CONSTRAINT fk_custom_sequence_company FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: part fk_part_category; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part
    ADD CONSTRAINT fk_part_category FOREIGN KEY (category_id) REFERENCES public.part_category(id) ON DELETE CASCADE;


--
-- Name: part_category fk_part_category_company_settings; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part_category
    ADD CONSTRAINT fk_part_category_company_settings FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: request fk_request_audio_description; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request
    ADD CONSTRAINT fk_request_audio_description FOREIGN KEY (audio_description_id) REFERENCES public.file(id) ON DELETE CASCADE;


--
-- Name: schedule_days_of_week fk_schedule_days_of_week_schedule; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.schedule_days_of_week
    ADD CONSTRAINT fk_schedule_days_of_week_schedule FOREIGN KEY (schedule_id) REFERENCES public.schedule(id) ON DELETE CASCADE;


--
-- Name: subscription_change_request fk_subscription_change_request_company; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.subscription_change_request
    ADD CONSTRAINT fk_subscription_change_request_company FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: super_account_relation fk_super_account_relation_child_user; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.super_account_relation
    ADD CONSTRAINT fk_super_account_relation_child_user FOREIGN KEY (child_user_id) REFERENCES public.own_user(id) ON DELETE CASCADE;


--
-- Name: super_account_relation fk_super_account_relation_super_user; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.super_account_relation
    ADD CONSTRAINT fk_super_account_relation_super_user FOREIGN KEY (super_user_id) REFERENCES public.own_user(id) ON DELETE CASCADE;


--
-- Name: ui_configuration fk_ui_configuration_company_settings; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.ui_configuration
    ADD CONSTRAINT fk_ui_configuration_company_settings FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: work_order fkac4vsg728gaycwq1w9o77uw3c; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order
    ADD CONSTRAINT fkac4vsg728gaycwq1w9o77uw3c FOREIGN KEY (completed_by_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: work_order fkajaqh96l0dquvxdfw8fj77241; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order
    ADD CONSTRAINT fkajaqh96l0dquvxdfw8fj77241 FOREIGN KEY (parent_preventive_maintenance_id) REFERENCES public.preventive_maintenance(id) ON DELETE SET NULL;


--
-- Name: multi_parts fkam5yy13545on89ahiokjtb59q; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.multi_parts
    ADD CONSTRAINT fkam5yy13545on89ahiokjtb59q FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: asset fkas2sx5fk8xkk8l6mppu2tmlvc; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.asset
    ADD CONSTRAINT fkas2sx5fk8xkk8l6mppu2tmlvc FOREIGN KEY (deprecation_id) REFERENCES public.deprecation(id) ON DELETE SET NULL;


--
-- Name: work_order fkauql9ts1kbmwftgtrjbdys6a3; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order
    ADD CONSTRAINT fkauql9ts1kbmwftgtrjbdys6a3 FOREIGN KEY (team_id) REFERENCES public.team(id) ON DELETE SET NULL;


--
-- Name: t_location_vendor_associations fkb6alk3ojlofcs76q4hnce764b; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_location_vendor_associations
    ADD CONSTRAINT fkb6alk3ojlofcs76q4hnce764b FOREIGN KEY (id_location) REFERENCES public.location(id) ON DELETE CASCADE;


--
-- Name: part_quantity fkb8l63n0csjq7q33wwbkvsj61u; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part_quantity
    ADD CONSTRAINT fkb8l63n0csjq7q33wwbkvsj61u FOREIGN KEY (purchase_order_id) REFERENCES public.purchase_order(id) ON DELETE CASCADE;


--
-- Name: work_order_meter_trigger fkbdhu8fagmbqqtyf07h10lap9o; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger
    ADD CONSTRAINT fkbdhu8fagmbqqtyf07h10lap9o FOREIGN KEY (image_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: work_order_meter_trigger_assigned_to fkbjgihoivnrlo4tnjf3mlb93e8; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger_assigned_to
    ADD CONSTRAINT fkbjgihoivnrlo4tnjf3mlb93e8 FOREIGN KEY (assigned_to_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: workflow_condition fkbn902y2gyu5mrf43spdiw8duo; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_condition
    ADD CONSTRAINT fkbn902y2gyu5mrf43spdiw8duo FOREIGN KEY (part_id) REFERENCES public.part(id) ON DELETE CASCADE;


--
-- Name: asset fkbnbckrvy4gleqsugkauihx7d7; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.asset
    ADD CONSTRAINT fkbnbckrvy4gleqsugkauihx7d7 FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: task fkbopfrnwvm6sr4iq4y1j8xa36e; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.task
    ADD CONSTRAINT fkbopfrnwvm6sr4iq4y1j8xa36e FOREIGN KEY (work_order_id) REFERENCES public.work_order(id) ON DELETE CASCADE;


--
-- Name: workflow_action fkbvldf2gcw2fnr9flgnfr76i7i; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_action
    ADD CONSTRAINT fkbvldf2gcw2fnr9flgnfr76i7i FOREIGN KEY (checklist_id) REFERENCES public.checklist(id) ON DELETE CASCADE;


--
-- Name: part_consumption fkbx2tggt11xc2ofuwui2xsxkg0; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part_consumption
    ADD CONSTRAINT fkbx2tggt11xc2ofuwui2xsxkg0 FOREIGN KEY (part_id) REFERENCES public.part(id) ON DELETE CASCADE;


--
-- Name: location fkbxoiqd2lmvk7c3r3qhfoou2py; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.location
    ADD CONSTRAINT fkbxoiqd2lmvk7c3r3qhfoou2py FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: purchase_order_category fkc7wlc4jicpk0243alj8biab6v; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.purchase_order_category
    ADD CONSTRAINT fkc7wlc4jicpk0243alj8biab6v FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: customer fkcc6lvs1hfb70cc5rjbyq0m8is; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT fkcc6lvs1hfb70cc5rjbyq0m8is FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: work_order_files fkccol3khq2jntfddtvcfv8hk56; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_files
    ADD CONSTRAINT fkccol3khq2jntfddtvcfv8hk56 FOREIGN KEY (files_id) REFERENCES public.file(id) ON DELETE CASCADE;


--
-- Name: part_preventive_maintenances fkcec0nx6ooubsuiwcwg23jod93; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part_preventive_maintenances
    ADD CONSTRAINT fkcec0nx6ooubsuiwcwg23jod93 FOREIGN KEY (part_id) REFERENCES public.part(id) ON DELETE SET NULL;


--
-- Name: own_user_work_orders fkcgnpjx8ahn3ptxpl9ucot819u; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.own_user_work_orders
    ADD CONSTRAINT fkcgnpjx8ahn3ptxpl9ucot819u FOREIGN KEY (work_orders_id) REFERENCES public.work_order(id) ON DELETE SET NULL;


--
-- Name: preventive_maintenance fkcp1qytc19odw5ngu7y4lx79me; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance
    ADD CONSTRAINT fkcp1qytc19odw5ngu7y4lx79me FOREIGN KEY (team_id) REFERENCES public.team(id) ON DELETE SET NULL;


--
-- Name: own_user_preventive_maintenances fkcppm5srhdsuc9di027fiv62aa; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.own_user_preventive_maintenances
    ADD CONSTRAINT fkcppm5srhdsuc9di027fiv62aa FOREIGN KEY (preventive_maintenances_id) REFERENCES public.preventive_maintenance(id) ON DELETE SET NULL;


--
-- Name: t_meter_user_associations fkctimil7gh7ea6xa1n98kea0id; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_meter_user_associations
    ADD CONSTRAINT fkctimil7gh7ea6xa1n98kea0id FOREIGN KEY (id_user) REFERENCES public.own_user(id) ON DELETE CASCADE;


--
-- Name: custom_field fkcwi4mla1ubj888tvm6ex3k3hy; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.custom_field
    ADD CONSTRAINT fkcwi4mla1ubj888tvm6ex3k3hy FOREIGN KEY (vendor_id) REFERENCES public.vendor(id) ON DELETE CASCADE;


--
-- Name: workflow_action fkd1dqs6sf06v5i8jp26pax02dc; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_action
    ADD CONSTRAINT fkd1dqs6sf06v5i8jp26pax02dc FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: company fkd2u2jho0d84whs0ryeg9ixs5t; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.company
    ADD CONSTRAINT fkd2u2jho0d84whs0ryeg9ixs5t FOREIGN KEY (logo_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: checklist_task_bases fkd34phs94o7382otdgl82mcoua; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.checklist_task_bases
    ADD CONSTRAINT fkd34phs94o7382otdgl82mcoua FOREIGN KEY (checklist_id) REFERENCES public.checklist(id) ON DELETE SET NULL;


--
-- Name: request_files fkd3vswlusjseoo7lpwb0697w2o; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request_files
    ADD CONSTRAINT fkd3vswlusjseoo7lpwb0697w2o FOREIGN KEY (request_id) REFERENCES public.request(id) ON DELETE SET NULL;


--
-- Name: task_base fkd4mq9o4l0yvmwa8n913k8xmei; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.task_base
    ADD CONSTRAINT fkd4mq9o4l0yvmwa8n913k8xmei FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: work_order fkdbtdl51i4yup1hs6ek3ecqros; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order
    ADD CONSTRAINT fkdbtdl51i4yup1hs6ek3ecqros FOREIGN KEY (location_id) REFERENCES public.location(id) ON DELETE SET NULL;


--
-- Name: role_view_permissions fkdcn9sty6hgjhdocywpdyqbl8s; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.role_view_permissions
    ADD CONSTRAINT fkdcn9sty6hgjhdocywpdyqbl8s FOREIGN KEY (role_id) REFERENCES public.role(id) ON DELETE CASCADE;


--
-- Name: work_order_meter_trigger fkdkxi8xmqmo48y8xtml1860nbc; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger
    ADD CONSTRAINT fkdkxi8xmqmo48y8xtml1860nbc FOREIGN KEY (asset_id) REFERENCES public.asset(id) ON DELETE SET NULL;


--
-- Name: work_order_files fkdoggd73pxsy9naoq00g3epsg1; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_files
    ADD CONSTRAINT fkdoggd73pxsy9naoq00g3epsg1 FOREIGN KEY (work_order_id) REFERENCES public.work_order(id) ON DELETE CASCADE;


--
-- Name: request_files fke28fh1hvbl1e8jww275n3b1w0; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request_files
    ADD CONSTRAINT fke28fh1hvbl1e8jww275n3b1w0 FOREIGN KEY (files_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: t_location_user_associations fke43mw9vk8u1y3ugxjhwt19s0g; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_location_user_associations
    ADD CONSTRAINT fke43mw9vk8u1y3ugxjhwt19s0g FOREIGN KEY (id_user) REFERENCES public.own_user(id) ON DELETE CASCADE;


--
-- Name: own_user fkedmmabpmsf25ut5ak07i1rban; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.own_user
    ADD CONSTRAINT fkedmmabpmsf25ut5ak07i1rban FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: t_asset_file_associations fkefr6a3an7giyclgfs4e2vqjp0; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_asset_file_associations
    ADD CONSTRAINT fkefr6a3an7giyclgfs4e2vqjp0 FOREIGN KEY (id_file) REFERENCES public.file(id) ON DELETE CASCADE;


--
-- Name: request_assigned_to fkeg8mmectqp7vcxgxw7k64wt1h; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request_assigned_to
    ADD CONSTRAINT fkeg8mmectqp7vcxgxw7k64wt1h FOREIGN KEY (request_id) REFERENCES public.request(id) ON DELETE SET NULL;


--
-- Name: part fkeh8vu21l8gci666ew34wnfgb9; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part
    ADD CONSTRAINT fkeh8vu21l8gci666ew34wnfgb9 FOREIGN KEY (image_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: task_option fkepxf7nnly1w2n7w9c4wj9w68m; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.task_option
    ADD CONSTRAINT fkepxf7nnly1w2n7w9c4wj9w68m FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: workflow_condition fkexm8hsr4hficvbx66p66asyhs; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_condition
    ADD CONSTRAINT fkexm8hsr4hficvbx66p66asyhs FOREIGN KEY (vendor_id) REFERENCES public.vendor(id) ON DELETE CASCADE;


--
-- Name: user_invitation fkf77hi4ixclj9edbkfheps1sv9; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.user_invitation
    ADD CONSTRAINT fkf77hi4ixclj9edbkfheps1sv9 FOREIGN KEY (role_id) REFERENCES public.role(id) ON DELETE CASCADE;


--
-- Name: deprecation fkfcqj01lp3ibnkgsmym76tx1hh; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.deprecation
    ADD CONSTRAINT fkfcqj01lp3ibnkgsmym76tx1hh FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: task_base fkfcyjas01bhns54mn9uxk3xqx8; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.task_base
    ADD CONSTRAINT fkfcyjas01bhns54mn9uxk3xqx8 FOREIGN KEY (asset_id) REFERENCES public.asset(id) ON DELETE CASCADE;


--
-- Name: floor_plan fkfg2lm01gcc8gwo3kkm1l64vc0; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.floor_plan
    ADD CONSTRAINT fkfg2lm01gcc8gwo3kkm1l64vc0 FOREIGN KEY (image_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: relation fkfi6xl41fol251r2391ypx9ga5; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.relation
    ADD CONSTRAINT fkfi6xl41fol251r2391ypx9ga5 FOREIGN KEY (parent_id) REFERENCES public.work_order(id) ON DELETE SET NULL;


--
-- Name: labor fkfqjl9rhhuh45t4tyuo7i5qys9; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.labor
    ADD CONSTRAINT fkfqjl9rhhuh45t4tyuo7i5qys9 FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: company fkfv376ws8n2akfbxvagtxbkiu2; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.company
    ADD CONSTRAINT fkfv376ws8n2akfbxvagtxbkiu2 FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: request fkfweq9owhxrrcsowk9w12qgmrb; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request
    ADD CONSTRAINT fkfweq9owhxrrcsowk9w12qgmrb FOREIGN KEY (category_id) REFERENCES public.work_order_category(id) ON DELETE SET NULL;


--
-- Name: work_order_history fkggkgvrsfxoevabt4igrse99m3; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_history
    ADD CONSTRAINT fkggkgvrsfxoevabt4igrse99m3 FOREIGN KEY (user_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: t_work_order_file_associations fkghh8ggrdasrs4wij0xneb4qhj; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_work_order_file_associations
    ADD CONSTRAINT fkghh8ggrdasrs4wij0xneb4qhj FOREIGN KEY (id_file) REFERENCES public.file(id) ON DELETE CASCADE;


--
-- Name: workflow_secondary_conditions fkghlfm1gckeadderktdefpo66s; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_secondary_conditions
    ADD CONSTRAINT fkghlfm1gckeadderktdefpo66s FOREIGN KEY (workflow_id) REFERENCES public.workflow(id) ON DELETE SET NULL;


--
-- Name: t_work_order_file_associations fkgky3mpbw56uh8apli8ys6w4lv; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_work_order_file_associations
    ADD CONSTRAINT fkgky3mpbw56uh8apli8ys6w4lv FOREIGN KEY (id_work_order) REFERENCES public.work_order(id) ON DELETE CASCADE;


--
-- Name: work_order_customers fkglrmndromgkolt5unqykpu45u; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_customers
    ADD CONSTRAINT fkglrmndromgkolt5unqykpu45u FOREIGN KEY (customers_id) REFERENCES public.customer(id) ON DELETE SET NULL;


--
-- Name: task_base fkgtij68ko3kykqk1od01ahoudg; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.task_base
    ADD CONSTRAINT fkgtij68ko3kykqk1od01ahoudg FOREIGN KEY (meter_id) REFERENCES public.meter(id) ON DELETE CASCADE;


--
-- Name: t_multi_parts_part_associations fkh2jvrtqx4b25nfqafdlc92aek; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_multi_parts_part_associations
    ADD CONSTRAINT fkh2jvrtqx4b25nfqafdlc92aek FOREIGN KEY (id_part) REFERENCES public.part(id) ON DELETE CASCADE;


--
-- Name: asset fkhh76eg71adtmdagspxgbnmjd5; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.asset
    ADD CONSTRAINT fkhh76eg71adtmdagspxgbnmjd5 FOREIGN KEY (image_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: checklist_task_bases fkhk7924rrpw72xmw6xcnd04xtf; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.checklist_task_bases
    ADD CONSTRAINT fkhk7924rrpw72xmw6xcnd04xtf FOREIGN KEY (task_bases_id) REFERENCES public.task_base(id) ON DELETE SET NULL;


--
-- Name: subscription fkhn8hnxbdoi29nb4m7ojkocqfm; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.subscription
    ADD CONSTRAINT fkhn8hnxbdoi29nb4m7ojkocqfm FOREIGN KEY (subscription_plan_id) REFERENCES public.subscription_plan(id) ON DELETE SET NULL;


--
-- Name: workflow_condition fkhsrmx7f4fbfh4g1jdo5vray90; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_condition
    ADD CONSTRAINT fkhsrmx7f4fbfh4g1jdo5vray90 FOREIGN KEY (asset_id) REFERENCES public.asset(id) ON DELETE CASCADE;


--
-- Name: t_location_file_associations fkhtvits97qtdn3ocj1kgik44j; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_location_file_associations
    ADD CONSTRAINT fkhtvits97qtdn3ocj1kgik44j FOREIGN KEY (id_file) REFERENCES public.file(id) ON DELETE CASCADE;


--
-- Name: additional_cost fkhw3t1120mikcf9ajl5tvqb4le; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.additional_cost
    ADD CONSTRAINT fkhw3t1120mikcf9ajl5tvqb4le FOREIGN KEY (category_id) REFERENCES public.cost_category(id) ON DELETE SET NULL;


--
-- Name: asset fkhw44q3ymkd329b8b6mvqxatsh; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.asset
    ADD CONSTRAINT fkhw44q3ymkd329b8b6mvqxatsh FOREIGN KEY (category_id) REFERENCES public.asset_category(id) ON DELETE SET NULL;


--
-- Name: t_request_file_associations fki27xearjt3x6ralbb0of1jmmd; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_request_file_associations
    ADD CONSTRAINT fki27xearjt3x6ralbb0of1jmmd FOREIGN KEY (id_request) REFERENCES public.request(id) ON DELETE CASCADE;


--
-- Name: part_consumption fkib1h4krpiuuk1meixq7qf9g86; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part_consumption
    ADD CONSTRAINT fkib1h4krpiuuk1meixq7qf9g86 FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: preventive_maintenance fkibhc2hvq2hfbom3rwxu7pfxw0; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance
    ADD CONSTRAINT fkibhc2hvq2hfbom3rwxu7pfxw0 FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: floor_plan fkidx35wj5iwhfi5xrcs9jdsr2d; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.floor_plan
    ADD CONSTRAINT fkidx35wj5iwhfi5xrcs9jdsr2d FOREIGN KEY (location_id) REFERENCES public.location(id) ON DELETE CASCADE;


--
-- Name: t_asset_customer_associations fkil356y7ax7m8tqfryd4p8pe6o; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_asset_customer_associations
    ADD CONSTRAINT fkil356y7ax7m8tqfryd4p8pe6o FOREIGN KEY (id_asset) REFERENCES public.asset(id) ON DELETE CASCADE;


--
-- Name: file fkipblk8l80i440v7n7be1gnyet; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.file
    ADD CONSTRAINT fkipblk8l80i440v7n7be1gnyet FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: request fkj7y0rwrqngdydkkdcohwisqq6; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request
    ADD CONSTRAINT fkj7y0rwrqngdydkkdcohwisqq6 FOREIGN KEY (location_id) REFERENCES public.location(id) ON DELETE SET NULL;


--
-- Name: part_consumption fkj99sa2uououd6s977aqyc0yri; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part_consumption
    ADD CONSTRAINT fkj99sa2uououd6s977aqyc0yri FOREIGN KEY (work_order_id) REFERENCES public.work_order(id) ON DELETE CASCADE;


--
-- Name: t_asset_user_associations fkjgn04l4eish0drw94bb50lrk3; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_asset_user_associations
    ADD CONSTRAINT fkjgn04l4eish0drw94bb50lrk3 FOREIGN KEY (id_user) REFERENCES public.own_user(id) ON DELETE CASCADE;


--
-- Name: preventive_maintenance_customers fkjihm0pei7bll8d9oim1v4edjo; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance_customers
    ADD CONSTRAINT fkjihm0pei7bll8d9oim1v4edjo FOREIGN KEY (preventive_maintenance_id) REFERENCES public.preventive_maintenance(id) ON DELETE SET NULL;


--
-- Name: preventive_maintenance_assigned_to fkjqfkojt6e6my5qxjgirsg6v8; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance_assigned_to
    ADD CONSTRAINT fkjqfkojt6e6my5qxjgirsg6v8 FOREIGN KEY (assigned_to_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: location fkjuo4g2hd6k6g383v9jr6megvr; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.location
    ADD CONSTRAINT fkjuo4g2hd6k6g383v9jr6megvr FOREIGN KEY (image_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: workflow_condition fkjus3y7kh66dyo0ryefx02iqx3; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_condition
    ADD CONSTRAINT fkjus3y7kh66dyo0ryefx02iqx3 FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: task_base fkjuw0e6wckoo1tqast1m6baj9f; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.task_base
    ADD CONSTRAINT fkjuw0e6wckoo1tqast1m6baj9f FOREIGN KEY (user_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: workflow_action fkk62qy20rgsjmy2l8jvehrew58; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_action
    ADD CONSTRAINT fkk62qy20rgsjmy2l8jvehrew58 FOREIGN KEY (purchase_order_category_id) REFERENCES public.purchase_order_category(id) ON DELETE CASCADE;


--
-- Name: t_asset_customer_associations fkk6oovqj8yvfaxueq7pdjm9rj6; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_asset_customer_associations
    ADD CONSTRAINT fkk6oovqj8yvfaxueq7pdjm9rj6 FOREIGN KEY (id_customer) REFERENCES public.customer(id) ON DELETE CASCADE;


--
-- Name: cost_category fkkbgeqfdaesfnsrbf0vxfdho6t; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.cost_category
    ADD CONSTRAINT fkkbgeqfdaesfnsrbf0vxfdho6t FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: checklist fkkffakgosiaa46j512a564wkpd; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.checklist
    ADD CONSTRAINT fkkffakgosiaa46j512a564wkpd FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: file fkkl8espv0gf1wcu82gvj2lccbm; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.file
    ADD CONSTRAINT fkkl8espv0gf1wcu82gvj2lccbm FOREIGN KEY (task_id) REFERENCES public.task(id) ON DELETE CASCADE;


--
-- Name: task_option fkko048mkiejn0ikwy5t4rqwf7o; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.task_option
    ADD CONSTRAINT fkko048mkiejn0ikwy5t4rqwf7o FOREIGN KEY (task_base_id) REFERENCES public.task_base(id) ON DELETE SET NULL;


--
-- Name: task fkkovhsjug063l45ggbgdfxp21s; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.task
    ADD CONSTRAINT fkkovhsjug063l45ggbgdfxp21s FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: work_order_meter_trigger_customers fkkvfp8se58k6wyyt8ctgv4r3f0; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger_customers
    ADD CONSTRAINT fkkvfp8se58k6wyyt8ctgv4r3f0 FOREIGN KEY (work_order_meter_trigger_id) REFERENCES public.work_order_meter_trigger(id) ON DELETE SET NULL;


--
-- Name: request_customers fklbeh6vh70b2pqoj6lri2ua4fk; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request_customers
    ADD CONSTRAINT fklbeh6vh70b2pqoj6lri2ua4fk FOREIGN KEY (request_id) REFERENCES public.request(id) ON DELETE SET NULL;


--
-- Name: t_part_vendor_associations fklhnjg0qhqks9ob72oybq4xk73; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_part_vendor_associations
    ADD CONSTRAINT fklhnjg0qhqks9ob72oybq4xk73 FOREIGN KEY (id_vendor) REFERENCES public.vendor(id) ON DELETE CASCADE;


--
-- Name: asset_category fklj3296bvmjcd0xlho5feip44a; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.asset_category
    ADD CONSTRAINT fklj3296bvmjcd0xlho5feip44a FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: t_location_team_associations fkljl6bq0u1fc9qgyj3ry1pfu1n; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_location_team_associations
    ADD CONSTRAINT fkljl6bq0u1fc9qgyj3ry1pfu1n FOREIGN KEY (id_location) REFERENCES public.location(id) ON DELETE CASCADE;


--
-- Name: t_asset_part_associations fklok6yse9itekmdxni6i1f58ys; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_asset_part_associations
    ADD CONSTRAINT fklok6yse9itekmdxni6i1f58ys FOREIGN KEY (id_asset) REFERENCES public.asset(id) ON DELETE CASCADE;


--
-- Name: company_settings fklr3cfk7ltvoc41wylou0p9llc; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.company_settings
    ADD CONSTRAINT fklr3cfk7ltvoc41wylou0p9llc FOREIGN KEY (work_order_configuration_id) REFERENCES public.work_order_configuration(id) ON DELETE SET NULL;


--
-- Name: t_request_file_associations fklrujxbod3pgniljml93urvthe; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_request_file_associations
    ADD CONSTRAINT fklrujxbod3pgniljml93urvthe FOREIGN KEY (id_file) REFERENCES public.file(id) ON DELETE CASCADE;


--
-- Name: workflow_action fklujtc6kod27c7hqhtuvfx5nx6; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_action
    ADD CONSTRAINT fklujtc6kod27c7hqhtuvfx5nx6 FOREIGN KEY (work_order_category_id) REFERENCES public.work_order_category(id) ON DELETE CASCADE;


--
-- Name: preventive_maintenance_customers fkm4lsl8y9ttb1jvliu0af15mh3; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance_customers
    ADD CONSTRAINT fkm4lsl8y9ttb1jvliu0af15mh3 FOREIGN KEY (customers_id) REFERENCES public.customer(id) ON DELETE SET NULL;


--
-- Name: work_order_meter_trigger fkmdb3avajahyo8mc6wi38ls8xi; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger
    ADD CONSTRAINT fkmdb3avajahyo8mc6wi38ls8xi FOREIGN KEY (location_id) REFERENCES public.location(id) ON DELETE SET NULL;


--
-- Name: work_order_assigned_to fkmfhu1adi2mobtmdpsprmuo267; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_assigned_to
    ADD CONSTRAINT fkmfhu1adi2mobtmdpsprmuo267 FOREIGN KEY (work_order_id) REFERENCES public.work_order(id) ON DELETE CASCADE;


--
-- Name: t_part_file_associations fkmjt71i7hevju3uswyyumdgttb; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_part_file_associations
    ADD CONSTRAINT fkmjt71i7hevju3uswyyumdgttb FOREIGN KEY (id_part) REFERENCES public.part(id) ON DELETE CASCADE;


--
-- Name: request fkml2rlcjiurmq5rjyw1gmsstf6; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request
    ADD CONSTRAINT fkml2rlcjiurmq5rjyw1gmsstf6 FOREIGN KEY (asset_id) REFERENCES public.asset(id) ON DELETE SET NULL;


--
-- Name: work_order_meter_trigger fkmlswjhdj6yvdr0gxttjbivans; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger
    ADD CONSTRAINT fkmlswjhdj6yvdr0gxttjbivans FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: relation fkmn3265pc5poqrn82h1j75if3p; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.relation
    ADD CONSTRAINT fkmn3265pc5poqrn82h1j75if3p FOREIGN KEY (child_id) REFERENCES public.work_order(id) ON DELETE SET NULL;


--
-- Name: asset fkmq4as1d1exvm4mg3ayokdan30; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.asset
    ADD CONSTRAINT fkmq4as1d1exvm4mg3ayokdan30 FOREIGN KEY (primary_user_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: request fkn6hy6udqudy40u4cgtwvwtp9l; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request
    ADD CONSTRAINT fkn6hy6udqudy40u4cgtwvwtp9l FOREIGN KEY (primary_user_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: purchase_order fknhrkwmvmqly4yq8isdbsbs6mc; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.purchase_order
    ADD CONSTRAINT fknhrkwmvmqly4yq8isdbsbs6mc FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: work_order fknixhvhyqdk11xntyainal50tf; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order
    ADD CONSTRAINT fknixhvhyqdk11xntyainal50tf FOREIGN KEY (primary_user_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: field_configuration fknm0jfo2of1li65idn1qvbbm00; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.field_configuration
    ADD CONSTRAINT fknm0jfo2of1li65idn1qvbbm00 FOREIGN KEY (work_order_configuration_id) REFERENCES public.work_order_configuration(id) ON DELETE SET NULL;


--
-- Name: t_asset_part_associations fkno24a5qbnjjn9xl0x2goppspd; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_asset_part_associations
    ADD CONSTRAINT fkno24a5qbnjjn9xl0x2goppspd FOREIGN KEY (id_part) REFERENCES public.part(id) ON DELETE CASCADE;


--
-- Name: work_order fko87wf45c2qbyn4jhgjv8s4s5d; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order
    ADD CONSTRAINT fko87wf45c2qbyn4jhgjv8s4s5d FOREIGN KEY (parent_request_id) REFERENCES public.request(id) ON DELETE SET NULL;


--
-- Name: meter fkoid61jgpxbr04np7rop8pag13; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.meter
    ADD CONSTRAINT fkoid61jgpxbr04np7rop8pag13 FOREIGN KEY (meter_category_id) REFERENCES public.meter_category(id) ON DELETE SET NULL;


--
-- Name: company_settings fkokimhprb4eh1c0d48brd1fdaa; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.company_settings
    ADD CONSTRAINT fkokimhprb4eh1c0d48brd1fdaa FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: work_order_meter_trigger_files fkol2wwydmtktqbnc7lvv23r5jy; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger_files
    ADD CONSTRAINT fkol2wwydmtktqbnc7lvv23r5jy FOREIGN KEY (work_order_meter_trigger_id) REFERENCES public.work_order_meter_trigger(id) ON DELETE SET NULL;


--
-- Name: workflow_action fkonpcm48v2k8p83xkj6gf5wwip; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_action
    ADD CONSTRAINT fkonpcm48v2k8p83xkj6gf5wwip FOREIGN KEY (vendor_id) REFERENCES public.vendor(id) ON DELETE CASCADE;


--
-- Name: asset fkoo11h2f4j12wv0axk6d8u1wy0; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.asset
    ADD CONSTRAINT fkoo11h2f4j12wv0axk6d8u1wy0 FOREIGN KEY (location_id) REFERENCES public.location(id) ON DELETE SET NULL;


--
-- Name: request fkoo6uxlauwwyxfohx3lver2t0x; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request
    ADD CONSTRAINT fkoo6uxlauwwyxfohx3lver2t0x FOREIGN KEY (work_order_id) REFERENCES public.work_order(id) ON DELETE SET NULL;


--
-- Name: part_quantity fkoosoyfli9uk7bitxrpkrthrnj; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part_quantity
    ADD CONSTRAINT fkoosoyfli9uk7bitxrpkrthrnj FOREIGN KEY (work_order_id) REFERENCES public.work_order(id) ON DELETE CASCADE;


--
-- Name: workflow_condition fkoueqwngifye55uqf2pj5u0257; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_condition
    ADD CONSTRAINT fkoueqwngifye55uqf2pj5u0257 FOREIGN KEY (location_id) REFERENCES public.location(id) ON DELETE CASCADE;


--
-- Name: additional_cost fkov7r0agrfyv2u9v67rd4e4hxf; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.additional_cost
    ADD CONSTRAINT fkov7r0agrfyv2u9v67rd4e4hxf FOREIGN KEY (assigned_to_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: work_order_request_configuration fkow32v30lf3pnb8wnvp5lqst0w; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_request_configuration
    ADD CONSTRAINT fkow32v30lf3pnb8wnvp5lqst0w FOREIGN KEY (company_settings_id) REFERENCES public.company_settings(id) ON DELETE CASCADE;


--
-- Name: preventive_maintenance fkp1wj9d43qdhi19swp3ab00r4e; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance
    ADD CONSTRAINT fkp1wj9d43qdhi19swp3ab00r4e FOREIGN KEY (category_id) REFERENCES public.work_order_category(id) ON DELETE SET NULL;


--
-- Name: t_part_team_associations fkp3whk5onr642t9ts5p2jmuda9; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_part_team_associations
    ADD CONSTRAINT fkp3whk5onr642t9ts5p2jmuda9 FOREIGN KEY (id_part) REFERENCES public.part(id) ON DELETE CASCADE;


--
-- Name: work_order fkp4hbmaa9hcp6myymsfyxg6fo2; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order
    ADD CONSTRAINT fkp4hbmaa9hcp6myymsfyxg6fo2 FOREIGN KEY (asset_id) REFERENCES public.asset(id) ON DELETE SET NULL;


--
-- Name: t_asset_vendor_associations fkpgtou9e97sr7cmfyxfp1hp9sb; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_asset_vendor_associations
    ADD CONSTRAINT fkpgtou9e97sr7cmfyxfp1hp9sb FOREIGN KEY (id_asset) REFERENCES public.asset(id) ON DELETE CASCADE;


--
-- Name: t_location_file_associations fkpxrshqnllftrn323eubyaqqhq; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_location_file_associations
    ADD CONSTRAINT fkpxrshqnllftrn323eubyaqqhq FOREIGN KEY (id_location) REFERENCES public.location(id) ON DELETE CASCADE;


--
-- Name: team fkq7becd703i1w0ry1jxy15qxid; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.team
    ADD CONSTRAINT fkq7becd703i1w0ry1jxy15qxid FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: task fkqdyjp9iw7kxtukq2vlqrgtj16; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.task
    ADD CONSTRAINT fkqdyjp9iw7kxtukq2vlqrgtj16 FOREIGN KEY (preventive_maintenance_id) REFERENCES public.preventive_maintenance(id) ON DELETE CASCADE;


--
-- Name: preventive_maintenance_files fkqhoc4ma9gysgmv2445yitvs8f; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance_files
    ADD CONSTRAINT fkqhoc4ma9gysgmv2445yitvs8f FOREIGN KEY (preventive_maintenance_id) REFERENCES public.preventive_maintenance(id) ON DELETE SET NULL;


--
-- Name: part_quantity fkqipxpeva75fa76890xnl4u0fx; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part_quantity
    ADD CONSTRAINT fkqipxpeva75fa76890xnl4u0fx FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: request_assigned_to fkqlbo8p3wkhw4ddewc0cx4d28q; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request_assigned_to
    ADD CONSTRAINT fkqlbo8p3wkhw4ddewc0cx4d28q FOREIGN KEY (assigned_to_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: t_part_file_associations fkqny8ad10cc9oam3yrfhenfthp; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_part_file_associations
    ADD CONSTRAINT fkqny8ad10cc9oam3yrfhenfthp FOREIGN KEY (id_file) REFERENCES public.file(id) ON DELETE CASCADE;


--
-- Name: t_asset_team_associations fkqr34hfl16wsv4krhpdcatpeft; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_asset_team_associations
    ADD CONSTRAINT fkqr34hfl16wsv4krhpdcatpeft FOREIGN KEY (id_asset) REFERENCES public.asset(id) ON DELETE CASCADE;


--
-- Name: field_configuration fkqrsw1egn2l8w4ve311io2fa5e; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.field_configuration
    ADD CONSTRAINT fkqrsw1egn2l8w4ve311io2fa5e FOREIGN KEY (work_order_request_configuration_id) REFERENCES public.work_order_request_configuration(id) ON DELETE SET NULL;


--
-- Name: own_user fkqwalae8dm1n117q5p2k5xv8mk; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.own_user
    ADD CONSTRAINT fkqwalae8dm1n117q5p2k5xv8mk FOREIGN KEY (image_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: work_order_history fkqxdc4ix6tovtwyr0on2f59hh4; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_history
    ADD CONSTRAINT fkqxdc4ix6tovtwyr0on2f59hh4 FOREIGN KEY (work_order_id) REFERENCES public.work_order(id) ON DELETE CASCADE;


--
-- Name: workflow_condition fkr0f6t6jua29he3jhq40ty7wkc; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_condition
    ADD CONSTRAINT fkr0f6t6jua29he3jhq40ty7wkc FOREIGN KEY (purchase_order_category_id) REFERENCES public.purchase_order_category(id) ON DELETE CASCADE;


--
-- Name: company fkr5eqioud6jn02js440qjt6mxb; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.company
    ADD CONSTRAINT fkr5eqioud6jn02js440qjt6mxb FOREIGN KEY (subscription_id) REFERENCES public.subscription(id) ON DELETE SET NULL;


--
-- Name: labor fkr5slomxbec1ob9k9npjcdad05; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.labor
    ADD CONSTRAINT fkr5slomxbec1ob9k9npjcdad05 FOREIGN KEY (assigned_to_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: asset_downtime fkrbg55bho0cxaorbbt7jwskrpo; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.asset_downtime
    ADD CONSTRAINT fkrbg55bho0cxaorbbt7jwskrpo FOREIGN KEY (asset_id) REFERENCES public.asset(id) ON DELETE CASCADE;


--
-- Name: reading fkrk4bo4tq59pfymwvx2jnjvlae; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.reading
    ADD CONSTRAINT fkrk4bo4tq59pfymwvx2jnjvlae FOREIGN KEY (meter_id) REFERENCES public.meter(id) ON DELETE CASCADE;


--
-- Name: work_order_meter_trigger fkrle6bql4ubcd8vjmqb19aukwl; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger
    ADD CONSTRAINT fkrle6bql4ubcd8vjmqb19aukwl FOREIGN KEY (primary_user_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: own_user fkrlvsrdrcmmbtbgeqr8y4j69p4; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.own_user
    ADD CONSTRAINT fkrlvsrdrcmmbtbgeqr8y4j69p4 FOREIGN KEY (role_id) REFERENCES public.role(id) ON DELETE SET NULL;


--
-- Name: t_location_customer_associations fkrohs7o68xw77yvwvlo0prue70; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_location_customer_associations
    ADD CONSTRAINT fkrohs7o68xw77yvwvlo0prue70 FOREIGN KEY (id_location) REFERENCES public.location(id) ON DELETE CASCADE;


--
-- Name: t_asset_vendor_associations fkrqd179yspkkgkqn96oggb7lhp; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_asset_vendor_associations
    ADD CONSTRAINT fkrqd179yspkkgkqn96oggb7lhp FOREIGN KEY (id_vendor) REFERENCES public.vendor(id) ON DELETE CASCADE;


--
-- Name: push_notification_token fkrv32gwhy1ktdvrlfeg2y1pcqo; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.push_notification_token
    ADD CONSTRAINT fkrv32gwhy1ktdvrlfeg2y1pcqo FOREIGN KEY (user_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: work_order_assigned_to fks2pjdwafjgekyxtwj4f82qn4q; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_assigned_to
    ADD CONSTRAINT fks2pjdwafjgekyxtwj4f82qn4q FOREIGN KEY (assigned_to_id) REFERENCES public.own_user(id) ON DELETE CASCADE;


--
-- Name: workflow_action fks2ytj9hm7fm8w9uekixsq2vip; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_action
    ADD CONSTRAINT fks2ytj9hm7fm8w9uekixsq2vip FOREIGN KEY (user_id) REFERENCES public.own_user(id) ON DELETE CASCADE;


--
-- Name: work_order fks33w3o0htu3jkkj4r40w1plvs; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order
    ADD CONSTRAINT fks33w3o0htu3jkkj4r40w1plvs FOREIGN KEY (signature_id) REFERENCES public.file(id) ON DELETE SET NULL;


--
-- Name: t_location_team_associations fks4ryynu0uwcxtffdq28y54bbr; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_location_team_associations
    ADD CONSTRAINT fks4ryynu0uwcxtffdq28y54bbr FOREIGN KEY (id_team) REFERENCES public.team(id) ON DELETE CASCADE;


--
-- Name: workflow_condition fks9hh8bjsvrt9f5od4uyyw0j6c; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_condition
    ADD CONSTRAINT fks9hh8bjsvrt9f5od4uyyw0j6c FOREIGN KEY (user_id) REFERENCES public.own_user(id) ON DELETE CASCADE;


--
-- Name: workflow_action fksc5wshd9hdy2gdfrgnh73r9n2; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_action
    ADD CONSTRAINT fksc5wshd9hdy2gdfrgnh73r9n2 FOREIGN KEY (team_id) REFERENCES public.team(id) ON DELETE CASCADE;


--
-- Name: vendor fksfx6gf0an0bo7kwscuhi1hoya; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.vendor
    ADD CONSTRAINT fksfx6gf0an0bo7kwscuhi1hoya FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: workflow_secondary_conditions fkshydsqbgheutdqrqsol5h9e0p; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_secondary_conditions
    ADD CONSTRAINT fkshydsqbgheutdqrqsol5h9e0p FOREIGN KEY (secondary_conditions_id) REFERENCES public.workflow_condition(id) ON DELETE SET NULL;


--
-- Name: general_preferences fkskbryn4bunuqp0op70ogiu4ow; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.general_preferences
    ADD CONSTRAINT fkskbryn4bunuqp0op70ogiu4ow FOREIGN KEY (currency_id) REFERENCES public.currency(id) ON DELETE SET NULL;


--
-- Name: schedule fkslpq17o786xhp0jbk869hvdhy; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.schedule
    ADD CONSTRAINT fkslpq17o786xhp0jbk869hvdhy FOREIGN KEY (preventive_maintenance_id) REFERENCES public.preventive_maintenance(id) ON DELETE CASCADE;


--
-- Name: own_user fkssx9vqtrk77wqmtsi1gokyi8l; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.own_user
    ADD CONSTRAINT fkssx9vqtrk77wqmtsi1gokyi8l FOREIGN KEY (user_settings_id) REFERENCES public.user_settings(id) ON DELETE SET NULL;


--
-- Name: meter fkswqod52v3556tp6obl9c8lvxi; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.meter
    ADD CONSTRAINT fkswqod52v3556tp6obl9c8lvxi FOREIGN KEY (asset_id) REFERENCES public.asset(id) ON DELETE CASCADE;


--
-- Name: preventive_maintenance fkt6xom1a5ksujm9l99daervnjw; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.preventive_maintenance
    ADD CONSTRAINT fkt6xom1a5ksujm9l99daervnjw FOREIGN KEY (primary_user_id) REFERENCES public.own_user(id) ON DELETE SET NULL;


--
-- Name: work_order_meter_trigger fkt8pkfck219uufrehqu9k8ekh5; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.work_order_meter_trigger
    ADD CONSTRAINT fkt8pkfck219uufrehqu9k8ekh5 FOREIGN KEY (category_id) REFERENCES public.work_order_category(id) ON DELETE SET NULL;


--
-- Name: subscription_plan_features fkt9uih9cwfu9enes7yueekd2rx; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.subscription_plan_features
    ADD CONSTRAINT fkt9uih9cwfu9enes7yueekd2rx FOREIGN KEY (subscription_plan_id) REFERENCES public.subscription_plan(id) ON DELETE SET NULL;


--
-- Name: request fktb79vm0l79yhsnqtllqgf97nl; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.request
    ADD CONSTRAINT fktb79vm0l79yhsnqtllqgf97nl FOREIGN KEY (team_id) REFERENCES public.team(id) ON DELETE SET NULL;


--
-- Name: t_asset_user_associations fktelhjpyo61q5q6ex771eug6y; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.t_asset_user_associations
    ADD CONSTRAINT fktelhjpyo61q5q6ex771eug6y FOREIGN KEY (id_asset) REFERENCES public.asset(id) ON DELETE CASCADE;


--
-- Name: part fkthru5degka2ss0r44n7uphvoj; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.part
    ADD CONSTRAINT fkthru5degka2ss0r44n7uphvoj FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: relation fktka3m8kybt9riu4x4no4vwat0; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.relation
    ADD CONSTRAINT fktka3m8kybt9riu4x4no4vwat0 FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: asset_downtime fktm1akp965a93k4gdxg1st9rfi; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.asset_downtime
    ADD CONSTRAINT fktm1akp965a93k4gdxg1st9rfi FOREIGN KEY (company_id) REFERENCES public.company(id) ON DELETE CASCADE;


--
-- Name: own_user fktmprdfwe8axkp8cobywe2gc1d; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.own_user
    ADD CONSTRAINT fktmprdfwe8axkp8cobywe2gc1d FOREIGN KEY (location_id) REFERENCES public.location(id) ON DELETE SET NULL;


--
-- Name: role_create_permissions fktncs84qs8gmbgb3qsula45o4r; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.role_create_permissions
    ADD CONSTRAINT fktncs84qs8gmbgb3qsula45o4r FOREIGN KEY (role_id) REFERENCES public.role(id) ON DELETE CASCADE;


--
-- Name: workflow_condition fktqo77yorjst58d6j6rovs4yi7; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_condition
    ADD CONSTRAINT fktqo77yorjst58d6j6rovs4yi7 FOREIGN KEY (work_order_category_id) REFERENCES public.work_order_category(id) ON DELETE CASCADE;


--
-- Name: workflow_action fkufu41twy3j9sfswo2tm7nkue; Type: FK CONSTRAINT; Schema: public; Owner: rootUser
--

ALTER TABLE ONLY public.workflow_action
    ADD CONSTRAINT fkufu41twy3j9sfswo2tm7nkue FOREIGN KEY (asset_id) REFERENCES public.asset(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict 4QUV1azkHs8hPW8vg7Xw7YI31mhfqGWkvbBhnSw0O4eFl3wtMC7BeZu2GKkBOd3

