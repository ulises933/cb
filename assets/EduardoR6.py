# clientes_insert_generator.py
# Generador de INSERTs para tabla clientes desde CSV
# pip install pandas requests python-dateutil

import time, requests, pandas as pd
from dateutil import parser as dp

CSV_PATH = "export_2025_10_21-17_25_20.csv"
SQL_OUT = "clientes_inserts_mysql_EduardoR6.sql"
TABLE = "clientes"

# Campos NOT NULL según el esquema de la tabla:
# - id (AUTO_INCREMENT, no se incluye)
# - nombre (NOT NULL)
# - documento (NOT NULL) - generaremos uno basado en el índice
# - email (NOT NULL) - generaremos uno basado en el nombre
# - telefono (NOT NULL) - usaremos Phone number del CSV
# - direccion (NOT NULL) - construiremos desde geocoding
# - compras (NOT NULL) - inicializaremos en 0
# - ultima_compra (NOT NULL) - usaremos timestamp del CSV
# - fecha (NOT NULL) - current_timestamp()
# - created_at (NOT NULL) - current_timestamp()
# - updated_at (NOT NULL) - current_timestamp()

# Campos opcionales (NULL permitido):
# - clientid, tipo_descuento, estado, observaciones, colonia, ciudad, 
#   codigo_postal, latitud, longitud, coordenadas_gps, descuento, tipo

COLUMNS = [
    "clientid", "nombre", "documento", "email", "telefono", "tipo_descuento",
    "estado", "observaciones", "direccion", "colonia", "ciudad", "codigo_postal",
    "latitud", "longitud", "coordenadas_gps", "compras", "ultima_compra",
    "fecha", "created_at", "updated_at", "descuento", "tipo"
]

UA = "reverse-geocoder-ulises/1.0 (contacto: example@email.com)"
NOMINATIM_URL = "https://nominatim.openstreetmap.org/reverse"

def esc(v: str) -> str:
    """Escapa strings para SQL"""
    if v is None or pd.isna(v): 
        return "NULL"
    s = str(v).replace("\\", "\\\\").replace("'", "''").strip()
    return f"'{s}'"

def geocode(lat, lon):
    """Obtiene información de geocodificación inversa"""
    if pd.isna(lat) or pd.isna(lon):
        return {}
    
    params = {
        "format": "jsonv2",
        "lat": lat,
        "lon": lon,
        "addressdetails": 1
    }
    
    try:
        r = requests.get(NOMINATIM_URL, params=params, headers={"User-Agent": UA}, timeout=20)
        r.raise_for_status()
        j = r.json()
        addr = j.get("address", {})
        
        return {
            "municipio": addr.get("county") or addr.get("city") or addr.get("town") or addr.get("municipality"),
            "colonia": addr.get("neighbourhood") or addr.get("suburb") or addr.get("quarter") or addr.get("residential"),
            "calle": addr.get("road") or addr.get("pedestrian") or addr.get("footway"),
            "numero": addr.get("house_number"),
            "codigo_postal": addr.get("postcode")
        }
    except Exception as e:
        print(f"Error en geocoding: {e}")
        return {}

def build_direccion(geo: dict) -> str:
    """Construye dirección completa desde datos de geocoding"""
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

def generate_documento(index: int) -> int:
    """Genera un número de documento único basado en el índice"""
    return 1000000 + index

def generate_email(nombre: str, index: int) -> str:
    """Genera un email basado en el nombre"""
    if not nombre or pd.isna(nombre):
        return f"cliente{index}@tostadasapp.com"
    
    # Limpiar nombre para email
    clean_name = str(nombre).lower().replace(" ", "").replace("á", "a").replace("é", "e").replace("í", "i").replace("ó", "o").replace("ú", "u")
    return f"{clean_name}@tostadasapp.com"

def format_timestamp(ts_raw):
    """Convierte timestamp a formato MySQL"""
    if pd.isna(ts_raw):
        return "NOW()"
    
    try:
        dt = dp.parse(str(ts_raw))
        return f"'{dt.strftime('%Y-%m-%d %H:%M:%S')}'"
    except Exception:
        return "NOW()"

