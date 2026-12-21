FROM python:3.11-alpine AS base
WORKDIR /app
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PATH="/opt/venv/bin:$PATH"

RUN apk upgrade --no-cache sqlite-libs \
    && addgroup -S -g 10001 portfolio \
    && adduser -S -D -H -u 10001 -G portfolio portfolio

FROM base AS build
ENV PIP_NO_CACHE_DIR=1
RUN mkdir /opt/venv && chown portfolio:portfolio /opt/venv
COPY requirements.txt .
USER 10001:10001
RUN python -m venv /opt/venv \
    && python -m pip install -r requirements.txt \
    && python -m pip check \
    && python -m pip uninstall -y pip

FROM base
# Remove the system pip included in the Python image as well.
RUN rm -rf /usr/local/lib/python3.11/site-packages/pip \
           /usr/local/lib/python3.11/site-packages/pip-*.dist-info \
           /usr/local/bin/pip /usr/local/bin/pip3 /usr/local/bin/pip3.11
COPY --from=build --chown=0:0 /opt/venv /opt/venv
COPY static static
COPY templates templates
COPY app.py portfolio.json ./

USER 10001:10001
RUN test "$(id -u)" != 0 && gunicorn --check-config app:app
EXPOSE 8006
CMD ["gunicorn", "-b", "0.0.0.0:8006", "--workers", "4", "app:app"]
