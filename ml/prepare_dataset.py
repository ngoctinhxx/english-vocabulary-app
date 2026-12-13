"""Create leakage-safe features from learning_events ordered by time."""
import argparse
import os
from pathlib import Path
import pandas as pd
from pymongo import MongoClient
from dotenv import load_dotenv


def build_features(events: pd.DataFrame) -> pd.DataFrame:
    events = events.sort_values("attempted_at").copy()
    rows = []
    state = {}
    for event in events.itertuples():
        key = (str(event.user_id), str(event.vocabulary_id))
        previous = state.get(key, {"attempts": 0, "correct": 0, "last": None, "wrong_streak": 0})
        rows.append({
            "user_id": key[0], "vocabulary_id": key[1],
            "previous_attempts": previous["attempts"],
            "previous_accuracy": previous["correct"] / previous["attempts"] if previous["attempts"] else 0.0,
            "wrong_streak": previous["wrong_streak"],
            "days_since_review": (event.attempted_at - previous["last"]).total_seconds() / 86400 if previous["last"] else 30.0,
            "previous_response_time_ms": previous.get("response_time", 0),
            "target": int(event.is_correct),
            "attempted_at": event.attempted_at,
        })
        state[key] = {"attempts": previous["attempts"] + 1, "correct": previous["correct"] + int(event.is_correct), "last": event.attempted_at, "wrong_streak": 0 if event.is_correct else previous["wrong_streak"] + 1, "response_time": event.response_time_ms}
    return pd.DataFrame(rows)


def main():
    load_dotenv(Path(__file__).resolve().parents[1] / "server" / ".env")
    parser = argparse.ArgumentParser()
    parser.add_argument("--mongo-uri", default=os.getenv("MONGODB_URI"))
    parser.add_argument("--database", default=os.getenv("MONGODB_DB_NAME", "english_vocabulary"))
    parser.add_argument("--output", default="data/learning_features.csv")
    args = parser.parse_args()
    if not args.mongo_uri:
        raise SystemExit("Thiếu MONGODB_URI trong server/.env hoặc tham số --mongo-uri.")
    events = list(MongoClient(args.mongo_uri, serverSelectionTimeoutMS=10000)[args.database]["learningevents"].find())
    if not events:
        raise SystemExit("Chưa có learning_events thật. Hãy sử dụng ứng dụng và làm quiz trước khi huấn luyện.")
    frame = pd.DataFrame(events)
    frame["attempted_at"] = pd.to_datetime(frame["attempted_at"], utc=True)
    output = Path(args.output); output.parent.mkdir(parents=True, exist_ok=True)
    build_features(frame).to_csv(output, index=False)
    print(f"Saved {len(frame)} chronological samples to {output}")


if __name__ == "__main__": main()

