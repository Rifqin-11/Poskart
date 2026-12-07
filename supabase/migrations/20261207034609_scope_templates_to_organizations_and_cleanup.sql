-- Check template assignments after all cascades from an organization deletion.
-- A direct deletion of a frame that is still assigned to a device still fails.
alter table public.device_frame_templates
  drop constraint device_frame_templates_template_id_fkey,
  add constraint device_frame_templates_template_id_fkey
    foreign key (template_id) references public.templates(id) on delete no action;

-- Delete unused starter frames left behind by deleted organizations.
delete from public.templates as template
where template.organization_id is null
  and template.category = 'frame'
  and template.is_default
  and template.id ~ '^TPL-POSKART-[0-9a-f]{32}-(border|brand|four)$'
  and template.usage_count = 0
  and not exists (
    select 1 from public.device_frame_templates where template_id = template.id
  )
  and not exists (
    select 1 from public.devices
    where devices.template = template.id or template.id = any(frame_templates)
  )
  and not exists (
    select 1 from public.gallery_sessions where template_id = template.id
  )
  and not exists (
    select 1 from public.pos_sales where template_id = template.id
  )
  and not exists (
    select 1 from public.transactions where template_id = template.id
  )
  and not exists (
    select 1 from public.showcase_templates where template_id = template.id
  );

-- Templates belong to an organization. Cascading the ownership relationship
-- prevents future organization deletions from leaving visible orphan frames.
alter table public.templates
  drop constraint templates_tenant_id_fkey,
  add constraint templates_tenant_id_fkey
    foreign key (organization_id) references public.organizations(id) on delete cascade;
