FROM python:3.11-alpine
WORKDIR /app
ENV PYTHONUNBUFFERED=1

RUN apk upgrade --no-cache sqlite-libs

COPY requirements.txt .
# pip bundles an older setuptools and is only needed during the build.
RUN python -m pip install --no-cache-dir -r requirements.txt \
    && python -m pip check \
    && python -m pip uninstall -y pip

COPY static static
COPY templates templates
COPY app.py portfolio.json ./

EXPOSE 8006
CMD ["gunicorn", "-b", "0.0.0.0:8006", "--workers", "4", "app:app"]
