#!/bin/zsh
# Двойной щелчок в Finder запускает демо из готовой папки проекта.
set -eu
cd "${0:A:h}"
python_bin="$PWD/.venv/bin/python"
if [[ ! -x "$python_bin" ]]; then
    echo 'Сначала установите Python 3.12 и зависимости по разделу «Быстрый запуск» в README.md.'
    exit 1
fi
if ! "$python_bin" -c 'import fastapi, uvicorn, skops.io' >/dev/null 2>&1; then
    echo 'Зависимости сервиса ещё не установлены. Выполните .venv/bin/python -m pip install -r requirements-api.txt'
    exit 1
fi
if "$python_bin" -c 'from scripts.smoke import smoke; smoke("http://127.0.0.1:8041", 3, timeout=0)' >/dev/null 2>&1; then
    echo 'Демо уже запущено. Откройте http://127.0.0.1:8041/'
    exit 0
fi
echo 'Когда появится Uvicorn running, откройте http://127.0.0.1:8041/'
echo 'Для остановки нажмите Control + C.'
export GAMEPULSE_MODEL_VERSION=3 OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1
exec "$python_bin" -m uvicorn gamepulse.api:app --host 127.0.0.1 --port 8041 --no-access-log
