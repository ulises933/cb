from datetime import datetime

def generar_sql(id_ruta, cliente_inicio, cliente_fin, orden_inicio=2):
    sql = "INSERT INTO rutas_cliente (id,id_ruta, id_cliente, hora_estimada, orden_visita, estatus, created_at, observaciones, estatus_ruta)\nVALUES\n"
    valores = []

    orden_visita = orden_inicio
    orden_id = orden_inicio_id
    for cliente_id in range(cliente_inicio, cliente_fin + 1):
        valores.append(f"({orden_id}, {id_ruta}, {cliente_id}, NULL, {orden_visita}, 'Activo', NOW(), NULL, NULL)")
        orden_visita += 1
        orden_id += 1


    sql += ",\n".join(valores) + ";"
    return sql


# 🔧 Parámetros que puedes cambiar
id_ruta = 5822       # el id_ruta que quieres asignar
cliente_inicio = 1477  # primer id_cliente
cliente_fin = 1504    # último id_cliente
orden_inicio = 2      # desde qué número empieza el orden_visita
orden_inicio_id = 18423
# Generar SQL
sql_generado = generar_sql(id_ruta, cliente_inicio, cliente_fin, orden_inicio)

# Mostrar en pantalla
print(sql_generado)

# Opcional: Guardar en archivo .sql
with open("insert_clientes_julio.sql", "w") as f:
    f.write(sql_generado)

print("✅ Archivo 'insert_clientes.sql' generado correctamente.")
