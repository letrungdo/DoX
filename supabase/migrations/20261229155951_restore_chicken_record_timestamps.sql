-- The "new" and "edited" badges read created_at/updated_at. The 20260915 rewrites
-- of these functions dropped both, so a badge vanished on the next refresh.

create or replace function public.get_shared_chicken_batches(
  p_owner_id uuid,
  p_year int default null
)
returns jsonb
language sql
security invoker
stable
set search_path = ''
as $$
  select coalesce((
    select jsonb_agg(
      jsonb_build_object(
        'id', b.id,
        'name', b.name,
        'incubation_date', b.incubation_date,
        'quantity', b.quantity,
        'actual_hatch_date', b.actual_hatch_date,
        'dead_quantity', b.dead_quantity,
        'kept_quantity', b.kept_quantity,
        'created_at', b.created_at,
        'updated_at', b.updated_at,
        'vaccinations', coalesce((
          select jsonb_agg(jsonb_build_object(
            'id', v.id,
            'title', v.title,
            'scheduled_date', v.scheduled_date,
            'is_completed', v.is_completed
          ) order by v.scheduled_date)
          from public.vaccinations v
          where v.batch_id = b.id and v.user_id = p_owner_id
        ), '[]'::jsonb),
        'expenses', coalesce((
          select jsonb_agg(jsonb_build_object(
            'id', e.id,
            'type', e.type,
            'amount', e.amount,
            'date', e.date,
            'note', e.note,
            'created_at', e.created_at,
            'updated_at', e.updated_at
          ) order by e.date, e.created_at)
          from public.expenses e
          where e.batch_id = b.id and e.user_id = p_owner_id
        ), '[]'::jsonb),
        'cock_sales', coalesce((
          select jsonb_agg(jsonb_build_object(
            'id', s.id,
            'note', s.note,
            'amount', s.amount,
            'date', s.date,
            'category', s.category,
            'created_at', s.created_at,
            'updated_at', s.updated_at
          ) order by s.date, s.created_at)
          from public.cock_sales s
          where s.batch_id = b.id and s.user_id = p_owner_id
        ), '[]'::jsonb),
        'batch_sales', coalesce((
          select jsonb_agg(jsonb_build_object(
            'id', s.id,
            'date', s.date,
            'quantity', s.quantity,
            'amount', s.amount,
            'note', s.note,
            'created_at', s.created_at,
            'updated_at', s.updated_at
          ) order by s.date)
          from public.batch_sales s
          where s.batch_id = b.id and s.user_id = p_owner_id
        ), '[]'::jsonb)
      ) order by b.incubation_date desc, b.created_at desc
    )
    from public.chicken_batches b
    where b.user_id = p_owner_id
      and (p_year is null
        or extract(year from b.incubation_date) between p_year - 1 and p_year)
  ), '[]'::jsonb);
$$;

create or replace function public.get_chicken_batches(p_year int default null)
returns jsonb
language sql
security invoker
stable
set search_path = ''
as $$
  select coalesce((
    select jsonb_agg(
      jsonb_build_object(
        'id', b.id,
        'name', b.name,
        'incubation_date', b.incubation_date,
        'quantity', b.quantity,
        'actual_hatch_date', b.actual_hatch_date,
        'dead_quantity', b.dead_quantity,
        'kept_quantity', b.kept_quantity,
        'created_at', b.created_at,
        'updated_at', b.updated_at,
        'vaccinations', coalesce((
          select jsonb_agg(
            jsonb_build_object(
              'id', v.id,
              'title', v.title,
              'scheduled_date', v.scheduled_date,
              'is_completed', v.is_completed
            ) order by v.scheduled_date
          )
          from public.vaccinations v
          where v.batch_id = b.id
        ), '[]'::jsonb),
        'expenses', coalesce((
          select jsonb_agg(
            jsonb_build_object(
              'id', e.id,
              'type', e.type,
              'amount', e.amount,
              'date', e.date,
              'note', e.note,
              'created_at', e.created_at,
              'updated_at', e.updated_at
            ) order by e.date, e.created_at
          )
          from public.expenses e
          where e.batch_id = b.id
        ), '[]'::jsonb),
        'cock_sales', coalesce((
          select jsonb_agg(
            jsonb_build_object(
              'id', s.id,
              'note', s.note,
              'amount', s.amount,
              'date', s.date,
              'category', s.category,
              'created_at', s.created_at,
              'updated_at', s.updated_at
            ) order by s.date, s.created_at
          )
          from public.cock_sales s
          where s.batch_id = b.id
        ), '[]'::jsonb),
        'batch_sales', coalesce((
          select jsonb_agg(
            jsonb_build_object(
              'id', s.id,
              'date', s.date,
              'quantity', s.quantity,
              'amount', s.amount,
              'note', s.note,
              'created_at', s.created_at,
              'updated_at', s.updated_at
            ) order by s.date
          )
          from public.batch_sales s
          where s.batch_id = b.id
        ), '[]'::jsonb)
      ) order by b.incubation_date desc, b.created_at desc
    )
    from public.chicken_batches b
    where b.user_id = auth.uid() -- STRICT FILTER: Only own batches
      and (p_year is null
           or extract(year from b.incubation_date) between p_year - 1 and p_year)
  ), '[]'::jsonb);
$$;

create or replace function public.get_global_cock_sales(p_year int default null)
returns jsonb
language sql
security invoker
stable
set search_path = ''
as $$
  select coalesce((
    select jsonb_agg(
      jsonb_build_object(
        'id', s.id,
        'note', s.note,
        'amount', s.amount,
        'date', s.date,
        'category', s.category,
        'created_at', s.created_at,
        'updated_at', s.updated_at
      ) order by s.date desc, s.created_at desc
    )
    from public.cock_sales s
    where s.user_id = auth.uid() -- STRICT FILTER: Only own sales
      and s.batch_id is null
      and (p_year is null
           or extract(year from s.date) between p_year - 1 and p_year)
  ), '[]'::jsonb);
$$;

create or replace function public.get_global_expenses(p_year int default null)
returns jsonb
language sql
security invoker
stable
set search_path = ''
as $$
  select coalesce((
    select jsonb_agg(
      jsonb_build_object(
        'id', e.id,
        'type', e.type,
        'amount', e.amount,
        'date', e.date,
        'note', e.note,
        'created_at', e.created_at,
        'updated_at', e.updated_at
      ) order by e.date desc, e.created_at desc
    )
    from public.expenses e
    where e.user_id = auth.uid() -- STRICT FILTER: Only own expenses
      and e.batch_id is null
      and (p_year is null
           or extract(year from e.date) between p_year - 1 and p_year)
  ), '[]'::jsonb);
$$;
