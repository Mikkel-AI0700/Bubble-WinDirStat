FROM python:3.13-slim-bookworm

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Install Tcl/Tk runtime libraries for Tkinter and DejaVu fonts for UI text rendering
RUN apt-get update && apt-get install -y --no-install-recommends \
    tk \
    fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install Python dependencies first to maximize Docker layer caching
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

# Copy the desktop application and unit tests
COPY VIBOS_APP.py ./
COPY tests/ ./tests/

# Verify Tkinter bindings, Send2Trash, and unit tests at build time
RUN python -c "import tkinter, send2trash" \
    && python -m unittest discover -s tests -v

# Run as a non-root user with a writable home directory (used by filedialog & Send2Trash)
ARG UID=1000
ARG GID=1000
RUN groupadd --gid "${GID}" vibos \
    && useradd --uid "${UID}" --gid "${GID}" --create-home --shell /bin/bash vibos \
    && mkdir -p /scan \
    && chown -R vibos:vibos /app /scan

USER vibos

CMD ["python", "VIBOS_APP.py"]
