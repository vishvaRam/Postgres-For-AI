FROM postgres:18.7

# Set environment variables
ENV POSTGRES_VERSION=18
ENV AGE_VERSION=PG18/v1.8.0-rc0
ENV PGVECTOR_VERSION=1.0.0

# Install build dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    git \
    wget \
    postgresql-server-dev-${POSTGRES_VERSION} \
    libkrb5-dev \
    flex \
    bison \
    libreadline-dev \
    zlib1g-dev \
    cmake \
    && rm -rf /var/lib/apt/lists/*

# Install pgvector
RUN cd /tmp && \
    git clone --branch v${PGVECTOR_VERSION} https://github.com/pgvector/pgvector.git && \
    cd pgvector && \
    make && \
    make install && \
    cd .. && \
    rm -rf pgvector

# Install Apache AGE
RUN cd /tmp && \
    git clone --branch ${AGE_VERSION} https://github.com/apache/age.git && \
    cd age && \
    make install && \
    cd .. && \
    rm -rf age

# Install pg_cron for scheduling (optional but useful for AI pipelines)
RUN cd /tmp && \
    git clone https://github.com/citusdata/pg_cron.git && \
    cd pg_cron && \
    make && \
    make install && \
    cd .. && \
    rm -rf pg_cron

# Configure shared_preload_libraries
RUN echo "shared_preload_libraries = 'pg_cron,pg_stat_statements'" >> /usr/share/postgresql/postgresql.conf.sample

# Clean up build dependencies to reduce image size
RUN apt-get purge -y --auto-remove \
    build-essential \
    git \
    wget \
    postgresql-server-dev-${POSTGRES_VERSION} \
    cmake

EXPOSE 5432

# Bake the dynamic init script into the image
COPY ./init/001_extensions.sh /docker-entrypoint-initdb.d/001_extensions.sh
RUN chmod +x /docker-entrypoint-initdb.d/001_extensions.sh

COPY ./custom-entrypoint.sh /usr/local/bin/custom-entrypoint.sh
RUN chmod +x /usr/local/bin/custom-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/custom-entrypoint.sh"]
CMD ["postgres"]

