#!/usr/bin/env bash
#
# start-infra.sh
# Startet Docker-Netzwerk + SQL Server Container fuer eShopOnWeb.
#
# Verwendung:
#   ./scripts/start-infra.sh
# 
#  chmod +x scripts/start-infra.sh
# 

docker network create eshop-net
docker run -d \
  --name sqlserver \
  --network eshop-net \
  -e ACCEPT_EULA=Y \
  -e SA_PASSWORD=@someThingComplicated1234 \
  -p 1433:1433 \
  mcr.microsoft.com/azure-sql-edge


# danach
sleep 40
docker logs sqlserver

#danach

docker run --rm -it -p 8081:8080 \
  --network eshop-net \
  -e ASPNETCORE_URLS=http://+:8080 \
  -e ASPNETCORE_ENVIRONMENT=Docker \
  web

#!/usr/bin/env bash
#
# start-infra.sh
# Startet die lokale "Infrastruktur" (Docker-Netzwerk + SQL Server Container)
# fuer die eShopOnWeb App.
#
# Verwendung:
#   ./scripts/start-infra.sh
#
# set -euo pipefail
# NETWORK_NAME="eshop-net"
# SQL_CONTAINER_NAME="sqlserver"
# SQL_IMAGE="mcr.microsoft.com/azure-sql-edge"
# SA_PASSWORD="@someThingComplicated1234"

# echo "==> Pruefe Docker-Netzwerk '${NETWORK_NAME}'..."
# if docker network inspect "${NETWORK_NAME}" >/dev/null 2>&1; then
#   echo "    Netzwerk '${NETWORK_NAME}' existiert bereits, ueberspringe."
# else
#   echo "    Erstelle Netzwerk '${NETWORK_NAME}'..."
#   docker network create "${NETWORK_NAME}"
# fi

# echo "==> Pruefe SQL-Server-Container '${SQL_CONTAINER_NAME}'..."
# if docker ps -a --format '{{.Names}}' | grep -qx "${SQL_CONTAINER_NAME}"; then
#   # Container existiert schon (gestoppt oder laufend)
#   if docker ps --format '{{.Names}}' | grep -qx "${SQL_CONTAINER_NAME}"; then
#     echo "    Container '${SQL_CONTAINER_NAME}' laeuft bereits."
#   else
#     echo "    Container '${SQL_CONTAINER_NAME}' existiert, aber ist gestoppt. Starte neu..."
#     docker start "${SQL_CONTAINER_NAME}"
#   fi
# else
#   echo "    Erstelle und starte neuen Container '${SQL_CONTAINER_NAME}'..."
#   docker run -d \
#     --name "${SQL_CONTAINER_NAME}" \
#     --network "${NETWORK_NAME}" \
#     -e ACCEPT_EULA=Y \
#     -e SA_PASSWORD="${SA_PASSWORD}" \
#     -p 1433:1433 \
#     "${SQL_IMAGE}"
# fi

# echo "==> Warte, bis SQL Server bereit ist..."
# for i in $(seq 1 30); do
#   if docker logs "${SQL_CONTAINER_NAME}" 2>&1 | grep -q "SQL Server is now ready for client connections"; then
#     echo "    SQL Server ist bereit."
#     exit 0
#   fi
#   sleep 2
# done

# echo "    WARNUNG: SQL Server hat innerhalb von 60s keine Bereitschaft gemeldet."
# echo "    Pruefe manuell mit: docker logs ${SQL_CONTAINER_NAME}"
# exit 1