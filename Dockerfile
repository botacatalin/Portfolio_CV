FROM python:3.11-alpine
WORKDIR /app
ENV PYTHONUNBUFFERED=1

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py portfolio.json ./
COPY static static
COPY templates templates

EXPOSE 8006
CMD ["gunicorn", "-b", "0.0.0.0:8006", "--workers", "4", "app:app"]
