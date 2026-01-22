FROM python:3.12-slim

WORKDIR /app

# Instalar curl para healthcheck
RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

COPY ./requirements/base.txt .

RUN pip install --no-cache-dir -r base.txt

# this has to be after pip install, otherwise every change in the app will trigger a pip install
COPY . .

# Porta padrão (pode ser sobrescrita por SERVER_PORT)
ENV SERVER_PORT=8080

EXPOSE ${SERVER_PORT}

# Usar shell form para expandir variável de ambiente
CMD uvicorn app:app --host 0.0.0.0 --port ${SERVER_PORT}
