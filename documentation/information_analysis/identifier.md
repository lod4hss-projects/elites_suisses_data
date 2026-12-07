# Information about the `identifier` table

## Data Exploration

The table elites_suisses.identifier comprises links to different authority files.

Some are dereferenceable URIs, other URL to different pages.

In the perspective of LOD, we used the available information to create owl:sameAs relations
to Wikidata, idRef and LINDAS.

### Wikidata URIs

i = table "identifier"

'http://www.wikidata.org/entity/' + i."Identifier"



### IdRef URIs

i = table "identifier"

'http://www.idref.fr/' + i."Identifier" + '/id'



### LINDAS URIs

Regarding the LINDAS URIs identifiers, e.g. https://politics.ld.admin.ch/person/2060, the key of the person, here 2060, comes from the website of the Swiss Parlament: https://www.parlament.ch/en/biografie/wd/2060 - a person that is in on this website, like in this example Johann Ludwig Forrer, is **not necessarily** in LINDAS, like in this example.

The Swiss Parliament ID in Wikidata https://www.wikidata.org/wiki/Property:P1307 points to the Parliament website, not LINDAS. In the case of Forrer: https://www.wikidata.org/wiki/Q118183 .

We therefore collected the persons present in the corresponding LINDAS named graph (https://lindas.admin.ch/fch/curia), imported the data [through a CSV](../additional_data/LINDAS-persons-20261205.csv) to a dedicated table in the database, and only publish the owl:sameAs URIs of people de facto present in LINDAS  (to avoid broken links).
 

```
SELECT ?s ?idPerson (SAMPLE(?l) AS ?label) ?nOut ?nIn ?total
WHERE {
  {
    SELECT ?s ?idPerson (COUNT(?x) AS ?nOut) (COUNT(?y) AS ?nIn) ((COUNT(?x) + COUNT(?y)) AS ?total)
    WHERE {
      {
        SELECT DISTINCT ?s ?idPerson
        WHERE {
          GRAPH <https://lindas.admin.ch/fch/curia> {
            ?s a <http://schema.org/Person> .
            FILTER (isIRI(?s))
            BIND (STRAFTER(STR(?s), "https://politics.ld.admin.ch/person/") AS ?idPerson)
          }
        }
      }
      {
        GRAPH ?g2 {
          ?s ?p1 ?x .
        }
      }
      UNION
      {
        GRAPH ?g3 {
          ?y ?p2 ?s .
        }
      }
    }
    GROUP BY ?s ?idPerson
    ORDER BY DESC(?total) ?s
    # LIMIT 50
    OFFSET 0
  }
  OPTIONAL {
    VALUES ?lp {
      <http://www.w3.org/2000/01/rdf-schema#label>
      <https://sdhss.org/ontology/shortcuts/P9>
      <http://schema.org/name>
    }
    {
      ?s ?lp ?l .
    }
    UNION
    {
      GRAPH ?lg {
        ?s ?lp ?l .
      }
    }
  }
}
GROUP BY ?s ?nOut ?nIn ?total ?idPerson
ORDER BY DESC(?total) ?s
```




## Data Transformation

Cf. this script: [database_inspection/identifiers_data_wrangling.sql](../database_inspection/identifiers_data_wrangling.sql)
