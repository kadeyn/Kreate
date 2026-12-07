-- Kreate initial schema. Parent-first: a parent's auth user owns a family,
-- kids belong to a family, and nothing a kid writes is public until the
-- parent's controls allow it. Names match spec/product.json and
-- spec/parent-controls.json.

create extension if not exists pgcrypto;

-- ---------- enums ----------
create type post_kind as enum ('spark', 'struggle', 'pivot');
create type review_status as enum ('pending', 'approved', 'rejected');
create type audience as enum ('family', 'friends', 'all');
create type reaction_kind as enum ('keep_going', 'idea', 'respect');
create type experience as enum ('has_customers', 'tried_not_yet', 'just_starting');
create type first_100 as enum ('save', 'buy', 'invest', 'unsure');

-- ---------- families, parents, kids ----------
create table families (
  id uuid primary key default gen_random_uuid(),
  parent_user_id uuid not null unique references auth.users (id) on delete cascade,
  parent_first_name text not null check (char_length(parent_first_name) <= 30),
  created_at timestamptz not null default now()
);

create table kids (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references families (id) on delete cascade,
  kid_user_id uuid unique references auth.users (id) on delete set null,
  first_name text not null check (char_length(first_name) <= 24),
  birth_year int not null,
  grade text not null check (grade in ('6th','7th','8th','9th','10th','11th','12th')),
  experience experience,
  first_100 first_100,
  joined_on date not null default current_date,
  created_at timestamptz not null default now()
);

-- 14 to 18 at sign-up only (approximate by birth year; refine with real age
-- verification). A trigger, not a check, so kids can keep their history as they age.
create or replace function check_kid_age() returns trigger language plpgsql as $$
begin
  if extract(year from now())::int - new.birth_year not between 14 and 18 then
    raise exception 'Kreate is for ages 14 to 18';
  end if;
  return new;
end $$;
create trigger kids_age before insert on kids for each row execute function check_kid_age();

-- One row per consent given. Never updated, only inserted or revoked.
create table consents (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references families (id) on delete cascade,
  kid_id uuid not null references kids (id) on delete cascade,
  statements text[] not null,
  policy_version text not null,
  given_at timestamptz not null default now(),
  revoked_at timestamptz,
  user_agent text
);

create table parent_controls (
  kid_id uuid primary key references kids (id) on delete cascade,
  audience audience not null default 'family',
  approve_posts boolean not null default true,
  photos boolean not null default true,
  voice boolean not null default false,
  business_feed boolean not null default true,
  mr_kreate boolean not null default true,
  sales_tracker boolean not null default true,
  quiet_hours boolean not null default true,
  daily_limit_minutes int not null default 0 check (daily_limit_minutes in (0, 30, 60, 90)),
  updated_at timestamptz not null default now()
);

-- ---------- kid content ----------
create table posts (
  id uuid primary key default gen_random_uuid(),
  kid_id uuid not null references kids (id) on delete cascade,
  kind post_kind not null,
  situation text not null check (char_length(situation) <= 120),
  did text not null check (char_length(did) <= 120),
  happened text check (char_length(happened) <= 120),
  photo_path text,
  status review_status not null default 'pending',
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  constraint happened_required check (kind = 'struggle' or happened is not null)
);

create table post_reactions (
  post_id uuid not null references posts (id) on delete cascade,
  kid_id uuid not null references kids (id) on delete cascade,
  kind reaction_kind not null,
  created_at timestamptz not null default now(),
  primary key (post_id, kid_id, kind)
);

-- ---------- businesses ----------
create table businesses (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null,
  city text,
  subscription_status text not null default 'trial' check (subscription_status in ('trial','active','paused','cancelled')),
  monthly_price_cents int check (monthly_price_cents between 4900 and 9900),
  created_at timestamptz not null default now()
);

create table business_videos (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references businesses (id) on delete cascade,
  caption text not null,
  video_path text not null,
  duration_seconds int check (duration_seconds between 5 and 90),
  published boolean not null default false,
  created_at timestamptz not null default now()
);

