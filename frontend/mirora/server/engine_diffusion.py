"""
MIRORA Virtual Try-On - Diffusion AI Engine (IDM-VTON)
=====================================================
Integrates state-of-the-art IDM-VTON (Improving Diffusion Models for
Virtual Try-ON) via Gradio Client to the public Hugging Face Space `yisol/IDM-VTON`.

Generates photorealistic clothing synthesis where garments are naturally
draped over the human body with realistic sleeves, folds, and lighting.
"""

import os
import io
import sys
import time
import tempfile
import concurrent.futures
from typing import Optional
from PIL import Image

# Ensure Windows Python Store App user local-packages are on sys.path
_USER_SITE = os.path.join(
    os.path.expanduser("~"),
    "AppData", "Local", "Packages",
    "PythonSoftwareFoundation.Python.3.13_qbz5n2kfra8p0",
    "LocalCache", "local-packages", "Python313", "site-packages"
)
if _USER_SITE not in sys.path and os.path.isdir(_USER_SITE):
    sys.path.insert(0, _USER_SITE)

from gradio_client import Client, handle_file
import httpx

_IDM_CLIENT = None


def get_hf_token() -> Optional[str]:
    """Reads Hugging Face token only from the HF_TOKEN environment variable."""
    token = os.environ.get("HF_TOKEN")
    return token.strip() if token else None


def get_diffusion_client() -> Client:
    """Initializes and caches the IDM-VTON Gradio client."""
    global _IDM_CLIENT
    if _IDM_CLIENT is None:
        hf_token = get_hf_token()
        timeout = httpx.Timeout(240.0, connect=60.0, write=60.0, read=240.0)
        print(f"[Diffusion Engine] Initializing Client('yisol/IDM-VTON', token={'***' if hf_token else 'None'})...", flush=True)
        try:
            _IDM_CLIENT = Client("yisol/IDM-VTON", hf_token=hf_token, httpx_kwargs={'timeout': timeout})
        except TypeError:
            _IDM_CLIENT = Client("yisol/IDM-VTON", token=hf_token, httpx_kwargs={'timeout': timeout})
        print("[Diffusion Engine] Connected to IDM-VTON space successfully.", flush=True)
    return _IDM_CLIENT


def reset_diffusion_client():
    """Resets the cached client so next request re-establishes connection."""
    global _IDM_CLIENT
    _IDM_CLIENT = None


def preprocess_image(img_bytes: bytes, max_dim: int = 1024) -> bytes:
    """
    Converts image to RGB JPEG, scaling down if longer side exceeds max_dim.
    Does not crop, warp, or segment the garment.
    """
    img = Image.open(io.BytesIO(img_bytes)).convert("RGB")
    w, h = img.size
    if max(w, h) > max_dim:
        scale = max_dim / float(max(w, h))
        new_w, new_h = int(round(w * scale)), int(round(h * scale))
        img = img.resize((new_w, new_h), Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    img.save(buf, format="JPEG", quality=95)
    return buf.getvalue()


def is_diffusion_available() -> bool:
    """Checks if gradio_client is installed."""
    try:
        import importlib.util
        return importlib.util.find_spec("gradio_client") is not None
    except Exception:
        return False


def is_diffusion_configured() -> bool:
    return is_diffusion_available()


def render_diffusion_try_on(
    person_bytes: bytes,
    garment_bytes: bytes,
    timeout_sec: float = 240.0
) -> bytes:
    """
    Synthesizes the garment onto the person using IDM-VTON neural diffusion.
    Calls yisol/IDM-VTON space directly with gradio_client.
    No silent fallback to geometric overlay. Raises exceptions on failure.
    """
    # Requirement 7: Preprocess images (RGB JPEG, max 1024 px on the long side)
    prep_person = preprocess_image(person_bytes, max_dim=1024)
    prep_garment = preprocess_image(garment_bytes, max_dim=1024)

    with tempfile.NamedTemporaryFile(suffix=".jpg", delete=False) as p_tmp:
        p_tmp.write(prep_person)
        person_path = p_tmp.name

    with tempfile.NamedTemporaryFile(suffix=".jpg", delete=False) as g_tmp:
        g_tmp.write(prep_garment)
        garment_path = g_tmp.name

    try:
        client = get_diffusion_client()

        # Requirement 2: Call the Space with gradio_client using exact call
        def _call_space():
            return client.predict(
                dict={"background": handle_file(person_path), "layers": [], "composite": None},
                garm_img=handle_file(garment_path),
                garment_des="a garment",
                is_checked=True,
                is_checked_crop=False,
                denoise_steps=30,
                seed=42,
                api_name="/tryon",
            )

        # Requirement 8: Timeout of about 240 seconds for the Space call
        with concurrent.futures.ThreadPoolExecutor(max_workers=1) as executor:
            future = executor.submit(_call_space)
            try:
                result = future.result(timeout=timeout_sec)
            except concurrent.futures.TimeoutError:
                raise TimeoutError(f"IDM-VTON Space call timed out after {timeout_sec:.0f}s.")

        output_path = result[0] if isinstance(result, (list, tuple)) else result
        if not output_path or not os.path.exists(output_path):
            raise RuntimeError(f"IDM-VTON produced no output file. Result: {result}")

        with open(output_path, "rb") as f:
            return f.read()

    finally:
        for p in [person_path, garment_path]:
            try:
                os.remove(p)
            except Exception:
                pass
