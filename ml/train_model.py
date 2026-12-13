import argparse
from pathlib import Path
import joblib
import pandas as pd
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, classification_report, roc_auc_score
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler

FEATURES = ["previous_attempts", "previous_accuracy", "wrong_streak", "days_since_review", "previous_response_time_ms"]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--data", default="data/learning_features.csv")
    parser.add_argument("--model", default="models/logistic_regression.joblib")
    args = parser.parse_args()
    data = pd.read_csv(args.data).sort_values("attempted_at")
    if len(data) < 50 or data["target"].nunique() < 2:
        raise SystemExit("Cần ít nhất 50 sự kiện thật và có cả câu đúng lẫn sai. Hệ thống tiếp tục dùng gợi ý theo quy tắc.")
    split = int(len(data) * 0.8); train, test = data.iloc[:split], data.iloc[split:]
    if train["target"].nunique() < 2 or test["target"].nunique() < 2:
        raise SystemExit("Tập huấn luyện và kiểm tra theo thời gian đều cần đủ hai lớp đúng/sai.")
    model = Pipeline([("scale", StandardScaler()), ("model", LogisticRegression(max_iter=1000, class_weight="balanced"))])
    model.fit(train[FEATURES], train["target"])
    prediction = model.predict(test[FEATURES]); probability = model.predict_proba(test[FEATURES])[:, 1]
    print(f"Accuracy: {accuracy_score(test['target'], prediction):.3f}")
    print(f"ROC-AUC: {roc_auc_score(test['target'], probability):.3f}")
    print(classification_report(test["target"], prediction, digits=3))
    output = Path(args.model); output.parent.mkdir(parents=True, exist_ok=True); joblib.dump({"model": model, "features": FEATURES}, output)
    print(f"Saved model to {output}")


if __name__ == "__main__": main()
