-- Align explicit API role grants with Supabase's default-revoked public schema policy.
-- Preserves read-only / RPC-only table boundaries while allowing RLS-governed access.

grant usage on schema public to authenticated, service_role;

-- Service role requires full access to public tables, sequences, and routines.
grant all privileges on all tables in schema public to service_role;
grant all privileges on all sequences in schema public to service_role;
grant execute on all functions in schema public to service_role;

-- Authenticated role needs sequence usage for identity columns on writable tables.
grant usage, select on all sequences in schema public to authenticated;

-- Read-only / RPC-managed early tables (RLS allows SELECT only).
grant select on table
  public.audit_log,
  public.experiment_method_history,
  public.sample_flow,
  public.sys_permission,
  public.task_assignee,
  public.task_group_assignee,
  public.task_status_history
to authenticated;

-- Append-only tables (RLS allows SELECT and INSERT only).
grant select, insert on table
  public.attachment,
  public.experiment_data
to authenticated;

-- Versioned method table (RLS allows SELECT, INSERT, UPDATE).
grant select, insert, update on table
  public.experiment_method
to authenticated;

-- RLS-managed operational & admin tables (RLS policies govern ALL operations).
grant select, insert, update, delete on table
  public.experiment_task,
  public.lab_department,
  public.lab_group,
  public.lab_laboratory,
  public.research_project,
  public.sample,
  public.sys_category,
  public.sys_parameter,
  public.sys_position,
  public.sys_role,
  public.sys_role_permission,
  public.sys_unit,
  public.sys_user,
  public.sys_user_qualification,
  public.sys_user_role,
  public.sys_user_skill,
  public.sys_user_training,
  public.task_sample
to authenticated;
