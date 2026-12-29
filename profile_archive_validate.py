#!/usr/bin/env python3
import os, sys, tarfile
archive, destination = sys.argv[1:3]
MAX_FILES = 128
MAX_FILE_SIZE = 16 * 1024 * 1024
MAX_TOTAL_SIZE = 64 * 1024 * 1024
MAX_ARCHIVE_SIZE = 64 * 1024 * 1024
if os.path.getsize(archive) > MAX_ARCHIVE_SIZE:
    raise SystemExit("сжатый архив превышает лимит 64 MiB")
allowed = {"Makefile", "config.h", "colors.h", "profile.meta"}
seen = set()
try:
    with tarfile.open(archive, "r:gz") as tf:
        members = tf.getmembers()
        if not members:
            raise ValueError("архив пуст")
        if len(members) > MAX_FILES + 1:
            raise ValueError("слишком много объектов в архиве (лимит 128 файлов)")
        total_size = 0
        for m in members:
            name = m.name
            if not name or "\\x00" in name or any(ord(c) < 32 for c in name):
                raise ValueError("имя файла содержит управляющие символы")
            normalized = name[2:] if name.startswith("./") else name
            if normalized in ("", "."):
                if not m.isdir():
                    raise ValueError("корень архива должен быть каталогом")
                continue
            if normalized.startswith("/") or "/" in normalized or normalized in (".", ".."):
                raise ValueError("разрешены только файлы в корне архива")
            if normalized not in allowed and not (normalized.startswith("config_") and normalized.endswith(".h")):
                raise ValueError("недопустимый путь: " + repr(name))
            if normalized in seen:
                raise ValueError("повторяющийся путь: " + repr(name))
            seen.add(normalized)
            if not m.isfile():
                raise ValueError("ссылки, каталоги и специальные файлы запрещены: " + repr(name))
            if m.size < 0 or m.size > MAX_FILE_SIZE:
                raise ValueError("размер файла превышает лимит 16 MiB: " + repr(name))
            total_size += m.size
            if total_size > MAX_TOTAL_SIZE:
                raise ValueError("суммарный распакованный размер превышает лимит 64 MiB")
        if not {"Makefile", "config.h"}.issubset(seen):
            raise ValueError("архив должен содержать Makefile и config.h")
        for m in members:
            normalized = m.name[2:] if m.name.startswith("./") else m.name
            if normalized in ("", "."):
                continue
            target = os.path.join(destination, normalized)
            source = tf.extractfile(m)
            if source is None:
                raise ValueError("не удалось прочитать " + repr(m.name))
            with source, open(target, "xb") as out:
                remaining = m.size
                while remaining:
                    chunk = source.read(min(1024 * 1024, remaining))
                    if not chunk:
                        raise ValueError("обрезанный файл " + repr(m.name))
                    out.write(chunk)
                    remaining -= len(chunk)
except Exception as exc:
    print("Архив профиля отклонён: " + str(exc), file=sys.stderr)
    sys.exit(1)