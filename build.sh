#!/usr/bin/env bash
set -o errexit

cd frontend
npm ci
npm run build
cd ..

pip install --upgrade pip
pip install -r requirements.txt
python backend/manage.py collectstatic --noinput
