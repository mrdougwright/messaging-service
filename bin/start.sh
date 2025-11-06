#!/bin/bash

set -e

echo "Starting the messaging service..."
echo "Environment: ${MIX_ENV:-dev}"

# Set the port to 8080 as expected by the test script
export PORT=8080

# Ensure dependencies are compiled
echo "Compiling dependencies..."
mix deps.get
mix deps.compile

# Handle database setup based on MIX_ENV
if [ "${MIX_ENV}" = "test" ]; then
  echo "Test environment detected - resetting database for clean state..."
  mix ecto.drop --quiet || true
  mix ecto.create --quiet
  mix ecto.migrate --quiet
  echo "Database reset complete!"
else
  echo "Running database migrations..."
  mix ecto.migrate
fi

# Start the Phoenix server (enable server for test env)
if [ "${MIX_ENV}" = "test" ]; then
  echo "Starting Phoenix server on port $PORT (test mode)..."
  PHX_SERVER=true mix phx.server
else
  echo "Starting Phoenix server on port $PORT..."
  mix phx.server
fi
