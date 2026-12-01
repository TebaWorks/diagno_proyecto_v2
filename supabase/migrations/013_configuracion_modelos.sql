create table if not exists public.configuracion_modelos (
  id text primary key,
  nombre_archivo text not null,
  version text not null,
  url_descarga text not null check (url_descarga like 'https://%'),
  tamanio_bytes bigint not null check (tamanio_bytes > 0),
  sha256 text not null check (sha256 ~ '^[A-Fa-f0-9]{64}$'),
  activo boolean not null default true,
  creado_en timestamptz not null default now()
);

alter table public.configuracion_modelos enable row level security;

-- Solo lectura para usuarios autenticados; se modifica desde el panel
drop policy if exists "configuracion_modelos_lectura" on public.configuracion_modelos;
create policy "configuracion_modelos_lectura" on public.configuracion_modelos
  for select to authenticated using (activo);