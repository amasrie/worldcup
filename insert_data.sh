#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

tail -n +2 games.csv | while IFS=$',
' read YEAR ROUND WINNER OPPONENT GW GO
do
  WINNER_ID=$($PSQL "WITH x AS (INSERT INTO teams(name) VALUES ('$WINNER') ON CONFLICT(name) DO NOTHING RETURNING team_id) SELECT team_id from x UNION ALL SELECT team_id FROM teams WHERE name = '$WINNER' LIMIT 1;") 
  OPPONENT_ID=$($PSQL "WITH x AS (INSERT INTO teams(name) VALUES ('$OPPONENT') ON CONFLICT(name) DO NOTHING RETURNING team_id) SELECT team_id from x UNION ALL SELECT team_id FROM teams WHERE name = '$OPPONENT' LIMIT 1;") 
  INSERT_MATCH=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES ($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $GW, $GO);")
done

