-- Viagem em Conta: estrutura do banco no Supabase
-- Rodar inteiro no SQL Editor do projeto.

-- Tabelas --------------------------------------------------------------

create table if not exists public.categorias (
  id          uuid primary key,
  usuario_id  uuid not null default auth.uid() references auth.users(id) on delete cascade,
  nome        text not null,
  cor         bigint not null
);

create table if not exists public.viagens (
  id          uuid primary key,
  usuario_id  uuid not null default auth.uid() references auth.users(id) on delete cascade,
  nome        text not null,
  destino     text not null,
  data_inicio date not null,
  data_fim    date not null,
  orcamento   numeric(12,2) not null default 0
);

create table if not exists public.participantes (
  id         uuid primary key,
  viagem_id  uuid not null references public.viagens(id) on delete cascade,
  nome       text not null,
  telefone   text
);

create table if not exists public.despesas (
  id               uuid primary key,
  viagem_id        uuid not null references public.viagens(id) on delete cascade,
  categoria_id     uuid not null references public.categorias(id),
  participante_id  uuid not null references public.participantes(id),
  descricao        text not null,
  valor            numeric(12,2) not null,
  data             date not null,
  comprovante_url  text
);

-- Permissões da Data API -------------------------------------------------
-- Projetos novos do Supabase podem não liberar tabelas novas para a API
-- automaticamente. Sem estes GRANTs o app recebe "permission denied".
-- O RLS abaixo continua limitando cada usuário aos próprios dados.

grant usage on schema public to authenticated;
grant select, insert, update, delete on public.categorias    to authenticated;
grant select, insert, update, delete on public.viagens       to authenticated;
grant select, insert, update, delete on public.participantes to authenticated;
grant select, insert, update, delete on public.despesas      to authenticated;

-- Segurança: cada usuário só acessa os próprios dados (RLS) -------------

alter table public.categorias    enable row level security;
alter table public.viagens       enable row level security;
alter table public.participantes enable row level security;
alter table public.despesas      enable row level security;

create policy "categorias do usuario" on public.categorias
  for all using (usuario_id = auth.uid()) with check (usuario_id = auth.uid());

create policy "viagens do usuario" on public.viagens
  for all using (usuario_id = auth.uid()) with check (usuario_id = auth.uid());

create policy "participantes das viagens do usuario" on public.participantes
  for all
  using (exists (select 1 from public.viagens v where v.id = viagem_id and v.usuario_id = auth.uid()))
  with check (exists (select 1 from public.viagens v where v.id = viagem_id and v.usuario_id = auth.uid()));

create policy "despesas das viagens do usuario" on public.despesas
  for all
  using (exists (select 1 from public.viagens v where v.id = viagem_id and v.usuario_id = auth.uid()))
  with check (exists (select 1 from public.viagens v where v.id = viagem_id and v.usuario_id = auth.uid()));

-- Storage: bucket privado das fotos dos comprovantes --------------------
-- Cada foto fica em comprovantes/{usuario_id}/{despesa_id}.jpg

insert into storage.buckets (id, name, public)
values ('comprovantes', 'comprovantes', false)
on conflict (id) do nothing;

create policy "comprovantes do usuario" on storage.objects
  for all to authenticated
  using (bucket_id = 'comprovantes' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'comprovantes' and (storage.foldername(name))[1] = auth.uid()::text);
