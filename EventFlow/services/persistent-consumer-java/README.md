# persistent-consumer-java

Spring Boot Kafka consumer that reads validated payment events from `transactions.validated`, persists them, and publishes failures to `transactions.dlq`.

## What this service does

- Consumes `payment.authorized.v1` events from `transactions.validated`.
- Validates envelope and payload DTO constraints.
- Persists events idempotently by `event_id` into the `events` table.
- Publishes processing failures to `transactions.dlq`.

## Run locally

Prerequisites:

- Java 17+
- Maven 3.9+
- Docker (for Kafka and PostgreSQL)

Run:

```bash
cd infra
docker compose up -d kafka postgres prometheus grafana

cd ../services/persistent-consumer-java
mvn spring-boot:run
```

## Useful environment variables

- `KAFKA_BOOTSTRAP_SERVERS` (default: `localhost:9092`)
- `KAFKA_GROUP_ID` (default: `persistence-writer-java`)
- `EVENTFLOW_VALIDATED_TOPIC` (default: `transactions.validated`)
- `EVENTFLOW_DLQ_TOPIC` (default: `transactions.dlq`)
- `EVENTFLOW_DB_URL` (default: `jdbc:postgresql://localhost:5433/eventflow`)
- `EVENTFLOW_DB_DRIVER` (default: `org.postgresql.Driver`)
- `EVENTFLOW_DB_USERNAME` (default: `eventflow`)
- `EVENTFLOW_DB_PASSWORD` (default: `eventflow`)

## Metrics

- Actuator health: `http://localhost:8080/actuator/health`
- Prometheus endpoint: `http://localhost:8080/actuator/prometheus`
