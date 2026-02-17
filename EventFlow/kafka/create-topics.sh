#!/usr/bin/env bash
set -e

KAFKA_CONTAINER=kafka
BOOTSTRAP_SERVER=localhost:9092

echo "Creating FinPilot Kafka topics..."

create_topic () {
  docker exec -i $KAFKA_CONTAINER kafka-topics \
    --bootstrap-server $BOOTSTRAP_SERVER \
    --create \
    --if-not-exists \
    --topic $1 \
    --partitions $2 \
    --replication-factor 1
}

# -------------------------
# Ingestion
# -------------------------
create_topic transactions.raw 3

# -------------------------
# Processing stages
# -------------------------
create_topic transactions.validated 3
create_topic transactions.scored 3

# -------------------------
# AI and model lifecycle
# -------------------------
create_topic transactions.anomalies 2
create_topic model.updates 1

# -------------------------
# Failure handling
# -------------------------
create_topic transactions.dlq 1

echo "FinPilot Kafka topics created."
