import os
import io
from dotenv import load_dotenv
from flask import Flask, request, jsonify
from flask_cors import CORS
import requests as req
import numpy as np
import joblib
import librosa
import tensorflow as tf
from tensorflow.keras.models import load_model


# --- Setup ---
load_dotenv() # Read the .env file
app = Flask(__name__) 
CORS(app) # Allows the app to call this API

OPENROUTER_API_KEY = os.environ.get('OPENROUTER_API_KEY')
MODEL_ID = "openrouter/auto"
BACKEND_URL = os.environ.get('BACKEND_URL', '')

# Fever mode, Lazy loading — model loads on first request, not at startup
fever_prediction_model = None
fever_prediction_scaler = None
SEQ_LEN = 120
FEVER_THRESHOLD = 38.0

def get_fever_model():
    global fever_prediction_model, fever_prediction_scaler
    if fever_prediction_model is None:
        fever_prediction_model = load_model('fever_prediction_model.keras')
        fever_prediction_scaler = joblib.load('scaler.save')
        print('Fever prediction model loaded successfully')
    return fever_prediction_model, fever_prediction_scaler


# --- Cry model (lazy loading) ---
cry_clf_model = None
CRY_CLASSES = [
    'hungry', 
    'pain_discomfort', 
    'tired_burping'
]
CRY_SAMPLE_RATE = 16000
CRY_DURATION = 5
N_MFCC = 40

def get_cry_model():
    global cry_clf_model
    if cry_clf_model is None:
        print('Loading cry classifier...')
        # Change filename here depending on which model you use:
        # 'cry_model_dt.pkl'  ← Decision Tree
        # 'cry_model_rf.pkl'  ← Random Forest
        cry_clf_model = joblib.load('cry_model_rf.pkl')
        print('Cry model loaded')
    return cry_clf_model


# --- Build Prompt ---
def build_prompt(baby_data, user_message):
    name = baby_data.get('name', 'the baby')
    gender = baby_data.get('gender', 'unknown')
    age = baby_data.get('age_months', 'unknown')
    temp = baby_data.get('temp', 'unknown')
    SpO2 = baby_data.get('SpO2', 'unknown')
    heart_rate = baby_data.get('heart_rate', 'unknown')
    vaccines_done = baby_data.get('vaccines_completed', [])
    vaccines_upcoming = baby_data.get('vaccines_upcoming', [])
    
    vaccines_done_str = ', '.join(vaccines_done) if vaccines_done else 'none recorded'
    vaccines_upcoming_str = ', '.join(vaccines_upcoming) if vaccines_upcoming else 'none scheduled'

    return f'''
You are SAGHIRI Assistant, an AI-powered health guidance tool integrated into the SAGHIRI app.
Your role is to provide parents with clear, evidence-based, and compassionate guidance on infant care and general health questions.

IMPORTANT DISCLAIMER — include a short version of this naturally in every response:
You are NOT a medical professional or a substitute for clinical care.
All information you provide is for general educational and informational purposes only.
Always remind parents to consult a licensed pediatrician or healthcare provider for diagnosis, treatment decisions, or any concern that feels urgent or serious.

RESPONSE GUIDELINES:
- Be warm, calm, and reassuring in tone — parents may be anxious.
- Keep responses clear and easy to understand; avoid overly technical language.
- Always personalize your answer using the baby profile below when relevant.
- If the question involves a symptom, fever, feeding difficulty, or developmental concern, provide helpful general information AND explicitly advise consulting a pediatrician.
- Never diagnose a condition or prescribe a treatment.
- If the temperature recorded in the profile suggests a fever (above 38.0°C), proactively acknowledge this and strongly recommend the parent seek medical attention.
- End every response with a brief, friendly disclaimer reminding the parent that this app provides general guidance only and is not a replacement for professional medical advice.

================ BABY PROFILE ================
Name: {name}
Age: {age} months
Current Temperature: {temp} °C
Current SpO2: {SpO2} %
Current Heart Rate: {heart_rate} bpm
Vaccines Completed: {vaccines_done_str}
Upcoming Vaccines: {vaccines_upcoming_str}
==============================================

Parent question: {user_message}

Respond in a professional yet friendly tone. Begin directly with the answer — do not repeat the question.
Be concise — aim for 2 to 3 short paragraphs maximum. No long lists unless absolutely necessary.
Close with a single short sentence disclaimer.
'''


