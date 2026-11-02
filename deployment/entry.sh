#!/bin/sh

echo "Starting Prisma migrations..."
npx prisma migrate deploy
echo "Prisma migrations completed."

sh replace-variables.sh &&

nginx &

echo "Starting the API server..."
# The Dashboard below keeps the container alive, so if the API dies (e.g. OOM-killed)
# Kubernetes never restarts the pod and /api returns 502 forever. Restart it here instead.
(
	while true; do
		node packages/api/app.js
		echo "API server exited with code $?, restarting in 5 seconds..."
		sleep 5
	done
) &
echo "API server started in the background."

echo "Starting the Dashboard..."
cd packages/dashboard
npx next start -p 5000 -H 0.0.0.0
echo "Dashboard started."
