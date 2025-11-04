# make_inserts.py
# pip install pandas requests python-dateutil

import time, requests, pandas as pd
from dateutil import parser as dp

CSV_PATH = "export_2025_08_12-17_28_05.csv"  # tu archivo
SQL_OUT  = "clientes_inserts_mysql.sql"

TABLE = "clientes"

# Campos que generaremos para la tabla MySQL
# Incluimos todos los campos de la tabla clientes
COLUMNS = [
    "clientid", "nombre", "documento", "email", "telefono", 
    "tipo_descuento", "estado", "observaciones", "direccion", 
    "colonia", "ciudad", "codigo_postal", "latitud", "longitud", 
    "coordenadas_gps", "compras", "ultima_compra", "descuento", "tipo"
]

UA = "reverse-geocoder-ulises/1.0 (contacto: example@email.com)"
NOMINATIM_URL = "https://nominatim.openstreetmap.org/reverse"

def esc(v: str) -> str:
    if v is None: return "NULL"
    s = str(v).replace("\\", "\\\\").replace("'", "''").strip()
    return f"'{s}'"

def geocode(lat, lon):
    if pd.isna(lat) or pd.isna(lon):
        return {}
    params = {
        "format": "jsonv2",
        "lat": lat,
        "lon": lon,
        "addressdetails": 1
    }
    r = requests.get(NOMINATIM_URL, params=params, headers={"User-Agent": UA}, timeout=20)
    r.raise_for_status()
    j = r.json()
    addr = j.get("address", {})
    # Normalizamos a tus campos (omitimos estado geográfico)
    return {
        "ciudad": addr.get("county") or addr.get("city") or addr.get("town") or addr.get("municipality"),
        "colonia": addr.get("neighbourhood") or addr.get("suburb") or addr.get("quarter") or addr.get("residential"),
        "calle": addr.get("road") or addr.get("pedestrian") or addr.get("footway"),
        "numero": addr.get("house_number"),
        "codigo_postal": addr.get("postcode")
    }

def build_direccion(geo: dict) -> str:
    """Devuelve 'calle numero, colonia' según disponibilidad."""
    parts = []
    calle = geo.get("calle")
    numero = geo.get("numero")
    colonia = geo.get("colonia")
    if calle and numero:
        parts.append(f"{calle} {numero}")
    elif calle:
        parts.append(calle)
    if colonia:
        parts.append(colonia)
    return ", ".join(parts) if parts else "Dirección no disponible"

def main():
    df = pd.read_csv(CSV_PATH)

    rows_sql = []
    for i, row in df.iterrows():
        # Extraer datos del CSV
        nombre = row.get("Title", "")
        lat = row.get("Latitude")
        lon = row.get("Longitude")
        tel = row.get("Phone number", "")
        obs = "ErickR1"  # Fijo como solicitado
        ts_raw = row.get("Timestamp")

        # Parse timestamp -> 'YYYY-MM-DD HH:MM:SS'
        created_at = None
        if pd.notna(ts_raw):
            try:
                created_at = dp.parse(str(ts_raw)).strftime("%Y-%m-%d %H:%M:%S")
            except Exception:
                created_at = None

        # Reverse geocode (respetar rate limit de Nominatim: 1 req/seg)
        geo = {}
        try:
            geo = geocode(lat, lon)
            time.sleep(1.1)
        except Exception as e:
            geo = {}

        # Construcciones auxiliares para MySQL
        coords = None
        if pd.notna(lat) and pd.notna(lon):
            coords = f"{lat},{lon}"

        direccion = build_direccion(geo)

        # Generar valores para todos los campos
        values = [
            "NULL",  # clientid
            esc(nombre) if nombre else "NULL",  # nombre (NOT NULL)
            "1000",  # documento (NOT NULL) - valor por defecto
            "'email@default.com'",  # email (NOT NULL) - valor por defecto
            esc(tel) if tel else "'000-000-0000'",  # telefono (NOT NULL)
            "'Ninguno'",  # tipo_descuento
            "'Activo'",  # estado
            esc(obs),  # observaciones (fijo como ErickR1)
            esc(direccion),  # direccion (NOT NULL)
            esc(geo.get("colonia")) if geo.get("colonia") else "NULL",  # colonia
            esc(geo.get("ciudad")) if geo.get("ciudad") else "NULL",  # ciudad
            esc(geo.get("codigo_postal")) if geo.get("codigo_postal") else "NULL",  # codigo_postal
            "NULL" if pd.isna(lat) else str(lat),  # latitud
            "NULL" if pd.isna(lon) else str(lon),  # longitud
            esc(coords) if coords else "NULL",  # coordenadas_gps
            "0",  # compras (NOT NULL)
            "'0000-00-00 00:00:00'",  # ultima_compra (NOT NULL)
            "0",  # descuento
            "NULL"  # tipo
        ]

        sql = f"INSERT INTO {TABLE} ({', '.join(COLUMNS)}) VALUES ({', '.join(values)});"
        rows_sql.append(sql)

    with open(SQL_OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(rows_sql))

    print(f"Listo: se generaron {len(rows_sql)} INSERTs en {SQL_OUT}")

if __name__ == "__main__":
    main()
