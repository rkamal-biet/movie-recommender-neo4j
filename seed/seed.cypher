// ============================================================
// Movie Recommendation System — Seed Data
// Graph model:
//   (User)-[:LIKES]->(Movie)
//   (Actor)-[:ACTED_IN]->(Movie)
//   (Movie)-[:DIRECTED_BY]->(Director)
// ============================================================

// ---- Clean slate ----
MATCH (n) DETACH DELETE n;

// ---- Constraints (uniqueness + implicit indexes) ----
CREATE CONSTRAINT user_name IF NOT EXISTS FOR (u:User) REQUIRE u.name IS UNIQUE;
CREATE CONSTRAINT movie_title IF NOT EXISTS FOR (m:Movie) REQUIRE m.title IS UNIQUE;
CREATE CONSTRAINT actor_name IF NOT EXISTS FOR (a:Actor) REQUIRE a.name IS UNIQUE;
CREATE CONSTRAINT director_name IF NOT EXISTS FOR (d:Director) REQUIRE d.name IS UNIQUE;

// ---- Movies ----
CREATE (:Movie {title: 'Inception', year: 2010, genre: 'Sci-Fi'});
CREATE (:Movie {title: 'Interstellar', year: 2014, genre: 'Sci-Fi'});
CREATE (:Movie {title: 'The Dark Knight', year: 2008, genre: 'Action'});
CREATE (:Movie {title: 'Tenet', year: 2020, genre: 'Sci-Fi'});
CREATE (:Movie {title: 'Oppenheimer', year: 2023, genre: 'Drama'});
CREATE (:Movie {title: 'The Wolf of Wall Street', year: 2013, genre: 'Drama'});
CREATE (:Movie {title: 'Shutter Island', year: 2010, genre: 'Thriller'});
CREATE (:Movie {title: 'The Departed', year: 2006, genre: 'Crime'});
CREATE (:Movie {title: 'Titanic', year: 1997, genre: 'Romance'});
CREATE (:Movie {title: 'Catch Me If You Can', year: 2002, genre: 'Crime'});
CREATE (:Movie {title: 'Pulp Fiction', year: 1994, genre: 'Crime'});
CREATE (:Movie {title: 'Kill Bill', year: 2003, genre: 'Action'});
CREATE (:Movie {title: 'Django Unchained', year: 2012, genre: 'Western'});
CREATE (:Movie {title: 'Once Upon a Time in Hollywood', year: 2019, genre: 'Drama'});
CREATE (:Movie {title: 'Fight Club', year: 1999, genre: 'Drama'});
CREATE (:Movie {title: 'Se7en', year: 1995, genre: 'Thriller'});
CREATE (:Movie {title: 'Gone Girl', year: 2014, genre: 'Thriller'});
CREATE (:Movie {title: 'The Social Network', year: 2010, genre: 'Drama'});
CREATE (:Movie {title: 'Jurassic Park', year: 1993, genre: 'Adventure'});
CREATE (:Movie {title: 'Saving Private Ryan', year: 1998, genre: 'War'});
CREATE (:Movie {title: 'Schindler\'s List', year: 1993, genre: 'Drama'});
CREATE (:Movie {title: 'The Matrix', year: 1999, genre: 'Sci-Fi'});
CREATE (:Movie {title: 'John Wick', year: 2014, genre: 'Action'});
CREATE (:Movie {title: 'Avatar', year: 2009, genre: 'Sci-Fi'});

// ---- Directors ----
CREATE (:Director {name: 'Christopher Nolan'});
CREATE (:Director {name: 'Martin Scorsese'});
CREATE (:Director {name: 'Quentin Tarantino'});
CREATE (:Director {name: 'David Fincher'});
CREATE (:Director {name: 'Steven Spielberg'});
CREATE (:Director {name: 'James Cameron'});
CREATE (:Director {name: 'Lana Wachowski'});
CREATE (:Director {name: 'Chad Stahelski'});

