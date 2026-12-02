#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=postgres -t --no-align -c"

NUM=$((RANDOM % 1000 + 1))


echo "Enter your username:"
read NAME
USERNAME=$($PSQL "SELECT username FROM users WHERE username ='$NAME';")
if [[ -n $USERNAME ]]; then
{  
  GAME_P=$($PSQL "SELECT COUNT(game_id) FROM games LEFT JOIN users ON games.user_id=users.user_id WHERE username='$NAME';")
  BEST_SCORE=$($PSQL "SELECT COALESCE(MIN(score),0) FROM games LEFT JOIN users ON games.user_id=users.user_id WHERE username='$NAME';")
  echo "Welcome back, $USERNAME! You have played $GAME_P games, and your best game took $BEST_SCORE guesses."

}
else
{
  echo "Welcome, $NAME! It looks like this is your first time here."
  
} fi
GUESSES=0

read_value() {
  read VAR
  if [[ ! "$VAR" =~ ^[0-9]+$ ]]; then
  {
    echo "That is not an integer, guess again:"
    read_value
  } fi
}

round()
{
  read_value
  ((GUESSES++))
  if [[ $VAR -lt $NUM ]]; then
  {
    echo "It's lower than that, guess again:"
  }
  elif [[ $VAR -gt $NUM ]]; then
  {
  echo "It's higher than that, guess again:"
  }
  else {
    
    return 0
  } fi
  round
}

echo "Guess the secret number between 1 and 1000: "
round

if [[ -z $USERNAME ]]; then
{ 
  $($PSQL "INSERT INTO users(username) VALUES('$NAME');")
} fi
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$NAME';")
$($PSQL "INSERT INTO games(score, user_id) VALUES ('$GUESSES', '$USER_ID');")
echo "You guessed it in $GUESSES tries. The secret number was $NUM. Nice job!"