import os
import subprocess
import time

edge_path = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
chrome_path = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
browser = chrome_path if os.path.exists(chrome_path) else edge_path

temp_dir = r"C:\Users\victu\AppData\Local\Temp\siagalapor_pdf"
os.makedirs(temp_dir, exist_ok=True)

targets = [
    {
        "name": "presentasi",
        "url": "http://localhost/capstone%20project/presentasi.html",
        "file_url": "file:///c:/laragon/www/capstone%20project/presentasi.html",
        "output": r"C:\laragon\www\capstone project\Presentasi_Pitching_SiagaLapor.pdf"
    },
    {
        "name": "naskah",
        "url": "http://localhost/capstone%20project/naskah_presentasi_siagalapor.html",
        "file_url": "file:///c:/laragon/www/capstone%20project/naskah_presentasi_siagalapor.html",
        "output": r"C:\laragon\www\capstone project\Naskah_Presentasi_SiagaLapor.pdf"
    },
    {
        "name": "analisis_desain",
        "url": "http://localhost/capstone%20project/presentasi_analisis_desain.html",
        "file_url": "file:///c:/laragon/www/capstone%20project/presentasi_analisis_desain.html",
        "output": r"C:\laragon\www\capstone project\Presentasi_Analisis_Desain_Sistem.pdf"
    }
]

for item in targets:
    tmp_out = os.path.join(temp_dir, f"out_{item['name']}.pdf")
    user_dir = os.path.join(temp_dir, f"userdata_{item['name']}")
    os.makedirs(user_dir, exist_ok=True)
    
    if os.path.exists(tmp_out):
        os.remove(tmp_out)
        
    cmd = [
        browser,
        "--headless=new",
        "--disable-gpu",
        "--no-sandbox",
        "--allow-file-access-from-files",
        f"--user-data-dir={user_dir}",
        f"--print-to-pdf={tmp_out}",
        "--no-pdf-header-footer",
        item["url"]
    ]
    print(f"Generating PDF for: {item['url']} -> {item['output']}")
    try:
        proc = subprocess.run(cmd, capture_output=True, text=True, timeout=25)
    except subprocess.TimeoutExpired:
        print(f"Timeout on HTTP, falling back to file URL: {item['file_url']}")
        cmd[-1] = item["file_url"]
        proc = subprocess.run(cmd, capture_output=True, text=True, timeout=25)
        
    time.sleep(1)
    
    if os.path.exists(tmp_out):
        with open(tmp_out, "rb") as f_in, open(item["output"], "wb") as f_out:
            f_out.write(f_in.read())
        size = os.path.getsize(item["output"])
        print(f"SUCCESS: {item['output']} created ({size} bytes)")
    else:
        print(f"FAILED to generate {item['output']}. Stderr: {proc.stderr}")
