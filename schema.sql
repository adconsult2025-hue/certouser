CREATE EXTENSION IF NOT EXISTS citext;
-- Schema multi-tenant per CER TO USER SUITE (Postgres / Neon)
-- Nota: usare estensione citus/fog? per multi-tenant in futuro.

CREATE TABLE tenants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('cer', 'cec', 'patrimonio', 'partner', 'franchisee')),
    parent_tenant_id UUID REFERENCES tenants(id),
    cabina_primaria_code TEXT,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT NOT NULL UNIQUE,
    description TEXT,
    scope TEXT NOT NULL CHECK (scope IN ('global', 'tenant', 'cabina', 'client'))
);

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email CITEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    full_name TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    default_tenant_id UUID REFERENCES tenants(id),
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE user_roles (
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    role_id UUID REFERENCES roles(id) ON DELETE CASCADE,
    tenant_id UUID REFERENCES tenants(id),
    cabina_code TEXT,
    scope_metadata JSONB DEFAULT '{}',
    PRIMARY KEY (user_id, role_id, COALESCE(tenant_id, '00000000-0000-0000-0000-000000000000'))
);

CREATE TABLE customers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    type TEXT NOT NULL CHECK (type IN ('lead', 'customer', 'partner', 'affiliate', 'bank', 'esco')),
    business_name TEXT,
    first_name TEXT,
    last_name TEXT,
    vat_number TEXT,
    tax_code TEXT,
    email TEXT,
    phone TEXT,
    address JSONB,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE cers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    codice_cer TEXT NOT NULL UNIQUE,
    cabina_primaria_code TEXT,
    regolamento_version TEXT,
    normativa_refs JSONB DEFAULT '{}',
    status TEXT NOT NULL DEFAULT 'draft',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE cer_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cer_id UUID NOT NULL REFERENCES cers(id) ON DELETE CASCADE,
    customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
    role TEXT NOT NULL CHECK (role IN ('producer', 'prosumer', 'consumer', 'investor', 'partner')),
    quota_energy NUMERIC(10,4),
    quota_economic NUMERIC(10,4),
    joined_at DATE,
    metadata JSONB DEFAULT '{}'
);

CREATE TABLE plants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    cer_id UUID REFERENCES cers(id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('fv', 'wind', 'hydro', 'biomass', 'storage', 'other')),
    pod_code TEXT,
    power_kw NUMERIC(12,3),
    commissioning_date DATE,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE consumptions (
    id BIGSERIAL PRIMARY KEY,
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    cer_id UUID REFERENCES cers(id) ON DELETE SET NULL,
    customer_id UUID REFERENCES customers(id) ON DELETE SET NULL,
    pod_code TEXT NOT NULL,
    reading_date DATE NOT NULL,
    fascia TEXT CHECK (fascia IN ('F1', 'F2', 'F3')),
    energy_kwh NUMERIC(12,3) NOT NULL,
    metadata JSONB DEFAULT '{}'
);

CREATE TABLE productions (
    id BIGSERIAL PRIMARY KEY,
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    plant_id UUID NOT NULL REFERENCES plants(id) ON DELETE CASCADE,
    reference_date DATE NOT NULL,
    energy_kwh NUMERIC(12,3) NOT NULL,
    metadata JSONB DEFAULT '{}'
);

CREATE TABLE patrimoni_destinati (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    codice TEXT NOT NULL UNIQUE,
    description TEXT,
    cabina_primaria_code TEXT,
    investment_target NUMERIC(14,2),
    normativa_refs JSONB DEFAULT '{}',
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE pd_shares (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    patrimonio_id UUID NOT NULL REFERENCES patrimoni_destinati(id) ON DELETE CASCADE,
    investor_id UUID REFERENCES customers(id) ON DELETE SET NULL,
    quota NUMERIC(12,4) NOT NULL,
    amount NUMERIC(14,2) NOT NULL,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE traders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    license_code TEXT,
    contact JSONB,
    metadata JSONB DEFAULT '{}'
);

CREATE TABLE contracts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    type TEXT NOT NULL CHECK (type IN ('energy_participation', 'patrimonio', 'brand_license', 'service', 'trader', 'other')),
    code TEXT NOT NULL,
    title TEXT NOT NULL,
    counterparty_id UUID REFERENCES customers(id) ON DELETE SET NULL,
    trader_id UUID REFERENCES traders(id) ON DELETE SET NULL,
    cer_id UUID REFERENCES cers(id) ON DELETE SET NULL,
    patrimonio_id UUID REFERENCES patrimoni_destinati(id) ON DELETE SET NULL,
    start_date DATE,
    end_date DATE,
    terms JSONB DEFAULT '{}',
    normativa_refs JSONB DEFAULT '{}',
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE doc_templates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID REFERENCES tenants(id) ON DELETE SET NULL,
    code TEXT NOT NULL,
    name TEXT NOT NULL,
    format TEXT NOT NULL CHECK (format IN ('html', 'markdown', 'text')),
    content TEXT NOT NULL,
    placeholders JSONB DEFAULT '[]',
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (tenant_id, code)
);

CREATE TABLE generated_docs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    template_id UUID REFERENCES doc_templates(id) ON DELETE SET NULL,
    entity_type TEXT NOT NULL,
    entity_id UUID,
    payload JSONB NOT NULL,
    rendered_content TEXT,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabelle di supporto per simulatore e ristrutturazioni possono essere aggiunte successivamente.
-- Utilizzare view/materialized view per riparti GSE e riparti economici.
