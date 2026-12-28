# Diving club database

> Part of my portfolio: [ilangav.github.io](https://ilangav.github.io/projects/diving-club.html)

Design and implementation of the relational database of a scuba diving club, from the client's requirements to the SQL queries the club needs. First-semester project at IUT Montpellier-Sète (SAÉ S1.04, *Database design*, autumn 2025).

## The brief

The club wanted to manage its members (licence, medical certificate, diving and instructor levels), its training courses and the skills they validate, its outings (boat, dive site, date), the dive groups (*palanquées*) with their planned and actual depth and duration, and the equipment it lends.

## Entity-relationship model

![Entity-relationship model](docs/er-model.png)

Main design choices:

- **Levels and prerogatives**: a level (N1–N4, instructor levels E1–E4) grants two prerogatives, one for autonomous diving and one for supervised diving, each with a maximum authorised depth. Safety checks compare the planned depth of a group with the prerogatives of its divers.
- A member has at most one current level, one instructor level and one level in preparation, stored as three separate relationships.
- Equipment loans keep a loan date and a return date, so the history stays available and overlapping loans can be detected.

## Files

| File | Content |
| --- | --- |
| `diving_club.sql` | Table creation with primary keys, foreign keys and `CHECK` constraints, then a fictional data set (Oracle SQL) |
| `queries.sql` | 17 queries answering the club's questions and checking data consistency |
| `docs/er-model.png` | Entity-relationship model (made with Looping) |

## Run it

On an Oracle database (the dates use the `DD-MM-YYYY` format):

```sql
@diving_club.sql
@queries.sql
```

## Queries (examples)

- Divers whose group went deeper or stayed longer than planned, ranked by number of infringements.
- Groups planned deeper than their members are allowed to dive, or with supervised divers but no guide.
- Outings with more divers than seats on the boat; equipment lent twice over overlapping periods.
- Members who have only ever dived around Sète; the deepest site visited in 2025; the most active diver.

## My contribution

Team of four students. I designed most of the model and wrote most of the SQL: the creation script, the test data and the queries.

## What I learned

- Turning a client's description into entities, relationships and cardinalities, and defending those choices.
- Moving from a conceptual model to a relational schema with integrity constraints.
- Writing SQL that uses joins, subqueries, set operators (`MINUS`), grouping and correlated subqueries.
