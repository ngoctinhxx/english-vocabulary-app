import argparse
import json
import joblib
import pandas as pd


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--model", default="models/logistic_regression.joblib")
    parser.add_argument("--features", required=True, help="JSON object containing the five model features")
    args = parser.parse_args()
    bundle = joblib.load(args.model); values = json.loads(args.features)
    probability = bundle["model"].predict_proba(pd.DataFrame([values])[bundle["features"]])[0, 1]
    print(json.dumps({"probability_correct": round(float(probability), 4)}, ensure_ascii=False))


if __name__ == "__main__": main()
