import numpy as np
import pandas as pd

np.random.seed(42)
records = []

for patient_id in range(1,301): # 300 patients
    base_temp = np.random.uniform(36.2, 36.8)
    develops_fever = patient_id % 2 == 0 # Half of the patients develop fever

    for step in range(300): # 300 steps = 25 minutes 
        if develops_fever and step > 100: # Gradual rise starting at step 100 
            rise = (step - 100) * 0.018  #stronger rise, starts earlier
            temp = base_temp + rise + np.random.normal(0, 0.03) #less noise for fever cases
        else:
            temp = base_temp + np.random.normal(0, 0.05) #less noise for non-fever cases

        temp = round(max(35.0, min(41.0, temp)), 2) # Ensure temp stays within realistic bounds
        records.append({
            'patient_id': patient_id,
            'step': step,
            'temperature': temp
        })

df = pd.DataFrame(records)
df.to_csv('fever_dataset.csv', index=False)
print('Dataset saved')
print('Shape', df.shape)
print(df.head(10))