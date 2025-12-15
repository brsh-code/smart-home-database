FROM postgres:15-alpine

# Copy initialization scripts
COPY init.sql /docker-entrypoint-initdb.d/
COPY seed_data.sql /docker-entrypoint-initdb.d/

# Set environment variables
ENV POSTGRES_DB=smart_home_db
ENV POSTGRES_USER=admin
ENV POSTGRES_PASSWORD=admin123

# Expose port
EXPOSE 5432

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD pg_isready -U admin -d smart_home_db