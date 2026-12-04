#!/usr/bin/env bash

read -p "Are you sure you want to restart? (Y/n): " CONFIRM

if [ "${CONFIRM,,}" = "y" ]; then
	docker compose -f /opt/m7u4/docker-compose.yaml restart
fi
