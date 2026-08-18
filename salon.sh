#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --no-align --tuples-only -c"

MAIN_MENU () {
  SERVICES_LIST=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")

  echo "$SERVICES_LIST" | while IFS='|' read ID NAME
  do
    echo "$ID) $NAME"
  done
}

SELECT_SERVICE () {
  read SERVICE_ID_SELECTED

  SELECTED_SERVICE_FROM_DB=$($PSQL "SELECT * FROM services WHERE service_id = $SERVICE_ID_SELECTED")

  if [[ -z $SELECTED_SERVICE_FROM_DB ]]
  then
    # if service not found redirect to main menu
    echo -e "\nI could not find that service. What would you like today?"
    MAIN_MENU
    SELECT_SERVICE
  else
    SELECTED_SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

    CHECK_PHONE
  fi
}

CHECK_PHONE () {
  echo -e "\nWhat's your phone number?"

  read CUSTOMER_PHONE

  SELECTED_CUSTOMER_PHONE_FROM_DB=$($PSQL "SELECT * FROM customers WHERE phone = '$CUSTOMER_PHONE'")

  if [[ -z $SELECTED_CUSTOMER_PHONE_FROM_DB ]]
  then
    # if phone number not found ask to enter new name and add a new customer
    ADD_NEW_CUSTOMER
  else
    ADD_NEW_APPOINTMENT
  fi
}

ADD_NEW_CUSTOMER () {
  echo -e "\nI don't have a record for that phone number, what's your name?"

  read CUSTOMER_NAME

  INSERT_NEW_CUSTOMER=$($PSQL "INSERT INTO customers (phone, name) VALUES ('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")

  ADD_NEW_APPOINTMENT
}

ADD_NEW_APPOINTMENT () {

  SELECTED_CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")

  echo -e "\nWhat time would you like your $SELECTED_SERVICE_NAME, $SELECTED_CUSTOMER_NAME?"

  read SERVICE_TIME

  # check time format (XX:XX or XXam/pm)
  # TIME_PATTERN_1="([01]?[0-9]|2[0-3]):[0-5][0-9]"
  # TIME_PATTERN_2="^(1[0-2]|[1-9])(am|pm)$"

  # if [[ ! $SERVICE_TIME =~ $TIME_PATTERN_1 && ! $SERVICE_TIME =~ $TIME_PATTERN_2 ]]
  # then
  #   ADD_NEW_APPOINTMENT
  #   return
  # fi

  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

  INSERT_NEW_APPOINTMENT=$($PSQL "INSERT INTO appointments (time, customer_id, service_id) VALUES ('$SERVICE_TIME', $CUSTOMER_ID, $SERVICE_ID_SELECTED)")

  echo -e "\nI have put you down for a $SELECTED_SERVICE_NAME at $SERVICE_TIME, $SELECTED_CUSTOMER_NAME."
}

echo -e "\n~~~~~ MY SALON ~~~~~"

echo -e "\nWelcome to My Salon, how can I help you?\n"

MAIN_MENU
SELECT_SERVICE
