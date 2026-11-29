import os, tempfile, shutil
from contextlib import asynccontextmanager

from dotenv import load_dotenv
from fastapi import FastAPI, UploadFile, File, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import Response

load_dotenv()

try:
    from gradio_client import Client, handle_file
except ImportError:
    from gradio_client import Client, file as handle_file

from database import engine, migrate_db
from models import Base
from recommender import router as recommend_router
from routers.auth_router import router as auth_router
from routers.cart_router import router as cart_router
from routers.orders_router import router as orders_router, seller_router
from routers.products_router import router as products_router
from routers.tryons_router import router as tryons_router

HF_TOKEN = os.environ.get("HF_TOKEN")
SPACE = os.environ.get("TRYON_SPACE", "yisol/IDM-VTON")


@asynccontextmanager
async def lifespan(_app: FastAPI):
    os.makedirs("saved_results", exist_ok=True)
    Base.metadata.create_all(bind=engine)
    migrate_db(engine)
    yield


app = FastAPI(lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)
app.include_router(recommend_router)
app.include_router(auth_router)
app.include_router(products_router)
app.include_router(cart_router)
app.include_router(orders_router)
app.include_router(seller_router)
app.include_router(tryons_router)
_client = None

def get_client():
    global _client
    if _client is None:
        try:
            _client = Client(SPACE, hf_token=HF_TOKEN)
        except TypeError:
            _client = Client(SPACE, token=HF_TOKEN)
    return _client

@app.get("/health")
def health():
    return {"ok": True}

@app.post("/tryon")
def tryon(person: UploadFile = File(...), garment: UploadFile = File(...)):
    with tempfile.TemporaryDirectory() as tmp:
        p_path = f"{tmp}/person.jpg"
        g_path = f"{tmp}/garment.jpg"
        for upload, path in ((person, p_path), (garment, g_path)):
            with open(path, "wb") as f:
                shutil.copyfileobj(upload.file, f)

        # DEBUG: keep a copy of exactly what the app sent
        shutil.copy(p_path, "last_person.jpg")
        shutil.copy(g_path, "last_garment.jpg")
        print("TRYON: received person + garment, calling the model...")

        try:
            result = get_client().predict(
                dict={"background": handle_file(p_path), "layers": [], "composite": None},
                garm_img=handle_file(g_path),
                garment_des="a garment",
                is_checked=True,
                is_checked_crop=False,
                denoise_steps=30,
                seed=42,
                api_name="/tryon",
            )
            shutil.copy(result[0], "last_result.png")
            print("TRYON: done, saved last_result.png")
            with open(result[0], "rb") as f:
                return Response(content=f.read(), media_type="image/png")
        except Exception as e:
            print("TRYON ERROR:", e)
            raise HTTPException(502, f"Try-on service failed: {str(e)[:300]}")