import os
try:
    from gradio_client import Client, handle_file
except ImportError:
    from gradio_client import Client, file as handle_file

token = os.environ.get("HF_TOKEN")
try:
    client = Client("yisol/IDM-VTON", hf_token=token)
except TypeError:
    client = Client("yisol/IDM-VTON", token=token)

result = client.predict(
    dict={"background": handle_file("person.jpg"), "layers": [], "composite": None},
    garm_img=handle_file("garment.jpg"),
    garment_des="short sleeve t-shirt",
    is_checked=True,
    is_checked_crop=False,
    denoise_steps=30,
    seed=42,
    api_name="/tryon",
)
print(result)