FROM postgres:18-alpine
COPY database/ /docker-entrypoint-initdb.d/
