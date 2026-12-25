-- Development only. No real financial or identity data.
begin;
create schema if not exists compliance_lab;
create table compliance_lab.regulatory_authorities (
 id uuid primary key default gen_random_uuid(), name text not null unique
);
create table compliance_lab.regulatory_documents (
 id uuid primary key default gen_random_uuid(), authority_id uuid references compliance_lab.regulatory_authorities(id),
 title text not null, public_reference text, created_at timestamptz not null default now()
);
create table compliance_lab.authorization_records (
 id uuid primary key default gen_random_uuid(), document_id uuid not null references compliance_lab.regulatory_documents(id),
 reported_status text not null check (reported_status in ('submitted','user_reported','unverified')),
 created_at timestamptz not null default now()
);
create table compliance_lab.compliance_requirements (
 id uuid primary key default gen_random_uuid(), authority_id uuid references compliance_lab.regulatory_authorities(id),
 description text not null, source_url text
);
create table compliance_lab.compliance_reviews (
 id uuid primary key default gen_random_uuid(), requirement_id uuid not null references compliance_lab.compliance_requirements(id),
 outcome text not null check (outcome in ('pending','needs_evidence','test_reviewed')),
 reviewed_at timestamptz not null default now()
);
create table compliance_lab.audit_events (
 id bigint generated always as identity primary key, table_name text not null, operation text not null,
 record_id uuid not null, occurred_at timestamptz not null default now()
);
create function compliance_lab.log_event() returns trigger language plpgsql set search_path = pg_catalog, compliance_lab as $$
begin
 insert into compliance_lab.audit_events(table_name,operation,record_id)
 values (TG_TABLE_NAME,TG_OP,case when TG_OP='DELETE' then OLD.id else NEW.id end);
 if TG_OP='DELETE' then return OLD; end if;
 return NEW;
end; $$;
do $$ declare t text; begin
 foreach t in array array['regulatory_authorities','regulatory_documents','authorization_records','compliance_requirements','compliance_reviews'] loop
 execute format('create trigger audit_change after insert or update or delete on compliance_lab.%I for each row execute function compliance_lab.log_event()',t);
 execute format('alter table compliance_lab.%I enable row level security',t);
 end loop;
end $$;
alter table compliance_lab.audit_events enable row level security;
revoke all on schema compliance_lab from public, anon, authenticated;
revoke all on all tables in schema compliance_lab from public, anon, authenticated;
commit;
