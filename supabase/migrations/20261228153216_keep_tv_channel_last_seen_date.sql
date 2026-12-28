-- Lets the refresh say when each channel was last seen playing.
--
-- The run used to drop any channel whose links did not answer at that one
-- moment, which took national channels off the list for two days whenever
-- their host had a bad night. It now keeps a channel for a week after it was
-- last seen, and for that the date has to survive a run that did not see it.
-- A row sent without one is stamped with the time of the run, as before.
create or replace function public.replace_tv_channels(
  p_country text,
  p_rows jsonb
)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_count integer;
begin
  -- An empty result is a failed run, not a country that went off the air, so
  -- it must never be allowed to wipe a list that was working.
  if p_rows is null or jsonb_array_length(p_rows) = 0 then
    raise exception 'replace_tv_channels: refusing to empty %', p_country;
  end if;

  delete from public.tv_channels where country_code = p_country;

  insert into public.tv_channels (
    country_code, slug, name, url, urls, logo, categories, quality,
    is_geo_blocked, is_intermittent, headers, sort_order, checked_at
  )
  select
    p_country,
    row_value ->> 'slug',
    row_value ->> 'name',
    row_value ->> 'url',
    -- A run written before this column existed sends no `urls`; the one link
    -- it does send is then the whole list.
    coalesce(
      nullif(array(select jsonb_array_elements_text(row_value -> 'urls')), '{}'),
      array[row_value ->> 'url']
    ),
    row_value ->> 'logo',
    -- A missing or empty `categories` yields no rows, and `array()` over no
    -- rows is already the empty array the column wants.
    array(select jsonb_array_elements_text(row_value -> 'categories')),
    row_value ->> 'quality',
    coalesce((row_value -> 'is_geo_blocked')::boolean, false),
    coalesce((row_value -> 'is_intermittent')::boolean, false),
    coalesce(row_value -> 'headers', '{}'::jsonb),
    (row_value ->> 'sort_order')::integer,
    coalesce((row_value ->> 'checked_at')::timestamptz, now())
  from jsonb_array_elements(p_rows) as row_value;

  get diagnostics v_count = row_count;
  return v_count;
end;
$$;
