# Use a lightweight Python base image
FROM python:3.14-slim

# Prevent Python from buffering standard output and standard error
# This is critical for capturing logs immediately before an OOM kill
ENV PYTHONUNBUFFERED=1

# Copy the application files and configure exec
WORKDIR /app
COPY app.py .
CMD ["python", "app.py"]