create table sparks (
  video_id uuid not null references business_videos (id) on delete cascade,
  kid_id uuid not null references kids (id) on delete cascade,
  note text check (char_length(note) <= 140),
  created_at timestamptz not null default now(),
  primary key (video_id, kid_id)
);

create table idea_drops (
  id uuid primary key default gen_random_uuid(),
  video_id uuid not null references business_videos (id) on delete cascade,
  kid_id uuid not null references kids (id) on delete cascade,
  text text check (char_length(text) <= 140),
  voice_path text,
  status review_status not null default 'pending',
  created_at timestamptz not null default now(),
  constraint drop_has_content check (text is not null or voice_path is not null)
);

-- ---------- private journey ----------
create table ideas (
  id uuid primary key default gen_random_uuid(),
  kid_id uuid not null references kids (id) on delete cascade,
  text text not null check (char_length(text) <= 200),
  source text not null,
  created_at timestamptz not null default now()
);

create table dreams (
  kid_id uuid primary key references kids (id) on delete cascade,
  right_now text check (char_length(right_now) <= 90),
  in_1_year text check (char_length(in_1_year) <= 90),
  by_18 text check (char_length(by_18) <= 90),
  updated_at timestamptz not null default now()
);

create table milestones (
  id uuid primary key default gen_random_uuid(),
  kid_id uuid not null references kids (id) on delete cascade,
  key text not null,
  detail text,
  reached_on date not null default current_date,
  unique (kid_id, key, detail)
);

create table sales (
  id uuid primary key default gen_random_uuid(),
  kid_id uuid not null references kids (id) on delete cascade,
  customer_label text not null check (char_length(customer_label) <= 30),
  amount_cents int not null check (amount_cents > 0),
  sold_on date not null default current_date,
  created_at timestamptz not null default now()
);

create table mr_kreate_messages (
  id bigint generated always as identity primary key,
  kid_id uuid not null references kids (id) on delete cascade,
  from_kid boolean not null,
  body text not null check (char_length(body) <= 500),
  created_at timestamptz not null default now()
);

create table usage_days (
  kid_id uuid not null references kids (id) on delete cascade,
  day date not null,
  minutes int not null default 0,
  primary key (kid_id, day)
);

-- ---------- helper functions for policies ----------
create or replace function is_parent_of(k uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from kids join families f on f.id = kids.family_id
                 where kids.id = k and f.parent_user_id = auth.uid());
$$;

create or replace function is_kid(k uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from kids where id = k and kid_user_id = auth.uid());
$$;

create or replace function current_kid() returns uuid
language sql stable security definer set search_path = public as $$
  select id from kids where kid_user_id = auth.uid();
$$;

create or replace function has_active_consent(k uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from consents where kid_id = k and revoked_at is null);
$$;

-- An approved post is visible to another kid only if the author's parent
-- chose audience 'all' (friends comes later with an approved-friends table).
create or replace function post_visible_to_others(k uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select audience = 'all' from parent_controls where kid_id = k), false);
$$;

-- New posts and drops are pending unless the parent turned approval off.
create or replace function set_initial_status() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if not coalesce((select approve_posts from parent_controls where kid_id = new.kid_id), true) then
    new.status := 'approved';
  else
    new.status := 'pending';
  end if;
  return new;
end $$;

create trigger posts_initial_status before insert on posts
  for each row execute function set_initial_status();
create trigger drops_initial_status before insert on idea_drops
  for each row execute function set_initial_status();

-- ---------- row level security ----------
alter table families enable row level security;
alter table kids enable row level security;
alter table consents enable row level security;
alter table parent_controls enable row level security;
alter table posts enable row level security;
alter table post_reactions enable row level security;
alter table businesses enable row level security;
alter table business_videos enable row level security;
alter table sparks enable row level security;
alter table idea_drops enable row level security;
alter table ideas enable row level security;
alter table dreams enable row level security;
alter table milestones enable row level security;
alter table sales enable row level security;
alter table mr_kreate_messages enable row level security;
alter table usage_days enable row level security;

