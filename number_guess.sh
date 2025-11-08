#!/bin/bash

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# --- 1. OBTENER USERNAME ---
echo "Enter your username:"
read USERNAME

# --- 2. BUSCAR USUARIO EN LA BD ---
# Busca al usuario por su username
USER_DATA=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME'")

# Comprueba si el usuario existe
if [[ -z $USER_DATA ]]
then
  # Usuario nuevo
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Insertar nuevo usuario
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  # Obtener el nuevo user_id
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
  GAMES_PLAYED=0
  BEST_GAME=0
else
  # Usuario existente
  # Extraer datos usando IFS (Internal Field Separator)
  IFS="|" read USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_DATA"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# --- 3. INICIAR EL JUEGO ---
echo "Guess the secret number between 1 and 1000:"
NUMBER_OF_GUESSES=0

# Loop principal del juego
while true; do
  # Leer el intento
  read GUESS
  
  # Incrementar el contador de intentos
  (( NUMBER_OF_GUESSES++ ))

  # Validar si es un entero
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue # Vuelve al inicio del loop
  fi

  # Comprobar el número
  if (( GUESS < SECRET_NUMBER ))
  then
    echo "It's higher than that, guess again:"
  elif (( GUESS > SECRET_NUMBER ))
  then
    echo "It's lower than that, guess again:"
  else
    # ¡Adivinó!
    echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
    break # Rompe el loop
  fi
done

# --- 4. ACTUALIZAR LA BASE DE DATOS ---

# Incrementar el total de juegos jugados
# (Las variables $GAMES_PLAYED y $BEST_GAME se obtuvieron en el Paso 3)
GAMES_PLAYED_NEW=$(( GAMES_PLAYED + 1 ))
UPDATE_GAMES_RESULT=$($PSQL "UPDATE users SET games_played = $GAMES_PLAYED_NEW WHERE user_id = $USER_ID")

# Comprobar y actualizar el mejor juego
# Si es 0 (usuario nuevo) O si el nuevo puntaje es mejor
if [[ $BEST_GAME -eq 0 || $NUMBER_OF_GUESSES -lt $BEST_GAME ]]
then
  UPDATE_BEST_RESULT=$($PSQL "UPDATE users SET best_game = $NUMBER_OF_GUESSES WHERE user_id = $USER_ID")
fi