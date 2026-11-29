# MIRORA – AI-Powered Virtual Fashion Studio

MIRORA is an AI-powered virtual fashion application developed as a university group project. The application combines virtual try-on technology, smart outfit recommendations, an AI fashion chatbot, and e-commerce functionality to improve the online fashion shopping experience.

## Project Features

### 1. AI Virtual Try-On
- Allows users to upload a personal photo and select clothing items from the catalogue.
- Generates a virtual try-on preview using IDM-VTON through the Gradio Client.
- Provides a visual representation of how selected garments may look on a person.

### 2. Smart Clothing Matching
- Recommends clothing combinations based on garment categories, colours, styles, occasions, and weather conditions.
- Uses weather information from the Open-Meteo API to support outfit recommendations.

### 3. Bilingual AI Fashion Chatbot
- Provides fashion and styling assistance in Sinhala and English.
- Uses Retrieval-Augmented Generation (RAG) with Google Gemini.
- Retrieves relevant fashion knowledge and catalogue information using ChromaDB and sentence-transformers.
- Supports styling advice and catalogue-based product recommendations.

### 4. Online Shopping
- Allows users to browse and filter products.
- Supports cart management, order placement, and order tracking.
- Includes Cash on Delivery (COD) and card payment options.

### 5. Seller Management
- Provides functionality for sellers to manage products, pricing, and stock.
- Supports customer order management.

---

## Project Structure

```text
ai-fashion-application/
├── frontend/
│   └── mirora/                   # Flutter application
├── ai-services/
│   ├── chatbot-rag/               # RAG-based AI stylist
│   └── virtual-try-on/             # Core backend and AI services
├── docs/                           # Project documentation
└── AI fashion.pdf                  # Project proposal and specifications
```

---

## Technologies Used

| Component | Technologies |
|---|---|
| Frontend | Flutter, Dart |
| State Management | Riverpod |
| Navigation | GoRouter |
| Backend | Python, FastAPI |
| ORM | SQLAlchemy |
| Data Validation | Pydantic |
| AI Chatbot | Google Gemini |
| RAG & Vector Search | ChromaDB, sentence-transformers |
| Virtual Try-On | IDM-VTON, Gradio Client |
| Weather API | Open-Meteo |
| Database | SQLite / PostgreSQL |

---

## Setup and Installation

### 1. Core Backend and Virtual Try-On Service

```bash
cd ai-services/virtual-try-on

python -m venv venv
venv\Scripts\activate

pip install -r requirements.txt

python seed.py

uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

### 2. AI Chatbot Service

```bash
cd ai-services/chatbot-rag

python -m venv venv
venv\Scripts\activate

pip install -r requirements.txt
```

Configure the environment variables using the `.env.example` file and add the required Gemini API key.

Run the service:

```bash
python main.py
```

The chatbot service runs on port `8001`.

Alternatively, on Windows:

```bash
run_chatbot.bat
```

### 3. Flutter Application

```bash
cd frontend/mirora

flutter pub get

flutter run
```

---

## Chatbot API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/health` | Checks the service status and indexed catalogue information. |
| POST | `/chat` | Provides Sinhala or English styling assistance and catalogue-based recommendations. |
| POST | `/reindex` | Rebuilds the vector index using available data. |

---

## Running Chatbot Tests

```bash
cd ai-services/chatbot-rag

pytest test_chatbot.py -v
```

---

## Project Context

This application is developed as part of the undergraduate Mobile Application Development module. The project focuses on integrating mobile application development, backend services, AI-based image processing, recommendation systems, and Retrieval-Augmented Generation into a single application.

