FROM litestream/litestream:0.3.13 AS litestream

FROM python:3.11-slim
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
WORKDIR /app
COPY --from=litestream /usr/local/bin/litestream /usr/local/bin/litestream
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY webapps/ .
COPY start.sh /start.sh
# Migrations are not committed to the repo, so generate them at build time.
RUN DJANGO_SECRET_KEY=build-only python manage.py makemigrations burger \
 && DJANGO_SECRET_KEY=build-only python manage.py collectstatic --noinput
CMD ["sh", "/start.sh"]
