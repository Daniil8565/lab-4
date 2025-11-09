#!/bin/bash

# -----------------------------
# Пути к папкам (относительно скрипта)
# -----------------------------
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
POP_DIR="$SCRIPT_DIR/Поп-Культуроведение/tests"
CIRCUS_DIR="$SCRIPT_DIR/Цирковое_Дело/tests"
STUDENTS_DIR="$SCRIPT_DIR/students/groups"

# -----------------------------
# Справка по скрипту
# -----------------------------
print_help() {
    echo "Использование: $0 <команда> <параметр>"
    echo ""
    echo "Команды:"
    echo "  min_retries <группа>   - студент с минимальными пересдачами тестов"
    echo "  fio_length <группа>    - студенты с самой короткой и длинной ФИО"
    echo "  -h, --help             - показать эту справку"
    echo ""
    echo "Примеры:"
    echo "  $0 min_retries A-06-04"
    echo "  $0 fio_length A-06-04"
}

# -----------------------------
# Проверка существования группы
# -----------------------------
check_group() {
    GROUP_FILE="$STUDENTS_DIR/$1"
    if [[ ! -f "$GROUP_FILE" ]]; then
        echo "Ошибка: группа $1 не найдена в $STUDENTS_DIR"
        exit 1
    fi
}

# -----------------------------
# Команда: min_retries
# -----------------------------
min_retries() {
    GROUP="$1"
    check_group "$GROUP"

    declare -A retries

    # Инициализация массива студентов
    while read -r student; do
        [[ -z "$student" ]] && continue
        retries["$student"]=0
    done < "$STUDENTS_DIR/$GROUP"

    # Обработка тестов
    for test_dir in "$POP_DIR" "$CIRCUS_DIR"; do
        for test_file in "$test_dir"/TEST-[1-4]; do
            [[ -f "$test_file" ]] || continue
            while IFS=";" read -r group student _ _ _; do
                [[ "$group" != "$GROUP" ]] && continue
                (( retries["$student"]++ ))
            done < "$test_file"
        done
    done

    # Поиск студента с минимальными пересдачами
    min_val=999
    min_student=""
    for student in "${!retries[@]}"; do
        if (( retries[$student] < min_val )); then
            min_val=${retries[$student]}
            min_student=$student
        fi
    done

    echo "Студент с минимальными пересдачами: $min_student ($min_val раз)"
}

# -----------------------------
# Команда: fio_length
# -----------------------------
fio_length() {
    GROUP="$1"
    check_group "$GROUP"

    min_len=999
    max_len=0
    min_name=""
    max_name=""

    while read -r student; do
        [[ -z "$student" ]] && continue
        len=${#student}
        (( len < min_len )) && { min_len=$len; min_name=$student; }
        (( len > max_len )) && { max_len=$len; max_name=$student; }
    done < "$STUDENTS_DIR/$GROUP"

    echo "Студент с самой короткой ФИО: $min_name"
    echo "Студент с самой длинной ФИО: $max_name"
}

# -----------------------------
# Основной блок
# -----------------------------
if [[ $# -lt 1 ]]; then
    print_help
    exit 1
fi

case "$1" in
    min_retries)
        [[ "$2" == "-h" || "$2" == "--help" ]] && { echo "min_retries <номер_группы>: показывает студента с минимальными пересдачами"; exit 0; }
        [[ -z "$2" ]] && { echo "Ошибка: номер группы обязателен"; exit 1; }
        min_retries "$2"
        ;;
    fio_length)
        [[ "$2" == "-h" || "$2" == "--help" ]] && { echo "fio_length <номер_группы>: показывает студентов с минимальной и максимальной длиной ФИО"; exit 0; }
        [[ -z "$2" ]] && { echo "Ошибка: номер группы обязателен"; exit 1; }
        fio_length "$2"
        ;;
    -h|--help|*)
        print_help
        ;;
esac
