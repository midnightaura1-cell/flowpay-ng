begin;
create schema if not exists flowpay_lab;
create table if not exists flowpay_lab.evidence (
 id bigint generated always as identity primary key,
 title text not null unique,
 status text not null check(status in ('pending','test_reviewed','needs_evidence')),
 updated_at timestamptz not null default now()
);
insert into flowpay_lab.evidence(title,status) values
 ('Synthetic corporate registration','pending'),('Synthetic regulatory authorization','needs_evidence'),('Synthetic reconciliation review','pending')
 on conflict(title) do nothing;
revoke all on schema flowpay_lab from public;
revoke all on all tables in schema flowpay_lab from public;
commit;
