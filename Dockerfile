FROM python:3.11-alpine
WORKDIR /app
COPY server.py /app/
USER 65534:65534
EXPOSE 8080
CMD ["python3", "-B", "server.py"]
