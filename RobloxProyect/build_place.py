#!/usr/bin/env python3
"""Actualiza los Source existentes dentro del único place Dune Experience.rbxl.

No crea places/experiences, no publica el juego y no modifica otros chunks del place.
La estructura binaria se valida antes de escribir para evitar reemplazar scripts equivocados.
"""
from __future__ import annotations

import os
import struct
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PLACE = ROOT / "RobloxProyect" / "Dune Experience.rbxl"
SERVER = ROOT / "RobloxProyect" / "src" / "ArrakisServer.lua"
CLIENT = ROOT / "RobloxProyect" / "src" / "ArrakisClient.lua"
ACTIVITIES = ROOT / "RobloxProyect" / "src" / "ArrakisActivities.lua"

HEADER_SIZE = 32
CHUNK_HEADER = struct.Struct("<4sIII")
SCRIPT_CLASS = 55
LOCAL_SCRIPT_CLASS = 36
SOURCE_PROPERTY = b"Source"


def zstd(data: bytes, decompress: bool = False) -> bytes:
    command = ["zstd", "-q", "-d", "-c"] if decompress else ["zstd", "-q", "-19", "-c"]
    result = subprocess.run(command, input=data, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if result.returncode:
        raise RuntimeError(f"zstd error: {result.stderr.decode('utf-8', 'replace')}")
    return result.stdout


def unpack_source_property(payload: bytes) -> tuple[int, list[bytes]]:
    if len(payload) < 9:
        raise RuntimeError("PROP demasiado corto")
    class_id = struct.unpack_from("<I", payload, 0)[0]
    name_len = struct.unpack_from("<I", payload, 4)[0]
    name_end = 8 + name_len
    if name_end + 1 > len(payload):
        raise RuntimeError("Nombre de propiedad truncado")
    if payload[8:name_end] != SOURCE_PROPERTY or payload[name_end] != 1:
        raise RuntimeError("La propiedad no es Source de tipo string")
    offset = name_end + 1
    values: list[bytes] = []
    while offset < len(payload):
        if offset + 4 > len(payload):
            raise RuntimeError("Longitud de Source truncada")
        length = struct.unpack_from("<I", payload, offset)[0]
        offset += 4
        if offset + length > len(payload):
            raise RuntimeError("Valor Source truncado")
        values.append(payload[offset:offset + length])
        offset += length
    return class_id, values


def pack_source_property(class_id: int, values: list[bytes]) -> bytes:
    payload = struct.pack("<I", class_id) + struct.pack("<I", len(SOURCE_PROPERTY)) + SOURCE_PROPERTY + b"\x01"
    for value in values:
        payload += struct.pack("<I", len(value)) + value
    return payload


def main() -> None:
    for path in (PLACE, SERVER, CLIENT, ACTIVITIES):
        if not path.is_file():
            raise FileNotFoundError(path)

    server = SERVER.read_bytes()
    client = CLIENT.read_bytes()
    activities = ACTIVITIES.read_bytes()
    for name, source in (("ArrakisServer.lua", server), ("ArrakisClient.lua", client), ("ArrakisActivities.lua", activities)):
        source.decode("utf-8-sig")
        if not source.strip():
            raise RuntimeError(f"{name} está vacío")

    original = PLACE.read_bytes()
    if not original.startswith(b"<roblox!"):
        raise RuntimeError("El archivo no parece un place binario Roblox (.rbxl)")
    if len(original) < HEADER_SIZE:
        raise RuntimeError("Cabecera del place incompleta")

    output: list[bytes] = [original[:HEADER_SIZE]]
    offset = HEADER_SIZE
    replaced_scripts = 0
    replaced_local_scripts = 0
    found_end = False

    while offset + CHUNK_HEADER.size <= len(original):
        kind, compressed_size, uncompressed_size, reserved = CHUNK_HEADER.unpack_from(original, offset)
        chunk_end = offset + CHUNK_HEADER.size + compressed_size
        if chunk_end > len(original):
            raise RuntimeError(f"Chunk {kind!r} truncado en offset {offset}")
        chunk = original[offset:chunk_end]
        if kind == b"PROP":
            raw_payload = zstd(original[offset + CHUNK_HEADER.size:chunk_end], decompress=True)
            if len(raw_payload) != uncompressed_size:
                raise RuntimeError("El tamaño descomprimido de un PROP no coincide")
            class_id = struct.unpack_from("<I", raw_payload, 0)[0]
            name_len = struct.unpack_from("<I", raw_payload, 4)[0]
            property_name = raw_payload[8:8 + name_len]
            if property_name == SOURCE_PROPERTY and class_id in (SCRIPT_CLASS, LOCAL_SCRIPT_CLASS):
                _, old_values = unpack_source_property(raw_payload)
                if class_id == SCRIPT_CLASS:
                    if replaced_scripts or len(old_values) != 2:
                        raise RuntimeError(f"Estructura Script.Source inesperada: {len(old_values)} valores")
                    new_payload = pack_source_property(SCRIPT_CLASS, [server, activities])
                    replaced_scripts = 1
                else:
                    if replaced_local_scripts or len(old_values) != 1:
                        raise RuntimeError(f"Estructura LocalScript.Source inesperada: {len(old_values)} valores")
                    new_payload = pack_source_property(LOCAL_SCRIPT_CLASS, [client])
                    replaced_local_scripts = 1
                compressed = zstd(new_payload)
                chunk = kind + CHUNK_HEADER.pack(kind, len(compressed), len(new_payload), reserved) + compressed

        output.append(chunk)
        offset = chunk_end
        if kind == b"END\x00":
            found_end = True
            break

    if not found_end or replaced_scripts != 1 or replaced_local_scripts != 1:
        raise RuntimeError("No se encontraron exactamente 2 Scripts y 1 LocalScript en el place; archivo sin cambios.")

    output.append(original[offset:])
    updated = b"".join(output)

    verify_offset = HEADER_SIZE
    verified = {SCRIPT_CLASS: False, LOCAL_SCRIPT_CLASS: False}
    while verify_offset + CHUNK_HEADER.size <= len(updated):
        kind, compressed_size, _, _ = CHUNK_HEADER.unpack_from(updated, verify_offset)
        chunk_end = verify_offset + CHUNK_HEADER.size + compressed_size
        if kind == b"PROP":
            raw_payload = zstd(updated[verify_offset + CHUNK_HEADER.size:chunk_end], decompress=True)
            if len(raw_payload) >= 9:
                class_id = struct.unpack_from("<I", raw_payload, 0)[0]
                name_len = struct.unpack_from("<I", raw_payload, 4)[0]
                if raw_payload[8:8 + name_len] == SOURCE_PROPERTY and class_id in verified:
                    _, values = unpack_source_property(raw_payload)
                    expected = [server, activities] if class_id == SCRIPT_CLASS else [client]
                    if values != expected:
                        raise RuntimeError(f"Verificación Source fallida para clase {class_id}")
                    verified[class_id] = True
        verify_offset = chunk_end
        if kind == b"END\x00":
            break
    if not all(verified.values()):
        raise RuntimeError("No se pudo verificar el round-trip de los Source")

    fd, temporary_name = tempfile.mkstemp(prefix="dune-place-", suffix=".rbxl", dir=str(PLACE.parent))
    try:
        with os.fdopen(fd, "wb") as stream:
            stream.write(updated)
        os.replace(temporary_name, PLACE)
    finally:
        if os.path.exists(temporary_name):
            os.unlink(temporary_name)

    print(
        f"Place original actualizado; {len(original)} -> {len(updated)} bytes. "
        "Se actualizaron 2 Scripts y 1 LocalScript; los demás chunks se conservaron."
    )


if __name__ == "__main__":
    main()
