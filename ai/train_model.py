import numpy as np
from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import LSTM, Dense, Dropout
from tensorflow.keras.callbacks import EarlyStopping


# --- Load preprocess data ---
X_train = np.load('X_train.npy')
y_train = np.load('y_train.npy')
X_test = np.load('X_test.npy')
y_test = np.load('y_test.npy')

print('X_train shape: ', X_train.shape)


# --- Build the LSTM model ---
model = Sequential([
    LSTM(128, input_shape=(X_train.shape[1], 1), return_sequences=True),
    Dropout(0.2),
    # Add another LSTM layer for deeper learning
    LSTM(64),
    Dropout(0.2), 
    Dense(1) # No activation _ regression output
])

model.compile(
    optimizer='adam', 
    loss='mse', # Mean Squared Error for regression
)

model.summary()


# --- Train the model ---
early_stop = EarlyStopping(
    monitor='val_loss', 
    patience=10, 
    restore_best_weights=True
)

history = model.fit(
    X_train, y_train,  
    epochs=50, 
    batch_size=32, 
    validation_split=0.1,
    callbacks=[early_stop],
    verbose=1
)


#--- Save the trained model ---
model.save('fever_prediction_model.keras')
print('Model saved as fever_model.keras')


#--- Quick test evaluation ---
loss = model.evaluate(X_test, y_test, verbose=0)
print(f'Test Loss (MSE scaled): {loss:.4f}')
print('Note: MAE in Celsius will be calculated in evaluate_model.py')
