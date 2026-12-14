-- Políticas RLS vigentes en producción (exportadas desde pg_policies el 14-12-2026)

alter table public.catalogo_chequeo enable row level security;
alter table public.catalogo_tarea enable row level security;
alter table public.chequeo enable row level security;
alter table public.configuracion_modelos enable row level security;
alter table public.conocimiento_offline enable row level security;
alter table public.consulta enable row level security;
alter table public.conversacion enable row level security;
alter table public.especificacion enable row level security;
alter table public.guia_paso enable row level security;
alter table public.kb_documento enable row level security;
alter table public.mensaje enable row level security;
alter table public.modelo_vehiculo enable row level security;
alter table public.pauta_mantencion enable row level security;
alter table public.perfil enable row level security;
alter table public.registro_mantencion enable row level security;
alter table public.retroalimentacion enable row level security;
alter table public.testigo enable row level security;
alter table public.vehiculo enable row level security;
drop policy if exists catalogo_chequeo_select on public.catalogo_chequeo;
create policy catalogo_chequeo_select on public.catalogo_chequeo as PERMISSIVE for SELECT to authenticated
  using (true);
drop policy if exists catalogo_tarea_select on public.catalogo_tarea;
create policy catalogo_tarea_select on public.catalogo_tarea as PERMISSIVE for SELECT to authenticated
  using (true);