// ---- Actors ----
CREATE (:Actor {name: 'Leonardo DiCaprio'});
CREATE (:Actor {name: 'Matthew McConaughey'});
CREATE (:Actor {name: 'Christian Bale'});
CREATE (:Actor {name: 'Cillian Murphy'});
CREATE (:Actor {name: 'Brad Pitt'});
CREATE (:Actor {name: 'Uma Thurman'});
CREATE (:Actor {name: 'Samuel L. Jackson'});
CREATE (:Actor {name: 'Tom Hanks'});
CREATE (:Actor {name: 'Keanu Reeves'});
CREATE (:Actor {name: 'Kate Winslet'});
CREATE (:Actor {name: 'Matt Damon'});
CREATE (:Actor {name: 'Jesse Eisenberg'});
CREATE (:Actor {name: 'Ben Affleck'});
CREATE (:Actor {name: 'Jamie Foxx'});
CREATE (:Actor {name: 'Anne Hathaway'});
CREATE (:Actor {name: 'John David Washington'});

// ---- Users ----
CREATE (:User {name: 'Raj', age: 35});
CREATE (:User {name: 'Priya', age: 29});
CREATE (:User {name: 'Alex', age: 31});
CREATE (:User {name: 'Sara', age: 26});
CREATE (:User {name: 'David', age: 41});
CREATE (:User {name: 'Meera', age: 33});
CREATE (:User {name: 'Ken', age: 24});
CREATE (:User {name: 'Lena', age: 38});

// ---- DIRECTED_BY ----
MATCH (m:Movie), (d:Director {name: 'Christopher Nolan'})
WHERE m.title IN ['Inception', 'Interstellar', 'The Dark Knight', 'Tenet', 'Oppenheimer']
CREATE (m)-[:DIRECTED_BY]->(d);

MATCH (m:Movie), (d:Director {name: 'Martin Scorsese'})
WHERE m.title IN ['The Wolf of Wall Street', 'Shutter Island', 'The Departed']
CREATE (m)-[:DIRECTED_BY]->(d);

MATCH (m:Movie), (d:Director {name: 'Quentin Tarantino'})
WHERE m.title IN ['Pulp Fiction', 'Kill Bill', 'Django Unchained', 'Once Upon a Time in Hollywood']
CREATE (m)-[:DIRECTED_BY]->(d);

MATCH (m:Movie), (d:Director {name: 'David Fincher'})
WHERE m.title IN ['Fight Club', 'Se7en', 'Gone Girl', 'The Social Network']
CREATE (m)-[:DIRECTED_BY]->(d);

MATCH (m:Movie), (d:Director {name: 'Steven Spielberg'})
WHERE m.title IN ['Jurassic Park', 'Saving Private Ryan', 'Schindler\'s List', 'Catch Me If You Can']
CREATE (m)-[:DIRECTED_BY]->(d);

MATCH (m:Movie), (d:Director {name: 'James Cameron'})
WHERE m.title IN ['Titanic', 'Avatar']
CREATE (m)-[:DIRECTED_BY]->(d);

MATCH (m:Movie {title: 'The Matrix'}), (d:Director {name: 'Lana Wachowski'})
CREATE (m)-[:DIRECTED_BY]->(d);

MATCH (m:Movie {title: 'John Wick'}), (d:Director {name: 'Chad Stahelski'})
CREATE (m)-[:DIRECTED_BY]->(d);

