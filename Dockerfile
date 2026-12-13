FROM python:3.14-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    default-libmysqlclient-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

RUN DJANGO_SECRET_KEY=build-only-placeholder ALLOWED_HOSTS=localhost DEBUG=False python manage.py collectstatic --noinput

EXPOSE 8003

CMD ["gunicorn", "takecare.wsgi:application", "--bind", "0.0.0.0:8003", "--workers", "2"]
