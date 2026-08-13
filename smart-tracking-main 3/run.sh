#!/usr/bin/env bash
# run.sh — one-shot setup and launch for MindTrack.
# Usage: bash run.sh

set -e  # exit immediately on any error

echo "==> Creating virtual environment..."
python3 -m venv venv

echo "==> Activating virtual environment..."
# shellcheck disable=SC1091
source venv/bin/activate

echo "==> Installing dependencies..."
pip install --quiet -r requirements.txt

echo "==> Applying database migrations..."
python manage.py migrate --run-syncdb

echo "==> Starting development server..."
echo ""
echo "    Open http://127.0.0.1:8000/ in your browser."
echo "    Press Ctrl+C to stop."
echo ""
python manage.py runserver
