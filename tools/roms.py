"""Encuentra la ROM por su contenido y la copia, en el orden de bytes .z64, con el nombre que espera el juego.

    roms.py <carpeta donde buscar> <carpeta donde dejarla>
"""
import hashlib
import os
import sys
import zipfile

sys.stdout.reconfigure(encoding="utf-8")
sys.stderr.reconfigure(encoding="utf-8")

TAMANO = 32 * 1024 * 1024
SHA1 = "166eda1c05670d337e2c3f15a5db528ae1e5d6e3"  # de la .z64
NOMBRE = "marioparty2.n64.us.1.0.z64"              # con el que la busca el juego


def en_orden(datos: bytes):
    """Una ROM de N64 en su orden, el de los .z64; None si no es una ROM de N64."""
    cabeza = datos[:4]
    if cabeza == b"\x80\x37\x12\x40":
        return datos
    r = bytearray(datos)
    if cabeza == b"\x37\x80\x40\x12":  # .v64: cada dos bytes, cambiados
        r[0::2], r[1::2] = datos[1::2], datos[0::2]
    elif cabeza == b"\x40\x12\x37\x80":  # .n64: cada cuatro, del revés
        r[0::4], r[1::4], r[2::4], r[3::4] = datos[3::4], datos[2::4], datos[1::4], datos[0::4]
    else:
        return None
    return bytes(r)


def candidatas(carpeta):
    """(de dónde sale, los datos) de cada archivo que por su tamaño puede ser la buena"""
    for donde, _, nombres in os.walk(carpeta):
        for n in sorted(nombres):
            ruta = os.path.join(donde, n)
            try:
                if n.lower().endswith((".z64", ".n64", ".v64", ".rom", ".bin")) and os.path.getsize(ruta) == TAMANO:
                    with open(ruta, "rb") as f:
                        yield ruta, f.read()
                elif n.lower().endswith(".zip"):
                    with zipfile.ZipFile(ruta) as z:
                        for i in z.infolist():
                            if i.file_size == TAMANO:
                                yield f"{ruta} → {i.filename}", z.read(i)
            except (OSError, zipfile.BadZipFile, NotImplementedError, RuntimeError) as e:
                print(f"   no se puede leer {ruta}: {e}")


def main():
    de, a = sys.argv[1], sys.argv[2]
    os.makedirs(a, exist_ok=True)
    ruta = os.path.join(a, NOMBRE)
    if os.path.isfile(ruta) and hashlib.sha1(open(ruta, "rb").read()).hexdigest() == SHA1:
        print(f"Mario Party 2 (USA): ya estaba en {ruta}")
        return 0
    for origen, datos in candidatas(de):
        datos = en_orden(datos)
        if datos and hashlib.sha1(datos).hexdigest() == SHA1:
            with open(ruta + ".parte", "wb") as f:
                f.write(datos)
            os.replace(ruta + ".parte", ruta)
            print(f"Mario Party 2 (USA): {origen}")
            return 0
    print(f"FALTA Mario Party 2 (USA): la que tiene SHA-1 {SHA1} (en .z64). La europea y la japonesa no valen.")
    return 1


sys.exit(main())