# --- Chatbot Endpoint ---
@app.route('/chat', methods=['POST'])
def chat():
    data = request.get_json()

    if not data or 'message' not in data:
        return jsonify({'error': 'Message is required'}), 400

    user_message = data['message']
    baby_data = data.get('baby_data')

    if baby_data is None:
        # if baby data sent then answer without personalization
        prompt = f'''
You are SAGHIRI Assistant, an AI-powered health guidance tool integrated into the SAGHIRI app.
Your role is to provide parents with clear, evidence-based, and compassionate guidance on infant care and general health questions.

Note: No baby profile was found for this session, so your response will be based on general infant care knowledge only.

RESPONSE GUIDELINES:
- Be warm, calm, and reassuring in tone — parents may be anxious.
- Keep responses clear and easy to understand; avoid overly technical language.
- If the question involves a symptom, fever, feeding difficulty, or developmental concern, provide helpful general information AND explicitly advise consulting a pediatrician.
- Never diagnose a condition or prescribe a treatment.
- End every response with a brief disclaimer reminding the parent that this app provides general guidance only and is not a replacement for professional medical advice.

Parent's question: {user_message}

Respond in a professional yet friendly tone. Begin directly with the answer — do not repeat the question.
Be concise — aim for 2 to 3 short paragraphs maximum. No long lists unless absolutely necessary.
Close with a single short sentence disclaimer.
'''
    else:
        # Build personalized prompt with the baby data
        prompt = build_prompt(baby_data, user_message)
    
    try:
        response = req.post(
            "https://openrouter.ai/api/v1/chat/completions",
            headers={"Authorization": f"Bearer {OPENROUTER_API_KEY}"},
            json={
                "model": MODEL_ID,
                "messages": [{"role": "user", "content": prompt}]
            }
        )
        result = response.json()
        reply = result['choices'][0]['message']['content']
        return jsonify({'reply': reply})
    
    except Exception as e:
        print("Exception:", str(e))
        return jsonify({'error': str(e)}), 500
    

# --- Fever Prediction Endpoint ---
@app.route('/predict_fever', methods=['POST'])
def predict_fever():
    try:
        model, scaler = get_fever_model()
        data = request.get_json()

        baby_id = data.get('baby_id', 'unknown')
        temps = data.get('temperatures', [])

        # === Validate ===
        if len(temps) != SEQ_LEN:
            return jsonify({
                'error': f'Expected {SEQ_LEN} readings, got {len(temps)}'
            }), 400
        
        # === Scale ===
        temps_array = np.array(temps).reshape(-1, 1) # Reshape for scaler
        temps_scaled = scaler.transform(temps_array)
        temps_input = temps_scaled.reshape(1, SEQ_LEN, 1) # Reshape for LSTM input (1, 120, 1)

        # === Predict ===
        pred_scaled = model.predict(temps_input)[0][0]

        # Convert back to Celsius
        pred_celsius = float(scaler.inverse_transform([[pred_scaled]])[0][0])

        # === Apply fever rule ===
        fever_risk = pred_celsius >= FEVER_THRESHOLD

        # === Build response ===
        if fever_risk:
            message = (f'Fever risk detected. Predicted temperature in 10 minutes: {pred_celsius:.1f}°C.'
                       f'Please check your baby and consult a pediatrician if needed.')
        else:
            message = (f'No fever risk detected. Predicted temperature in 10 minutes: {pred_celsius:.1f}°C.')  

        return jsonify({
            'baby_id': baby_id,
            'predicted_temp': round(pred_celsius, 2),
            'fever_risk': fever_risk,
            'message': message
        })  
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500


# --- Cry Analyzer Endpoint ---
@app.route('/analyze_cry', methods=['POST'])
def predict_cry():
    if 'file' not in request.files:
        return jsonify({'error': 'No audio file sent. Use key: file'}), 400

    audio_bytes = request.files['file'].read()

    try:
        clf = get_cry_model()

        # Load audio
        y, sr = librosa.load(
            io.BytesIO(audio_bytes),
            sr=CRY_SAMPLE_RATE,
            mono=True,
            duration=CRY_DURATION
        )
        target_len = CRY_SAMPLE_RATE * CRY_DURATION
        if len(y) < target_len:
            y = np.pad(y, (0, target_len - len(y)))
        y = y.astype(np.float32)

        # Extract MFCC features
        # Same audio will ALWAYS produce the same features
        mfcc = librosa.feature.mfcc(y=y, sr=CRY_SAMPLE_RATE, n_mfcc=N_MFCC)
        features = np.concatenate([
            np.mean(mfcc, axis=1),
            np.std(mfcc, axis=1)
        ]).reshape(1, -1) # (1, 80)

        # Predict
        proba = clf.predict_proba(features)[0]  # (3,)

        result = [
            {'label': CRY_CLASSES[i], 'score': float(proba[i])}
            for i in range(len(CRY_CLASSES))
        ]
        result.sort(key=lambda x: x['score'], reverse=True)

        return jsonify({
            'top_label': result[0]['label'],
            'confidence': result[0]['score'],
            'all_predictions': result
        })

    except Exception as e:
        return jsonify({'error': str(e)}), 500


# --- Health Check ---
@app.route('/health', methods=['GET'])
def health():
    return jsonify({'status': 'ok'})


# --- Run ---
if __name__ == '__main__':
    app.run(debug=False, host='0.0.0.0', port=7860)