def main():
    print("Leyendo archivo CSV...")
    df = pd.read_csv(CSV_PATH)
    print(f"Encontrados {len(df)} registros")

    rows_sql = []
    
    for i, row in df.iterrows():
        print(f"Procesando registro {i+1}/{len(df)}: {row.get('Title', 'Sin nombre')}")
        
        # Datos del CSV
        nombre = row.get("Title")
        lat = row.get("Latitude")
        lon = row.get("Longitude")
        telefono = row.get("Phone number")
        descripcion = row.get("Description")
        ts_raw = row.get("Timestamp")
        
        # Campos NOT NULL - generar valores si no existen
        if not nombre or pd.isna(nombre):
            nombre = f"Cliente {i+1}"
        
        documento = generate_documento(i)
        email = generate_email(nombre, i)
        
        if not telefono or pd.isna(telefono):
            telefono = "000-000-0000"  # Valor por defecto para NOT NULL
        
        # Geocoding para obtener dirección
        geo = {}
        if pd.notna(lat) and pd.notna(lon):
            try:
                geo = geocode(lat, lon)
                time.sleep(1.1)  # Respetar rate limit de Nominatim
            except Exception as e:
                print(f"Error en geocoding para registro {i+1}: {e}")
                geo = {}
        
        # Construir dirección (NOT NULL)
        direccion = build_direccion(geo)
        
        # Coordenadas GPS
        coordenadas_gps = None
        if pd.notna(lat) and pd.notna(lon):
            coordenadas_gps = f"{lat},{lon}"
        
        # Construir valores para INSERT
        values = [
            "NULL",  # clientid (opcional)
            esc(nombre),  # nombre (NOT NULL)
            str(documento),  # documento (NOT NULL)
            esc(email),  # email (NOT NULL)
            esc(telefono),  # telefono (NOT NULL)
            "NULL",  # tipo_descuento (opcional)
            "'Activo'",  # estado (opcional, por defecto Activo)
            "'EduardoR6'",  # observaciones (fijo como solicitaste)
            esc(direccion),  # direccion (NOT NULL)
            esc(geo.get("colonia")) if geo.get("colonia") else "NULL",  # colonia
            esc(geo.get("municipio")) if geo.get("municipio") else "NULL",  # ciudad
            esc(geo.get("codigo_postal")) if geo.get("codigo_postal") else "NULL",  # codigo_postal
            "NULL" if pd.isna(lat) else str(lat),  # latitud
            "NULL" if pd.isna(lon) else str(lon),  # longitud
            esc(coordenadas_gps) if coordenadas_gps else "NULL",  # coordenadas_gps
            "0",  # compras (NOT NULL, inicializar en 0)
            format_timestamp(ts_raw),  # ultima_compra (NOT NULL)
            "NOW()",  # fecha (NOT NULL, current_timestamp)
            "NOW()",  # created_at (NOT NULL, current_timestamp)
            "NOW()",  # updated_at (NOT NULL, current_timestamp)
            "0",  # descuento (opcional, por defecto 0)
            "NULL"  # tipo (opcional)
        ]
        
        sql = f"INSERT INTO {TABLE} ({', '.join(COLUMNS)}) VALUES ({', '.join(values)});"
        rows_sql.append(sql)
    
    # Escribir archivo SQL
    with open(SQL_OUT, "w", encoding="utf-8") as f:
        f.write("-- INSERTs generados para tabla clientes\n")
        f.write("-- Generado desde: " + CSV_PATH + "\n")
        f.write("-- Fecha: " + pd.Timestamp.now().strftime("%Y-%m-%d %H:%M:%S") + "\n\n")
        f.write("\n".join(rows_sql))
    
    print(f"\n¡Listo! Se generaron {len(rows_sql)} INSERTs en {SQL_OUT}")
    print("\nCampos NOT NULL manejados:")
    print("- nombre: desde Title del CSV")
    print("- documento: generado automáticamente (1000000 + índice)")
    print("- email: generado desde nombre + @tostadasapp.com")
    print("- telefono: desde Phone number del CSV (000-000-0000 si está vacío)")
    print("- direccion: construida desde geocoding")
    print("- compras: inicializado en 0")
    print("- ultima_compra: desde Timestamp del CSV")
    print("- fecha, created_at, updated_at: NOW()")
    print("- observaciones: 'EduardoR6' (fijo)")

if __name__ == "__main__":
    main()
