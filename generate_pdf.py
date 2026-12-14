import os
import subprocess
import tempfile
import time

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

edge_path = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
chrome_path = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
browser = chrome_path if os.path.exists(chrome_path) else edge_path

temp_dir = os.path.join(tempfile.gettempdir(), "siapsiaga_pdf_export")
os.makedirs(temp_dir, exist_ok=True)

targets = [
    {
        "name": "presentasi_sidang_akhir",
        "html": os.path.join(BASE_DIR, "presentasi_sidang_akhir.html"),
        "output": os.path.join(BASE_DIR, "Presentasi_Sidang_Akhir_Siap_Siaga.pdf"),
    },
    {
        "name": "laporan_akhir",
        "html": os.path.join(BASE_DIR, "Laporan_Akhir_Siap_Siaga.html"),
        "output": os.path.join(BASE_DIR, "Laporan_Akhir_Siap_Siaga.pdf"),
    },
]

for item in targets:
    if not os.path.exists(item["html"]):
        continue
    tmp_out = os.path.join(temp_dir, f"out_{item['name']}.pdf")
    user_dir = os.path.join(temp_dir, f"profile_{item['name']}")
    os.makedirs(user_dir, exist_ok=True)

    if os.path.exists(tmp_out):
        os.remove(tmp_out)

    file_url = "file:///" + item["html"].replace("\\", "/")
    cmd = [
        browser,
        "--headless=new",
        "--disable-gpu",
        "--no-sandbox",
        "--allow-file-access-from-files",
        f"--user-data-dir={user_dir}",
        f"--print-to-pdf={tmp_out}",
        "--no-pdf-header-footer",
        file_url,
    ]
    print(f"Generating PDF: {item['output']} ...")
    subprocess.run(cmd, capture_output=True, text=True, timeout=45)
    time.sleep(1)

    if os.path.exists(tmp_out):
        with open(tmp_out, "rb") as f_in, open(item["output"], "wb") as f_out:
            f_out.write(f_in.read())
        print(f"SUCCESS: {item['output']} ({os.path.getsize(item['output'])} bytes)")
    else:
        print(f"FAILED: {item['output']}")
