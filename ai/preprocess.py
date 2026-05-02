import pandas as pd
import numpy as np
from sklearn.preprocessing import MinMaxScaler
from sklearn.model_selection import train_test_split
import joblib


# --- SETTINGS ---
SEQ_LEN = 120 # Input window: 120 readings = 10 minutes
LOOKAHEAD = 120 # Predict 120 steps ahead = 10 minutes
CSV_FILE = 'fever_dataset.csv'


# --- Load data ---
df = pd.read_csv(CSV_FILE)
print('Loaded', df.shape)


# --- Normalize temperature to range [0, 1] ---
scaler = MinMaxScaler()
df['temp_scaled'] = scaler.fit_transform(df[['temperature']])

# Save the scaler for later to scale incoming readings before feeding them to the model
joblib.dump(scaler, 'scaler.save')
print('Scaler saved')


# --- Build sequences with lookahead labels ---
X, y = [], []

for patient_id, group in df.groupby('patient_id'):
    temps = group['temp_scaled'].values

    # We need at least SEQ_LEN + LOOKAHEAD readings per patient
    if len(temps) < SEQ_LEN + LOOKAHEAD:
        continue # Skip patients with too few readings

    for i in range(len(temps) - SEQ_LEN - LOOKAHEAD + 1):
        window = temps[i: i + SEQ_LEN] # 120 input readings
        label = temps[i + SEQ_LEN + LOOKAHEAD - 1] # Temp 120 steps ahead
        X.append(window) 
        y.append(label)

X = np.array(X) # Shape: (num_sequences, 120)
y = np.array(y) # Shape: (num_sequences,)

# 3D input: (samples, timesteps, features)
X = X.reshape((X.shape[0], X.shape[1], 1))

print('X shape: ', X.shape) 
print('y shape: ', y.shape) 
print('y min: ', round(y.min(), 3), ' | y max: ', round (y.max(), 3))


# --- Train/test split ---
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42
)

np.save('X_train.npy', X_train)
np.save('X_test.npy', X_test)
np.save('y_train.npy', y_train)
np.save('y_test.npy', y_test)

print('Done. Train: ', X_train.shape[0], ' | Test: ', X_test.shape[0])
