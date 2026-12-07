\set ON_ERROR_STOP 1
create role app nologin; grant usage on schema public, auth to app; grant all on all tables in schema public to app; grant execute on all functions in schema auth to app;
insert into auth.users values ('00000000-0000-0000-0000-00000000000a'),('00000000-0000-0000-0000-00000000000b'),('00000000-0000-0000-0000-00000000000c');
insert into families(id,parent_user_id,parent_first_name) values ('10000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-00000000000a','Dana');
insert into kids(id,family_id,kid_user_id,first_name,birth_year,grade) values ('20000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-00000000000b','Kay',2011,'9th');
insert into kids(id,family_id,kid_user_id,first_name,birth_year,grade) values ('20000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-00000000000c','Jo',2010,'10th');
insert into parent_controls(kid_id) values ('20000000-0000-0000-0000-000000000001'),('20000000-0000-0000-0000-000000000002');
insert into consents(family_id,kid_id,statements,policy_version) values ('10000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000001','{a}','v1');
set role app;
set request.uid='00000000-0000-0000-0000-00000000000b';
insert into posts(kid_id,kind,situation,did,happened,status) values ('20000000-0000-0000-0000-000000000001','spark','bored','mowed','$20','approved');
select 'kid sees own, status='||status from posts;
set request.uid='00000000-0000-0000-0000-00000000000c';
select 'other kid sees (expect 0): '||count(*) from posts;
set request.uid='00000000-0000-0000-0000-00000000000a';
update posts set status='approved'; update parent_controls set audience='all' where kid_id='20000000-0000-0000-0000-000000000001';
set request.uid='00000000-0000-0000-0000-00000000000c';
select 'other kid sees after approve+all (expect 1): '||count(*) from posts;
select 'other kid sees Kay sales (expect 0): '||count(*) from sales;
do $$ begin
  insert into posts(kid_id,kind,situation,did,happened) values ('20000000-0000-0000-0000-000000000002','spark','a','b','c');
  raise notice 'FAIL: no-consent insert allowed';
exception when others then raise notice 'no-consent kid blocked: ok';
end $$;
reset role;
do $$ begin insert into kids(family_id,first_name,birth_year,grade) values ('10000000-0000-0000-0000-000000000001','Tiny',2016,'6th'); raise notice 'FAIL age';
exception when others then raise notice 'under-14 blocked: ok'; end $$;