// ---- ACTED_IN ----
MATCH (a:Actor {name: 'Leonardo DiCaprio'}), (m:Movie)
WHERE m.title IN ['Inception', 'The Wolf of Wall Street', 'Shutter Island', 'The Departed', 'Titanic', 'Catch Me If You Can', 'Django Unchained', 'Once Upon a Time in Hollywood']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Matthew McConaughey'}), (m:Movie)
WHERE m.title IN ['Interstellar', 'The Wolf of Wall Street']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Christian Bale'}), (m:Movie)
WHERE m.title IN ['The Dark Knight']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Cillian Murphy'}), (m:Movie)
WHERE m.title IN ['Inception', 'The Dark Knight', 'Oppenheimer']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Brad Pitt'}), (m:Movie)
WHERE m.title IN ['Fight Club', 'Se7en', 'Once Upon a Time in Hollywood']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Uma Thurman'}), (m:Movie)
WHERE m.title IN ['Pulp Fiction', 'Kill Bill']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Samuel L. Jackson'}), (m:Movie)
WHERE m.title IN ['Pulp Fiction', 'Django Unchained', 'Jurassic Park']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Tom Hanks'}), (m:Movie)
WHERE m.title IN ['Saving Private Ryan', 'Catch Me If You Can']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Keanu Reeves'}), (m:Movie)
WHERE m.title IN ['The Matrix', 'John Wick']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Kate Winslet'}), (m:Movie)
WHERE m.title IN ['Titanic']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Matt Damon'}), (m:Movie)
WHERE m.title IN ['The Departed', 'Saving Private Ryan', 'Interstellar', 'Oppenheimer']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Jesse Eisenberg'}), (m:Movie)
WHERE m.title IN ['The Social Network']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Ben Affleck'}), (m:Movie)
WHERE m.title IN ['Gone Girl']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Jamie Foxx'}), (m:Movie)
WHERE m.title IN ['Django Unchained']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'Anne Hathaway'}), (m:Movie)
WHERE m.title IN ['Interstellar', 'The Dark Knight']
CREATE (a)-[:ACTED_IN]->(m);

MATCH (a:Actor {name: 'John David Washington'}), (m:Movie)
WHERE m.title IN ['Tenet']
CREATE (a)-[:ACTED_IN]->(m);

// ---- LIKES ----
MATCH (u:User {name: 'Raj'}), (m:Movie)
WHERE m.title IN ['Inception', 'Interstellar', 'The Dark Knight', 'The Matrix', 'Fight Club']
CREATE (u)-[:LIKES {rating: 5}]->(m);

MATCH (u:User {name: 'Priya'}), (m:Movie)
WHERE m.title IN ['Inception', 'Titanic', 'The Wolf of Wall Street', 'Gone Girl']
CREATE (u)-[:LIKES {rating: 4}]->(m);

MATCH (u:User {name: 'Alex'}), (m:Movie)
WHERE m.title IN ['Pulp Fiction', 'Kill Bill', 'Django Unchained', 'Fight Club', 'Se7en']
CREATE (u)-[:LIKES {rating: 5}]->(m);

MATCH (u:User {name: 'Sara'}), (m:Movie)
WHERE m.title IN ['Titanic', 'Avatar', 'Catch Me If You Can', 'The Social Network']
CREATE (u)-[:LIKES {rating: 4}]->(m);

MATCH (u:User {name: 'David'}), (m:Movie)
WHERE m.title IN ['Saving Private Ryan', 'Schindler\'s List', 'Jurassic Park', 'The Departed']
CREATE (u)-[:LIKES {rating: 5}]->(m);

MATCH (u:User {name: 'Meera'}), (m:Movie)
WHERE m.title IN ['Interstellar', 'Inception', 'Oppenheimer', 'Tenet', 'The Matrix']
CREATE (u)-[:LIKES {rating: 5}]->(m);

MATCH (u:User {name: 'Ken'}), (m:Movie)
WHERE m.title IN ['John Wick', 'The Matrix', 'Kill Bill', 'The Dark Knight']
CREATE (u)-[:LIKES {rating: 4}]->(m);

MATCH (u:User {name: 'Lena'}), (m:Movie)
WHERE m.title IN ['Gone Girl', 'Se7en', 'Shutter Island', 'The Social Network', 'Fight Club']
CREATE (u)-[:LIKES {rating: 5}]->(m);
