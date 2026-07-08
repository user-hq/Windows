<#
    Скрипт для проверки целостности системных файлов Windows с помощью SFC
    
    ОПИСАНИЕ:
    Скрипт сканирует указанные исходные директории на наличие файлов,
    которых нет в целевой директории F:\Windows, и запускает проверку
    их целостности с помощью утилиты SFC (System File Checker).

    ВАЖНЫЕ ТРЕБОВАНИЯ:
    * Свободное место на диске C: для временных файлов SFC (очень много, %TEMP%\SSS_*\ )
    * Достаточное свободное место на диске $targetRoot (минимум 15-20% от размера проверяемых файлов)
    * Права администратора для выполнения скрипта
    * Доступность всех указанных путей
    * Доступ к исходным директориям для чтения
    * Доступ к целевой директории для записи
    * Корректная работа службы Windows Resource Protection
    * Наличие подключения к интернету (может потребоваться для восстановления файлов)
    * Убедитесь в стабильности электропитания

    ОГРАНИЧЕНИЯ:
    * Проверка может занять продолжительное время
    * При недостатке места операция может не завершится ошибкой, а продолжит напрасные попытки для путей

    ПАРАМЕТРЫ:
    $sourceRoots - массив исходных директорий для сканирования
    $targetRoot - целевая директория (F:\Windows), она же $offwinDir
    $offbootDir - путь к загрузочной директории
    $offwinDir - путь к Windows директории
    * Пути должны заканчиваться \
#>

# Определяем пути
$sourceRoots = @(
    "C:\mnt\Install.Wim\Windows\",
    "L:\Windows\",
    "C:\Windows\"
)
$targetRoot = "F:\Windows\"
$offbootDir = "F:\"
$offwinDir = "F:\Windows\"

# Получаем все файлы из целевых директорий и формируем команды SFC
foreach ($sourceRoot in $sourceRoots) {
    try {
        Write-Host "Обработка источника: ${sourceRoot}"
        
        # Получаем все файлы из текущей директории
        Get-ChildItem -Path $sourceRoot -Recurse -File | ForEach-Object {
            try {
                # Формируем относительный путь
                $relativePath = $_.FullName.Substring($sourceRoot.Length)
                $targetPath = Join-Path $targetRoot $relativePath
                
                # Проверяем наличие файла в целевой директории
                if (-not (Test-Path $targetPath)) {
                    # Формируем команду SFC только для отсутствующих файлов
                    $sfcCommand = @"
sfc /SCANFILE="$targetPath" /OFFBOOTDIR="$offbootDir" /OFFWINDIR="$offwinDir"
"@
                    
                    Write-Host "Формируется команда для: ${targetPath}"
                    
                    # Запускаем проверку
                    try {
                        Invoke-Expression $sfcCommand
                    } catch {
                        Write-Host "Ошибка при выполнении SFC для файла ${targetPath}: $_"
                    }
                }
            } catch {
                Write-Host "Ошибка при обработке файла $($_.FullName): $_"
            }
        }
    } catch {
        Write-Host "Ошибка при обработке источника ${sourceRoot}: $_"
    }
}
