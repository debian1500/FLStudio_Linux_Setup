#!/bin/bash

# 0. Переменные и папки

# Переменная - корневая папка FLStudio
export FLSTUDIO_ROOT="/home/$USER/FLStudio"

# Переменная - папка расположения Wineprefix
export WINEPREFIX_FOLDER="$FLSTUDIO_ROOT/wineprefix"

# Переменная - оригинальное место установки FLStudio
export FLSTUDIO_INSTALLED="$WINEPREFIX_FOLDER/drive_c/Program Files/Image-Line/FL Studio 2025"

# Переменная - альтернативная папка расположения программы для удобства (симлинк)
export FLSTUDIO_SYMLINK="$FLSTUDIO_ROOT/program"

## Создаём только базовые папки. Папка программы и симлинк для нее будут созданы в конце скрипта.
mkdir -pm755 "$FLSTUDIO_ROOT" "$WINEPREFIX_FOLDER"

## Сообщаем о запуске
echo "[START] $(date '+%d.%m.%y %H:%M:%S') Скрипт запущен" > "$FLSTUDIO_ROOT/FLStudioSetup.log"
echo "[DIR] $(date '+%d.%m.%y %H:%M:%S') Созданы базовые директории: $FLSTUDIO_ROOT и $WINEPREFIX_FOLDER" >> "$FLSTUDIO_ROOT/FLStudioSetup.log"

# 1. Репозитории и пакеты

# Условие с проверкой ввода пользователя
while true; do
    read -p "Установить Wine и Winetricks ([Д]/н)? " user_input

    # Если ввели Enter (пустой ввод) - считаем как Да
    if [[ -z "$user_input" ]]; then
        user_input="Y"
    fi

    # Если ввели Д или Y (независимо от регистра) - начинаем установку
    if [[ "$user_input" =~ ^[ДдYy]$ ]]; then

        echo "[USER INPUT] $(date '+%d.%m.%y %H:%M:%S') Пользователь подтвердил установку Wine и Winetricks." >> "$FLSTUDIO_ROOT/FLStudioSetup.log"
        echo "Предварительная настройка и добавление репозитория WineHQ..."

        echo "Включение поддержки 32-битной архитектуры..."
        sudo dpkg --add-architecture i386
        echo "[SYS] $(date '+%d.%m.%y %H:%M:%S') Включена поддержка архитектуры i386" >> "$FLSTUDIO_ROOT/FLStudioSetup.log"

        # Создаем директорию для ключей, если её нет, сразу назначая права
        sudo mkdir -pm755 /etc/apt/keyrings
        echo "[SYS] $(date '+%d.%m.%y %H:%M:%S') Проверена/создана папка /etc/apt/keyrings" >> "$FLSTUDIO_ROOT/FLStudioSetup.log"

        # Скачиваем актуальный ключ репозитория сразу в хранилище ключей
        sudo wget -O /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key
        echo "[DOWNLOAD] $(date '+%d.%m.%y %H:%M:%S') Скачан ключ репозитория WineHQ" >> "$FLSTUDIO_ROOT/FLStudioSetup.log"

        # Скачиваем файл источников репозитория для Ubuntu 20.04 (Focal)
        sudo wget -O /etc/apt/sources.list.d/winehq-focal.sources https://dl.winehq.org/wine-builds/ubuntu/dists/focal/winehq-focal.sources
        echo "[DOWNLOAD] $(date '+%d.%m.%y %H:%M:%S') Скачан файл репозитория winehq-focal.sources" >> "$FLSTUDIO_ROOT/FLStudioSetup.log"


        echo "Обновление кэша пакетов..."
        sudo apt update
        echo "[SYS] $(date '+%d.%m.%y %H:%M:%S') Кэш пакетов apt успешно обновлен" >> "$FLSTUDIO_ROOT/FLStudioSetup.log"

        echo "Установка Wine, Winetricks и Zenity..."
        sudo apt install --install-recommends winehq-stable winetricks zenity -y

        echo "Установка пакетов завершена. Продолжаем..."
        echo "[INSTALL] $(date '+%d.%m.%y %H:%M:%S') Успешно установлены пакеты winehq-stable, winetricks и zenity" >> "$FLSTUDIO_ROOT/FLStudioSetup.log"
        break # Выходим из цикла

    elif [[ "$user_input" =~ ^[НнNn]$ ]]; then
        echo "Установка пакетов пропущена. Продолжаем..."
        echo "[USER INPUT] $(date '+%d.%m.%y %H:%M:%S') Пользователь пропустил установку Wine и Winetricks." >> "$FLSTUDIO_ROOT/FLStudioSetup.log"
        break # Выходим из цикла

    else
        echo "Некорректный ввод. Пожалуйста, введите Д или Н."
        echo "[USER INPUT ERROR] $(date '+%d.%m.%y %H:%M:%S') Неверный ввод пользователя: $user_input" >> "$FLSTUDIO_ROOT/FLStudioSetup.log"
        echo ""
    fi
done

# 3. Настраиваем права в папках
echo "Настройка прав доступа корневой директории..."
## Меняем права и владельца $FLSTUDIO_ROOT на текущего пользователя
chown -R $USER:$USER "$FLSTUDIO_ROOT" && chmod 755 "$FLSTUDIO_ROOT" && chmod g+s "$FLSTUDIO_ROOT"
echo "[PERMISSIONS] $(date '+%d.%m.%y %H:%M:%S') Изменен владелец на $USER и выставлены права 755 на $FLSTUDIO_ROOT" >> "$FLSTUDIO_ROOT/FLStudioSetup.log"ллллллллллллллллллллллллллллллллллллллллллллллллллллллл

# 4. Устанавлллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллллл
echo "Установка библиотек через winetricks (это может занять несколько минут)..."
echo "[WINETRICKS START] $(date '+%d.%m.%y %H:%M:%S') Начало установки компонентов win10, dotnet48, vcrun2022, dxvk" >> "$FLSTUDIO_ROOT/FLStudioSetup.log"

## Установка библиотек через winetricks (ошибки пишутся в лог)
WINEPREFIX="$WINEPREFIX_FOLDER" winetricks -q win10 dotnet48 vcrun2022 dxvk 2>> "$FLSTUDIO_ROOT/FLStudioSetup.log"
echo "[WINETRICKS END] $(date '+%d.%m.%y %H:%M:%S') Процесс winetricks завершен" >> "$FLSTUDIO_ROOT/FLStudioSetup.log"


