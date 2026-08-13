# 🧠 MindTrack — Smart Mental Health Monitoring System

**Django + scikit-learn | Random Forest | 16-feature model | UK timezone**

A full-stack web application that lets users log a daily mental-health check-in and receive an ML-predicted stress level, rule-based burnout and depression-risk scores, and personalised recommendations — all tracked over time on a live dashboard.

---

## Quick start

### 1. Clone / unzip and enter the project folder

```bash
cd smart-tracking-main
```

### 2. Create and activate a virtual environment

```bash
python3 -m venv venv
source venv/bin/activate        # Mac / Linux
venv\Scripts\activate           # Windows
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Configure environment variables (optional for local dev)

The app runs out of the box with safe dev defaults. To customise, copy `.env.example` to `.env` and fill in the values:

```bash
cp .env.example .env
```

To generate a proper `SECRET_KEY`:

```bash
python3 -c "import secrets; print(secrets.token_urlsafe(50))"
```

### 5. Set up the database

```bash
python manage.py migrate
```

> **Note:** `makemigrations` is not needed — the migration file is already included.

### 6. Train the ML model

The trained `.pkl` files are already included, so this step is optional unless you want to retrain:

```bash
python tracker/ml/train_model.py
```

This prints a full model comparison (Logistic Regression vs Decision Tree vs Random Forest), accuracy, ROC-AUC, a confusion matrix, and saves a `confusion_matrix.png` and `feature_importance.png` for use in reports.

### 7. Run the development server

```bash
python manage.py runserver
```

Open → **http://127.0.0.1:8000/**

---

## Optional extras

```bash
# Create a superuser to access the admin panel at /admin/
python manage.py createsuperuser

# Run the automated test suite
python manage.py test tracker
```

Or use the helper scripts:

```bash
# One-shot setup (creates venv, installs deps, migrates, runs server)
bash run.sh

# Via Makefile
make setup    # install deps + migrate
make run      # start dev server
make test     # run test suite
make retrain  # retrain the ML model
```

---

## Project structure

```
smart-tracking-main/
├── manage.py
├── requirements.txt             ← pinned dependencies
├── .env.example                 ← environment variable reference
├── Makefile                     ← dev shortcuts
├── run.sh                       ← one-shot setup script
│
├── mental_health/               ← Django project config
│   ├── settings.py              ← reads SECRET_KEY, DEBUG, TZ from env
│   ├── urls.py
│   ├── wsgi.py
│   └── asgi.py
│
├── tracker/                     ← main app
│   ├── models.py                ← UserProfile, MoodEntry (16 fields), PredictionResult
│   ├── forms.py                 ← MoodEntryForm with validation + notes sanitisation
│   ├── views.py                 ← optimised queries, pagination, select_related
│   ├── urls.py
│   ├── admin.py
│   ├── tests.py                 ← 30+ unit tests
│   └── ml/
│       ├── train_model.py       ← GridSearchCV, ROC-AUC, confusion matrix
│       ├── predictor.py         ← loaded once, reused per request
│       ├── stress_model.pkl
│       ├── label_encoder.pkl
│       ├── feature_columns.pkl
│       └── scaler.pkl           ← kept for LR comparison; not used by RF predictor
│
└── templates/
    ├── base.html                ← non-diagnostic disclaimer on every page
    └── tracker/
        ├── dashboard.html       ← 5 Chart.js charts
        ├── mood_entry.html      ← 3-section form
        ├── result.html          ← stress / burnout / depression cards
        ├── history.html         ← paginated table (15 rows/page)
        └── weekly_summary.html  ← weekly aggregate + status badge
```

---

## The 16-question form

| # | Field | Type | Range |
|---|-------|------|-------|
| 1 | Mood score | Slider | 1–10 |
| 2 | Sleep hours | Number | 0–24 h |
| 3 | Work/study hours | Number | 0–24 h |
| 4 | Self-reported stress | Slider | 1–10 |
| 5 | Anxiety level | Slider | 1–10 |
| 6 | Energy level | Slider | 1–10 |
| 7 | Concentration | Slider | 1–10 |
| 8 | Motivation | Slider | 1–10 |
| 9 | Social interaction | Dropdown | Low / Medium / High |
| 10 | Appetite | Dropdown | Low / Normal / High |
| 11 | Screen time | Number | 0–24 h |
| 12 | Physical activity | Checkbox | Yes / No |
| 13 | Feeling hopeless | Checkbox | Yes / No |
| 14 | Loss of interest | Checkbox | Yes / No |
| 15 | Feeling tired | Checkbox | Yes / No |
| 16 | Trouble sleeping | Checkbox | Yes / No |

---

## ML model summary

| Item | Detail |
|------|--------|
| Algorithm | Random Forest (tuned via GridSearchCV) |
| Features | 16 input fields |
| Training data | 1,500 synthetic samples |
| Target | stress_category (Low / Medium / High) |
| Model selection | LR vs Decision Tree vs Random Forest, 5-fold CV |
| Evaluation | Accuracy, ROC-AUC, per-class precision/recall/F1, confusion matrix |
| Burnout risk | Rule-based point score (separate from ML, fully transparent) |
| Depression risk | Count of 4 PHQ-9-inspired boolean indicators |
| Training data limitation | Synthetic labels derived from a scoring formula — not clinically validated. See `train_model.py` docstring. |

---

## Environment variables

| Variable | Default | Description |
|----------|---------|-------------|
| `DJANGO_SECRET_KEY` | insecure dev key | Generate with `secrets.token_urlsafe(50)` |
| `DJANGO_DEBUG` | `True` | Set to `False` in production |
| `DJANGO_ALLOWED_HOSTS` | `localhost,127.0.0.1` | Comma-separated hostnames |
| `DJANGO_TIME_ZONE` | `Europe/London` | IANA timezone (handles GMT/BST automatically) |
| `DJANGO_CRISIS_HELPLINE_TEXT` | findahelpline.com link | Shown to users with High depression risk |

---

## URL reference

| URL | Purpose |
|-----|---------|
| `/` | Home |
| `/login/` | Login |
| `/register/` | Register |
| `/logout/` | Logout |
| `/dashboard/` | Main dashboard with charts |
| `/entry/` | Create or edit today's entry |
| `/result/<pk>/` | View a prediction result |
| `/history/` | Paginated history table |
| `/weekly/` | Weekly summary |
| `/admin/` | Django admin panel |

---

## Sample predictions

| Mood | Sleep | Work | Anxiety | Energy | Depression signals | Expected stress |
|------|-------|------|---------|--------|--------------------|-----------------|
| 9 | 8 h | 4 h | 1 | 9 | 0 / 4 | **Low** |
| 6 | 6.5 h | 8 h | 5 | 5 | 1 / 4 | **Medium** |
| 2 | 3.5 h | 13 h | 9 | 2 | 4 / 4 | **High** |

---

> **Disclaimer:** MindTrack is a self-tracking wellness tool, not a medical or diagnostic device. Its outputs are estimates based on self-reported answers and are not a substitute for professional clinical assessment.
