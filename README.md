# SmartRecipe Backend

> **Part of the SmartRecipe Ecosystem** — Senior Graduation Project (*Comparative Analysis of CNN Architectures and LLM-Based Intelligent Recipe Assistant*, Project ID: `27111402`) at Erciyes University, Department of Computer Engineering.

[![Python](https://img.shields.io/badge/Python-3.11+-3776AB?style=flat&logo=python&logoColor=white)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.115+-009688?style=flat&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?style=flat&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![SQLAlchemy](https://img.shields.io/badge/SQLAlchemy-ORM-D71F00?style=flat)](https://www.sqlalchemy.org/)

---

## 🔗 SmartRecipe Ecosystem

SmartRecipe is structured into three modular repositories separating computer vision evaluation, backend persistence/LLM orchestration, and the client interface:

| Module | Repository | Tech Stack | Role |
| :--- | :--- | :--- | :--- |
| **Frontend UI** | [`SmartRecipe-Dashboard`](https://github.com/gbusray/SmartRecipe-Dashboard) | Angular, TypeScript, Tailwind CSS | Interactive dashboard, profile & dietary restrictions, CNN Engine view, EN/TR i18n |
| **Backend API (Current)** | [`SmartRecipe-Backend`](https://github.com/gbusray/SmartRecipe-Backend) | Python, FastAPI, PostgreSQL | RESTful API, PostgreSQL profile & restriction persistence, LLM recipe orchestration |
| **CNN Vision Engine** | [`SmartRecipe-CNN-Evaluator`](https://github.com/gbusray/SmartRecipe-CNN-Evaluator) | PyTorch, Torchvision, Matplotlib | Food-101 benchmarking (`ResNet-50`, `EfficientNet-B1`, `MobileNetV3-Large`, `DenseNet-121`, `VGG-16`) |

---

## ✨ Key Capabilities

- **User Profile & Dietary Persistence:** Relational PostgreSQL schema storing user accounts, predefined dietary restriction keys (`i18n_key`), and user-defined custom restriction tags with duplicate-key protection.
- **Allergen-Safe LLM Recipe Generation:** Combines recognized dish labels from the CNN vision pipeline with strict user dietary exclusion rules to generate safe, bilingual (EN/TR) recipes.
- **RESTful API & Interactive Swagger Docs:** High-performance FastAPI endpoints with Pydantic schema validation and auto-generated OpenAPI documentation at `/docs`.
- **CORS & Frontend Integration:** Configured for seamless communication with [`SmartRecipe-Dashboard`](https://github.com/gbusray/SmartRecipe-Dashboard) running on `http://localhost:4200`.

---

## 📁 Project Structure

```text
SmartRecipe-Backend/
├── app/
│   ├── api/              # FastAPI route handlers (auth, profile, recipes, cnn-engine)
│   ├── core/             # Application settings, database connection, and security config
│   ├── models/           # SQLAlchemy ORM models (User, DietaryRestriction, Recipe)
│   ├── schemas/          # Pydantic request/response validation schemas
│   └── services/         # Business logic, restriction syncing, and LLM orchestration
├── main.py               # FastAPI application entry point
├── requirements.txt      # Python dependencies
└── .env.example          # Environment variable template
```

---

## 🚀 Getting Started

### Prerequisites
- **Python** 3.11+
- **PostgreSQL** 15+ running locally or via Docker
- LLM API key (configured via `.env`)

### Installation & Local Development

1. **Clone the repository:**
   ```bash
   git clone https://github.com/gbusray/SmartRecipe-Backend.git
   cd SmartRecipe-Backend
   ```

2. **Create and activate a virtual environment:**
   ```bash
   python -m venv .venv
   source .venv/bin/activate      # macOS / Linux
   # .venv\Scripts\activate       # Windows
   ```

3. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

4. **Configure environment variables:**
   Create a `.env` file in the root directory:
   ```env
   DATABASE_URL=postgresql://postgres:yourpassword@localhost:5432/smartrecipe
   SECRET_KEY=your_secret_key
   LLM_API_KEY=your_llm_api_key
   ```

5. **Start the development server:**
   ```bash
   uvicorn main:app --reload --port 8000
   ```
   - API Base URL: `http://localhost:8000`
   - Interactive Swagger UI: `http://localhost:8000/docs`
   - ReDoc Documentation: `http://localhost:8000/redoc`

---

## 🔌 Core API Endpoints

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/health` | Service and database health check |
| `POST` | `/auth/register` | Register a new user account |
| `POST` | `/auth/login` | Authenticate user and retrieve access token |
| `GET` | `/profile` | Retrieve user profile and active dietary restrictions |
| `PUT` | `/profile` | Persist updated profile details, standard restrictions, and custom tags |
| `POST` | `/recipes/generate` | Generate allergen-adapted recipes from dish predictions or user prompts |

---

## 📚 Additional Resources

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [SQLAlchemy Documentation](https://docs.sqlalchemy.org/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
