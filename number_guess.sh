#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

NUMBER=$((1 + $RANDOM % 1000))
NUMBER_OF_GUESSES=0

echo -e "\nEnter your username:"
read USERNAME

GAME(){
  echo -e "\nGuess the secret number between 1 and 1000:"
  read GUESS
    while (( $GUESS != $NUMBER )) ; do
      if [[ "$GUESS" =~ ^[0-9]+$ ]] ; then
        if (( $GUESS > $NUMBER )) ; then
          echo -e "\nIt's lower than that, guess again:"
          read GUESS
          (( NUMBER_OF_GUESSES++ ))
        else
          echo -e "\nIt's higher than that, guess again:"
          read GUESS
          (( NUMBER_OF_GUESSES++ ))
        fi
      else
        echo -e "\nThat is not an integer, guess again:"
        read GUESS
      fi
    done
  echo - "\You guessed it in $(( ++NUMBER_OF_GUESSES )) tries. The secret number was $NUMBER. Nice job!"
  INSER_GAME=$($PSQL "INSERT INTO games (secret_number, number_of_guesses, user_id) VALUES ($NUMBER, $(( NUMBER_OF_GUESSES )), $USER_ID);")
}

USERNAME_CHECK=$($PSQL "SELECT username FROM users WHERE username='$USERNAME';")
if [[ "$USERNAME_CHECK" ]] ; then
    USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME';")
    BEST_GAME=$($PSQL "SELECT MIN(number_of_guesses) FROM games WHERE user_id=$USER_ID;")
    NUMBER_OF_GAMES=$($PSQL "SELECT COUNT(game_id) FROM games WHERE user_id=$USER_ID;")
    echo -e "\nWelcome back, $USERNAME! You have played $NUMBER_OF_GAMES games, and your best game took $BEST_GAME guesses."
    GAME
  else
    echo -e "\nWelcome, $USERNAME! It looks like this is your first time here."
    USER_INSERTION=$($PSQL "INSERT INTO users (username) VALUES ('$USERNAME');")
    USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME';")
    GAME
fi