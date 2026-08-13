.PHONY: setup run test retrain clean

# Install dependencies and apply database migrations.
setup:
	pip install -r requirements.txt
	python manage.py migrate

# Start the Django development server.
run:
	python manage.py runserver

# Run the full automated test suite.
test:
	python manage.py test tracker --verbosity=2

# Retrain the ML model and regenerate the .pkl files.
retrain:
	python tracker/ml/train_model.py

# Remove compiled Python files and the local SQLite database.
clean:
	find . -type f -name "*.pyc" -delete
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	rm -f db.sqlite3
