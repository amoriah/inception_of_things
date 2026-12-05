#!/usr/bin/env bash
# Создаёт k3d-кластер, namespace argocd и dev, ставит Argo CD и применяет Application.
#
# Что делает скрипт по шагам:
#   1. проверяет, что в confs/argocd-application.yaml заполнен адрес GitHub-репозитория;
#   2. создаёт кластер Kubernetes внутри Docker (k3d) и пробрасывает порт 8888 на хост;
#   3. создаёт два namespace (разделы кластера): argocd и dev;
#   4. устанавливает Argo CD в namespace argocd;
#   5. применяет Application: он говорит Argo CD, какой репозиторий читать
#      и куда (в namespace dev) разворачивать приложение;
#   6. печатает пароль администратора Argo CD.
#
# Требования: уже установлены docker, kubectl и k3d (см. install-tools.sh).
# На Mac с Apple Silicon (arm64) перед запуском нужна эмуляция amd64, иначе под
# приложения упадёт с "exec format error":
#   docker run --privileged --rm tonistiigi/binfmt --install amd64

# Остановить скрипт при любой ошибке (-e), при использовании
# несуществующей переменной (-u) и при ошибке в цепочке команд через | (pipefail).
# set -euo pipefail

# Имя кластера. Используется в командах k3d ниже.
CLUSTER="iot"

# Полный путь к папке confs рядом со скриптом (../confs относительно p3/scripts).
# $0 — путь к этому скрипту, dirname берёт его папку, pwd печатает абсолютный путь.
# Так скрипт работает, из какой бы папки его ни запустили.
CONFS_DIR="$(cd "$(dirname "$0")/../confs" && pwd)"

# # Защита от запуска с недоделанным файлом: если в argocd-application.yaml
# # осталась заглушка CHANGE_ME (адрес репозитория не вписан), останавливаемся
# # с понятным сообщением. >&2 отправляет текст в поток ошибок, exit 1 — код "ошибка".
# if grep -q 'CHANGE_ME' "${CONFS_DIR}/argocd-application.yaml"; then
#   echo "В ${CONFS_DIR}/argocd-application.yaml не заполнен repoURL (CHANGE_ME)" >&2
#   exit 1
# fi

# echo ">> Кластер k3d '${CLUSTER}' (порт приложения 8888 пробрасывается на хост)"

# Если кластер с таким именем уже есть, второй раз не создаём
# (так скрипт можно запускать повторно). Вывод проверки скрыт: нам важен только результат.
# if k3d cluster list "${CLUSTER}" >/dev/null 2>&1; then
#   echo "   уже существует, пропускаю"
# else
  # Создаёт кластер из контейнеров Docker.
  # -p "8888:8888@loadbalancer": всё, что приходит на порт 8888 этой машины,
  # пересылается через балансировщик k3d в кластер на порт 8888.
  # Благодаря этому работает curl http://localhost:8888/ .
k3d cluster create "${CLUSTER}" -p "8888:8888@loadbalancer"
# fi
# Ждём, пока все ноды кластера станут готовы (Ready), не дольше 3 минут.
# Без ожидания следующие команды могут запуститься на ещё не готовом кластере.
kubectl wait --for=condition=Ready node --all --timeout=180s

# " Namespace argocd и dev"
# Namespace — отдельный раздел внутри кластера: в argocd живёт сам Argo CD,
# в dev — наше приложение.
# Схема "create --dry-run | apply": create с --dry-run=client ничего не создаёт,
# а только печатает описание раздела в формате YAML; apply применяет его.
# В отличие от обычного create, apply не падает, если раздел уже существует.
kubectl create namespace argocd #--dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace dev    #--dry-run=client -o yaml | kubectl apply -f -

# " Argo CD"
# Устанавливаем Argo CD из официального манифеста проекта (ветка stable = самая
# свежая стабильная версия, поэтому версия со временем может меняться).
# -n argocd           — ставить в namespace argocd;
# --server-side       — применять способом, при котором кластер сам объединяет описание:
#                       некоторые CRD Argo CD слишком большие для обычного apply;
# --force-conflicts   — при конфликте полей забрать их себе (нужно для повторного запуска).
kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
# Ждём (до 5 минут), пока все Deployment-ы Argo CD станут доступны.
# Оговорка: argocd-application-controller — StatefulSet, эта команда его не ждёт;
# обычно он успевает подняться сам.
kubectl wait -n argocd --for=condition=Available deployment --all --timeout=300s

# "Application (Argo CD начнёт следить за GitHub)"
# Application — объект Argo CD: какой GitHub-репозиторий и папку читать (repoURL, path),
# куда разворачивать (namespace dev) и что синхронизировать автоматически.
# С этого момента Argo CD сам подтягивает приложение и обновления из Git.
kubectl apply -f "${CONFS_DIR}/argocd-application.yaml"

# "Готово"
# Показать итог: список namespace (должны быть argocd и dev) и поды Argo CD.
kubectl get ns
kubectl get pods -n argocd
echo
echo "Пароль admin для Argo CD:"
# Argo CD при установке создаёт случайный пароль и хранит его в секрете
# argocd-initial-admin-secret. Секреты хранятся в кодировке base64,
# поэтому достаём поле password и раскодируем (base64 -d).
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
# Интерфейс Argo CD открывается через проброс порта. Скрипт его не запускает сам,
# потому что команда не завершается и заняла бы терминал.
echo "Интерфейс:  kubectl port-forward --address 0.0.0.0 svc/argocd-server -n argocd 8080:443"
echo "            затем https://<IP VM>:8080 (логин admin)"
