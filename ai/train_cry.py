import numpy as np
import librosa
import os
from sklearn.model_selection import train_test_split, GridSearchCV
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import confusion_matrix, classification_report
import matplotlib.pyplot as plt
import seaborn as sns
import joblib


# --- Config ---
CLASSES = [
    'hungry', 
    'pain_discomfort', 
    'tired_burping'
]
DATASET_PATH = 'donateacry_corpus'
SAMPLE_RATE = 16000
DURATION = 5
TARGET_COUNT = 150 # augment minority classes up to this number
N_MFCC = 40 # number of MFCC features per clip


# --- Audio loading + augmentation ---
def load_audio(file_path):
    y, sr = librosa.load(file_path, sr=SAMPLE_RATE, mono=True, duration=DURATION)
    target_len = SAMPLE_RATE * DURATION
    if len(y) < target_len:
        y = np.pad(y, (0, target_len - len(y)))
    return y.astype(np.float32)

def build_raw_dataset():
    X, y = [], []
    for label_idx, class_name in enumerate(CLASSES):
        folder = os.path.join(DATASET_PATH, class_name)
        if not os.path.exists(folder):
            print(f'WARNING: folder not found — {folder}')
            continue
        files = [f for f in os.listdir(folder) if f.endswith('.wav')]
        print(f'  {class_name}: {len(files)} files')
        for fname in files:
            try:
                audio = load_audio(os.path.join(folder, fname))
                X.append(audio)
                y.append(label_idx)
            except Exception as e:
                print(f'    Skipping {fname}: {e}')
    return X, np.array(y)

def augment_audio(audio):
    technique = np.random.choice(['noise', 'pitch', 'time_stretch', 'time_shift'])
    if technique == 'noise':
        # Add very light Gaussian noise
        return (audio + np.random.normal(0, 0.005, len(audio))).astype(np.float32)
    elif technique == 'pitch':
        # Shift pitch slightly up or down (preserves cry pattern)
        return librosa.effects.pitch_shift(audio, sr=SAMPLE_RATE, n_steps=np.random.uniform(-1.5, 1.5))
    elif technique == 'time_stretch':
        # Slightly speed up or slow down (preserves frequency content)
        rate = np.random.uniform(0.85, 1.15)
        stretched = librosa.effects.time_stretch(audio, rate=rate)
        # Re-pad or trim to original length
        target_len = SAMPLE_RATE * DURATION
        if len(stretched) < target_len:
            stretched = np.pad(stretched, (0, target_len - len(stretched)))
        return stretched[:target_len].astype(np.float32)
    elif technique == 'time_shift':
        # Shift audio forward or backward in time
        shift = np.random.randint(SAMPLE_RATE // 4, SAMPLE_RATE)
        if np.random.choice(['left', 'right']) == 'right':
            return np.pad(audio, (shift, 0))[:len(audio)].astype(np.float32)
        else:
            return np.pad(audio, (0, shift))[shift:].astype(np.float32)

def augment_dataset(X_raw, y_raw):
    X_aug, y_aug = list(X_raw), list(y_raw)
    for label_idx, class_name in enumerate(CLASSES):
        class_samples = [X_raw[i] for i in range(len(y_raw)) if y_raw[i] == label_idx]
        current_count = len(class_samples)
        if current_count >= TARGET_COUNT:
            print(f'  {class_name}: {current_count} samples — no augmentation needed')
            continue
        needed = TARGET_COUNT - current_count
        print(f'  {class_name}: {current_count} samples → augmenting {needed} more')
        for i in range(needed):
            X_aug.append(augment_audio(class_samples[i % current_count]))
            y_aug.append(label_idx)
    return X_aug, np.array(y_aug)


# --- MFCC extraction ---
def extract_mfcc(audio):
    mfcc = librosa.feature.mfcc(y=audio, sr=SAMPLE_RATE, n_mfcc=N_MFCC)
    return np.concatenate([np.mean(mfcc, axis=1), np.std(mfcc, axis=1)])

def extract_all_mfcc(X_raw):
    features = []
    for i, audio in enumerate(X_raw):
        features.append(extract_mfcc(audio))
        if (i + 1) % 100 == 0:
            print(f'    Processed {i+1}/{len(X_raw)}')
    return np.array(features)


# --- Main ---
print('\n=== 1. Loading audio files ===')
X_raw, y_raw = build_raw_dataset()

print('\n=== 2. Augmenting minority classes ===')
X_raw, y_raw = augment_dataset(X_raw, y_raw)
print(f'Total after augmentation: {len(X_raw)} samples')

print('\n=== 3. Extracting MFCC features ===')
# Reuse cached MFCCs from DT run if they exist
if (os.path.exists('X_mfcc.npy') and os.path.exists('y_mfcc.npy')
        and np.load('X_mfcc.npy').shape[0] == len(X_raw)):
    print('Loading cached MFCCs from disk')
    X_feat = np.load('X_mfcc.npy')
    y_feat = np.load('y_mfcc.npy')
else:
    X_feat = extract_all_mfcc(X_raw)
    y_feat = y_raw
    np.save('X_mfcc.npy', X_feat)
    np.save('y_mfcc.npy', y_feat)
print(f'Feature matrix shape: {X_feat.shape}')

print('\n=== 4. Train/test split ===')
X_train, X_test, y_train, y_test = train_test_split(
    X_feat, y_feat, test_size=0.2, random_state=42, stratify=y_feat
)

print('\n=== 5. Training Random Forest ===')
param_grid = {
    'n_estimators': [100, 200, 300], # number of trees in the forest
    'max_depth': [5, 10, 20, None], # depth of each tree
    'min_samples_split': [2, 5, 10],
    'min_samples_leaf': [1, 2, 4],
    'max_features': ['sqrt', 'log2'], # features considered at each split (sqrt/log2 add randomness = less overfitting)
}
rf = RandomForestClassifier(random_state=42, class_weight='balanced', n_jobs=-1)
grid_search = GridSearchCV(
    rf, param_grid,
    cv=5,
    scoring='f1_macro',
    n_jobs=-1,
    verbose=1
)
grid_search.fit(X_train, y_train)
print(f'Best parameters: {grid_search.best_params_}')
best_rf = grid_search.best_estimator_

print('\n=== 6. Evaluation ===')
y_pred = best_rf.predict(X_test)
acc = np.mean(y_pred == y_test)
print(f'Test Accuracy: {acc:.2%}')
print('\nClassification Report:')
print(classification_report(y_test, y_pred, target_names=CLASSES, zero_division=0))

print('\n=== 7. Confusion matrix ===')
cm = confusion_matrix(y_test, y_pred)
plt.figure(figsize=(7, 5))
sns.heatmap(cm, annot=True, fmt='d', xticklabels=CLASSES, yticklabels=CLASSES, cmap='Oranges')
plt.title('Confusion Matrix — Random Forest + MFCC')
plt.ylabel('Actual')
plt.xlabel('Predicted')
plt.tight_layout()
plt.savefig('confusion_matrix_rf.png')
print('Saved confusion_matrix_rf.png')

print('\n=== 8. Saving model ===')
joblib.dump(best_rf, 'cry_model_rf.pkl')
print('Saved cry_model_rf.pkl')
np.save('cry_classes.npy', np.array(CLASSES))