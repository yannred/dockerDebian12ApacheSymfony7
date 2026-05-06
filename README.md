# dockerDebian12ApacheSymfony7
Generate a docker image for Symfony 7 based on recent PHP and Debian versions (configurable via Docker build args).

## Build for local usage (dev)
```bash
docker build --target dev -t debian12-apache-symfony7:dev .
```

## Build production image
```bash
docker build --target prod -t debian12-apache-symfony7:prod .
```

## Run (dev target via docker-compose)
```bash
docker compose up -d --build
```

## Publish on Docker hub

Pour x86_64
```bash
docker login -u "ityannred" docker.io && \
docker build -t ityannred/debian12-apache-symfony7 . && \
docker tag debian12-apache-symfony7:latest ityannred/debian12-apache-symfony7:latest && \
docker push ityannred/debian12-apache-symfony7:latest
```

Pour ARM64
```bash
docker login -u "ityannred" docker.io && \
docker build --platform linux/arm64/v8 -t debian12-apache-symfony7:arm64 .
docker tag debian12-apache-symfony7:arm64 ityannred/debian12-apache-symfony7:arm64 && \
docker push ityrannred/debian12-apache-symfony7:arm64
```
