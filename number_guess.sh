#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

NUMBER=$(( RANDOM % 1000 + 1 ))
echo "Enter your username:"
read NAME

QUERY=$($PSQL "SELECT games_played, best_game FROM users WHERE name = '$NAME'")
if [[ -z $QUERY ]]
then
  echo "Welcome, $NAME! It looks like this is your first time here."
  INSERT_NAME=$($PSQL "INSERT INTO users(name, games_played, best_game) VALUES('$NAME', 0, 0)")
else
  IFS="|" read GAMES_PLAYED BEST_GAME <<< "$QUERY"
  echo "Welcome back, $NAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

echo "Guess the secret number between 1 and 1000:"
COUNT=0
while true
do
  read GUESS
  if ! [[ $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  (( COUNT++ ))

  if [[ $NUMBER -lt $GUESS ]]
  then
    echo "It's lower than that, guess again:"
  elif [[ $NUMBER -gt $GUESS ]]
  then
    echo "It's higher than that, guess again:"
  else
    echo "You guessed it in $COUNT tries. The secret number was $NUMBER. Nice job!"
    INSERT_GAMES_PLAYED=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE name = '$NAME'")
    if [[ $COUNT -lt $BEST_GAME || $BEST_GAME -eq 0 ]]
    then
      INSERT_BEST_GAME=$($PSQL "UPDATE users SET best_game = $COUNT WHERE name = '$NAME'")
    fi
    break
  fi
done

