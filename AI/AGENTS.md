# AI Team — Agent Instructions & Project Context

This file gives any AI assistant opening a new chat inside `AI/` full context on the **SimuSafety AI Team**'s goals, data contract, environment, current progress, and next steps.

---

## 1. Project & Team Role

- **Project:** SimuSafety (UAV navigation safety & fault detection graduation project).
- **Our Track:** **AI Team** (owns `AI/`).
- **Upstream Tracks:** `Flight_Dynamics/` and `Navigation/` (generate UAV simulation data and fault-injection datasets in MATLAB, e.g., `Navigation/Data_Extraction/GPS_Signal_Loss/dataset/GPS_Signal_Loss_Dataset.csv`).
- **Our Objective:** Build AI models that detect GPS signal loss / faults from navigation sensor readings, present an initial working prototype for the mid-term / half-year review, and later integrate the trained Python model with **MATLAB** (`pyenv` / `pyrunfile`).

---

## 2. Folder Structure (`AI/`)

```text
AI/
├── AGENTS.md                        # Context & instructions for AI assistants
├── README.md                        # Team overview, setup, and progress tracker
├── requirements.txt                 # Direct Python dependencies for teammates
├── .gitignore                       # Ignores venv/ and .ipynb_checkpoints/
├── data/
│   └── GPS_Signal_Loss_Dataset.csv  # Working copy of initial GPS Signal Loss dataset
├── Models/
│   └── pytorch_gps_model.pt         # Saved PyTorch 2-output model + scaler parameters
├── notebooks/
│   └── 01_pytorch_multioutput_model.ipynb  # Single 2-output PyTorch model + plots
├── Reports/
│   └── AI_Team_GPS_Fault_Detection_Report.docx  # Word report + architecture & notebook visuals
└── venv/                            # Local Python 3.12.3 virtual environment (gitignored)
```

---

## 3. Data Contract & Modeling Specification

**Dataset:** `AI/data/GPS_Signal_Loss_Dataset.csv` (`101` rows × `10` columns; 10 Hz over 10 seconds, GPS signal loss injected in `[4, 6)` seconds → `81` healthy rows, `20` fault rows).

| Role | Columns | Notes |
| --- | --- | --- |
| **Inputs (7)** | `Time`, `Position_1`, `Position_2`, `Position_3`, `Velocity_1`, `Velocity_2`, `Velocity_3` | Fill intentional `NaN` values (sensor dropouts during signal loss) with `0` |
| **Outputs (2)** | `GPS_Available`, `FaultLabel` | `GPS_Available`: `1` healthy / `0` lost; `FaultLabel`: `0` healthy / `1` fault |
| **Excluded** | `TimeSinceLastValid` | Drop completely — do not use as input or output |

### Key Modeling Rules
1. **Single Multi-Output Model:** Do **not** split into two separate models in a loop. The target architecture is **one model taking 7 inputs and producing 2 outputs** (`GPS_Available` and `FaultLabel`), using **PyTorch** (Deep Learning) as the primary direction.
2. **Dataset Scope & Caveat:** In this initial 101-row dataset, `NaN` (`→ 0`) on the 6 position/velocity columns coincides 1:1 with `FaultLabel == 1` (`GPS_Available == 0`). Achieving 100% accuracy on this small sample is expected for the initial prototype/demo, not proof of real-world generalization. Be transparent about this when reporting metrics.

---

## 4. Python Environment & Tooling

- **Interpreter:** `AI/venv/bin/python` (**Python 3.12.3**). Always use this interpreter (not system Python) when running scripts, notebooks, or verification commands.
- **Installed & Verified Packages (`pip check` clean):**
  - Core / ML: `pandas` (`3.1.2`), `numpy` (`2.5.5`), `scikit-learn` (`1.10.0`), `joblib` (`1.6.0`)
  - Deep Learning: `torch` (`2.15.0+cu132`, running on **CPU** in this environment: `cuda_available: False`), `tensorboard` (`2.21.0`), `tqdm` (`4.70.1`)
  - Visualization & Notebooks: `matplotlib` (`3.11.2`), `notebook` (`7.7.0`)
- Keep `AI/requirements.txt` updated if new direct packages are added. Prefer offline/local solutions or ask before heavy package downloads if the user has limited internet.

---

## 5. Planned MATLAB Integration

- The team plans to run Python **in-process from MATLAB** using `pyenv` (pointing to a Python 3.12 environment compatible with the target MATLAB version) and `pyrunfile` / `py.` calls.
- When preparing inference scripts later, keep entry points as simple, stateless/lightweight Python functions (e.g., `predict(features)` accepting a 1D/2D array and returning simple Python/NumPy types) rather than complex classes.

---

## 6. Current Progress & Next Steps

### Completed
- Created `AI/` workspace (`data/`, `notebooks/`, `venv/`, `requirements.txt`, `.gitignore`).
- Copied `GPS_Signal_Loss_Dataset.csv` into `AI/data/`.
- Added and verified `torch`, `matplotlib`, `tensorboard`, and `tqdm` inside `AI/venv/`.
- Built, executed, and verified `notebooks/01_pytorch_multioutput_model.ipynb` — **one PyTorch `GPSFaultNet` model (7 inputs → 2 outputs: `GPS_Available`, `FaultLabel`)** with `matplotlib` loss/accuracy curves & confusion matrices, reaching 100% test accuracy on the 21-sample test split and saving weights + scaler params to `AI/Models/pytorch_gps_model.pt`.
- Generated architecture diagram, notebook training & confusion-matrix screenshots, and the Word technical report in `AI/Reports/`.

### Next Up
1. Prepare a clean `predict.py` inference wrapper loading `Models/pytorch_gps_model.pt` for MATLAB `pyenv` / `pyrunfile` integration testing.
2. Re-train and validate properly once the Navigation team provides larger multi-run / multi-fault datasets.

---

## 7. Interaction Style

- Keep replies concise and practical.
- The user typically communicates in **Egyptian Arabic** with English technical terms — match that style naturally unless asked otherwise.
