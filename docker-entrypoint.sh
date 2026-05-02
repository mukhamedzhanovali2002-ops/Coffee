#!/bin/sh
set -e

echo "Waiting for database to be ready..."
# Simple wait loop - check if we can connect to database
RETRIES=30
until npx prisma db push --accept-data-loss --skip-generate > /dev/null 2>&1 || [ $RETRIES -eq 0 ]; do
  echo "Waiting for database... $RETRIES retries left"
  RETRIES=$((RETRIES-1))
  sleep 2
done

if [ $RETRIES -eq 0 ]; then
  echo "Database connection failed!"
  exit 1
fi

echo "Database is ready!"

echo "Checking Prisma Client..."
# Prisma Client should already be generated in builder stage
# Only generate if not found in standalone
if ! node -e "require('@prisma/client')" 2>/dev/null; then
  echo "Prisma Client not found, generating..."
  npx prisma generate || echo "Warning: Could not generate Prisma Client"
else
  echo "Prisma Client found, skipping generation"
fi

echo "Running Prisma migrations..."
# Try to run migrations, if fails use db push
npx prisma migrate deploy 2>/dev/null || npx prisma db push --accept-data-loss --skip-generate

echo "Starting application..."
exec "$@"

