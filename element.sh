#!/bin/bash

# Script para consultar información de elementos de la tabla periódica
# Uso: ./element.sh [atomic_number|symbol|name]

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Verificar si se proporcionó un argumento
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

# Determinar el tipo de argumento y construir la consulta
if [[ $1 =~ ^[0-9]+$ ]]
then
  # Es un número atómico - ESPECIFICAR LA TABLA con e.
  QUERY_CONDITION="e.atomic_number=$1"
elif [[ $1 =~ ^[A-Z][a-z]?$ ]]
then
  # Es un símbolo (1 o 2 letras, primera mayúscula)
  QUERY_CONDITION="e.symbol='$1'"
else
  # Es un nombre
  QUERY_CONDITION="e.name='$1'"
fi

# Consultar la base de datos
ELEMENT_INFO=$($PSQL "SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius 
FROM elements e 
INNER JOIN properties p ON e.atomic_number = p.atomic_number 
INNER JOIN types t ON p.type_id = t.type_id 
WHERE $QUERY_CONDITION")

# Verificar si se encontró el elemento
if [[ -z $ELEMENT_INFO ]]
then
  echo "I could not find that element in the database."
else
  # Parsear la información usando IFS
  IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING <<< "$ELEMENT_INFO"
  
  # Mostrar el resultado en el formato requerido
  echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
fi