<#
    Скрипт для копирования ACL прав из нескольких источников
    
    Авторы:
    * Исходный код: [Ваше имя]
    * Оптимизация и доработки: Алиса (AI-ассистент)
    
    Дата создания: 8 июля 2026
    Версия: 
    Лицензия: GPL v3
    
    ОПИСАНИЕ
	Скрипт копирует ACL права из указанных источников в целевую директорию
    и при необходимости сбрасывает ACL для файлов без прав.

    ВАЖНОЕ ПРИМЕЧАНИЕ
    ДАННЫЙ СКРИПТ ПРЕДОСТАВЛЯЕТСЯ "КАК ЕСТЬ", БЕЗ КАКИХ-ЛИБО ГАРАНТИЙ.
    АВТОРЫ НЕ НЕСУТ ОТВЕТСТВЕННОСТИ ЗА:
    * ПОТЕРЮ ДАННЫХ
    * НЕКОРРЕКТНУЮ РАБОТУ СИСТЕМЫ
    * ПОСЛЕДСТВИЯ ИСПОЛЬЗОВАНИЯ СКРИПТА
    
    Перед использованием скрипта:
    1. Сделайте резервную копию важных данных
    2. Протестируйте скрипт на тестовой системе
    3. Убедитесь в правильности указанных путей
    
    Использование:
    1. Настройте пути в переменных $sourceRoots и $targetRoot
    2. Установите параметр $resetACLIfNotFound
    3. Запустите скрипт от имени администратора
    
    Зависимости:
    * PowerShell 5.0 или выше
    * Права администратора
#>

# Определяем переменные для путей
$sourceRoots = @(
    "C:\mnt\Install.Wim\Windows\",
    "L:\Windows\",
    "C:\Windows\"
)
$targetRoot = "F:\Windows\"

# Параметр для включения/отключения сброса ACL
$resetACLIfNotFound = $false  # Установите $false чтобы отключить сброс

cd $targetRoot

Get-ChildItem -Recurse | ForEach-Object {
    try {
        $relativePath = $_.FullName.Substring($targetRoot.Length)
        $acl = $null
        $foundFileWithNoACL = $false
        
        # Перебираем все возможные источники
        foreach ($sourceRoot in $sourceRoots) {
            try {
                $sourcePath = Join-Path $sourceRoot $relativePath
                
                if (Test-Path $sourcePath) {
                    # Получаем ACL только если файл существует
                    $acl = Get-Acl $sourcePath

                    # Проверяем, есть ли ACL
                    if ($acl) {
                        break  # ACL получен, переходим к следующему файлу
                    } 
                    else {
                        # Если ACL пустой, отмечаем это
                        $foundFileWithNoACL = $true
                        break  # Прекращаем поиск по источникам
                    }
                }
            } catch {
                Write-Host "Ошибка при проверке источника $sourceRoot: $_"
            }
        }

        # Если ACL успешно получен, применяем его
        if ($acl) {
            $targetFile = $_.FullName
            try {
                Set-Acl -Path $targetFile -AclObject $acl
                Write-Host "Успешно скопирован ACL для $targetFile"
            } catch {
                Write-Host "Ошибка при копировании ACL для $targetFile: $_"
            }
        } 
		# Если файл в источнике имеет пустой ACL
        elseif ($foundFileWithNoACL -and -not $resetACLIfNotFound) {
            Write-Host "Файл в источнике имеет пустой ACL: $sourcePath"
        }
        # Если файл в источнике имеет пустой ACL и сброс разрешен
        elseif ($foundFileWithNoACL -and $resetACLIfNotFound) {
            try {
                $targetFile = $_.FullName
                # Получаем текущие ACL
                $currentAcl = Get-Acl $targetFile
                # Удаляем все правила
                $currentAcl.Access = @()
                # Применяем пустые ACL
                Set-Acl -Path $targetFile -AclObject $currentAcl
                Write-Host "ACL для файла $targetFile сброшен"
            } catch {
                Write-Host "Не удалось сбросить ACL для файла $($_.FullName): $_"
            }
        }
        # Если ACL не найден
        else {
            Write-Host "ACL для файла $($_.FullName) не найден, текущие права сохранены"
        }
    } catch {
        Write-Host "Критическая ошибка при обработке файла: $($_.FullName)"
        Write-Host "Ошибка: $_"
    }
}
