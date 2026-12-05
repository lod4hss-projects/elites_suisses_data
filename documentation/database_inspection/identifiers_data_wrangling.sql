/*
 * December 2026
 * 
 * Using the available information, the view creates owl:sameAs relations
 * to wikidata, idRef and LINDAS
 * 
 * 
 */



select * 
from elites_suisses.identifier i
limit 10;


alter table elites_suisses.identifier add column creation_notes TEXT;

select i."Identifier_code", count(*) as num
from elites_suisses.identifier i
group by "Identifier_code" 
order by "Identifier_code" ;



/*
 * Wikidata
 */

select * 
from elites_suisses.identifier i
where i."Identifier_code" ~* 'wikida'
limit 10;


select i."zkf_ID_linked", concat('http://www.wikidata.org/entity/', i."Identifier") 
from elites_suisses.identifier i
where i."Identifier_code" ~* 'wikida'
limit 10;


select *
from elites_suisses.v_same_as
where "zkf_ID_linked" = 71142
limit 10;


select *
from elites_suisses.identite i 
where i.id = 71142;






/*
 * IdRef
 */

select * 
from elites_suisses.identifier i
where i."Identifier_code" ~* 'idRef'
limit 10;


select i."zkf_ID_linked", concat('http://www.idref.fr/', i."Identifier", '/id') 
from elites_suisses.identifier i
where i."Identifier_code" ~* 'idRef'
limit 10;








/*
 * Parlament - LINDAS
 * 
 * As stated in the documentation (), not all the persons that have 
 * an id in the Swiss parliament website have also a LINDAS URI.
 * 
 * We therefore use the data export from LINDAS (5 December 2026) to filter out 
 * the not available persons in the view.
 * 
 * This list should be update in the future
 * 
 */

 

select * 
from elites_suisses.identifier i
where i."Identifier_code" ~* 'parlem'
limit 10;

-- 3512 in December 2026
select count(*) 
from elites_suisses.identifier i
	join elites_suisses.t_lindas_persons tlp on tlp.idperson = i."Identifier"::integer 
where i."Identifier_code" ~* 'parlem'
limit 10;


select i."zkf_ID_linked", concat('https://politics.ld.admin.ch/person/', i."Identifier") 
from elites_suisses.identifier i
where i."Identifier_code" ~* 'parlem'
offset 3500
limit 10;






/*
 * create view
 */


select i."zkf_ID_linked", concat('http://www.wikidata.org/entity/', 
i."Identifier") same_as
from elites_suisses.identifier i
where i."Identifier_code" ~* 'wikida'
union
select i."zkf_ID_linked", 
concat('http://www.idref.fr/', i."Identifier", '/id') as same_as
from elites_suisses.identifier i
where i."Identifier_code" ~* 'idRef'
union 
select i."zkf_ID_linked", concat('https://politics.ld.admin.ch/person/', i."Identifier") 
from elites_suisses.identifier i
	join elites_suisses.t_lindas_persons tlp on tlp.idperson = i."Identifier"::integer 
where i."Identifier_code" ~* 'parlem'
order by "zkf_ID_linked" 
limit 50;


-- if needed add additional identifiers

CREATE OR REPLACE VIEW elites_suisses.v_same_as
AS 
select i."zkf_ID_linked", concat('http://www.wikidata.org/entity/', 
i."Identifier") same_as
from elites_suisses.identifier i
where i."Identifier_code" ~* 'wikida'
union
select i."zkf_ID_linked", 
concat('http://www.idref.fr/', i."Identifier", '/id') as same_as
from elites_suisses.identifier i
where i."Identifier_code" ~* 'idRef'
union
select i."zkf_ID_linked", concat('https://politics.ld.admin.ch/person/', i."Identifier") 
from elites_suisses.identifier i
	join elites_suisses.t_lindas_persons tlp on tlp.idperson = i."Identifier"::integer 
where i."Identifier_code" ~* 'parlem';


select *
from elites_suisses.v_same_as
order by "zkf_ID_linked" 
limit 20;


/*
 * Further identifiers
 */


SELECT *
FROM elites_suisses.identifier i 
where i."URL" ~ 'I82638';

SELECT *
FROM elites_suisses.identifier
WHERE "URL" LIKE '%http%http%';

-- deleted not possible to correct by hand
-- "zkf_ID_linked": 100552,50400,54883,60115,69384,98451
delete 
FROM elites_suisses.identifier
WHERE "URL" LIKE '%http%http%';



SELECT *
FROM elites_suisses.identifier i 
where i."URL" ~ 'Ruth_Lüthi';


SELECT *
FROM elites_suisses.identifier i 
where i."URL" ~ '\n';

update elites_suisses.identifier i set "URL" =  regexp_replace("URL", '\n', '')
where i."URL" ~ '\n';


select *
from elites_suisses.identifier
where "zkf_ID_linked" in (98451, 51952 ) ;

select *
from elites_suisses.identifier
where "zkf_ID_linked" in (98451, 51952 ) 
and"URL" ~ '\n';

delete from elites_suisses.identifier
where "zkf_ID_linked" in (98451, 51952 ) 
and "URL" ~ '\n';

