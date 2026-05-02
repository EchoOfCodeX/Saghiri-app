import numpy as np
import joblib
from tensorflow.keras.models import load_model
from sklearn.metrics import mean_absolute_error, mean_squared_error, precision_score


# --- Load everything ---
model = load_model('fever_prediction_model.keras')
scaler = joblib.load('scaler.save')
X_test = np.load('X_test.npy')
y_test = np.load('y_test.npy')


# --- Predict ---
y_pred_scaled = model.predict(X_test).flatten()


# --- Convert scaled values back to real Celsius ---
y_pred_celsius = scaler.inverse_transform(y_pred_scaled.reshape(-1, 1)).flatten()
y_true_celsius = scaler.inverse_transform(y_test.reshape(-1, 1)).flatten()


# --- Regression metrics ---
mae = mean_absolute_error(y_true_celsius, y_pred_celsius)
rmse = np.sqrt(mean_squared_error(y_true_celsius, y_pred_celsius))

print('=== Regression Metrics (in Celsius)===')
print(f'MAE: {mae:.3f} °C')
print(f'RMSE: {rmse:.3f} °C')
print(f'Meaning: on average, predictions are off by {mae:.2f}°C')


# --- Fever detection evaluation ---
# Apply the 38.0°C rule to both predictions and true values
FEVER_THRESHOLD = 38.0
y_pred_fever = (y_pred_celsius >= FEVER_THRESHOLD).astype(int)
y_true_fever = (y_true_celsius >= FEVER_THRESHOLD).astype(int)

# Calculate fever detection accuracy
correct = (y_pred_fever == y_true_fever).sum()
total = len(y_true_fever)
fever_acc = correct / total

# Calculate precision
precision = precision_score(y_true_fever, y_pred_fever)

#Recall: of all real fever cases, how many did we catch?
fever_cases = y_true_fever.sum()
caught = ((y_pred_fever == 1) & (y_true_fever == 1)).sum()
recall = caught / fever_cases if fever_cases > 0 else 0

print()
print('=== Fever Detection (after applying 38.0°C threshold) ===')
print(f'Fever Detection Accuracy: {fever_acc:.4f}')
print(f'Precision: {precision:.4f}')
print(f'Recall (fever cases caught): {recall:.4f}')
print(f'Total Fever Cases in Test Set: {fever_cases}')
print(f'Fever cases correctly detected: {caught}')
