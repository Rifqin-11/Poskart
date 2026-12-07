-- Remove default Minimalist layouts left behind when their organization was
-- deleted. Organization-owned layouts are intentionally preserved.
delete from public.layout_schemas as layout
where layout.organization_id is null
  and lower(layout.name) = 'minimalist'
  and layout.id like 'default-minimalist-org_%'
  and not exists (
    select 1
    from public.devices
    where devices.layout_schema_id = layout.id
  )
  and not exists (
    select 1
    from public.gallery_sessions
    where gallery_sessions.layout_schema_id = layout.id
  )
  and not exists (
    select 1
    from public.showcase_themes
    where showcase_themes.layout_schema_id = layout.id
  );