drop policy if exists chequeo_update_propio on public.chequeo;
create policy chequeo_update_propio on public.chequeo as PERMISSIVE for UPDATE to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id))
  with check (((( SELECT auth.uid() AS uid) = usuario_id) AND (EXISTS ( SELECT 1
   FROM vehiculo v
  WHERE ((v.id = chequeo.vehiculo_id) AND (v.usuario_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists chequeo_delete_propio on public.chequeo;
create policy chequeo_delete_propio on public.chequeo as PERMISSIVE for DELETE to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists chequeo_insert_propio on public.chequeo;
create policy chequeo_insert_propio on public.chequeo as PERMISSIVE for INSERT to authenticated
  with check (((( SELECT auth.uid() AS uid) = usuario_id) AND (EXISTS ( SELECT 1
   FROM vehiculo v
  WHERE ((v.id = chequeo.vehiculo_id) AND (v.usuario_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists chequeo_select_propio on public.chequeo;
create policy chequeo_select_propio on public.chequeo as PERMISSIVE for SELECT to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists configuracion_modelos_lectura on public.configuracion_modelos;
create policy configuracion_modelos_lectura on public.configuracion_modelos as PERMISSIVE for SELECT to authenticated
  using (activo);
drop policy if exists configuracion_modelos_lectura_publica on public.configuracion_modelos;
create policy configuracion_modelos_lectura_publica on public.configuracion_modelos as PERMISSIVE for SELECT to anon, authenticated
  using ((activo = true));
drop policy if exists conocimiento_offline_select on public.conocimiento_offline;
create policy conocimiento_offline_select on public.conocimiento_offline as PERMISSIVE for SELECT to authenticated
  using (((usuario_id = ( SELECT auth.uid() AS uid)) OR (usuario_id IS NULL) OR comunitaria));
drop policy if exists consulta_delete_propia on public.consulta;
create policy consulta_delete_propia on public.consulta as PERMISSIVE for DELETE to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists consulta_insert_propia on public.consulta;
create policy consulta_insert_propia on public.consulta as PERMISSIVE for INSERT to authenticated
  with check ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists consulta_update_propia on public.consulta;
create policy consulta_update_propia on public.consulta as PERMISSIVE for UPDATE to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id))
  with check ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists consulta_select_propia on public.consulta;
create policy consulta_select_propia on public.consulta as PERMISSIVE for SELECT to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists conversacion_insert_propia on public.conversacion;
create policy conversacion_insert_propia on public.conversacion as PERMISSIVE for INSERT to authenticated
  with check ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists conversacion_delete_propia on public.conversacion;
create policy conversacion_delete_propia on public.conversacion as PERMISSIVE for DELETE to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists conversacion_select_propia on public.conversacion;
create policy conversacion_select_propia on public.conversacion as PERMISSIVE for SELECT to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists conversacion_update_propia on public.conversacion;
create policy conversacion_update_propia on public.conversacion as PERMISSIVE for UPDATE to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id))
  with check ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists especificacion_select on public.especificacion;
create policy especificacion_select on public.especificacion as PERMISSIVE for SELECT to authenticated
  using (true);
drop policy if exists guia_paso_select on public.guia_paso;
create policy guia_paso_select on public.guia_paso as PERMISSIVE for SELECT to authenticated
  using (true);
drop policy if exists kb_documento_select_publicado on public.kb_documento;
create policy kb_documento_select_publicado on public.kb_documento as PERMISSIVE for SELECT to authenticated
  using ((estado = 'publicado'::text));
drop policy if exists mensaje_select_propio on public.mensaje;
create policy mensaje_select_propio on public.mensaje as PERMISSIVE for SELECT to authenticated
  using ((EXISTS ( SELECT 1
   FROM conversacion c
  WHERE ((c.id = mensaje.conversacion_id) AND (c.usuario_id = ( SELECT auth.uid() AS uid))))));
drop policy if exists mensaje_insert_usuario on public.mensaje;
create policy mensaje_insert_usuario on public.mensaje as PERMISSIVE for INSERT to authenticated
  with check (((emisor = 'usuario'::text) AND (EXISTS ( SELECT 1
   FROM conversacion c
  WHERE ((c.id = mensaje.conversacion_id) AND (c.usuario_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists modelo_vehiculo_select on public.modelo_vehiculo;
create policy modelo_vehiculo_select on public.modelo_vehiculo as PERMISSIVE for SELECT to authenticated
  using (true);
drop policy if exists fotos_delete_propia on storage.objects;
create policy fotos_delete_propia on storage.objects as PERMISSIVE for DELETE to authenticated
  using (((bucket_id = 'fotos'::text) AND ((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text)));
drop policy if exists fotos_insert_propia on storage.objects;
create policy fotos_insert_propia on storage.objects as PERMISSIVE for INSERT to authenticated
  with check (((bucket_id = 'fotos'::text) AND ((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text)));
drop policy if exists fotos_select_propia on storage.objects;
create policy fotos_select_propia on storage.objects as PERMISSIVE for SELECT to authenticated
  using (((bucket_id = 'fotos'::text) AND ((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text)));
drop policy if exists pauta_mantencion_select on public.pauta_mantencion;
create policy pauta_mantencion_select on public.pauta_mantencion as PERMISSIVE for SELECT to authenticated
  using (true);
drop policy if exists perfil_select_propio on public.perfil;
create policy perfil_select_propio on public.perfil as PERMISSIVE for SELECT to authenticated
  using ((( SELECT auth.uid() AS uid) = id));
drop policy if exists perfil_update_propio on public.perfil;
create policy perfil_update_propio on public.perfil as PERMISSIVE for UPDATE to authenticated
  using ((( SELECT auth.uid() AS uid) = id))
  with check ((( SELECT auth.uid() AS uid) = id));
drop policy if exists perfil_insert_propio on public.perfil;
create policy perfil_insert_propio on public.perfil as PERMISSIVE for INSERT to authenticated
  with check ((( SELECT auth.uid() AS uid) = id));
drop policy if exists registro_mantencion_select_propio on public.registro_mantencion;
create policy registro_mantencion_select_propio on public.registro_mantencion as PERMISSIVE for SELECT to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists registro_mantencion_insert_propio on public.registro_mantencion;
create policy registro_mantencion_insert_propio on public.registro_mantencion as PERMISSIVE for INSERT to authenticated
  with check ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists registro_mantencion_delete_propio on public.registro_mantencion;
create policy registro_mantencion_delete_propio on public.registro_mantencion as PERMISSIVE for DELETE to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists registro_mantencion_update_propio on public.registro_mantencion;
create policy registro_mantencion_update_propio on public.registro_mantencion as PERMISSIVE for UPDATE to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id))
  with check ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists retroalimentacion_select_propia on public.retroalimentacion;
create policy retroalimentacion_select_propia on public.retroalimentacion as PERMISSIVE for SELECT to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists retroalimentacion_insert_propia on public.retroalimentacion;
create policy retroalimentacion_insert_propia on public.retroalimentacion as PERMISSIVE for INSERT to authenticated
  with check (((( SELECT auth.uid() AS uid) = usuario_id) AND ((mensaje_id IS NULL) OR (EXISTS ( SELECT 1
   FROM (mensaje m
     JOIN conversacion c ON ((c.id = m.conversacion_id)))
  WHERE ((m.id = retroalimentacion.mensaje_id) AND (c.usuario_id = ( SELECT auth.uid() AS uid)) AND (m.emisor = 'asistente'::text)))))));
drop policy if exists testigo_select on public.testigo;
create policy testigo_select on public.testigo as PERMISSIVE for SELECT to authenticated
  using (true);
drop policy if exists vehiculo_delete_propio on public.vehiculo;
create policy vehiculo_delete_propio on public.vehiculo as PERMISSIVE for DELETE to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists vehiculo_insert_propio on public.vehiculo;
create policy vehiculo_insert_propio on public.vehiculo as PERMISSIVE for INSERT to authenticated
  with check ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists vehiculo_update_propio on public.vehiculo;
create policy vehiculo_update_propio on public.vehiculo as PERMISSIVE for UPDATE to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id))
  with check ((( SELECT auth.uid() AS uid) = usuario_id));
drop policy if exists vehiculo_select_propio on public.vehiculo;
create policy vehiculo_select_propio on public.vehiculo as PERMISSIVE for SELECT to authenticated
  using ((( SELECT auth.uid() AS uid) = usuario_id));