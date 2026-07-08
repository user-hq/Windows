<#
Скрипт для автоматического удаления временных папок в %TEMP%

ОПИСАНИЕ:
Скрипт регулярно проверяет папку %TEMP% на наличие подпапок,
начинающихся с SSS_, и удаляет их, если они старше 10 минут

ПАРАМЕТРЫ:
- Временной интервал: 10 минут
- Маска папок: SSS_*
- Путь: %TEMP%
#>

# Определяем путь к временной папке
$tempPath = [System.Environment]::GetEnvironmentVariable("TEMP")
$folderPattern = "SSS_*"
$timeThreshold = 10 # в минутах

# Функция для удаления старых папок
function Remove-OldFolders {
    try {
        # Получаем список подходящих папок
        $folders = Get-ChildItem -Path $tempPath -Directory | 
                  Where-Object { $_.Name -like $folderPattern }

        foreach ($folder in $folders) {
            # Проверяем возраст папки
            if ((Get-Date) - $folder.LastWriteTime -gt [timespan]::FromMinutes($timeThreshold)) {
                Write-Host "Удаление папки: $($folder.FullName)"
                Remove-Item -Path $folder.FullName -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    } catch {
        Write-Host "Ошибка при обработке: $_"
    }
}

# Бесконечный цикл с задержкой
while ($true) {
    try {
        Write-Host "Проверка временных папок в $tempPath"
        Remove-OldFolders
        
        # Пауза на 1 минуту перед следующей проверкой
        Start-Sleep -Seconds 60
    } catch {
        Write-Host "Критическая ошибка: $_"
        Start-Sleep -Seconds 60
    }
}