-- Parents own their family
create policy fam_parent on families for all
  using (parent_user_id = auth.uid()) with check (parent_user_id = auth.uid());

-- Kids rows: parent full access, kid can read self
create policy kids_parent on kids for all
  using (exists (select 1 from families f where f.id = family_id and f.parent_user_id = auth.uid()))
  with check (exists (select 1 from families f where f.id = family_id and f.parent_user_id = auth.uid()));
create policy kids_self_read on kids for select using (kid_user_id = auth.uid());

-- Consents: parent inserts and reads; revoke by update of revoked_at
create policy consents_parent on consents for all
  using (is_parent_of(kid_id)) with check (is_parent_of(kid_id));

-- Controls: parent writes, kid reads
create policy controls_parent on parent_controls for all
  using (is_parent_of(kid_id)) with check (is_parent_of(kid_id));
create policy controls_kid_read on parent_controls for select using (is_kid(kid_id));

-- Posts
create policy posts_parent on posts for all using (is_parent_of(kid_id)) with check (is_parent_of(kid_id));
create policy posts_kid_own on posts for select using (is_kid(kid_id));
create policy posts_kid_insert on posts for insert
  with check (is_kid(kid_id) and has_active_consent(kid_id));
create policy posts_kid_delete on posts for delete using (is_kid(kid_id));
create policy posts_others on posts for select
  using (status = 'approved' and current_kid() is not null and post_visible_to_others(kid_id));

-- Reactions: a kid reacts as themself to posts they can see
create policy reactions_kid on post_reactions for all
  using (is_kid(kid_id)) with check (is_kid(kid_id));
create policy reactions_read on post_reactions for select using (current_kid() is not null);

-- Businesses and videos: readable by signed-in users, written by service role only
create policy biz_read on businesses for select using (auth.uid() is not null);
create policy videos_read on business_videos for select using (published and auth.uid() is not null);

-- Sparks
create policy sparks_kid on sparks for all using (is_kid(kid_id)) with check (is_kid(kid_id));
create policy sparks_parent on sparks for select using (is_parent_of(kid_id));

-- Idea drops
create policy drops_parent on idea_drops for all using (is_parent_of(kid_id)) with check (is_parent_of(kid_id));
create policy drops_kid_own on idea_drops for select using (is_kid(kid_id));
create policy drops_kid_insert on idea_drops for insert
  with check (is_kid(kid_id) and has_active_consent(kid_id));
create policy drops_others on idea_drops for select
  using (status = 'approved' and current_kid() is not null);

-- Private journey tables: kid and their parent only
create policy ideas_rw on ideas for all
  using (is_kid(kid_id) or is_parent_of(kid_id)) with check (is_kid(kid_id) or is_parent_of(kid_id));
create policy dreams_rw on dreams for all
  using (is_kid(kid_id) or is_parent_of(kid_id)) with check (is_kid(kid_id) or is_parent_of(kid_id));
create policy milestones_rw on milestones for all
  using (is_kid(kid_id) or is_parent_of(kid_id)) with check (is_kid(kid_id) or is_parent_of(kid_id));
create policy sales_rw on sales for all
  using (is_kid(kid_id) or is_parent_of(kid_id)) with check (is_kid(kid_id) or is_parent_of(kid_id));
create policy mr_rw on mr_kreate_messages for all
  using (is_kid(kid_id) or is_parent_of(kid_id)) with check (is_kid(kid_id) or is_parent_of(kid_id));
create policy usage_rw on usage_days for all
  using (is_kid(kid_id) or is_parent_of(kid_id)) with check (is_kid(kid_id) or is_parent_of(kid_id));

-- Parent's "erase everything": deleting the family cascades to every kid table.
