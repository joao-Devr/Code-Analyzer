FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Atualiza pacotes do sistema para reduzir CVEs apontadas pelo Trivy
RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RRUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt \
    && python -m pip uninstall -y setuptools pip
COPY . .


# Coleta arquivos estáticos (CSS/JS/SVG) sem gravar chave real na imagem
RUN SECRET_KEY=build-only-placeholder python manage.py collectstatic --noinput

# Executa o container com usuário sem privilégios de root
RUN adduser --disabled-password --gecos "" appuser \
    && chown -R appuser:appuser /app

USER appuser

EXPOSE 10000
CMD ["sh", "-c", "python manage.py migrate --noinput && exec gunicorn mysite.wsgi:application --bind 0.0.0.0:${PORT:-10000}"]