#!/usr/bin/env bash

read -p "Are you sure you want to delete? (Y/n): " CONFIRM

if [ "${CONFIRM,,}" = "y" ]; then
	docker compose -f /opt/m7u4/docker-compose.yaml down -v
	docker compose -f /opt/m7u4/docker-compose.yaml rm -s -v -f
fi
