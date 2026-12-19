# SimuSafety — AI Team

This folder contains the **AI Track** work for the **SimuSafety** UAV navigation fault-detection project.

## 1. What We Are Building

The Navigation and Flight Dynamics teams simulate UAV flights in MATLAB and inject navigation faults (starting with **GPS Signal Loss**). The AI team's responsibility is to:

1. Preprocess the extracted sensor/navigation datasets.
2. Train an AI model to predict **GPS availability and fault status** from sensor measurements.
3. Present an initial working prototype before the mid-term / half-year evaluation.
4. Integrate the trained Python model back into **MATLAB** (via MATLAB's Python engine: `pyenv` / `pyrunfile`).

---

## 2. Folder Structure

```text
AI/
├── AGENTS.md                        # Instructions & context for AI coding assistants
├── README.md                        # Project overview, setup, and current progress
├── requirements.txt                 # Python dependencies list for the team
├── .gitignore                       # Ignores local venv/ and .ipynb_checkpoints/
├── data/
│   └── GPS_Signal_Loss_Dataset.csv  # Initial GPS Signal Loss dataset (101 rows × 10 cols)
├── Models/
│   └── pytorch_gps_model.pt         # Saved PyTorch 2-output model + scaler
├── notebooks/
│   └── 01_pytorch_multioutput_model.ipynb  # Single 2-output PyTorch model + plots
├── Reports/
│   └── AI_Team_GPS_Fault_Detection_Report.docx  # Team technical report for review
└── venv/                            # Local Python 3.12.3 virtual environment (not tracked in git)
```

---

## 3. Problem Formulation & Dataset

**Source dataset:** `data/GPS_Signal_Loss_Dataset.csv` (copied from `Navigation/Data_Extraction/GPS_Signal_Loss/dataset/GPS_Signal_Loss_Dataset.csv`).

- **Samples:** `101` rows (`10` seconds at `10 Hz`)
  - Healthy (`GPS_Available=1`, `FaultLabel=0`): `81` rows
  - Signal Loss (`GPS_Available=0`, `FaultLabel=1`): `20` rows (fault window `[4, 6)` seconds)
- **Inputs (7 features):** `Time`, `Position_1`, `Position_2`, `Position_3`, `Velocity_1`, `Velocity_2`, `Velocity_3`
- **Outputs (2 targets):** `GPS_Available`, `FaultLabel`
- **Preprocessing:**
  - Intentional `NaN` values in `Position_*` and `Velocity_*` (during GPS signal loss) are replaced with `0`.
  - `TimeSinceLastValid` is dropped and not used.

> **Note:** This 101-row dataset is a single-run initial integration sample. Because all 6 sensor readings become `NaN` (`→ 0`) during the fault window, models easily reach 100% accuracy on this sample. Generalization will be evaluated once larger multi-scenario datasets are delivered.

---

## 4. Environment Setup (For Teammates)

Requires **Python 3.12** (recommended for compatibility with both the project environment and MATLAB `pyenv`).

```bash
cd AI
python3 -m venv venv
source venv/bin/activate        # On Windows: venv\Scripts\activate
pip install -r requirements.txt
```

To open the notebooks:

```bash
cd AI
source venv/bin/activate
jupyter notebook
```

### Main Libraries Used
- **Data & ML:** `pandas`, `numpy`, `scikit-learn`, `joblib`
- **Deep Learning:** `torch`, `tensorboard`, `tqdm`
- **Visualization & Notebooks:** `matplotlib`, `notebook`

---

## 5. Progress So Far

### Done
- Set up the `AI/` workspace structure (`data/`, `notebooks/`, `venv/`, `requirements.txt`).
- Imported and cleaned `GPS_Signal_Loss_Dataset.csv`.
- Installed and verified `torch`, `matplotlib`, `tensorboard`, and `tqdm` in `AI/venv` (`pip check` passed with zero dependency conflicts).
- Built and executed `notebooks/01_pytorch_multioutput_model.ipynb`: a **single PyTorch neural network (`GPSFaultNet`, 7 inputs → 2 outputs)** predicting `GPS_Available` and `FaultLabel` simultaneously, with `matplotlib` training curves & confusion matrices and weights saved to `Models/pytorch_gps_model.pt`.
- Prepared the Word report (`Reports/AI_Team_GPS_Fault_Detection_Report.docx`) with dataset cleaning summary, custom neural network architecture diagram, and notebook training/confusion-matrix visuals.

### Current Focus & Next Steps
- **MATLAB Integration:** Package a clean `predict.py` inference script loading `Models/pytorch_gps_model.pt` and test calling it from MATLAB via `pyenv` and `pyrunfile`.
- **Scaling Up:** Retrain and evaluate on larger multi-fault datasets from the Navigation team.
