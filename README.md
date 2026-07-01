# FirstStep — Backend

Flask API + TF-IDF matching engine for the FirstStep scholarship navigator.
Split out from [FirstStep-College-Navigator](https://github.com/kingston1x/FirstStep-College-Navigator)
so the backend can be deployed and versioned independently of the Streamlit
frontend. See [`DATA_CONTRACT.md`](./DATA_CONTRACT.md) for the request/response
shape the frontend expects.

## Structure

| Path | Purpose |
|---|---|
| `backend/app.py` | Flask API — `/`, `/scholarships`, `/recommend`, `/scholarship/<id>` |
| `backend/matcher.py` | TF-IDF matching/ranking engine |
| `backend/explainer.py` | Gemini-powered "why this fits" explanations (optional) |
| `backend/cleaner.py` | Cleans raw scholarship data into `data/clean/` |
| `backend/evaluate.py` | Precision@k evaluation against `evaluation/ground_truth.csv` |
| `data/raw/` | Raw scraped/collected scholarship data |
| `data/clean/` | Cleaned dataset the API serves (`scholarships_clean.csv`) |
| `evaluation/` | Ground-truth labels for evaluating match quality |

## Getting started

**Requirements:** Python 3.9+

```bash
pip install -r backend/requirements.txt

# optional — for Gemini-generated explanations, put in a .env file at repo root:
# GEMINI_API_KEY=your-key-here

python backend/app.py
```

The API reads `data/clean/scholarships_clean.csv` by default. Override with the
`SCHOLARSHIPS_CSV` env var if you deploy the data elsewhere.

## Regenerating the dataset

```bash
python data/raw/scrape_scholars4dev.py --output data/raw/Scholarships.csv
python backend/cleaner.py --input data/raw/Scholarships.csv --output data/clean/scholarships_clean.csv
python backend/evaluate.py --csv data/clean/scholarships_clean.csv --truth evaluation/ground_truth.csv
```

## Deploying

Any standard Python host (Render, Railway, Fly.io, etc.) works:

```bash
pip install gunicorn
gunicorn --chdir backend app:app
```

Set `SCHOLARSHIPS_CSV` to an absolute path if your platform's working directory
isn't the repo root, and `GEMINI_API_KEY` (+ optional `GEMINI_MODEL`) if you want
real explanations instead of the rule-based fallback.

Once deployed, point the frontend at this API by setting its `API_BASE_URL` env
var to this service's URL.
