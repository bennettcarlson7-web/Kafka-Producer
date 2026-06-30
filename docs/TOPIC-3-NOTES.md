# Topic 3: Create Your First Kafka Topic

## What Is a Kafka Topic?

A **Kafka topic** is a named category or channel where messages are published and stored. Think of it as a folder in a filing system — producers write messages into a topic, and consumers read messages from it.

Key concepts:

| Concept | Description |
|---------|-------------|
| **Topic** | A named stream of records (e.g., `user-events`, `order-events`) |
| **Partition** | A topic is split into partitions for parallelism and scalability. Each partition is an ordered, immutable sequence of messages. |
| **Offset** | A unique ID (position) for each message within a partition. Consumers track offsets to know what they have read. |
| **Replication Factor** | How many copies of each partition exist across brokers for fault tolerance. |
| **Producer** | Writes messages to a topic. |
| **Consumer** | Reads messages from a topic. |

### Why Topics Matter

Topics organize data by **business domain** or **event type**:

- `user-events` — login, signup, profile updates
- `order-events` — order placed, shipped, cancelled

This separation lets different teams produce and consume data independently without coupling services.

---

## Setup: Connect to Kafka

### Start Kafka (Docker)

From the project root:

```powershell
docker compose up -d
```

Verify the container is running:

```powershell
docker ps
```

You should see a container named `kafka` listening on port **9092**.

### Connect via CLI

All topic commands run inside the Kafka container using `kafka-topics.sh`:

```powershell
docker exec kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 <command>
```

`--bootstrap-server localhost:9092` tells the CLI where the Kafka broker is.

---

## Kafka Topic Commands Used

### 1. List All Topics

```powershell
docker exec kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --list
```

**Purpose:** Shows every topic that currently exists in the cluster.

---

### 2. Create Topic: `user-events`

```powershell
docker exec kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --create --topic user-events --partitions 3 --replication-factor 1
```

**Purpose:** Creates a topic for user-related events (signups, logins, profile changes). Three partitions allow parallel consumption.

---

### 3. Create Topic: `order-events`

```powershell
docker exec kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --create --topic order-events --partitions 3 --replication-factor 1
```

**Purpose:** Creates a topic for order lifecycle events (placed, paid, shipped, cancelled).

---

### 4. Describe a Topic

```powershell
docker exec kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --describe --topic user-events
```

**Purpose:** Shows partition count, leader broker, replicas, and ISR (in-sync replicas) for a topic.

---

### 5. Delete a Test Topic

```powershell
docker exec kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --delete --topic test-topic
```

**Purpose:** Removes a topic and its data. Use only for test topics — deletion is irreversible.

---

### 6. Recreate a Test Topic

```powershell
docker exec kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --create --topic test-topic --partitions 1 --replication-factor 1
```

**Purpose:** Creates the topic again after deletion to confirm create/delete lifecycle works.

---

## Run the Full Lab Automatically

```powershell
.\scripts\topic-3-lab.ps1
```

This script runs all commands in order and prints the final topic list for your screenshot.

---

## Expected Output (Screenshot)

After running the lab, your topic list should include:

```
order-events
test-topic
user-events
```

Take a screenshot of this output for your deliverable.

---

## Topic Purpose Summary

| Topic | Purpose | Example Events |
|-------|---------|----------------|
| `user-events` | Track user activity across the platform | `user.signed_up`, `user.logged_in`, `user.updated_profile` |
| `order-events` | Track order lifecycle in e-commerce | `order.placed`, `order.paid`, `order.shipped`, `order.cancelled` |
| `test-topic` | Practice create/delete operations | Used only for lab exercises |

---

## Quick Reference

| Action | Flag |
|--------|------|
| List topics | `--list` |
| Create topic | `--create --topic <name> --partitions <n> --replication-factor <n>` |
| Describe topic | `--describe --topic <name>` |
| Delete topic | `--delete --topic <name>` |

---

## Cleanup

Stop Kafka when finished:

```powershell
docker compose down
```
