# Project Architecture

The project has two containers running on a private Docker network.

**API container**: Runs the Node.js application on port 8080. The API is accessible from the host computer through the configured host port (8080 by default).

**Redis container**: Stores the number of successful conversions. It uses port 6379 and is only accessible inside the Docker network.

**Docker network**: Allows the API and Redis containers to communicate with each other.

**Redis volume**: Stores Redis data so the conversion count is not lost when the Redis container is replaced.

## How the containers connect

The browser or curl sends requests to the API through the host port. The API then communicates with Redis using the container name project3-redis and port 6379.

Redis is not exposed directly to the host computer. Its data is stored in the named volume project3-redis-data.

## Simple layout

Host Computer
     |
     | HTTP requests (host_port)
     |
     v
API Container (port 8080)
     |
     | project3-redis:6379
     |
     v
Redis Container (port 6379)
     |
     v
Named Volume (project3-redis-data)


API Container and Redis Container are connected through the same private Docker network.
